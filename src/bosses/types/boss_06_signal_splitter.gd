extends FloatBoss
## Level 6: Funkspalter. Versteckt sich zwischen Projektionen. Sie flackern, werfen keinen
## Schatten und platzen bei Treffern. Wer den Echten trifft, überlastet ihn.

const SHELL := 0.5
const STUNNED := 2.0

## Hologramm des Bosses. Zählt als Ziel, damit die Zielhilfe den Echten nicht verrät.
class Ghost extends Node3D:
	var body_radius := 1.8
	var obstacle: CollisionObject3D
	var health := Health.new()
	var model: MachineModel
	var facing := 0.0
	var _boss: Boss
	var _time := randf() * 10.0

	func _init(boss: Boss, packed: PackedScene) -> void:
		_boss = boss
		top_level = true
		model = MachineModel.new(packed)
		add_child(model)
		model.set_shadows(false)
		model.set_tint(Color(0.1, 0.3, 0.75, 0.7))
		var zone := HitZone.sphere(self, 1.5)
		add_child(zone)

	func get_aim_position() -> Vector3:
		return global_position

	func take_hit(hit: Hit) -> bool:
		if hit.team != Hit.Team.PLAYER or is_queued_for_deletion():
			return false
		_boss.call(&"_pop_ghost", self)
		return true

	func _process(delta: float) -> void:
		_time += delta
		var flicker := 0.12 + 0.1 * sin(_time * 7.0) + (0.3 if fmod(_time, 1.7) < 0.09 else 0.0)
		model.set_dissolve(maxf(flicker, 0.02))
		model.global_transform = Transform3D(Basis(Vector3.UP, facing), global_position + Vector3.UP * sin(_time * 1.3) * 0.18)
		model.part("Ring").rotation.z = _time * 0.6
		model.update(delta)

var _ghosts: Array[Ghost] = []
var _shell: Array[HitZone] = []
var _spin := 0.0
var _spin_speed := 0.6
## Schaden seit Beginn der Täuschung.
var _found := 0.0
var _is_hidden := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/signal_splitter.scn")


func _setup() -> void:
	display_name = "FUNKSPALTER"
	epithet = "Welche Stimme ist die echte?"
	glow = Color(0.3, 0.62, 1.0)
	speed = 4.6
	turn_rate = 3.0
	body_radius = 1.8
	aim_height = 0.0
	hover = 4.2
	_shell.append(add_weak_point("Body", 1.0, Vector3.ZERO, 1.0))
	add_zone("Body", Vector3(4.6, 4.6, 0.9), Vector3(0, 0, 0.35), SHELL)


func _calm() -> void:
	super()
	_drop_ghosts()
	_spin_speed = 0.6
	set_open(_shell, false, 1.0)


func _exit_tree() -> void:
	_drop_ghosts()


func dismiss() -> void:
	_drop_ghosts()
	super()


func take_hit(hit: Hit) -> bool:
	var was_hurt := super(hit)
	if was_hurt and _is_hidden:
		_found += hit.damage
	return was_hurt


func _die() -> void:
	_drop_ghosts()
	super()


func _fight() -> void:
	await circle(1.4, 12.0)
	if phase == 1:
		await minefield(8, 6.0)
	elif phase == 2:
		await spiral("Muzzle", 4, 2.6)
	await volley(["Muzzle"], 8 + phase * 3, 0.13, 21.0, 8.0, 0.05)
	match randi() % 2:
		0:
			await _pulse_waves(2 + phase)
		1:
			await _short_circuit()
	await track(0.4)
	await _deceive()
	await track(0.6)


## Elektrische Impulswellen laufen über den Boden. Drüberspringen.
func _pulse_waves(count: int) -> void:
	hover = 2.4
	_spin_speed = 5.0
	await charge_up(0.8)
	for k in count:
		quake(global_position, 15.0, 11.0 + k * 1.5)
		for n in 4:
			var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 4.0 + k) * 3.0
			Battle.current.effects.lightning(global_position, Vector3(global_position.x, arena.y, global_position.z) + out, glow, 0.05, 0.2)
		await track(0.62)
	hover = 4.2
	_spin_speed = 0.6


## Blitze schlagen in einer Reihe auf die Figur zu.
func _short_circuit() -> void:
	for k in 2 + phase:
		await eruption(_on_ground(global_position), 8, 1.7, 15.0, 0.0, [0.0, 0.35, -0.35][k % 3])
		await track(0.25)


## Verteilt sich mit seinen Abbildern im Kreis. Alle feuern, aber nur einer ist echt.
func _deceive() -> void:
	is_invulnerable = true
	await charge_up(0.7)
	Sound.play(&"warp", global_position, 3.0)
	Battle.current.effects.warp(global_position, glow, 4.0)
	var count := 4 + phase
	var own := randi() % count
	var turn := randf() * TAU
	var radius := minf(arena_radius * 0.62, 14.0)
	var places := PackedVector3Array()
	for k in count:
		places.append(arena + Vector3(sin(turn + TAU * k / count) * radius, hover, cos(turn + TAU * k / count) * radius))
	for k in count:
		if k == own:
			global_position = places[k]
			velocity = Vector3.ZERO
			reset_physics_interpolation()
		else:
			var ghost := Ghost.new(self, _get_model())
			get_parent().add_child(ghost)
			ghost.global_position = places[k]
			Battle.current.add_target(ghost)
			_ghosts.append(ghost)
		Battle.current.effects.warp(places[k], glow, 2.6)
	is_invulnerable = false
	_is_hidden = true
	_found = 0.0
	var until := _time + 9.0
	var next_shot := _time + 0.9
	var limit := _get_timed_damage(0.035)
	while _time < until and _found < limit and not _ghosts.is_empty():
		turn += 0.2 * get_physics_process_delta_time()
		_orbit(turn, own, count, radius)
		if _time > next_shot:
			next_shot = _time + 0.85 - phase * 0.12
			_shoot_from_any()
		await ticked
	_is_hidden = false
	if _found >= limit or _ghosts.is_empty():
		await _overload()
	else:
		await _punish()


func _orbit(turn: float, own: int, count: int, radius: float) -> void:
	var slot := 0
	for k in count:
		var place := arena + Vector3(sin(turn + TAU * k / count) * radius, hover, cos(turn + TAU * k / count) * radius)
		if k == own:
			global_position = Vector3(place.x, global_position.y, place.z)
			turn_to(get_player_direction())
			continue
		for ghost in _ghosts:
			if ghost.get_meta(&"slot", -1) == k or not ghost.has_meta(&"slot") and slot == 0:
				ghost.set_meta(&"slot", k)
				ghost.global_position = place
				var way := get_player_position() - place
				ghost.facing = atan2(-way.x, -way.z)
				slot = 1
				break
		slot = 0


## Alle dürfen schießen. Die Projektionen treffen schwächer.
func _shoot_from_any() -> void:
	var pick := randi() % (_ghosts.size() + 1)
	if pick == _ghosts.size():
		fan(_at("Muzzle"), 5, 0.6, 17.0, 10.0)
	else:
		fan(_ghosts[pick].global_position, 5, 0.6, 17.0, 5.0)


func _pop_ghost(ghost: Ghost) -> void:
	_ghosts.erase(ghost)
	var at := ghost.global_position
	ghost.queue_free()
	Battle.current.effects.warp(at, glow, 3.0)
	Battle.current.effects.sparks(at, Vector3.UP, glow, 2.0)
	Sound.play(&"shield_break", at, -2.0)
	# Der Trugschluss kostet: Das Bild entlädt sich.
	burst(at, 10, 10.0, 7.0, randf())


func _drop_ghosts() -> void:
	_is_hidden = false
	for ghost in _ghosts:
		if is_instance_valid(ghost):
			ghost.queue_free()
	_ghosts.clear()


## Enttarnt: Die Projektionen brechen zusammen und der Kern liegt frei.
func _overload() -> void:
	for ghost in _ghosts.duplicate():
		Battle.current.effects.warp(ghost.global_position, glow, 2.4)
	_drop_ghosts()
	Sound.play(&"shield_break", global_position, 3.0)
	set_open(_shell, true, STUNNED)
	hover = 1.9
	_spin_speed = 0.1
	tilt = Vector3(0.25, 0, 0.3)
	var until := _time + 4.4 - phase * 0.4
	while _time < until:
		if randf() < 0.12:
			Battle.current.effects.lightning(global_position, global_position + Vector3(randf_range(-3, 3), randf_range(-1.6, 2.5), randf_range(-3, 3)), glow, 0.05, 0.15)
		await ticked
	set_open(_shell, false, 1.0)
	tilt = Vector3.ZERO
	hover = 4.2
	_spin_speed = 0.6


## Nicht gefunden: Jedes Bild schickt eine Impulswelle.
func _punish() -> void:
	for ghost in _ghosts:
		quake(ghost.global_position, 14.0, 12.0)
		Battle.current.effects.warp(ghost.global_position, glow, 3.0)
		await wait(0.35)
	_drop_ghosts()
	quake(global_position, 14.0, 12.0)


func _animate_parts(delta: float) -> void:
	_spin += _spin_speed * delta
	model.part("Ring").rotation.z = _spin
	for k in 5:
		model.part("Claw%d" % k).rotation.x = sin(_time * 1.7 + k * 1.1) * 0.18 - 0.1
	if randf() < 0.05:
		var a := randf() * TAU
		Battle.current.effects.lightning(global_position, model.global_transform * (Vector3(sin(a), cos(a), 0) * 2.3), glow, 0.03)

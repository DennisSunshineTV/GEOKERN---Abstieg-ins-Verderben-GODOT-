extends SpiderBoss
## Level 18: Spaltzahn. Verschwindet im lockeren Fels am Rand der Halle und bricht an
## anderer Stelle hervor. Bleibt der Bohrer danach stecken, klaffen die Antriebsgehäuse auf.

const ARMORED := 0.5
const EXPOSED := 2.2
const STONE := Color(0.32, 0.29, 0.34)

var _drives: Array[HitZone] = []
var _spin := 0.0
var _spin_speed := 1.5
var _flap := 0.0
var _is_exposed := false
var _is_buried := false
var _nod := 0.0
var _nod_now := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/cleft_tooth.scn")


func _setup() -> void:
	display_name = "SPALTZAHN"
	epithet = "Für ihn ist jede Wand nur eine Tür"
	glow = Color(1.0, 0.6, 0.16)
	speed = 4.4
	turn_rate = 2.6
	body_radius = 2.1
	aim_height = 2.6
	ride_height = 2.3
	build_legs(4, 1.9, 2.4, Vector2(1.35, 1.3), Vector2(2.9, 2.8), 0.3)
	add_zone("Body", Vector3(2.9, 2.6, 3.8), Vector3(0, 0.4, 0.2), ARMORED)
	add_zone("Neck", Vector3(1.7, 1.7, 3.4), Vector3(0, 0, -2.2), 0.2)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var zone := HitZone.sphere(self, 1.0, 0.0)
		zone.position = Vector3(side * 0.35, 0, 0)
		model.part("Drive%d" % k).add_child(zone)
		zone.set_active(false)
		_drives.append(zone)


func _calm() -> void:
	super()
	_surface()
	_close_drives()
	_spin_speed = 1.5
	_nod = 0.0


func _die() -> void:
	_surface()
	super()


func _fight() -> void:
	if phase == 1:
		await leap_to_player(6.0, 0.9, 3.6, 22.0)
	elif phase == 2:
		await leap_to_player(6.0, 0.85, 3.6, 22.0)
		await strike_lanes(2)
	await approach(10.0, 1.4)
	match randi() % 3:
		0:
			await _split_ground()
		1:
			await _throw_rocks()
		2:
			await stomp(1 + phase, 17.0)
	await track(0.3)
	for k in 1 + phase:
		await _burrow(k == phase)
	await _get_stuck()
	await track(0.4)


# --- Durch den Fels -----------------------------------------------------------

## Läuft zur nächsten Wand, bohrt sich hinein und bricht bei der Figur wieder heraus.
func _burrow(is_last: bool) -> void:
	var out := Vector3(global_position.x - arena.x, 0, global_position.z - arena.z)
	out = out.normalized() if out.length() > 1.0 else -get_player_direction()
	_spin_speed = 16.0
	var edge := arena + out * (arena_radius - 2.5)
	var limit := _time + 3.0
	while _time < limit and Vector2(global_position.x - edge.x, global_position.z - edge.z).length() > 2.0:
		var way := (edge - global_position) * Vector3(1, 0, 1)
		turn_to(way.normalized(), 8.0)
		move(way.normalized(), 2.6)
		await ticked
	stop()
	is_invulnerable = true
	is_flying = true
	Sound.play(&"beam", global_position, 1.0)
	var from := global_position
	var start := _time
	while _time < start + 0.9:
		turn_to(out, 10.0)
		global_position = from + out * (_time - start) / 0.9 * 7.5
		velocity = Vector3.ZERO
		_break_rock(arena + out * (arena_radius - 0.5) + Vector3.UP * randf_range(0.5, 4.0))
		await ticked
	_bury()
	# Das Grollen wandert an der Wand entlang zu einer Stelle, die der Figur nahe ist.
	var here := atan2(out.x, out.z)
	var player := get_player_position() - arena
	var goal := atan2(player.x, player.z) + randf_range(0.9, 2.2) * (1.0 if randf() < 0.5 else -1.0)
	var span := wrapf(goal - here, -PI, PI)
	var seconds := 0.8 + absf(span) * 0.45
	start = _time
	while _time < start + seconds:
		var angle := here + span * (_time - start) / seconds
		_break_rock(arena + Vector3(sin(angle), 0, cos(angle)) * (arena_radius - 0.5) + Vector3.UP * randf_range(0.3, 3.0), 0.25)
		await ticked
	var spot := arena + Vector3(sin(goal), 0, cos(goal)) * (arena_radius - 0.5)
	var toward := (get_player_position() - spot) * Vector3(1, 0, 1)
	var line := toward.normalized()
	# Die Spur am Boden zeigt, wohin der Stoß geht.
	for k in 9:
		Battle.current.effects.mark(_on_ground(spot + line * (2.0 + k * 3.0)), 1.7, 0.85 - phase * 0.08, glow)
	var until := _time + 0.85 - phase * 0.08
	while _time < until:
		_break_rock(spot + Vector3.UP * randf_range(0.5, 4.0))
		await ticked
	global_position = Vector3(spot.x, arena.y, spot.z)
	facing = atan2(-line.x, -line.z)
	reset_physics_interpolation()
	_surface()
	for k in 5:
		_break_rock(spot + Vector3(randf_range(-1, 1), randf_range(1, 4), randf_range(-1, 1)), 1.0)
	Battle.current.camera.add_shake(0.6)
	Sound.play(&"explosion", spot, 2.0)
	await _charge_through(line, is_last)


## Stürmt mit dem Bohrer voran quer durch die Halle.
func _charge_through(direction: Vector3, is_last: bool) -> void:
	var from := global_position
	var has_hit := false
	while true:
		var out := Vector3(global_position.x - arena.x, 0, global_position.z - arena.z)
		if global_position.distance_to(from) > 6.0 and out.length() > arena_radius - 3.6 and out.dot(direction) > 0.0:
			break
		_wish = direction * (21.0 + phase * 1.5)
		velocity.x = _wish.x
		velocity.z = _wish.z
		var tip := _at("Tip")
		var body := get_player_position() + Vector3.UP
		if not has_hit and (get_player_distance() < body_radius + 1.2 or body.distance_to(tip) < 1.9) and get_player_position().y < global_position.y + 2.6:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 26.0, body, direction, 15.0))
		if randf() < 0.4:
			Battle.current.effects.debris(_on_ground(global_position), STONE, 0.7)
		await ticked
	stop()
	velocity = Vector3.ZERO
	quake(global_position + direction * 2.0, 15.0, 13.0)
	if not is_last:
		await wait(0.25)


func _bury() -> void:
	_is_buried = true
	model.visible = false
	Battle.current.targets.erase(self)


func _surface() -> void:
	if not _is_buried:
		return
	_is_buried = false
	model.visible = true
	is_invulnerable = false
	is_flying = false
	walker.reset()
	if self not in Battle.current.targets:
		Battle.current.targets.append(self)


func _break_rock(at: Vector3, chance := 0.5) -> void:
	if randf() < chance:
		Battle.current.effects.debris(at, STONE, 1.5)
		Battle.current.effects.smoke(at, 2.2, Color(0.4, 0.37, 0.42, 0.5))
		if randf() < 0.3:
			Sound.play(&"slam", at, -6.0, 0.2)
			Battle.current.shake_at(at, 0.2)


## Der Bohrer steckt in der Wand. Die Klappen der Antriebe springen auf.
func _get_stuck() -> void:
	stop()
	_spin_speed = 0.0
	_nod = -0.25
	_is_exposed = true
	for zone in _drives:
		zone.set_active(true)
	set_open(_drives, true, EXPOSED)
	Sound.play(&"shield_break", global_position)
	var until := _time + 5.0 - phase * 0.3
	while _time < until:
		twist = sin(_time * 13.0) * 0.07
		if randf() < 0.14:
			var k := randi() % 2
			Battle.current.effects.sparks(_at("Drive%d" % k), model.global_basis.x * (-1.0 if k == 0 else 1.0), glow, 1.2)
			Battle.current.effects.smoke(_at("Drive%d" % k), 1.2)
		await ticked
	_close_drives()
	twist = 0.0
	_nod = 0.0
	_spin_speed = 1.5
	await wait(0.4)


func _close_drives() -> void:
	_is_exposed = false
	set_open(_drives, false, 0.0)
	for zone in _drives:
		zone.set_active(false)


# --- Angriffe -----------------------------------------------------------------

## Setzt den Bohrer auf den Boden: Risse laufen auf die Figur zu.
func _split_ground() -> void:
	stop()
	_nod = 0.35
	_spin_speed = 12.0
	await charge_up(0.7)
	_nod = -0.6
	crouch = 0.6
	await wait(0.16)
	var at := _on_ground(global_position + get_forward() * 4.0)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.8, 22.0, 12.0)
	Battle.current.effects.debris(at, STONE, 2.0)
	Battle.current.shake_at(at, 0.5)
	for k in 2 + phase:
		for turn: float in [-0.42, 0.0, 0.42]:
			eruption(at, 9, 1.7, 15.0, 0.0, turn + (0.21 if k % 2 else 0.0))
		await wait(0.75)
	crouch = 0.0
	_nod = 0.0
	_spin_speed = 1.5


## Schleudert Gesteinsbrocken hoch, die rund um die Figur niedergehen.
func _throw_rocks() -> void:
	stop()
	_nod = -0.5
	_spin_speed = 14.0
	await charge_up(0.6)
	_nod = 0.35
	for k in 4:
		Battle.current.effects.debris(global_position + get_forward() * 3.5 + Vector3.UP, STONE, 1.6)
	await bombard(3 + phase, 3 + phase, 2.2, 1.05, 0.5, 17.0)
	_nod = 0.0
	_spin_speed = 1.5


func _animate_body(delta: float, _body: Node3D) -> void:
	_spin += _spin_speed * delta
	_nod_now = lerpf(_nod_now, _nod, 1.0 - exp(-10.0 * delta))
	_flap = lerpf(_flap, 1.0 if _is_exposed else 0.0, 1.0 - exp(-8.0 * delta))
	model.part("Neck").rotation.x = _nod_now
	model.part("Drill").rotation.z = _spin
	for k in 2:
		model.part("Flap%d" % k).rotation.z = (-1.0 if k == 0 else 1.0) * _flap * 1.9
		var mesh: MeshInstance3D = model.part("Drive%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _flap * (2.4 + sin(_time * 14.0) * 0.8))

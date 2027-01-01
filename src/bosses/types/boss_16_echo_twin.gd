extends MechBoss
## Level 16: Echozwilling. Neben dem Echten läuft eine Projektion, die jede Bewegung
## nachmacht. Nur der Echte wirft einen Schatten, wirbelt Staub auf und lässt den Boden beben.

const ARMORED := 0.8
const STUNNED := 2.0

## Projektion des Bosses. Zählt als Ziel, damit die Zielhilfe den Echten nicht verrät.
class Echo extends Node3D:
	var body_radius := 1.3
	var obstacle: CollisionObject3D
	var health := Health.new()
	var model: MachineModel
	## Winkel zum Echten, von der Figur aus gesehen.
	var turn := PI
	var facing := 0.0
	var away := 0.0
	var _boss: MechBoss
	var _parts: Array[Array] = []
	var _damage := 0.0
	var _time := 0.0

	func _init(boss: MechBoss, packed: PackedScene) -> void:
		_boss = boss
		top_level = true
		model = MachineModel.new(packed)
		add_child(model)
		model.set_shadows(false)
		var zone := HitZone.box(self, Vector3(2.0, 4.2, 1.8))
		zone.position.y = 2.6
		add_child(zone)
		var own := model.scene.find_children("*", "Node3D", true, false)
		var other := boss.model.scene.find_children("*", "Node3D", true, false)
		for k in own.size():
			if own[k] is not MeshInstance3D:
				_parts.append([own[k], other[k]])

	func get_aim_position() -> Vector3:
		return global_position + Vector3.UP * 3.8

	func take_hit(hit: Hit) -> bool:
		if hit.team != Hit.Team.PLAYER or away > 0.0:
			return false
		model.flash(0.25)
		_damage += hit.damage
		if _damage > 90.0:
			_damage = 0.0
			_boss.call(&"_punish_mistake", self)
		return true

	func vanish(seconds: float) -> void:
		away = seconds
		model.visible = false
		Battle.current.targets.erase(self)
		Battle.current.effects.warp(get_aim_position(), _boss.glow, 3.0)

	func appear() -> void:
		away = 0.0
		model.visible = true
		if self not in Battle.current.targets:
			Battle.current.targets.append(self)

	## Läuft dorthin, wo der Echte im Spiegel stünde.
	func _physics_process(delta: float) -> void:
		_time += delta
		if away > 0.0:
			away -= delta
			if away <= 0.0 and not _boss.is_invulnerable:
				appear()
				Battle.current.effects.warp(get_aim_position(), _boss.glow, 3.0)
			return
		var player := _boss.get_player_position()
		var offset := (_boss.global_position - player).rotated(Vector3.UP, turn)
		var goal := player + Vector3(offset.x, 0, offset.z)
		var out := Vector3(goal.x - _boss.arena.x, 0, goal.z - _boss.arena.z).limit_length(_boss.arena_radius - 1.5)
		goal = _boss.arena + out
		var flat := Vector3(global_position.x, goal.y, global_position.z).move_toward(goal, delta * maxf(_boss.velocity.length() * 1.5, 7.0))
		global_position = Vector3(flat.x, _boss.global_position.y, flat.z)
		var way := player - global_position
		var ahead := atan2(-way.x, -way.z) + wrapf(_boss.facing - atan2(-_boss.get_player_direction().x, -_boss.get_player_direction().z), -PI, PI)
		facing = lerp_angle(facing, ahead, 1.0 - exp(-8.0 * delta))

	func _process(delta: float) -> void:
		if away > 0.0:
			return
		for pair in _parts:
			pair[0].transform = pair[1].transform
		model.global_transform = Transform3D(Basis(Vector3.UP, facing), get_global_transform_interpolated().origin)
		# Kaum sichtbar: Alle paar Sekunden reißt das Bild kurz ab.
		model.set_dissolve(0.3 if fmod(_time, 3.1) < 0.07 else 0.015)
		model.update(delta)

var _echoes: Array[Echo] = []
var _core: Array[HitZone] = []
## Schaden seit dem letzten Zusammenbruch.
var _found := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/echo_twin.scn")


func _setup() -> void:
	display_name = "ECHOZWILLING"
	epithet = "Zwei Schritte, nur ein Klang"
	glow = Color(0.2, 0.88, 1.0)
	speed = 5.4
	turn_rate = 4.0
	body_radius = 1.9
	aim_height = 3.8
	hip_height = 2.75
	shoulder = Vector3(0.95, 1.45, 0.0)
	rest_pose = Vector3(1.7, 1.9, -1.5)
	build_rig(Vector2(1.6, 1.6), Vector2(2.1, 2.3), 0.52, 0.85, 0.2)
	walker.step_time = 0.36
	_core.append(add_weak_point("Torso", 0.6, Vector3(0, 1.2, -0.45), 1.2))
	add_zone("Torso", Vector3(2.0, 1.8, 1.7), Vector3(0, 1.2, 0), ARMORED)
	add_zone("Head", Vector3(0.9, 0.9, 1.6), Vector3(0, 0.2, -0.3), 1.0)
	add_zone("Body", Vector3(1.5, 2.6, 1.3), Vector3(0, -0.9, 0), 0.6)


func begin_fight() -> void:
	for k in 2:
		var echo := Echo.new(self, _get_model())
		echo.turn = PI if k == 0 else TAU / 3.0
		get_parent().add_child(echo)
		echo.global_position = global_position
		_echoes.append(echo)
		Battle.current.add_target(echo)
		echo.vanish(1000.0)
	super()


func take_hit(hit: Hit) -> bool:
	var was_hurt := super(hit)
	if was_hurt:
		_found += hit.damage
	return was_hurt


func _calm() -> void:
	super()
	set_open(_core, false, 1.2)


func _die() -> void:
	_drop_echoes()
	super()


func _exit_tree() -> void:
	_drop_echoes()


func _drop_echoes() -> void:
	for echo in _echoes:
		if is_instance_valid(echo):
			echo.queue_free()
	_echoes.clear()


func _fight() -> void:
	await _shuffle()
	# Nichts davon kommt aus seinem Körper, sonst wäre der Echte sofort zu erkennen.
	if phase == 1:
		await minefield(7, 6.0)
	elif phase == 2:
		await encircle(2)
	var until := _time + 13.0
	var limit := _get_timed_damage(0.085)
	_found = 0.0
	while _time < until and _found < limit:
		await approach(6.0, 1.3)
		match randi() % 4:
			0:
				await _claws()
			1:
				await leap_to_player(4.5, 0.75, 3.2, 20.0)
				await track(0.35)
			2:
				await _scream()
			3:
				await _step_shots()
	if _found >= limit:
		await _short_out()
	await track(0.3)


# --- Täuschung ----------------------------------------------------------------

## Alle verschwinden und tauchen vertauscht wieder auf.
func _shuffle() -> void:
	stop()
	is_invulnerable = true
	await charge_up(0.5)
	Battle.current.effects.warp(get_aim_position(), glow, 3.6)
	Sound.play(&"warp", global_position, 3.0)
	model.visible = false
	for echo in _echoes:
		echo.vanish(1000.0)
	await wait(0.45)
	var used := 1 if phase < 2 else 2
	var player := get_player_position()
	var base := randf() * TAU
	var place := _in_arena(player + Vector3.FORWARD.rotated(Vector3.UP, base) * 9.0, 2.5)
	if place.distance_to(player) < 5.0:
		place = _in_arena(arena * 2.0 - player, 6.0)
	global_position = place
	velocity = Vector3.ZERO
	var way := player - place
	facing = atan2(-way.x, -way.z)
	walker.reset()
	reset_physics_interpolation()
	model.visible = true
	is_invulnerable = false
	Battle.current.effects.warp(get_aim_position(), glow, 3.0)
	for k in used:
		var echo := _echoes[k]
		echo.turn = PI if used == 1 else (TAU / 3.0) * (k + 1.0)
		var offset := (place - player).rotated(Vector3.UP, echo.turn)
		echo.global_position = _in_arena(player + offset, 2.5)
		echo.facing = atan2(offset.x, offset.z)
		echo.reset_physics_interpolation()
		echo.appear()
		Battle.current.effects.warp(echo.get_aim_position(), glow, 3.0)


## Auf das Bild geschossen: Es entlädt sich und ist kurz weg.
func _punish_mistake(echo: Echo) -> void:
	if _dying >= 0.0:
		return
	burst(echo.get_aim_position(), 12, 10.0, 9.0, randf())
	Sound.play(&"shield_break", echo.global_position)
	echo.vanish(3.0)


## Genug eingesteckt: Die Projektoren brechen zusammen, der Echte steht allein da.
func _short_out() -> void:
	stop()
	for echo in _echoes:
		if echo.away <= 0.0:
			echo.vanish(1000.0)
	Sound.play(&"shield_break", global_position, 3.0)
	set_open(_core, true, STUNNED)
	crouch = 0.75
	lean = -0.5
	set_arms(_mirror(Vector3(1.5, 0.6, -1.5), 0), Vector3(1.5, 0.6, -1.5), 5.0)
	var until := _time + 4.2 - phase * 0.3
	while _time < until:
		if randf() < 0.1:
			var at := get_aim_position()
			Battle.current.effects.lightning(at, at + Vector3(randf_range(-2, 2), randf_range(-1.6, 2), randf_range(-2, 2)), glow, 0.04, 0.14)
		await ticked
	set_open(_core, false, 1.2)
	crouch = 0.0
	rest_arms()


# --- Angriffe -----------------------------------------------------------------

func _claws() -> void:
	await approach(5.6, 1.0, 1.4)
	for k in 2 + mini(phase, 1):
		await _slash(k % 2)
	await track(0.35)


## Schneller Hieb mit einer Klaue samt Ausfallschritt.
func _slash(side: int) -> void:
	arm_goal[side] = _mirror(Vector3(2.6, 4.6, 1.0), side)
	arm_rate = 12.0
	twist = -0.6 if side == 1 else 0.6
	var until := _time + 0.38
	while _time < until:
		turn_to(get_player_direction(), 7.0)
		await ticked
	arm_goal[side] = _mirror(Vector3(-0.8, 1.2, -3.4), side)
	arm_rate = 26.0
	twist = -twist
	lean = -0.3
	velocity += get_forward() * 7.0
	await wait(0.1)
	swipe(5.4, 2.0, 18.0)
	Battle.current.effects.sparks(global_position + get_forward() * 2.6 + Vector3.UP * 0.3, get_forward(), glow, 1.5)
	await wait(0.2)
	rest_arms(8.0)


## Schallwelle aus dem Lichtring. Nur unter dem Echten bebt der Boden.
func _scream() -> void:
	stop()
	lean = 0.3
	set_arms(_mirror(Vector3(2.8, 4.2, 0.4), 0), Vector3(2.8, 4.2, 0.4), 7.0)
	await charge_up(0.7)
	lean = -0.2
	for k in 1 + phase:
		quake(global_position, 15.0, 12.5 + k * 1.5)
		await wait(0.55)
	rest_arms()


func _step_shots() -> void:
	for k in 3 + phase:
		var side := _strafe_side
		var until := _time + 0.34
		while _time < until:
			turn_to(get_player_direction(), 7.0)
			move(get_player_direction().cross(Vector3.UP) * side, 1.5)
			await ticked
		fan(_at("Eye"), 3 + phase, 0.35, 19.0, 9.0)
		_strafe_side = -_strafe_side
	stop()


func _on_step(at: Vector3) -> void:
	super(at)
	Battle.current.effects.smoke(at + Vector3.UP * 0.15, 1.0, Color(0.5, 0.55, 0.58, 0.45))
	Battle.current.effects.sparks(at, Vector3.UP, Color(1.0, 0.7, 0.35), 0.5)


func _animate(delta: float) -> void:
	super(delta)
	model.part("Halo").rotation.z = _time * 0.9

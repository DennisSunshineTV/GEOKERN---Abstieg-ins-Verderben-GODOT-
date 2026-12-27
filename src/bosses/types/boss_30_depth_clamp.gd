extends SpiderBoss
## Level 30, Hauptboss: Tiefenklammer. Fährt Druckwände aus dem Boden und engt die Arena
## ein. Ihre Klammern greifen langsam nach der Figur. Solange sie greifen, stehen die
## Hauben über den Antrieben offen.

const ARMORED := 0.35
const EXPOSED := 2.1
const GRAB_RADIUS := 2.8

var _arms: ArmRig
var _drives: Array[HitZone] = []
var _walls: Array[ClampWall] = []
var _cover: Array[float] = [0.0, 0.0]
var _cover_goal: Array[float] = [0.0, 0.0]
var _jaw: Array[float] = [0.35, 0.35]
var _jaw_now: Array[float] = [0.35, 0.35]


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/depth_clamp.scn")


func _setup() -> void:
	display_name = "TIEFENKLAMMER"
	epithet = "Der Druck hat jetzt Hände"
	glow = Color(1.0, 0.52, 0.16)
	speed = 3.2
	turn_rate = 1.9
	body_radius = 3.4
	aim_height = 5.2
	ride_height = 3.7
	build_legs(4, 2.6, 3.2, Vector2(1.9, 1.7), Vector2(4.3, 3.9), 0.55, 48.0, 134.0)
	_arms = ArmRig.new(model, 3.6, 3.8, Vector3(2.7, 2.6, 0.2), Vector3(5.6, 9.6, -3.4))
	_arms.pole = Vector3(1.0, 0.5, 0.5)
	add_zone("Body", Vector3(4.2, 4.6, 3.4), Vector3(0, 1.0, 0.2), ARMORED)
	_aim_part = add_zone("Body", Vector3(0.9, 1.6, 0.5), Vector3(0, 1.5, -1.6), 0.8)
	for side in 2:
		var zone := HitZone.sphere(self, 1.05, 0.0)
		zone.position = Vector3(0, 0, -0.3)
		model.part("Drive%d" % side).add_child(zone)
		zone.set_active(false)
		_drives.append(zone)


func _calm() -> void:
	super()
	_arms.relax()
	for side in 2:
		_jaw[side] = 0.35
	_close_drives()


func _die() -> void:
	_retract_walls()
	super()


func _exit_tree() -> void:
	_retract_walls()


func _enter_phase() -> void:
	_retract_walls()
	await super()


func _fight() -> void:
	await _raise_walls(2 + mini(phase, 1))
	for k in 1 + mini(phase, 1):
		await _heavy_attack()
		await track(0.3)
	await _grab(randi() % 2)
	await _heavy_attack()
	if phase == 2:
		await _double_grab()
	else:
		await _grab(randi() % 2)
	if phase > 0:
		await summon([TrooperEnemy, BulwarkEnemy], 2)
	await track(0.4)


func _heavy_attack() -> void:
	match randi() % 4:
		0:
			await approach(9.0, 1.8)
			await stomp(1 + phase, 17.0)
		1:
			await _claw_sweep()
		2:
			await _pressure_rings(2 + phase)
		3:
			await _pressure_bolts()


# --- Druckwände ---------------------------------------------------------------

## Speichen aus Druckwänden teilen die Arena. In der Mitte bleibt ein Durchgang.
func _raise_walls(spokes: int) -> void:
	_retract_walls()
	stop()
	await charge_up(0.6)
	var turn := randf() * TAU
	for k in spokes:
		var angle := turn + TAU * k / spokes + randf_range(-0.25, 0.25)
		var out := Vector3(sin(angle), 0, cos(angle))
		for step in 4:
			var spot := arena + out * (9.6 + step * 5.1)
			if spot.distance_to(arena) > arena_radius - 2.0 or spot.distance_to(global_position) < body_radius + 3.0:
				continue
			_walls.append(ClampWall.spawn(_on_ground(spot), angle + PI * 0.5, 17.0))
		await wait(0.2)
	Sound.play(&"barrier_on", global_position, 3.0)
	await track(0.7)


func _retract_walls() -> void:
	for wall in _walls:
		if is_instance_valid(wall):
			wall.retract()
	_walls.clear()


# --- Klammern -----------------------------------------------------------------

func _open_drives(sides: Array[int]) -> void:
	var zones: Array[HitZone] = []
	for side in sides:
		_cover_goal[side] = 1.0
		_drives[side].set_active(true)
		zones.append(_drives[side])
	set_open(zones, true, EXPOSED)
	Sound.play(&"shield_break", global_position, -2.0)


func _close_drives() -> void:
	set_open(_drives, false, 0.0)
	for side in 2:
		_cover_goal[side] = 0.0
		_drives[side].set_active(false)


## Die Klammer öffnet sich, folgt der Figur träge und schnappt dann zu.
func _grab(side: int) -> void:
	await approach(13.0, 1.6)
	stop()
	_open_drives([side])
	await _reach_for([side], 2.5 - phase * 0.25)
	_close_drives()
	_arms.relax()
	_jaw[side] = 0.35
	await wait(0.4)


## Beide Klammern zugleich, eine etwas später als die andere.
func _double_grab() -> void:
	stop()
	_open_drives([0, 1])
	await _reach_for([0, 1], 2.4)
	_close_drives()
	_arms.relax()
	_jaw = [0.35, 0.35]
	await wait(0.4)


func _reach_for(sides: Array[int], seconds: float) -> void:
	var spots: Array[Vector3] = [global_position, global_position]
	for side in sides:
		_jaw[side] = 0.95
		spots[side] = global_position + get_forward().rotated(Vector3.UP, 0.7 if side == 0 else -0.7) * 7.0
	Sound.play(&"charge", global_position, 4.0)
	var until := _time + seconds
	var next_mark := 0.0
	while _time < until:
		turn_to(get_player_direction(), 1.1)
		var step := get_physics_process_delta_time() * (5.4 + phase * 0.6)
		for side in sides:
			# Zwei Klammern nehmen die Figur von links und rechts.
			var aside := Vector3.ZERO if sides.size() == 1 else get_player_direction().cross(Vector3.UP) * (-2.6 if side == 0 else 2.6)
			spots[side] = spots[side].move_toward(_limit_reach(get_player_position() + aside), step)
			_arms.aim(side, model.global_transform.affine_inverse() * (spots[side] + Vector3.UP * 7.4), 7.0)
			if _time > next_mark:
				Battle.current.effects.mark(_on_ground(spots[side]), GRAB_RADIUS, 0.2, glow)
		if _time > next_mark:
			next_mark = _time + 0.16
		await ticked
	for side in sides:
		Battle.current.effects.mark(_on_ground(spots[side]), GRAB_RADIUS, 0.4, Color(1.0, 0.16, 0.08))
	await wait(0.4)
	for side in sides:
		var at := _on_ground(spots[side])
		_arms.aim(side, model.global_transform.affine_inverse() * (at + Vector3.UP * 4.5), 26.0)
		_jaw[side] = -0.12
		Sound.play(&"swing", global_position, 4.0)
		await wait(0.12)
		Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, GRAB_RADIUS, 32.0, 15.0)
		quake(at, 15.0, 12.0)
		Battle.current.effects.debris(at, Color(0.3, 0.29, 0.28), 2.2)
		if sides.size() > 1:
			await wait(0.25)
	# Die Backen stecken im Boden.
	var stuck := _time + 2.4 - phase * 0.25
	while _time < stuck:
		if randf() < 0.14:
			Battle.current.effects.sparks(_at("Drive%d" % sides[randi() % sides.size()]), Vector3.UP, glow, 1.3)
		await ticked


func _limit_reach(point: Vector3) -> Vector3:
	var offset := (point - global_position) * Vector3(1, 0, 1)
	return global_position + offset.normalized() * clampf(offset.length(), 6.0, 10.5)


## Fegt mit geschlossenen Klammern knapp über den Boden. Drüberspringen.
func _claw_sweep() -> void:
	stop()
	for side in 2:
		_jaw[side] = 0.0
		_arms.reach(side, Vector3(7.4, 5.0, 0.4), 5.0)
	await charge_up(0.9 - phase * 0.08)
	var way := 1.0 if randf() < 0.5 else -1.0
	var from := facing
	var start := _time
	var seconds := 1.5 + phase * 0.2
	var turns := 0.75 + phase * 0.2
	var next_hit := 0.0
	Sound.play(&"swing", global_position, 6.0)
	while _time < start + seconds:
		facing = from + way * TAU * turns * smoothstep(0.0, 1.0, (_time - start) / seconds)
		var offset := get_player_position() - global_position
		var flat := Vector2(offset.x, offset.z).length()
		for side in 2:
			var arm := Vector3(-1.0 if side == 0 else 1.0, 0, 0).rotated(Vector3.UP, facing)
			var gap := absf(wrapf(atan2(offset.x, offset.z) - atan2(arm.x, arm.z), -PI, PI))
			if _time > next_hit and flat < 10.5 and gap * flat < 1.3 and offset.y < 0.9:
				next_hit = _time + 0.6
				get_player().take_hit(Hit.create(Hit.Team.ENEMY, 24.0, get_player_position() + Vector3.UP, arm.cross(Vector3.UP) * -way, 14.0))
			if randf() < 0.35:
				Battle.current.effects.sparks(Vector3(global_position.x, arena.y + 0.15, global_position.z) + arm * randf_range(6.0, 10.0), Vector3.UP, glow, 1.0)
		await ticked
	_arms.relax()
	await wait(0.4)


# --- Druck --------------------------------------------------------------------

func _pressure_rings(count: int) -> void:
	stop()
	for side in 2:
		_arms.reach(side, Vector3(6.4, 8.4, 0.0), 5.0)
	await charge_up(0.7)
	for k in count:
		quake(global_position, 15.0, 11.5 + k * 1.2)
		burst(_at("Core"), 14 + phase * 2, 10.5, 10.0, k * 0.2)
		await _aim_for(0.85)
	_arms.relax()


func _pressure_bolts() -> void:
	stop()
	await charge_up(0.6)
	await bombard(3 + phase, 4, 2.4, 1.0, 0.5, 18.0)
	await volley(["Core"], 6 + phase * 3, 0.13, 21.0, 9.0, 0.05, 0.2)


func _animate_body(delta: float, body: Node3D) -> void:
	_arms.update(delta, body.transform)
	for side in 2:
		_cover[side] = lerpf(_cover[side], _cover_goal[side], 1.0 - exp(-8.0 * delta))
		model.part("Cover%d" % side).rotation.x = _cover[side] * 1.9
		var mesh: MeshInstance3D = model.part("Drive%d" % side).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _cover[side] * (2.4 + sin(_time * 9.0) * 0.6))
		_jaw_now[side] = lerpf(_jaw_now[side], _jaw[side], 1.0 - exp(-11.0 * delta))
		for jaw in 2:
			model.part("Jaw%d%d" % [side, jaw]).rotation.z = (-1.0 if jaw == 0 else 1.0) * _jaw_now[side]
	# Wände, die ihm im Weg stehen, drückt er in den Boden.
	for wall in _walls:
		if is_instance_valid(wall) and wall.global_position.distance_to(global_position) < body_radius + 1.4:
			wall.retract()

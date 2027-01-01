extends MechBoss
## Level 10, Hauptboss: Schleusenriese. Schlägt den Stab in den Boden. Nach jedem Beben
## klappen an seinen Flanken die Kühlmodule auf.

const ARMORED := 0.3
const COOLING := 2.2

var _coolers: Array[HitZone] = []
var _flap := 0.0
var _flap_goal := 0.0
## Richtung des Stabs im Raum des Modells und seine Lage in der Hand.
var _staff_goal := Vector3.UP
var _staff_now := Vector3.UP
var _staff_rate := 5.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/sluice_giant.scn")


func _setup() -> void:
	display_name = "SCHLEUSENRIESE"
	epithet = "Er hält das Tor, seit niemand mehr klopft"
	glow = Color(1.0, 0.6, 0.18)
	speed = 2.7
	turn_rate = 1.6
	body_radius = 2.8
	aim_height = 7.2
	hip_height = 4.9
	shoulder = Vector3(3.0, 3.4, 0.0)
	rest_pose = Vector3(4.0, 5.7, -1.8)
	build_rig(Vector2(2.6, 2.7), Vector2(2.8, 2.8), 1.25, 1.9, 0.75)
	add_weak_point("Torso", 1.1, Vector3(0, 2.35, -1.5), 0.7)
	add_zone("Torso", Vector3(4.6, 3.4, 2.6), Vector3(0, 2.3, 0.1), ARMORED)
	add_zone("Head", Vector3(1.6, 2.0, 1.6), Vector3(0, 0.6, 0), 0.6)
	add_zone("Body", Vector3(2.8, 2.2, 2.2), Vector3(0, -0.6, 0), ARMORED)
	for k in 2:
		var zone := HitZone.sphere(self, 1.35, 0.0)
		zone.position = Vector3(-0.7 if k == 0 else 0.7, 0, 0)
		model.part("Cooler%d" % k).add_child(zone)
		zone.set_active(false)
		_coolers.append(zone)


func _get_toughness() -> float:
	return 1.05


func _calm() -> void:
	super()
	_close_coolers()
	_rest_staff()


func _fight() -> void:
	await approach(10.0, 1.8)
	if phase == 2:
		await shot_wall(3)
	match randi() % 3:
		0:
			await _staff_sweep()
		1:
			for k in 2 + phase:
				await _staff_thrust()
		2:
			await _water_jets(2 + phase)
	if phase > 0:
		await _pressure_pulse()
	await _ground_slam(2 + phase)
	await _cool(5.0 - phase * 0.35)
	if phase == 2:
		await summon([TurretEnemy, TrooperEnemy], 2)
	await track(0.5)


# --- Angriffe -----------------------------------------------------------------

## Rammt den Stab in den Boden: mehrere Druckwellen und Risse zur Figur.
func _ground_slam(waves: int) -> void:
	stop()
	set_arms(Vector3(-0.9, 8.8, -3.4), Vector3(0.9, 11.4, -3.0), 5.0)
	_staff_goal = Vector3.UP
	lean = 0.2
	Sound.play(&"charge", global_position, 4.0)
	await charge_up(1.0 - phase * 0.12)
	var at := global_position + get_forward() * 5.2
	Battle.current.effects.mark(at, 4.0, 0.3, glow)
	await wait(0.18)
	set_arms(Vector3(-0.9, 4.0, -5.0), Vector3(0.9, 6.0, -5.2), 24.0)
	lean = -0.35
	crouch = 0.8
	await wait(0.13)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 4.0, 30.0, 14.0)
	Battle.current.camera.add_shake(0.5)
	for k in waves:
		quake(at, 17.0, 11.5 + k * 1.8)
		for turn: float in [-0.5, 0.0, 0.5]:
			if k == waves - 1 and phase > 0:
				eruption(at, 9, 1.8, 16.0, 0.0, turn)
		await wait(0.66)
	crouch = 0.0


## Der Stab fegt flach über den Boden: springen.
func _staff_sweep() -> void:
	stop()
	twist = -0.7
	set_arms(Vector3(-2.6, 4.6, -3.0), Vector3(5.0, 3.6, 0.5), 6.0)
	_staff_goal = Vector3(0.95, -0.2, 0.3).normalized()
	await charge_up(0.9 - phase * 0.1)
	Sound.play(&"swing", global_position, 6.0)
	var turns := 1 if phase == 0 else 2
	for n in turns:
		var start := _time
		var seconds := 0.75
		var has_hit := false
		while _time < start + seconds:
			var t := (_time - start) / seconds
			var angle := lerpf(-2.1, 2.1, t) * (1.0 if n % 2 == 0 else -1.0)
			var out := Vector3(-sin(angle), 0, -cos(angle))
			twist = angle * 0.45
			_staff_rate = 30.0
			_staff_goal = (out + Vector3.DOWN * 0.26).normalized()
			set_arms(out * 2.4 + Vector3(-0.8, 4.4, -0.6), out * 3.2 + Vector3.UP * 3.6, 24.0)
			var way := model.global_basis * out
			var offset := (get_player_position() - global_position) * Vector3(1, 0, 1)
			if not has_hit and offset.length() < 12.5 and way.angle_to(offset) < 0.3 and get_player_position().y < arena.y + 1.0:
				has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 25.0, get_player_position() + Vector3.UP, way.cross(Vector3.UP), 15.0))
			if randf() < 0.5:
				Battle.current.effects.sparks(Vector3(global_position.x, arena.y + 0.2, global_position.z) + way * randf_range(6.0, 11.0), Vector3.UP, glow, 1.0)
			await ticked
		await wait(0.15)
	rest_arms()
	_rest_staff()
	await wait(0.4)


## Stößt den Stab wie eine Lanze auf die Figur.
func _staff_thrust() -> void:
	stop()
	twist = -0.45
	lean = 0.12
	set_arms(Vector3(-1.6, 6.4, -2.6), Vector3(3.6, 8.0, 1.8), 7.0)
	var until := _time + 0.7 - phase * 0.1
	while _time < until:
		turn_to(get_player_direction(), 4.0)
		_staff_goal = _staff_toward(get_player_position())
		await ticked
	var at := global_position + (get_player_position() - global_position).limit_length(13.0)
	at.y = arena.y
	Battle.current.effects.mark(at, 2.6, 0.36, glow)
	await wait(0.26)
	twist = 0.35
	lean = -0.3
	set_arms(Vector3(-1.0, 5.2, -3.4), Vector3(1.6, 5.4, -4.4), 24.0)
	_staff_rate = 26.0
	_staff_goal = _staff_toward(at)
	Sound.play(&"swing", global_position, 3.0)
	await wait(0.11)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.6, 25.0, 12.0)
	Battle.current.effects.debris(at, Color(0.35, 0.33, 0.3), 1.6)
	Battle.current.effects.beam(_at("Staff"), at, glow, 0.3, 0.2)
	Battle.current.shake_at(at, 0.45)
	Sound.play(&"slam", at)
	await wait(0.35)
	rest_arms()
	_rest_staff()


## Druckwasser bricht in Reihen aus dem Boden.
func _water_jets(rows: int) -> void:
	set_arms(_mirror(Vector3(5.0, 8.6, -1.0), 0), Vector3(4.4, 9.6, -1.4), 5.0)
	await charge_up(0.7)
	for k in rows:
		for turn: float in [-0.75, 0.0, 0.75]:
			eruption(_on_ground(global_position), 11, 1.7, 16.0, 0.0, turn + (0.37 if k % 2 else 0.0))
		Sound.play(&"splash", global_position, 2.0)
		await _aim_for(0.95)
	rest_arms()


## Der Brustring entlädt sich in Ringen.
func _pressure_pulse() -> void:
	await charge_up(0.7)
	for k in 2 + phase:
		burst(model.part("Torso").to_global(Vector3(0, 2.35, -1.6)), 18, 11.0, 10.0, k * 0.17)
		await _aim_for(0.5)


# --- Kühlung ------------------------------------------------------------------

## Die Klappen fahren auf, Dampf strömt aus. Der Riese kniet erschöpft.
func _cool(seconds: float) -> void:
	stop()
	_flap_goal = 1.0
	crouch = 1.7
	lean = -0.12
	set_arms(Vector3(-3.6, 3.6, -2.2), Vector3(3.4, 5.6, -3.0), 4.0)
	for zone in _coolers:
		zone.set_active(true)
	set_open(_coolers, true, COOLING)
	Sound.play(&"flame", global_position, 4.0)
	var until := _time + seconds
	while _time < until:
		if randf() < 0.12:
			var k := randi() % 2
			var at := _at("Cooler%d" % k)
			Battle.current.effects.smoke(at + model.global_basis.x * (-1.6 if k == 0 else 1.6), 1.7, Color(0.82, 0.86, 0.9, 0.5))
		await ticked
	_close_coolers()
	crouch = 0.0
	lean = 0.0
	rest_arms()
	await wait(0.5)


func _close_coolers() -> void:
	_flap_goal = 0.0
	set_open(_coolers, false, 0.0)
	for zone in _coolers:
		zone.set_active(false)


# --- Stab ---------------------------------------------------------------------

func _staff_toward(point: Vector3) -> Vector3:
	return (model.global_transform.affine_inverse() * (point + Vector3.UP) - _arm_now[1]).normalized()


func _rest_staff() -> void:
	_staff_rate = 5.0
	_staff_goal = Vector3.UP


func _animate(delta: float) -> void:
	super(delta)
	_staff_now = _staff_now.lerp(_staff_goal, 1.0 - exp(-_staff_rate * delta))
	if _staff_now.length() < 0.1:
		_staff_now = Vector3.FORWARD * 0.2
	var up := _staff_now.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.UP).normalized()
	var hand := model.part("Arm1Foot")
	model.part("Staff").transform = Transform3D(Basis(side, up, side.cross(up)), hand.transform * Vector3(0, -1.5, -0.2))
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-7.0 * delta))
	for k in 2:
		model.part("Flap%d" % k).rotation.z = (-1.0 if k == 0 else 1.0) * _flap * 1.9
		var mesh: MeshInstance3D = model.part("Cooler%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _flap * (2.6 + sin(_time * 8.0) * 0.6))

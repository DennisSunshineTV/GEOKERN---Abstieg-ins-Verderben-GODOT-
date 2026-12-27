extends SpiderBoss
## Level 36: Kompressionsläufer. Er presst Druck durch die Arena: Wellen nach außen, Wellen
## nach innen und zuletzt den ganzen Raum. Nach jedem großen Stoß muss er Druck ablassen,
## dann stehen seine Panzerklappen offen.

const ARMORED := 0.35
const EXPOSED := 2.1
const STEAM := Color(0.80, 0.86, 0.92, 0.45)

var _cores: Array[HitZone] = []
var _flap := 0.0
var _flap_goal := 0.0
var _next_puff := 0.0
## Innendruck von 0 bis 1, sichtbar am Leuchten.
var _pressure := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/compressor.scn")


func _setup() -> void:
	display_name = "KOMPRESSIONSLÄUFER"
	epithet = "Er steht unter Druck"
	glow = Color(0.36, 0.70, 1.0)
	speed = 5.4
	turn_rate = 3.2
	body_radius = 1.9
	aim_height = 2.1
	ride_height = 2.0
	build_legs(4, 1.2, 1.3, Vector2(1.9, 1.5), Vector2(2.7, 2.4), 0.35)
	add_weak_point("Head", 0.55, Vector3(0, 0, -0.4), 1.0)
	add_zone("Body", Vector3(2.7, 2.2, 3.8), Vector3(0, 0.3, 0.1), ARMORED)
	for side in 2:
		_cores.append(add_weak_point("Core%d" % side, 0.7, Vector3.ZERO, 0.3))
	_shut()


func _calm() -> void:
	super()
	_shut()


func _fight() -> void:
	await _harry()
	match randi() % (3 if phase == 0 else 4):
		0:
			await _press_outward()
		1:
			await _press_inward()
		2:
			await _echo()
		3:
			await _crush()
	await _vent(5.0 - phase * 0.4)
	if phase == 2:
		await _harry()
		await _crush()
		await _vent(4.6)


func _enter_phase() -> void:
	await roar()
	await _crush()
	await _vent(4.6)


## Kleine Angriffe, während sich der Druck aufbaut.
func _harry() -> void:
	for k in 2 + mini(phase, 1):
		_pressure = minf(_pressure + 0.3, 1.0)
		match randi() % 3:
			0:
				await rush(18.0 + phase * 1.5, 22.0, 0.55, 22.0)
			1:
				await circle(0.9, 12.0)
				await volley(["Muzzle"], 8 + phase * 3, 0.09, 22.0, 8.0, 0.06)
			2:
				await approach(5.0, 1.6, 1.3)
				await _paw()
		await track(0.25)


## Prankenhieb nach vorn.
func _paw() -> void:
	lean = 0.35
	twist = 0.5 * _strafe_side
	await charge_up(0.4)
	lean = -0.25
	twist = -0.6 * _strafe_side
	_strafe_side = -_strafe_side
	swipe(5.4, 2.2, 22.0)
	Battle.current.effects.debris(global_position + get_forward() * 3.0, Color(0.3, 0.3, 0.31), 1.0)
	await wait(0.3)
	lean = 0.0
	twist = 0.0


# --- Große Stöße ---------------------------------------------------------------

func _load_up(seconds: float) -> void:
	stop()
	_pressure = 1.0
	crouch = -0.7
	lean = 0.3
	Sound.play(&"charge", global_position, 4.0)
	await charge_up(seconds)


func _slam_down() -> void:
	crouch = 0.8
	lean = -0.1
	await wait(0.12)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, global_position + Vector3.UP, body_radius + 2.0, 22.0, 13.0)
	Battle.current.effects.debris(global_position, Color(0.3, 0.3, 0.31), 2.0)


## Mehrere Wellen nach außen, in wechselndem Tempo.
func _press_outward() -> void:
	await _load_up(0.85)
	for k in 3 + phase:
		await _slam_down()
		quake(global_position, 18.0, 11.0 if k % 2 == 0 else 16.0)
		await wait(0.42)
		crouch = -0.4
		await wait(0.22)


## Zieht den Druck zu sich: Sog und Wellen vom Rand zur Mitte, dann der Schlag.
func _press_inward() -> void:
	await _load_up(0.7)
	var waves := 2 + phase
	var until := _time + 1.3 + waves * 0.9
	var next := _time
	var sent := 0
	Battle.current.effects.mark(_on_ground(global_position), 7.0, until - _time, glow)
	while _time < until:
		if _time > next and sent < waves:
			next = _time + 0.9
			sent += 1
			GroundWave.spawn_inward(Vector3(global_position.x, arena.y, global_position.z), 13.0, arena_radius * 1.05, 16.0, glow)
			Sound.play(&"shockwave", global_position, -2.0)
		get_player().drag(-get_player_direction() * 2.6 * get_physics_process_delta_time())
		if randf() < 0.3:
			var out := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 9.0)
			Battle.current.effects.beam(global_position + out + Vector3.UP * randf_range(0.5, 2.0), global_position + out * 0.5 + Vector3.UP * 1.6, Color(glow * 0.6, 1.0), 0.03, 0.12)
		await ticked
	await _slam_down()
	Battle.current.explode(Hit.Team.ENEMY, global_position + Vector3.UP, 7.0, 28.0, glow)
	Battle.current.shake_at(global_position, 0.7)


## Eine Welle hinaus, eine zurück: Man springt zweimal.
func _echo() -> void:
	await _load_up(0.8)
	for k in 2 + phase:
		await _slam_down()
		quake(global_position, 17.0, 14.0)
		await wait(0.35)
		GroundWave.spawn_inward(Vector3(global_position.x, arena.y, global_position.z), 14.0, arena_radius * 1.05, 17.0, glow)
		crouch = -0.4
		await wait(0.85)


## Setzt die ganze Arena unter Druck. Nur unter den Notfeldern hält der Anzug stand.
func _crush() -> void:
	stop()
	var time := 2.9 - phase * 0.25
	var turn := randf() * TAU
	for k in 3 - mini(phase, 1):
		var spot := _in_arena(get_player_position() + Vector3.RIGHT.rotated(Vector3.UP, turn + TAU * k / 3.0) * randf_range(6.0, 9.0), 5.0)
		PressureDome.spawn(spot, 3.4, time + 1.0)
	_pressure = 1.0
	crouch = -0.8
	lean = 0.35
	Sound.play(&"charge", global_position, 5.0)
	var until := _time + time
	while _time < until:
		var progress := 1.0 - (until - _time) / time
		model.set_charge(progress * 4.0)
		Battle.current.camera.add_shake(get_physics_process_delta_time() * progress * 1.4)
		turn_to(get_player_direction(), 1.5)
		await ticked
	await _slam_down()
	var at := Vector3(global_position.x, arena.y, global_position.z)
	Battle.current.effects.wave(at + Vector3.UP * 0.2, arena_radius * 1.2, 0.55, glow)
	Battle.current.effects.wave(at + Vector3.UP * 1.4, arena_radius * 1.2, 0.7, glow)
	Battle.current.camera.add_shake(0.9)
	Sound.play(&"explosion", global_position, 3.0)
	if not PressureDome.is_covered(get_player_position()):
		get_player().take_hit(Hit.create(Hit.Team.ENEMY, 34.0, get_player_position() + Vector3.UP, get_player_direction(), 13.0))


## Lässt Druck ab. Dabei steht er still und die Klappen offen.
func _vent(seconds: float) -> void:
	stop()
	model.set_charge(0.0)
	crouch = 0.55
	lean = 0.0
	_flap_goal = 1.0
	set_open(_cores, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 1.0)
	Sound.play(&"flame", global_position, 0.0)
	var until := _time + seconds
	while _time < until:
		_pressure = (until - _time) / seconds
		twist = sin(_time * 21.0) * 0.02
		if _time > _next_puff:
			_next_puff = _time + 0.06
			for side in 2:
				Battle.current.effects.smoke(_at("Vent%d" % side) + Vector3.UP * randf_range(0.2, 1.6), 1.6, STEAM)
		await ticked
	_shut()
	await wait(0.3)


func _shut() -> void:
	_flap_goal = 0.0
	_pressure = 0.0
	crouch = 0.0
	lean = 0.0
	twist = 0.0
	set_open(_cores, false, 0.3)


func _animate_body(delta: float, _body: Node3D) -> void:
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-10.0 * delta))
	model.part("Flap0").rotation.z = -_flap * 1.9
	model.part("Flap1").rotation.z = _flap * 1.9
	model.part("Head").rotation = Vector3(sin(_time * 2.1) * 0.05 - _flap * 0.35, 0, 0)
	if _pressure > 0.5 and randf() < 0.05:
		Battle.current.effects.smoke(_at("Vent%d" % (randi() % 2)), 0.7, STEAM)

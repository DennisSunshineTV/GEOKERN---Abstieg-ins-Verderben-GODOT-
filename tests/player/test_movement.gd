extends TestCase
## Misst das Laufgefühl in einer kleinen Testwelt. Die Kamera blickt nach -Z.

const PLAYER := preload("res://src/player/player.tscn")
const HELD: Array[StringName] = [InputActions.MOVE_FORWARD, InputActions.MOVE_BACK,
		InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, InputActions.JUMP, InputActions.DODGE,
		InputActions.SPRINT, InputActions.AIM]

var _world: Node3D
var _player: Player
var _config: PlayerMovement
var _landings: PackedFloat32Array = []


func before_each() -> void:
	if get_tree().current_scene:
		get_tree().unload_current_scene()
	_world = Node3D.new()
	add_child(_world)
	var camera := Camera3D.new()
	_world.add_child(camera)
	camera.make_current()
	_block(Vector3.ZERO, Vector3(60, 1, 60))
	_player = PLAYER.instantiate()
	_world.add_child(_player)
	_config = _player.movement
	_landings.clear()
	_player.landed.connect(func(speed: float) -> void: _landings.append(speed))
	await _seconds(0.2)


func after_each() -> void:
	for action in HELD:
		Input.action_release(action)
	_world.queue_free()
	await get_tree().physics_frame


func test_acceleration_and_stopping_are_snappy() -> void:
	Input.action_press(InputActions.MOVE_FORWARD)
	var time := await _until(func() -> bool: return _speed() > _config.run_speed * 0.98)
	check(time < 0.2, "Volles Tempo nach %.2f s, erlaubt 0,20" % time)
	check(_player.velocity.z < 0.0 and absf(_player.velocity.x) < 0.01, "Läuft geradeaus")
	Input.action_release(InputActions.MOVE_FORWARD)
	var start := _player.position
	time = await _until(func() -> bool: return _speed() < 0.05)
	check(time < 0.2, "Stillstand nach %.2f s" % time)
	var distance := start.distance_to(_player.position)
	check(distance < 0.6, "Bremsweg %.2f m, erlaubt 0,60" % distance)


func test_analog_speed() -> void:
	Input.action_press(InputActions.MOVE_FORWARD, 0.55)
	await _seconds(0.5)
	check(_speed() > 2.5 and _speed() < 4.0, "Halber Ausschlag geht: %.2f m/s" % _speed())


func test_turning_keeps_momentum() -> void:
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.4)
	Input.action_release(InputActions.MOVE_FORWARD)
	Input.action_press(InputActions.MOVE_RIGHT)
	var slowest := INF
	for i in 30:
		await get_tree().physics_frame
		slowest = minf(slowest, _speed())
	check(slowest > _config.run_speed * 0.8, "Kurve bremst auf %.2f m/s" % slowest)
	check(_player.velocity.x > _config.run_speed * 0.95, "Neue Richtung erreicht")


func test_full_and_short_jump() -> void:
	var full := await _measure_jump(1.0)
	check(full > 1.3 and full < 1.6, "Voller Sprung %.2f m" % full)
	var short := await _measure_jump(0.04)
	check(short > 0.35 and short < 0.9, "Kurzer Sprung %.2f m" % short)
	check_equal(_landings.size(), 2, "Eine Landung je Sprung")


func test_coyote_time() -> void:
	_player.teleport(Transform3D(Basis.IDENTITY, Vector3(0, 4.0, 10)))
	_block(Vector3(0, 4, 10), Vector3(2, 1, 2))
	await _seconds(0.2)
	Input.action_press(InputActions.MOVE_FORWARD)
	await _until(func() -> bool: return _player.state == Player.State.AIR)
	await _seconds(0.06)
	_tap(InputActions.JUMP)
	await _seconds(0.05)
	check(_player.velocity.y > 5.0, "Sprung kurz nach der Kante")


func test_jump_buffer() -> void:
	_player.teleport(Transform3D(Basis.IDENTITY, Vector3(0, 1.5, 0)))
	await _until(func() -> bool: return _player.position.y < 0.7)
	_tap(InputActions.JUMP)
	await _seconds(0.15)
	check(_player.velocity.y > 1.0 or _player.position.y > 0.3, "Früh gedrückter Sprung zählt")


func test_no_jump_in_mid_air() -> void:
	_player.teleport(Transform3D(Basis.IDENTITY, Vector3(0, 6, 0)))
	await _seconds(0.25)
	_tap(InputActions.JUMP)
	await _seconds(0.05)
	check(_player.velocity.y < 0.0, "Kein Sprung im freien Fall")


func test_dodge() -> void:
	var start := _player.position
	_tap(InputActions.DODGE)
	await _seconds(0.1)
	check_equal(_player.state, Player.State.DODGE, "Rolle startet")
	_tap(InputActions.DODGE)
	await _seconds(0.7)
	check_equal(_player.state, Player.State.GROUND, "Rolle endet")
	var distance := start.distance_to(_player.position)
	check(distance > 3.8 and distance < 5.6, "Rollweite %.2f m" % distance)


func test_dodge_into_jump_keeps_speed() -> void:
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.3)
	_tap(InputActions.DODGE)
	await _seconds(0.3)
	_tap(InputActions.JUMP, false)
	await _seconds(0.12)
	check_equal(_player.state, Player.State.AIR, "Sprung bricht die Rolle ab")
	check(_speed() > _config.sprint_speed, "Schwung bleibt: %.2f m/s" % _speed())


func test_stairs_up_and_down() -> void:
	for step in 8:
		_block(Vector3(0, (step + 1) * 0.2, -3.0 - step * 0.4), Vector3(4, (step + 1) * 0.2, 0.4))
	_block(Vector3(0, 1.6, -8.0), Vector3(4, 1.6, 4.0))
	Input.action_press(InputActions.MOVE_FORWARD)
	var airborne := [0]
	var slowest := INF
	for i in 140:
		await get_tree().physics_frame
		if i > 30:
			slowest = minf(slowest, _speed())
		if _player.state == Player.State.AIR:
			airborne[0] += 1
	check(_player.position.y > 1.55, "Treppe erklommen: %.2f m" % _player.position.y)
	check(slowest > _config.run_speed * 0.75, "Treppe bremst auf %.2f m/s" % slowest)
	Input.action_release(InputActions.MOVE_FORWARD)
	Input.action_press(InputActions.MOVE_BACK)
	for i in 170:
		await get_tree().physics_frame
		if _player.state == Player.State.AIR:
			airborne[0] += 1
	check(_player.position.y < 0.05, "Wieder unten: %.2f m" % _player.position.y)
	check_equal(airborne[0], 0, "Physikschritte in der Luft")


func test_wall_blocks() -> void:
	_block(Vector3(0, 3, -4), Vector3(6, 3, 1))
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.5)
	_tap(InputActions.DODGE)
	await _seconds(0.7)
	check(_player.position.z > -3.3, "Wand hält auch die Rolle auf: %.2f" % _player.position.z)
	check(_player.position.y < 0.05, "Kein Hochklettern")


func test_slope() -> void:
	var ramp := _block(Vector3(0, 2.4, -7), Vector3(6, 0.5, 10))
	ramp.rotation.x = deg_to_rad(30)
	Input.action_press(InputActions.MOVE_FORWARD)
	await _until(func() -> bool: return _player.position.y > 2.0)
	check(_player.position.y > 2.0, "Rampe mit 30 Grad: %.2f m" % _player.position.y)
	Input.action_release(InputActions.MOVE_FORWARD)
	await _seconds(0.4)
	var rest := _player.position
	await _seconds(0.5)
	check(rest.distance_to(_player.position) < 0.01, "Kein Abrutschen")
	check_equal(_player.state, Player.State.GROUND, "Steht am Hang")


func test_sneaking_is_a_toggle() -> void:
	GameInput.device = GameInput.Device.XBOX
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.4)
	check(_player.is_loud(), "Laufen ist laut")
	_tap(InputActions.SNEAK)
	await _seconds(0.5)
	check(_player.is_sneaking and not _player.is_loud(), "Einmal drücken: leise")
	check(absf(_speed() - _config.sneak_speed) < 0.1, "Langsamer: %.2f" % _speed())
	_tap(InputActions.SNEAK)
	await _seconds(0.5)
	check(not _player.is_sneaking and _speed() > _config.run_speed * 0.95, "Noch einmal drücken: normal, %.2f" % _speed())
	_tap(InputActions.SNEAK)
	await _seconds(0.2)
	_tap(InputActions.SPRINT)
	await _seconds(0.5)
	check(not _player.is_sneaking and _speed() > _config.sprint_speed * 0.95, "Rennen beendet das Schleichen")
	Input.action_release(InputActions.MOVE_FORWARD)


func test_sprint_and_strafe() -> void:
	GameInput.device = GameInput.Device.XBOX
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.2)
	_tap(InputActions.SPRINT)
	await _seconds(0.5)
	check(_speed() > _config.sprint_speed * 0.98, "Sprint nach einmal Drücken: %.2f" % _speed())
	Input.action_release(InputActions.MOVE_FORWARD)
	await _seconds(0.1)
	check(not _player.is_sprinting, "Loslassen beendet den Sprint")
	Input.action_press(InputActions.AIM)
	Input.action_press(InputActions.MOVE_RIGHT)
	await _seconds(0.6)
	check(absf(_player.facing) < 0.05, "Beim Zielen bleibt der Blick vorn")
	check(_player.velocity.x > _config.aim_speed * 0.95, "Seitwärtsbewegung")
	GameInput.device = GameInput.Device.KEYBOARD


func test_feet_do_not_slide() -> void:
	Input.action_press(InputActions.MOVE_FORWARD)
	await _seconds(0.6)
	var model: TavenModel = _player.get_node(^"Model")
	var previous := Vector3.INF
	var worst := 0.0
	var samples := 0
	for i in 90:
		await get_tree().process_frame
		var foot := _player.get_global_transform_interpolated() \
				* model.get_bone_global_pose(TavenRig.Bone.FOOT_L).origin
		if foot.y < TavenRig.ANKLE_HEIGHT + 0.012:
			if previous != Vector3.INF:
				worst = maxf(worst, absf(foot.z - previous.z))
				samples += 1
			previous = foot
		else:
			previous = Vector3.INF
	check(samples > 5, "Standphasen gefunden: %d" % samples)
	check(worst < 0.035, "Fuß rutscht je Bild höchstens %.3f m" % worst)


func _measure_jump(hold: float) -> float:
	var press := InputEventAction.new()
	press.action = InputActions.JUMP
	press.pressed = true
	Input.parse_input_event(press)
	var peak := 0.0
	var ticks := 0
	while ticks < 30 or _player.state == Player.State.AIR:
		await get_tree().physics_frame
		ticks += 1
		peak = maxf(peak, _player.position.y)
		if ticks == int(hold * Engine.physics_ticks_per_second):
			_release(InputActions.JUMP)
	_release(InputActions.JUMP)
	await _seconds(0.1)
	return peak


func _tap(action: StringName, release := true) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	if release:
		_release.call_deferred(action)


func _release(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)


func _speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


func _seconds(time: float) -> void:
	for i in int(time * Engine.physics_ticks_per_second):
		await get_tree().physics_frame


## Wartet höchstens zwei Sekunden Spielzeit und liefert die vergangene Zeit.
func _until(condition: Callable) -> float:
	var ticks := 0
	while not condition.call() and ticks < 240:
		await get_tree().physics_frame
		ticks += 1
	return float(ticks) / Engine.physics_ticks_per_second


func _block(top: Vector3, size: Vector3) -> GrayboxBlock:
	var block := GrayboxBlock.new()
	block.size = size
	block.position = top
	_world.add_child(block)
	return block

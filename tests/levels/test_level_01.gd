extends TestCase
## Läuft Level 1 mit simuliertem Controller vom Start bis in die Bossarena. Beweist,
## dass jede Lücke und Treppe mit den abgenommenen Bewegungswerten zu schaffen ist.

const LEVEL := preload("res://src/levels/level_01/level_01.tscn")
## So weit voraus sucht der Testläufer nach Boden, bevor er springt.
const LOOK_AHEAD := 0.45

const TO_GALLERY: Array[Vector2] = [
	Vector2(-2, -20), Vector2(-3.5, -36), Vector2(-2.5, -54), Vector2(1, -75), Vector2(0, -90),
	Vector2(0, -122), Vector2(4, -133), Vector2(9.6, -141.5), Vector2(20.8, -136.2),
	Vector2(23.8, -146), Vector2(16.8, -162.8), Vector2(7, -168.9), Vector2(0, -170), Vector2(0, -181),
]
## Absprung- und Landepunkte über die zerbrochenen Stege.
const ACROSS_YARD: Array[Vector2] = [
	Vector2(-0.6, -189), Vector2(-0.6, -193.5), Vector2(-3, -196), Vector2(-3, -201),
	Vector2(-3.2, -207.5), Vector2(-1.9, -211.5), Vector2(-1.6, -216), Vector2(0.4, -218.8),
	Vector2(0.9, -223.5), Vector2(2.4, -226), Vector2(2.6, -231), Vector2(2.4, -235), Vector2(2.2, -239.5),
	Vector2(0.8, -242), Vector2(0.8, -247), Vector2(0, -256),
]
const TO_ARENA: Array[Vector2] = [Vector2(0, -266), Vector2(0, -290), Vector2(0, -322)]

var _level: Level
var _player: Player


func before_each() -> void:
	if get_tree().current_scene:
		get_tree().unload_current_scene()
	_level = LEVEL.instantiate()
	add_child(_level)
	_player = _level.player
	Settings.set_value(Settings.CAMERA_ASSIST, false)
	GameInput.device = GameInput.Device.XBOX
	await _frames(20)


func after_each() -> void:
	Input.action_release(InputActions.MOVE_FORWARD)
	Input.action_release(InputActions.JUMP)
	Settings.reset_to_defaults()
	GameInput.device = GameInput.Device.KEYBOARD
	GameInput.gameplay_active = false
	_level.queue_free()
	await _frames(2)


func test_level_can_be_completed() -> void:
	if not await _walk(TO_GALLERY):
		return
	check(_player.position.y > 4.0, "Auf dem Steg: Höhe %.2f m" % _player.position.y)
	if not await _walk(ACROSS_YARD, 3.0):
		return
	await _walk(TO_ARENA)
	check(_player.position.y > 0.8, "Auf dem Podest der Arena: Höhe %.2f m" % _player.position.y)


func test_fallen_player_finds_the_way_back() -> void:
	_player.teleport(Transform3D(Basis.IDENTITY, Vector3(-17, 0.1, -177.2)))
	_level.camera.snap_to_target()
	if await _walk([Vector2(-2.5, -177.2)]):
		check(_player.position.y > 4.0, "Zurück auf dem Steg: Höhe %.2f m" % _player.position.y)


func test_ground_has_no_holes() -> void:
	var environment: LevelEnvironment = _level.get_node("Environment")
	var image := environment.cover_map.get_image()
	var holes: Array[Vector2i] = []
	for z in range(-354, 10):
		var reach := _get_half_width(z)
		for x in range(-reach, reach + 1):
			var cell := Vector2i(Vector2(x, z) - environment.cover_area.position)
			if image.get_pixelv(cell).r < -1.0:
				holes.append(Vector2i(x, z))
	check(holes.is_empty(), "Ohne Boden: %d m², zum Beispiel %s" % [holes.size(), holes.slice(0, 5)])


## Halbe Breite der begehbaren Fläche an dieser Stelle des Wegs.
func _get_half_width(z: int) -> int:
	if z > -91:
		return 22
	if z > -120:
		return 6
	if z > -172:
		return int(sqrt(maxf(26.0 * 26.0 - pow(z + 146.0, 2.0), 1.0)))
	if z > -176:
		return 3
	if z > -268:
		return 22
	if z > -290:
		return 5
	return int(sqrt(maxf(33.0 * 33.0 - pow(z + 322.0, 2.0), 1.0)))


## Liefert false, wenn der Weg versperrt ist oder die Figur unter [param lowest] fällt.
func _walk(points: Array[Vector2], lowest := -1.0) -> bool:
	Input.action_press(InputActions.MOVE_FORWARD)
	for point in points:
		var budget := int(_flat().distance_to(point) / 5.0 * 60.0) + 90
		while _flat().distance_to(point) > 0.6:
			budget -= 1
			if budget < 0 or _player.position.y < lowest:
				check(false, "Hängt bei %s auf dem Weg nach %s" % [_player.position, point])
				Input.action_release(InputActions.MOVE_FORWARD)
				return false
			var way := point - _flat()
			_level.camera._yaw = atan2(-way.x, -way.y)
			_jump_at_edges(Vector3(way.x, 0.0, way.y).normalized())
			await get_tree().process_frame
	Input.action_release(InputActions.MOVE_FORWARD)
	await _frames(20)
	return true


func _jump_at_edges(direction: Vector3) -> void:
	if _player.state != Player.State.GROUND:
		if _player.velocity.y < 0.0:
			Input.action_release(InputActions.JUMP)
		return
	var ahead := _player.position + direction * LOOK_AHEAD
	var ray := PhysicsRayQueryParameters3D.create(ahead + Vector3.UP, ahead + Vector3.DOWN * 1.2, 1)
	if _level.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		Input.action_press(InputActions.JUMP)
		var event := InputEventAction.new()
		event.action = InputActions.JUMP
		event.pressed = true
		Input.parse_input_event(event)
	else:
		Input.action_release(InputActions.JUMP)


func _flat() -> Vector2:
	return Vector2(_player.position.x, _player.position.z)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

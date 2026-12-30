class_name LevelTestCase
extends TestCase
## Basis für Durchläufe: lädt ein Level und steuert die Figur mit simuliertem Controller.

## So weit voraus sucht der Testläufer nach Boden, bevor er springt.
const LOOK_AHEAD := 0.45

## Ab dieser Höhe wird ein Hindernis übersprungen. Stufen bleiben darunter.
const OBSTACLE_HEIGHT := 0.5

## So weit darf die Figur unter den Weg geraten, bevor er als verfehlt gilt.
const MAX_BELOW := 1.6

var _level: Level
var _player: Player


func before_each() -> void:
	if get_tree().current_scene:
		get_tree().unload_current_scene()
	Level.with_gameplay = false
	_level = get_level().instantiate()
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
	Level.with_gameplay = true
	_level.queue_free()
	await _frames(2)


## Das zu prüfende Level.
func get_level() -> PackedScene:
	return null


## Läuft die Punkte ab, deren y die erwartete Bodenhöhe ist.
func _follow(points: Array[Vector3], tolerance := 0.5) -> bool:
	var previous := _player.position.y
	for point in points:
		if not await _walk([Vector2(point.x, point.z)], minf(previous, point.y) - MAX_BELOW, false):
			return false
		if absf(_player.position.y - point.y) > tolerance + 1.5:
			check(false, "Falsche Höhe %.2f m bei %s" % [_player.position.y, point])
			Input.action_release(InputActions.MOVE_FORWARD)
			return false
		previous = point.y
	Input.action_release(InputActions.MOVE_FORWARD)
	await _frames(40)
	check(absf(_player.position.y - points[-1].y) < tolerance,
			"Am Ziel: Höhe %.2f m statt %.2f m" % [_player.position.y, points[-1].y])
	return true


## Läuft den im Level hinterlegten Weg bis in die Arena ab.
func _follow_path() -> void:
	var points: Array[Vector3] = []
	for point in _level.path.points:
		if points.is_empty() or point.distance_to(points[-1]) > 0.9:
			points.append(point)
	await _follow(points.slice(1))


func _check_all_checkpoints() -> void:
	var count := (_level.get_node("Environment") as LevelEnvironment).checkpoints.size()
	check(count >= 4, "Nur %d Rücksetzpunkte" % count)
	await _check_checkpoints(count)


## Jeder Rücksetzpunkt braucht festen Boden und genug Platz für die Figur.
func _check_checkpoints(expected: int) -> void:
	var points := (_level.get_node("Environment") as LevelEnvironment).checkpoints
	check_equal(points.size(), expected, "Rücksetzpunkte")
	for point in points:
		_player.teleport(point)
		await _frames(30)
		var offset := _player.position - point.origin
		check(_player.is_on_floor() and offset.length() < 0.6,
				"Rücksetzpunkt %s: Figur landet bei %s" % [point.origin, _player.position])


## Böden neben dem Weg, auf denen eine abgestürzte Figur stehen bliebe: zu tief zum
## Hinaufspringen, aber zu flach, um sie zurückzusetzen (siehe [member Level.max_fall]).
static func find_pits(path: LevelPath, space: PhysicsDirectSpaceState3D, max_fall: float, fall_limit: float) -> PackedVector3Array:
	const REACH := 1.7
	var way := PackedVector3Array()
	for k in int(path.get_length() / 2.0):
		way.append(path.sample(k * 2.0))
	var pits := PackedVector3Array()
	for k in range(0, way.size() - 1, 2):
		var ahead := ((way[k + 1] - way[k]) * Vector3(1, 0, 1)).normalized()
		for shift: float in [-15.0, -11.0, -8.0, -5.5, 5.5, 8.0, 11.0, 15.0]:
			var from := way[k] + ahead.cross(Vector3.UP) * shift
			# Nur wo neben dem Weg wirklich ein Abgrund ist.
			var ray := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 1.2, from + Vector3.DOWN * (max_fall - 0.5), 1)
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or hit.normal.y < 0.7 or hit.position.y > way[k].y - REACH or hit.position.y < fall_limit:
				continue
			var has_way_back := false
			for point in way:
				if absf(point.y - hit.position.y) < REACH and Vector2(point.x - hit.position.x, point.z - hit.position.z).length() < 17.0:
					has_way_back = true
					break
			if not has_way_back:
				pits.append(hit.position)
	return pits


## Sucht vom Startpunkt aus alle Stellen, an denen die Figur laufend, springend oder
## kletternd das Gelände verlässt. [param is_inside] bekommt einen Punkt und sagt, ob er
## noch zum Gelände gehört.
func _find_ways_out(is_inside: Callable) -> PackedVector3Array:
	const CELL := 0.5
	const JUMP := 1.4
	const DROP := 16.0
	const LIFT := 0.04
	var space := _level.get_world_3d().direct_space_state
	var shape := CylinderShape3D.new()
	shape.radius = 0.28
	shape.height = 1.76
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	var middle := Vector3.UP * (shape.height * 0.5 + LIFT)
	var cast := func(from: Vector3, motion: Vector3) -> float:
		query.transform.origin = from + middle
		query.motion = motion
		return space.cast_motion(query)[0]
	# Schritte und Sprünge in acht Richtungen
	var moves: Array[Vector3] = []
	for x in [-1, 0, 1]:
		for z in [-1, 0, 1]:
			if x == 0 and z == 0:
				continue
			for steps: int in ([1, 4, 7] if x == 0 or z == 0 else [1, 3, 5]):
				moves.append(Vector3(x, 0, z) * CELL * steps)
	var open: Array[Vector3] = [_player.position]
	var seen: Dictionary[Vector3i, bool] = {}
	var exits := PackedVector3Array()
	while not open.is_empty():
		var from: Vector3 = open.pop_back()
		var top: Vector3 = from + Vector3.UP * JUMP * cast.call(from, Vector3.UP * JUMP)
		for move in moves:
			if cast.call(top, move) < 1.0:
				continue
			var above := top + move
			var share: float = cast.call(above, Vector3.DOWN * DROP)
			var spot := above + Vector3.DOWN * DROP * share
			var key := Vector3i((spot / CELL).round())
			if seen.has(key):
				continue
			seen[key] = true
			if not is_inside.call(spot):
				exits.append(from)
				continue
			# Auf steilem Fels findet die Figur keinen Halt.
			query.transform.origin = spot + middle + Vector3.DOWN * (LIFT + 0.05)
			var rest := space.get_rest_info(query)
			if rest.is_empty() or rest.normal.y > 0.6:
				open.append(spot)
	check(seen.size() > 1000, "Die Suche nach Auswegen kam nur an %d Stellen" % seen.size())
	return exits


## Liefert false, wenn der Weg versperrt ist oder die Figur unter [param lowest] fällt.
func _walk(points: Array[Vector2], lowest := -1.0, stop := true) -> bool:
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
	if stop:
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
	var ground := _level.get_world_3d().direct_space_state.intersect_ray(ray)
	if ground.is_empty() or _is_obstacle_ahead(direction):
		Input.action_press(InputActions.JUMP)
		var event := InputEventAction.new()
		event.action = InputActions.JUMP
		event.pressed = true
		Input.parse_input_event(event)
	else:
		Input.action_release(InputActions.JUMP)


## Niedriges Hindernis, das sich überspringen lässt.
func _is_obstacle_ahead(direction: Vector3) -> bool:
	var point := _player.position + direction * 0.75
	var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 1.3, point, 1)
	var hit := _level.get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.position.y - _player.position.y > OBSTACLE_HEIGHT


func _flat() -> Vector2:
	return Vector2(_player.position.x, _player.position.z)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

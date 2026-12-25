extends LevelTestCase
## Läuft Level 3 „Schwarzer Schacht“ vom Start bis in die Bossarena: an der Wand hinab und quer über den Abgrund.

const LEVEL := preload("res://src/levels/level_03/level_03.tscn")

const SHAFT := Vector3(0, 0, -82)
## Buchten an der Wand: Winkel in Grad und Höhe.
const FIRST_STATIONS: Array[Vector2] = [Vector2(140, -4), Vector2(185, -9), Vector2(230, -14)]
const LAST_STATIONS: Array[Vector2] = [Vector2(5, -25), Vector2(-45, -31)]


func test_level_can_be_completed() -> void:
	var route: Array[Vector3] = [Vector3(-7, 0, -8), Vector3(-7, 0, -34), Vector3(-7.5, 0, -46), Vector3(-10.5, 0, -47)]
	for station in FIRST_STATIONS:
		_add_station(route, station, 1.0)
	if not await _follow(route):
		return
	# Brücke mit zwei Bruchstellen und einer Säule in der Mitte
	var from := _at(230, 29.9, -14)
	var to := _at(50, 29.9, -20)
	route = [from]
	for part: float in [0.27, 0.5, 0.75, 1.0]:
		route.append(from.lerp(to, part))
	route.append(_at(50, 33.5, -20))
	if not await _follow(route):
		return
	route = [_at(50, 33.5, -20) + _along(50) * -4.6]
	for station in LAST_STATIONS:
		_add_station(route, station, -1.0)
	route.append_array([_at(-90, 33.5, -36), Vector3(0, -36, -124), Vector3(0, -36, -148), Vector3(0, -36, -180)])
	await _follow(route)


func _add_station(route: Array[Vector3], station: Vector2, turn: float) -> void:
	for side: float in [-4.6, 0.0, 4.6]:
		route.append(_at(station.x, 33.5, station.y) + _along(station.x) * side * turn)


func _at(degrees: float, radius: float, height: float) -> Vector3:
	var angle := deg_to_rad(degrees)
	return SHAFT + Vector3(cos(angle) * radius, height, sin(angle) * radius)


func _along(degrees: float) -> Vector3:
	var angle := deg_to_rad(degrees + 90.0)
	return Vector3(cos(angle), 0.0, sin(angle))


func get_level() -> PackedScene:
	return LEVEL


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

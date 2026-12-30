extends LevelTestCase
## Läuft Level 1 mit simuliertem Controller vom Start bis in die Bossarena. Beweist,
## dass jede Lücke und Treppe mit den abgenommenen Bewegungswerten zu schaffen ist.

const LEVEL := preload("res://src/levels/level_01/level_01.tscn")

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


func get_level() -> PackedScene:
	return LEVEL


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


func test_player_stays_inside() -> void:
	var places: Dictionary[Vector3i, bool] = {}
	for point in _find_ways_out(_is_inside):
		places[Vector3i((point / 4.0).round() * 4.0)] = true
	check(places.is_empty(), "Auswege aus dem Gelände bei %s" % [places.keys()])


## Vorplatz ohne die Rückseite des Gebäudes links, Halle, Rotunde, Hof, Tor und Arena.
func _is_inside(point: Vector3) -> bool:
	var x := absf(point.x)
	if point.y < -1.0:
		return false
	if point.z > -93.0:
		return point.x < 30.6 and point.z < 18.0 and point.x > (-27.2 if point.z < -26.0 else -14.0)
	if Vector2(x, point.z + 146.0).length() < 28.3:
		return true
	if point.z > -172.0:
		return x < 8.0
	if point.z > -268.0:
		return x < 24.9
	return (x < 8.6 and point.z > -292.0) or Vector2(x, point.z + 322.0).length() < 35.3


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(3)

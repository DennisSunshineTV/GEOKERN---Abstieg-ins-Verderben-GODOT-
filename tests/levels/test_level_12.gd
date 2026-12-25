extends LevelTestCase
## Läuft Level 12 „Kristallabgrund“ vom Start bis in die Bossarena: Außenposten, Hängebrücke, Trittsteine, Felsbrücke.

const LEVEL := preload("res://src/levels/level_12/level_12.tscn")

const TO_TOWER: Array[Vector3] = [
	Vector3(0, 0, 0),
	Vector3(-2.5, 0, -4),
	Vector3(-10.6, 1.1, -24),
	Vector3(-12, 1.1, -34),
	Vector3(-9.5, 1.1, -41),
	Vector3(-5.5, 1.2, -43.6),
	Vector3(21.5, 3, -61.5),
	Vector3(25.5, 3, -66),
	Vector3(26, 3, -73),
	Vector3(23.8, -2.8, -90),
	Vector3(20, -3, -98),
]
const OVER_RIVER: Array[Vector3] = [
	Vector3(10.3, -3.3, -105.9),
	Vector3(3.7, -2.7, -107.9),
	Vector3(-1.2, -3.2, -112.6),
	Vector3(-7.7, -2.8, -114.7),
	Vector3(-14, -3, -121),
	Vector3(-18.2, -3, -132),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(-11.6, -0.1, -152.4),
	Vector3(-5, -4, -171),
	Vector3(0, -4, -178),
	Vector3(0, -4, -196),
	Vector3(0, -4, -230),
	Vector3(0, -4, -245),
]


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	if await _follow(TO_TOWER) and await _follow(OVER_RIVER):
		await _follow(TO_ARENA)


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

extends LevelTestCase
## Läuft Level 13 „Flutkammer“ vom Start bis in die Bossarena: Wehr, Tunnel, Glasbauten, Hängeplattform.

const LEVEL := preload("res://src/levels/level_13/level_13.tscn")

const TO_BASIN: Array[Vector3] = [
	Vector3(-14, 0, 0),
	Vector3(-14, 3, -10),
	Vector3(-14, 3, -40),
	Vector3(-14, 3, -66),
	Vector3(-18.3, 3, -76),
	Vector3(-31.3, 3, -95.3),
	Vector3(-27.7, 3, -100),
	Vector3(-27.2, 3, -105.9),
]
const OVER_WATER: Array[Vector3] = [
	Vector3(-7.5, 3, -109.4),
	Vector3(-2.1, 3.5, -110.2),
	Vector3(3.5, 3, -110.9),
	Vector3(27.2, 3, -115.8),
	Vector3(27.6, 3, -121.6),
	Vector3(30.9, 3, -126.4),
	Vector3(11.1, 3, -149.6),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(14.6, 3, -155.3),
	Vector3(14.1, 3, -162.3),
	Vector3(9.9, 3, -167.3),
	Vector3(4, 3, -169),
	Vector3(4, 3, -179),
	Vector3(4, 6, -188),
	Vector3(4, 6, -198),
	Vector3(4, 6, -235),
	Vector3(4, 6, -250),
]


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	if await _follow(TO_BASIN) and await _follow(OVER_WATER):
		await _follow(TO_ARENA)


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

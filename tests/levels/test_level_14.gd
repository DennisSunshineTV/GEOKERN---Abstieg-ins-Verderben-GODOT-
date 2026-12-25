extends LevelTestCase
## Läuft Level 14 „Verbotene Zone“ vom Start bis in die Bossarena: Panzertor, Laufsteg, Schmelzturm, Treppe hinab.

const LEVEL := preload("res://src/levels/level_14/level_14.tscn")

const TO_CATWALK: Array[Vector3] = [
	Vector3(0, 0, 0),
	Vector3(0, 0, -20),
	Vector3(-14, 0, -32),
	Vector3(-20, 0, -44),
	Vector3(-20, 4.2, -57),
	Vector3(-20, 4.2, -104),
	Vector3(-19, 4.2, -108),
]
const AROUND_TOWER: Array[Vector3] = [
	Vector3(4.2, 4.2, -122.4),
	Vector3(3, 4.2, -127.5),
	Vector3(5.5, 4.2, -133.2),
	Vector3(12, 4.2, -136),
	Vector3(12, 4.2, -140),
	Vector3(12, 4.7, -145.8),
	Vector3(12, 4.2, -152),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(12, 0, -163),
	Vector3(6, 0, -176),
	Vector3(0, 0, -186),
	Vector3(0, 0, -215),
	Vector3(0, 0, -235),
]


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	if await _follow(TO_CATWALK) and await _follow(AROUND_TOWER):
		await _follow(TO_ARENA)


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

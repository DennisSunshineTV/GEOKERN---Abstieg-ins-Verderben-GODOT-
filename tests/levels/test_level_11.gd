extends LevelTestCase
## Läuft Level 11 „Verlorene Station“ vom Start bis in die Bossarena: Foyer, Labor, Galerie, Kernkammer.

const LEVEL := preload("res://src/levels/level_11/level_11.tscn")

const TO_LAB: Array[Vector3] = [
	Vector3(-2, 0, 0),
	Vector3(1, 0, -12),
	Vector3(1, 0, -24),
	Vector3(0, 0, -36),
	Vector3(1, 0, -47),
	Vector3(1, 0, -67),
	Vector3(-2, 0, -78),
	Vector3(-1, 0, -104),
	Vector3(8, 0, -108),
	Vector3(8, 0, -115),
]
const THROUGH_CORE: Array[Vector3] = [
	Vector3(-3.6, 5, -115),
	Vector3(-7, 5, -115.6),
	Vector3(-13, 5, -116),
	Vector3(-16, 5, -117.6),
	Vector3(-16, 5, -124),
	Vector3(-16, 5, -134),
	Vector3(-16, 5.4, -140),
	Vector3(-16, 5.4, -150),
	Vector3(-11, 5.3, -150),
	Vector3(-2, 5, -150),
	Vector3(0.3, 5, -155.7),
	Vector3(6, 5, -158),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(6, 5.5, -164.3),
	Vector3(6, 5, -171),
	Vector3(6, 5, -182),
	Vector3(6, 5, -205),
	Vector3(6, 5, -220),
]


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	if await _follow(TO_LAB) and await _follow(THROUGH_CORE):
		await _follow(TO_ARENA)


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(4)

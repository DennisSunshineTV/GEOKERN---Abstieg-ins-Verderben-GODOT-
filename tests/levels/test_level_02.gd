extends LevelTestCase
## Läuft Level 2 „Tiefentor“ vom Start bis in die Bossarena: Tunnel, Stege über der Glut, Seitengang.

const LEVEL := preload("res://src/levels/level_02/level_02.tscn")

const TO_HALL: Array[Vector3] = [
	Vector3(-1, 0, 0),
	Vector3(-1.5, 0, -14),
	Vector3(-1, 0, -34),
	Vector3(4.2, 0, -42),
	Vector3(4.2, 0, -56),
	Vector3(1, 0, -70),
	Vector3(5.5, 0, -97),
	Vector3(6, 0, -112),
	Vector3(4, 0, -124),
	Vector3(4, 0, -138),
	Vector3(-8, 0, -142),
]
const ACROSS_HALL: Array[Vector3] = [
	Vector3(-26, 0, -157.6),
	Vector3(-28, 0, -164),
	Vector3(-28, 0, -176.5),
	Vector3(-28, 2.85, -186),
	Vector3(-16, 2.85, -186.1),
	Vector3(-9, 3.3, -186.4),
	Vector3(-5.2, 3.3, -186.3),
	Vector3(0, 3.9, -186.2),
	Vector3(6.5, 3.4, -186),
	Vector3(19.5, 3.4, -187),
	Vector3(20, 3.4, -195),
	Vector3(20, 3.4, -203),
	Vector3(20, 3.4, -207),
	Vector3(20, 0, -216),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(18, 0, -226),
	Vector3(4, 0, -231),
	Vector3(-14, 0, -230),
	Vector3(-20, 0, -246),
	Vector3(-20, 0, -262),
	Vector3(-20, 0, -290),
	Vector3(-20, 0, -320),
]


func test_level_can_be_completed() -> void:
	if await _follow(TO_HALL) and await _follow(ACROSS_HALL):
		await _follow(TO_ARENA)


func get_level() -> PackedScene:
	return LEVEL


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

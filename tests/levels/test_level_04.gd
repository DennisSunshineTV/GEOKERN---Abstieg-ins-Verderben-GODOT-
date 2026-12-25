extends LevelTestCase
## Läuft Level 4 „Unter der Welt“ vom Start bis in die Bossarena: Bahntunnel, Brücke über der Grube, Terrassen hinab.

const LEVEL := preload("res://src/levels/level_04/level_04.tscn")

const TO_BRIDGE: Array[Vector3] = [
	Vector3(7, 0, -4),
	Vector3(5.8, 0, -20),
	Vector3(8.4, 0, -40),
	Vector3(10, 0, -56),
	Vector3(10.6, 0, -66),
	Vector3(10.6, 0, -88),
	Vector3(9.6, 0, -98),
	Vector3(10.6, 0, -106),
	Vector3(6, 0.25, -116),
	Vector3(-1, 0.25, -118.5),
	Vector3(-24, 0.3, -126.6),
	Vector3(-28, 0.3, -131),
	Vector3(-30, 0.3, -144),
	Vector3(-29.5, 0.3, -157),
]
const DOWN_TERRACES: Array[Vector3] = [
	Vector3(-25, 0.3, -160),
	Vector3(-12, 0.3, -160),
	Vector3(-6, 0.7, -160.3),
	Vector3(3, 0.7, -160.4),
	Vector3(8, 0.3, -160),
	Vector3(32.5, 0.3, -160),
	Vector3(34.2, 0.3, -166),
	Vector3(33.6, 0.3, -179),
	Vector3(25, -4.5, -183),
	Vector3(14, -9, -184.5),
	Vector3(8, -9, -183),
	Vector3(1, -9, -188),
]
const TO_ARENA: Array[Vector3] = [
	Vector3(1, -9, -232),
	Vector3(0, -9, -254),
	Vector3(-1, -9, -268),
	Vector3(0, -9, -292),
	Vector3(0, -9, -306),
	Vector3(0, -9, -325),
]


func test_level_can_be_completed() -> void:
	if await _follow(TO_BRIDGE) and await _follow(DOWN_TERRACES, 1.0):
		await _follow(TO_ARENA)


func get_level() -> PackedScene:
	return LEVEL


func test_checkpoints_are_safe() -> void:
	await _check_checkpoints(5)

extends LevelTestCase
## Läuft Level 39 „Sektor Null“ mit simuliertem Controller vom Start bis in die Bossarena.

const LEVEL := preload("res://src/levels/level_39/level_39.tscn")


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	await _follow_path()


func test_checkpoints_stand_on_solid_ground() -> void:
	await _check_all_checkpoints()

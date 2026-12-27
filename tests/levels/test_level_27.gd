extends LevelTestCase
## Läuft Level 27 „Glasgrenze“ mit simuliertem Controller vom Start bis in die Bossarena.

const LEVEL := preload("res://src/levels/level_27/level_27.tscn")


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	await _follow_path()


func test_checkpoints_stand_on_solid_ground() -> void:
	await _check_all_checkpoints()

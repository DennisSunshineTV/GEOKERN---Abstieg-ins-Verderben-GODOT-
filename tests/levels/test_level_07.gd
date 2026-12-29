extends LevelTestCase
## Läuft Level 7 „Schwarzes Depot“ mit simuliertem Controller vom Start bis in die Bossarena.

const LEVEL := preload("res://src/levels/level_07/level_07.tscn")


func get_level() -> PackedScene:
	return LEVEL


func test_level_can_be_completed() -> void:
	await _follow_path()


func test_checkpoints_stand_on_solid_ground() -> void:
	await _check_all_checkpoints()


## Früher lag der Hallenboden so knapp unter dem Weg, dass man unten festsaß.
func test_nobody_gets_stuck_below() -> void:
	var pits := find_pits(_level.path, _level.get_world_3d().direct_space_state, _level.max_fall, _level.fall_limit)
	check_equal(pits.size(), 0, "Böden ohne Rückweg: %s" % pits)

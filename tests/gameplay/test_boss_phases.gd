extends TestCase
## Kampfstil der Bosse: Jede Phase bringt eigene Angriffe, der Schachtjäger jagt nach Gehör.

const FOLDER := "res://src/bosses/types/"

var _level: Level


func after_each() -> void:
	if is_instance_valid(_level):
		_level.queue_free()
		await get_tree().process_frame
	GameSession._end_boss_fight()
	GameSession.progress = null
	GameSession.current_level = 0


## Phase 2 und Phase 3 haben in jedem Boss einen eigenen Zweig, nicht nur höhere Zahlen.
func test_every_boss_changes_its_style() -> void:
	var second := RegEx.create_from_string("(if phase > 0|if phase == 1|if phase else|phase == 0 else|match phase)")
	var third := RegEx.create_from_string("(if phase > 1|if phase == 2|phase < 2 else|match phase)")
	var count := 0
	for file in DirAccess.get_files_at(FOLDER):
		if file.begins_with("boss_") and file.ends_with(".gd"):
			count += 1
			var source := FileAccess.get_file_as_string(FOLDER + file)
			check(second.search(source) != null, "%s: Phase 2 ohne eigenen Angriff" % file)
			check(third.search(source) != null, "%s: Phase 3 ohne eigenen Angriff" % file)
	check_equal(count, SaveData.LEVEL_COUNT, "Alle Bosse geprüft")


func test_shaft_hunter_hears_steps_but_no_sneaking() -> void:
	GameSession._enter_boss_fight(3, SaveData.Difficulty.NORMAL)
	_level = load("res://src/levels/level_03/level_03.tscn").instantiate()
	get_tree().root.add_child(_level)
	await _level.prepare()
	for k in 600:
		if _level.director.stage == LevelDirector.Stage.BOSS:
			break
		await get_tree().physics_frame
	var boss := _level.director.boss
	var player := _level.player
	player.is_protected = true
	player.is_sneaking = true
	Input.action_press(InputActions.MOVE_RIGHT)
	await _wait(1.5)
	var gap := boss.get_player_position().distance_to(player.global_position)
	check(player.is_sneaking and gap > 1.5, "Schleichend verliert er die Spur: %.1f m daneben" % gap)
	check(not boss.call(&"can_hear"), "Er hört nichts")
	player.is_sneaking = false
	await _wait(0.5)
	check(boss.get_player_position().distance_to(player.global_position) < 0.3, "Laufend hört er die Figur")
	Input.action_release(InputActions.MOVE_RIGHT)
	await _wait(1.5)
	player.is_sneaking = true
	player.combat.fired.emit(player.combat.weapon)
	check(boss.call(&"can_hear"), "Ein Schuss verrät sie")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false, true).timeout

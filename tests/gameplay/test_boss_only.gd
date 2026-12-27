extends TestCase
## Der einzelne Bosskampf im Level: Start in der Arena, Uhr, Niederlage und Sieg.

var _level: Level


func after_each() -> void:
	if is_instance_valid(_level):
		_level.queue_free()
		await get_tree().process_frame
	GameSession._end_boss_fight()
	GameSession.progress = null
	GameSession.current_level = 0


func test_fight_from_start_to_victory() -> void:
	await _start(1)
	var director := _level.director
	var arena := _level.path.arena
	check(_level.player.global_position.distance_to(arena) < _level.path.arena_radius, "Start in der Arena")
	check_equal(director._count_open(), 0, "Keine Kampfzonen")
	await _until_fight()
	await _wait(1.0)
	check(director.fight_time > 0.8 and director.fight_time < 1.3, "Die Uhr läuft ab Kampfbeginn")

	_level.player.health.hurt(100000.0)
	await _wait(3.2)
	check(not _level.player.is_down, "Nach der Niederlage geht es weiter")
	await _until_fight()
	check(director.fight_time < 0.5, "Die Uhr beginnt von vorn")
	check_equal(_level.player.assist_scale, 1.0, "Keine Hilfe nach Niederlagen")
	check(_level.player.global_position.distance_to(arena) < _level.path.arena_radius, "Wieder in der Arena")

	await _wait(0.5)
	var cores := GameSession.progress.cores
	director.boss.health.hurt(1000000.0)
	await _wait(0.2)
	check_equal(director.stage, LevelDirector.Stage.VICTORY, "Sieg")
	var time := GameSession.boss_times.get_time(SaveData.Difficulty.HARD, 1)
	check_close(time, director.fight_time, "Bestzeit")
	check(director.is_record, "Neue Bestzeit")
	await _wait(3.5)
	check_equal(GameSession.progress.cores, cores, "Keine Belohnung")


## Level 50 hat nach dem Boss sonst noch den Countdown.
func test_last_boss_has_no_finale() -> void:
	await _start(50)
	check(_level.director.finale == null, "Kein Countdown")
	await _until_fight()
	await _wait(0.5)
	_level.director.boss.health.hurt(1000000.0)
	await _wait(4.0)
	check_equal(_level.director.stage, LevelDirector.Stage.VICTORY, "Sieg")


func _start(number: int) -> void:
	GameSession.progress = null
	GameSession.boss_times = BestTimes.new()
	GameSession._enter_boss_fight(number, SaveData.Difficulty.HARD)
	_level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	get_tree().root.add_child(_level)
	await _level.prepare()


func _until_fight() -> void:
	for k in 600:
		if _level.director.stage == LevelDirector.Stage.BOSS:
			return
		await get_tree().physics_frame
	check(false, "Der Kampf beginnt nicht")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false, true).timeout

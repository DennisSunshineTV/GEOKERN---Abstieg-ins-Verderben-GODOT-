extends TestCase
## Die letzten 60 Sekunden in Level 50: eigener Speicherpunkt, Handgriffe, Fehlschlag, Rettung.

var _level: Level
var _director: LevelDirector
var _finale: FinalRepair


func after_each() -> void:
	Engine.time_scale = 1.0
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await _wait(3)


func test_boss_opens_the_way_to_the_control_stand() -> void:
	await _start(false)
	check(_finale._barrier.is_closed, "Vor dem Sieg ist der Steg gesperrt")
	for encounter in _director.encounters:
		encounter.skip()
	_level.player.teleport(Transform3D(Basis.IDENTITY, _level.path.arena + Vector3.UP * 0.3))
	await _wait(60)
	check(is_instance_valid(_director.boss), "ASTRAVORN erscheint")
	_director.boss.health.hurt(1000000.0)
	_director.boss._die()
	check_equal(_director.stage, LevelDirector.Stage.FINALE, "Nach dem Sieg beginnt das Finale")
	await _wait(600)
	check_equal(_finale.state, FinalRepair.State.OPEN, "Der Steg ist frei")
	_level.player.teleport(_finale.get_entry())
	await _wait(60)
	check_equal(_finale.state, FinalRepair.State.READY, "Der Steuerstand ist bereit")
	check_equal(GameSession.progress.checkpoint_index, FinalRepair.SAVE_INDEX, "Eigener Speicherpunkt")


func test_continuing_starts_at_the_control_stand() -> void:
	await _start(true)
	check_equal(_director.stage, LevelDirector.Stage.FINALE, "Es geht im Finale weiter")
	check(_level.player.global_position.distance_to(_finale.get_center()) < FinalRepair.RADIUS, "Die Figur steht am Steuerstand")
	check(_director.boss == null, "Der Bosskampf wiederholt sich nicht")


func test_running_out_of_time_repeats_only_the_countdown() -> void:
	await _start(true)
	_use(0)
	check_equal(_finale.state, FinalRepair.State.RUNNING, "Der Countdown läuft")
	_use(0)
	check_equal(_finale.step, 1, "Der erste Handgriff ist getan")
	_finale.time_left = 0.05
	await _wait(480)
	check_equal(_finale.state, FinalRepair.State.READY, "Der Countdown wartet wieder")
	check_equal(_finale.step, 0, "Alle Handgriffe beginnen von vorn")
	check_equal(_finale.time_left, FinalRepair.SECONDS, "Wieder volle 60 Sekunden")
	check(_director.boss == null, "ASTRAVORN bleibt besiegt")
	check(_level.player.is_controllable, "Die Figur gehorcht wieder")


func test_defeat_during_the_countdown_repeats_only_the_countdown() -> void:
	await _start(true)
	_use(0)
	_level.player.health.hurt(100000.0)
	await _wait(400)
	check_equal(_director.stage, LevelDirector.Stage.FINALE, "Das Finale bleibt offen")
	check_equal(_finale.state, FinalRepair.State.READY, "Der Countdown wartet wieder")
	check(not _level.player.is_down, "Die Figur steht wieder")


func test_modules_must_run_in_step() -> void:
	await _start(true)
	for port: int in [0, 0, 1]:
		_use(port)
	check_equal(_finale.step, 2, "Jetzt sind die Module dran")
	_use(2)
	_finale._sync[0] = 0.02
	await _wait(10)
	check_equal(_finale.count_synced(), 0, "Ein Modul fällt nach einer Weile zurück")
	for port: int in [2, 3, 4]:
		_use(port)
	check_equal(_finale.step, 3, "Alle drei gemeinsam: Weiter geht es")


func test_five_tasks_save_the_earth() -> void:
	await _start(true)
	# Lambdas behalten nur eigene Kopien einfacher Werte.
	var was_finished := [false]
	_director.level_finished.connect(func() -> void: was_finished[0] = true)
	for port: int in [0, 0, 1, 2, 3, 4, 1, 0]:
		check(_finale.ports[port].is_enabled, "Pult %d ist frei" % port)
		_use(port)
	check_equal(_finale.state, FinalRepair.State.DONE, "Alle Handgriffe sind getan")
	check(was_finished[0], "Das Level ist geschafft")
	check(GameSession.progress.is_campaign_finished, "Die Kampagne ist abgeschlossen")
	check_equal(GameSession.progress.checkpoint_level, 0, "Der Speicherpunkt ist verbraucht")


func _use(port: int) -> void:
	_finale.ports[port].used.emit()


func _start(at_stand: bool) -> void:
	GameSession.progress = SaveData.new()
	GameSession.progress.highest_unlocked_level = 50
	GameSession.current_level = 50
	GameSession._start_index = FinalRepair.SAVE_INDEX if at_stand else -1
	_level = load("res://src/levels/level_50/level_50.tscn").instantiate()
	add_child(_level)
	_director = _level.director
	_finale = _director.finale
	await _level.prepare()
	await _wait(30)


func _wait(ticks: int) -> void:
	for k in ticks:
		await get_tree().physics_frame

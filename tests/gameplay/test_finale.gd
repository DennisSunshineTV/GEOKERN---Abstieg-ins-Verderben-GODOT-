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
	var time := GameSession.level_time
	var total := GameSession.progress.play_time_seconds
	_director.boss.health.hurt(1000000.0)
	_director.boss._die()
	check_equal(_director.stage, LevelDirector.Stage.FINALE, "Nach dem Sieg beginnt das Finale")
	await _wait(600)
	check_equal(_finale.state, FinalRepair.State.OPEN, "Der Steg ist frei")
	check_close(GameSession.level_time, time, "Die Levelzeit steht seit dem Sieg")
	check(GameSession.progress.play_time_seconds > total + 1.0, "Die Spielzeit der Kampagne läuft weiter")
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


func test_ending_and_credits_cannot_be_skipped() -> void:
	await _start(true)
	var hud := _director.hud
	var pause := _level.find_children("", "PauseMenu", true, false)[0] as PauseMenu
	var ending := Ending.new(_director)
	_director.add_child(ending)
	var was_played := [false]
	var play := func() -> void:
		await ending.play()
		was_played[0] = true
	play.call()
	check(GameInput.gameplay_active, "Das Level läuft noch")
	check(not hud._skip_hint.visible, "Kein Hinweis zum Überspringen")
	await _wait(30)
	await _press_everything(pause)
	check(not _director.cinematic.is_skipped(), "Die Kamerafahrt läuft weiter")

	Engine.time_scale = 20.0
	var time := 0.0
	var roll: CreditsRoll
	while roll == null and time < 200.0:
		await get_tree().process_frame
		time += get_process_delta_time()
		roll = hud.get_children().filter(func(node: Node) -> bool: return node is CreditsRoll).pop_back()
	check(roll != null and time > 60.0, "Nach der ganzen Fahrt kommt der Abspann (%.0f s)" % time)
	if roll == null:
		return
	check(roll.layer > hud.layer, "Der Abspann liegt über dem HUD")
	Engine.time_scale = 1.0
	await _wait(30)
	await _press_everything(pause)
	check(not roll.is_thanking(), "Der Abspann läuft weiter")
	Engine.time_scale = 20.0
	time = 0.0
	var saw_thanks := false
	while not was_played[0] and time < 300.0:
		await get_tree().process_frame
		time += get_process_delta_time()
		saw_thanks = saw_thanks or is_instance_valid(roll) and roll.is_thanking()
	check(saw_thanks, "Am Ende steht der Dank")
	check(was_played[0], "Der Abspann endet von selbst")
	Engine.time_scale = 1.0
	ending.queue_free()
	await _wait(3)
	pause.open()
	check(pause.visible, "Danach geht das Pausenmenü wieder")
	pause.close()


## Alles, womit man überspringen oder pausieren könnte.
func _press_everything(pause: PauseMenu) -> void:
	var events: Array[InputEvent] = []
	for key: Key in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		events.append(event)
	for button: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		events.append(event)
	for event in events:
		for pressed: bool in [true, false]:
			var step := event.duplicate() as InputEvent
			step.set(&"pressed", pressed)
			Input.parse_input_event(step)
			await _wait(2)
	pause.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not pause.visible and not get_tree().paused, "Nichts öffnet das Pausenmenü")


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

extends TestCase
## HUD-Einstellungen im Pausenmenü: Das HUD reagiert sofort, obwohl das Spiel steht.

var _level: Level


func after_each() -> void:
	get_tree().paused = false
	Settings.reset_to_defaults()
	GameInput.gameplay_active = false
	_level.queue_free()
	await get_tree().process_frame
	GameSession.progress = null
	GameSession.current_level = 0


func test_hud_reacts_while_paused() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 2
	_level = (load("res://src/levels/level_02/level_02.tscn") as PackedScene).instantiate()
	add_child(_level)
	await _level.prepare()
	var director := _level.director
	while director.stage == LevelDirector.Stage.INTRO:
		director.cinematic._is_skipped = true
		await get_tree().process_frame
	GameInput.gameplay_active = true
	await get_tree().create_timer(1.0).timeout
	var compass := director.hud._compass
	var corners := director.hud._canvas._corners
	check(compass.visible, "Kompass ist zu sehen")

	var seconds := GameSession.level_time
	var shown := corners._state
	await get_tree().create_timer(1.1).timeout
	check(GameSession.level_time > seconds + 0.9, "Die Levelzeit läuft")
	check(corners._state != shown, "Die Uhr wird jede Sekunde neu gezeichnet")
	check_equal(BestTimes.format_short(-1.0), "–", "Noch keine Bestzeit")
	check_equal(BestTimes.format_short(754.9), "12:34", "Minuten und Sekunden")

	var pause: PauseMenu = _level.find_children("*", "PauseMenu", true, false)[0]
	pause.open()
	pause._open_settings()
	check(get_tree().paused, "Das Spiel steht")
	check_close(pause._dim.color.a, PauseMenu.DIM, "Grafik: normal abgedunkelt")
	pause._settings._tabs.select(3)
	check_close(pause._dim.color.a, PauseMenu.DIM_HUD, "HUD: Hintergrund gut sichtbar")

	Settings.set_value(Settings.SHOW_COMPASS, false)
	check(not compass.visible, "Kompass sofort weg")
	Settings.set_value(Settings.SHOW_COMPASS, true)
	check(compass.visible, "Kompass sofort wieder da")
	for key: StringName in [Settings.SHOW_LEVEL, Settings.SHOW_SHARDS, Settings.SHOW_TIME, Settings.SHOW_BEST_TIME]:
		check(Settings.get_bool(key), "%s ist anfangs an" % key)
		var before := corners._state
		Settings.set_value(key, false)
		check(corners._state != before, "%s wird sofort neu gezeichnet" % key)

	for k in 3:
		Settings.set_value(Settings.MARKER_SIZE, k)
		check_equal(Settings.get_int(Settings.MARKER_SIZE), k, "Größe der Zielmarke")
		await get_tree().process_frame

	pause._close_settings()
	check_close(pause._dim.color.a, PauseMenu.DIM, "Danach wieder abgedunkelt")

	# Ein Kauf in der Werkstatt zieht die Energiekerne auch im HUD sofort ab.
	GameSession.progress.cores = 200
	corners._on_upgrade_bought()
	var workshop := WorkshopMenu.new()
	pause.add_child(workshop)
	var state := corners._state
	workshop._buy(&"armor")
	check(get_tree().paused, "Das Spiel steht beim Kauf")
	check_equal(roundi(corners._shown_cores), 110, "Energiekerne im HUD nach dem Kauf")
	check(corners._state != state, "Energiekerne werden sofort neu gezeichnet")
	workshop.free()
	pause.close()

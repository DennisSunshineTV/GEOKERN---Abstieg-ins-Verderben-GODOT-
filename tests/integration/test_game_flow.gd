extends TestCase
## Spielt den Ablauf Menü -> Level -> Pause -> Menü nur mit Gamepad-Eingaben durch.
## Mit Fenster (ohne --headless) entstehen Bildschirmfotos in tests/output.

const TIMEOUT_MS := 15000


func before_each() -> void:
	# Die echte Maus über dem Testfenster würde sonst Menüpunkte auswählen.
	get_window().mouse_passthrough = true
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))
	GameSession.progress = null
	GameSession.return_to_menu()
	await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")


func test_full_flow_with_gamepad() -> void:
	Settings.set_value(Settings.ADMIN_MODE, false)
	await _screenshot("01_hauptmenue")
	check_equal(_focus_name(), "NewCampaign", "Erster Fokus ohne Spielstand")
	for title: String in ["Continue", "LoadButton"]:
		check(not (get_tree().current_scene.get_node("%" + title) as Control).visible, "%s fehlt ohne Spielstand" % title)
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Normal", "Schwierigkeitsgrad")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Hard", "Navigation nach unten")
	await _screenshot("02_schwierigkeit")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level01"), "Level 1 lädt")
	check(not SaveService.has_save(), "Erst das eigene Speichern legt einen Stand an")
	check_equal(GameSession.progress.difficulty, SaveData.Difficulty.HARD, "Schwierigkeitsgrad")
	check(GameInput.gameplay_active, "Spielmodus aktiv")
	await _frames(20)
	await _screenshot("03_level_01")

	await _check_camera_movement()

	await _press(JOY_BUTTON_START)
	check(get_tree().paused, "Pause hält das Spiel an")
	check_equal(_focus_name(), "Resume", "Fokus im Pausenmenü")
	await _screenshot("04_pause")
	await _press(JOY_BUTTON_B)
	check(not get_tree().paused, "B setzt das Spiel fort")

	await _press(JOY_BUTTON_START)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "ProgressButton", "Kapitelfortschritt erreichbar")
	await _press(JOY_BUTTON_A)
	await _screenshot("04_fortschritt")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "ProgressButton", "Zurück aus dem Fortschritt")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "SettingsButton", "Einstellungen erreichbar")
	await _press(JOY_BUTTON_A)
	await _check_settings()
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "SettingsButton", "Fokus kehrt zurück")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "WorkshopButton", "Werkstatt erreichbar")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "armor", "Werkstatt zeigt Verbesserungen")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "WorkshopButton", "Zurück aus der Werkstatt")
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _check_save_slots()
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Zurück ins Hauptmenü")
	check(not get_tree().paused, "Hauptmenü läuft")

	check_equal(_focus_name(), "Continue", "Fortsetzen ist verfügbar")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "NewCampaign", "Neue Kampagne")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "LoadButton", "Laden steht unter Neue Kampagne")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("06_menue")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Speicherplätze sind offen")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("06_laden")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "LoadButton", "Zurück aus den Speicherplätzen")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Chapters", "Kapitel")
	await _press(JOY_BUTTON_A)
	await _frames(5)
	await _screenshot("06_kapitel")
	check(get_viewport().gui_get_focus_owner() is MenuEntry, "Level 1 ist wählbar")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	check(get_viewport().gui_get_focus_owner() is MenuEntry, "Blättern behält die Auswahl")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level01"), "Level aus der Kapitelwahl startet")


## Schaltet den Admin-Modus im Menü um und zählt, was die Kapitelwahl zeigt.
func test_admin_mode_shows_all_levels() -> void:
	Settings.set_value(Settings.ADMIN_MODE, false)
	GameSession.progress = SaveData.new()
	for number in 11:
		GameSession.progress.complete_level(number + 1, 100.0)
	GameSession.return_to_menu()
	await _frames(5)
	await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")
	var menu := get_tree().current_scene as MainMenu
	menu._open_page(menu._chapter_page, menu._chapters_button)
	await get_tree().create_timer(0.6).timeout
	check_equal(_count_chapters(menu), 2, "Kapitel ohne Admin-Modus")
	check_equal(_count_levels(menu), 2, "Level 11 und 12 in Kapitel II")
	await _screenshot("08_kapitel_normal")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	check_equal(_count_levels(menu), 10, "Weiterblättern überspringt gesperrte Kapitel")
	await _press(JOY_BUTTON_B)
	(menu.get_node(^"%Sandbox") as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "AdminMode", "Admin-Modus steht unter Testgelände")
	await _press(JOY_BUTTON_A)
	check(Settings.get_bool(Settings.ADMIN_MODE), "Admin-Modus ist an")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("08_admin")
	menu._open_page(menu._chapter_page, menu._chapters_button)
	await get_tree().create_timer(0.6).timeout
	check_equal(_count_chapters(menu), 5, "Alle Kapitel")
	check_equal(_count_levels(menu), 10, "Alle Level")
	await _screenshot("08_kapitel_admin")
	Settings.set_value(Settings.ADMIN_MODE, false)


## Eine neue Kampagne lässt den alten Stand in Ruhe, bis von Hand gespeichert wird.
func test_new_campaign_keeps_old_save() -> void:
	var old := SaveData.new()
	old.cores = 55
	SaveService.save_campaign(old)
	GameSession.start_new_campaign(SaveData.Difficulty.HARD)
	await _until(_is_in_scene.bind("Level01"), "Neue Kampagne lädt")
	await _frames(10)
	GameSession.progress.set_checkpoint(1, 0)
	GameSession.save()
	check_equal(SaveService.load_campaign().cores, 55, "Rücksetzpunkte überschreiben nichts")
	(get_tree().current_scene as Level).director.hud.toast("Rücksetzpunkt erreicht", (get_tree().current_scene as Level).director._get_save_note())
	await get_tree().create_timer(0.8).timeout
	await _screenshot("09_hinweis")
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await get_tree().create_timer(0.3).timeout
	await _screenshot("09_rueckfrage")
	check(_is_in_scene("Level01"), "Verlassen fragt nach")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Zurück ins Hauptmenü")
	check_equal(GameSession.progress.cores, 55, "Der alte Stand ist wieder da")
	var menu := get_tree().current_scene as MainMenu
	menu._open_page(menu._difficulty_page, menu._new_campaign)
	await get_tree().create_timer(0.6).timeout
	await _screenshot("09_schwierigkeit")

	GameSession.start_new_campaign(SaveData.Difficulty.EASY)
	await _until(_is_in_scene.bind("Level01"), "Zweite Kampagne lädt")
	check_equal(GameSession.save_to_slot(3), OK, "Von Hand speichern")
	check_equal(SaveService.load_campaign().difficulty, SaveData.Difficulty.EASY, "Jetzt gilt die neue Kampagne")
	check(not GameSession.is_unsaved, "Ab jetzt wird automatisch gespeichert")
	var level := get_tree().current_scene as Level
	level.director.hud.show_results(level.director)
	await get_tree().create_timer(0.8).timeout
	await _screenshot("09_auswertung")


func test_delete_slot() -> void:
	SaveService.save_slot(1, SaveData.new())
	SaveService.save_slot(2, SaveData.new())
	(get_tree().current_scene as MainMenu)._show_progress()
	(get_tree().current_scene.get_node(^"%LoadButton") as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	(get_tree().current_scene.find_child("Slot2", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(_focus_name(), "Delete2", "Löschen steht rechts daneben")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("10_loeschen")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "No", "Nein ist vorgewählt")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "No", "Die Auswahl bleibt in der Rückfrage")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("10_rueckfrage")
	await _press(JOY_BUTTON_A)
	check(SaveService.load_slot(2) != null, "Nein löscht nichts")
	check_equal(_focus_name(), "Delete2", "Zurück beim Knopf")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_B)
	check(SaveService.load_slot(2) != null, "Zurück gilt als Nein")
	check_equal(_focus_name(), "Delete2", "Die Seite bleibt offen")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check_equal(_focus_name(), "Yes", "Ja ist links")
	await _press(JOY_BUTTON_A)
	check(SaveService.load_slot(2) == null, "Ja löscht")
	check(SaveService.load_slot(1) != null, "Der andere Platz bleibt")
	check_equal(_focus_name(), "Slot2", "Die Auswahl bleibt am Platz")
	await _screenshot("10_geloescht")


## Der Platz des laufenden Durchgangs nimmt "Fortsetzen" mit, im Menü und im Level.
func test_deleted_save_removes_continue() -> void:
	for is_in_level: bool in [false, true]:
		GameSession.progress = SaveData.new()
		GameSession.save_to_slot(1)
		if is_in_level:
			GameSession.continue_campaign()
			await _until(_is_in_scene.bind("Level01"), "Level lädt")
			await _frames(10)
			await _press(JOY_BUTTON_START)
		else:
			GameSession.return_to_menu()
			await _frames(5)
			await _until(_is_in_scene.bind("MainMenu"), "Menü lädt")
			check((get_tree().current_scene.get_node(^"%Continue") as Control).visible, "Fortsetzen ist da")
		(get_tree().current_scene.find_child("LoadButton", true, false) as Control).grab_focus()
		await _press(JOY_BUTTON_A)
		await _press(JOY_BUTTON_DPAD_RIGHT)
		await _press(JOY_BUTTON_A)
		await get_tree().create_timer(0.3).timeout
		await _screenshot("11_rueckfrage")
		await _press(JOY_BUTTON_DPAD_LEFT)
		await _press(JOY_BUTTON_A)
		if is_in_level:
			GameSession.save()
			check(not SaveService.has_save(), "Das laufende Level legt ihn nicht wieder an")
			GameSession.return_to_menu()
			await _frames(5)
			await _until(_is_in_scene.bind("MainMenu"), "Zurück ins Menü")
			check_equal(_focus_name(), "NewCampaign", "Neue Kampagne ist gewählt")
		else:
			await _press(JOY_BUTTON_B)
			check_equal(_focus_name(), "NewCampaign", "Ohne Spielstand ist Neue Kampagne gewählt")
			check(not (get_tree().current_scene.get_node(^"%LoadButton") as Control).visible, "Laden ist weg")
		check(not (get_tree().current_scene.get_node(^"%Continue") as Control).visible, "Fortsetzen ist weg")
		await get_tree().create_timer(0.5).timeout
		await _screenshot("11_ohne_fortsetzen")


func test_load_from_main_menu() -> void:
	var data := SaveData.new()
	data.cores = 33
	data.set_checkpoint(1, 0)
	SaveService.save_slot(2, data)
	(get_tree().current_scene as MainMenu)._show_progress()
	(get_tree().current_scene.get_node(^"%LoadButton") as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot2", "Der belegte Platz ist vorgewählt")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level01"), "Spielstand lädt ohne Rückfrage")
	# Splitter direkt am Rücksetzpunkt sammelt die Figur sofort ein.
	check_equal(GameSession.progress.cores - GameSession.progress.count_shards(1), 33, "Der geladene Stand gilt")


func _count_chapters(menu: MainMenu) -> int:
	return menu._chapter_page._tabs._tabs.filter(func(tab: Button) -> bool: return tab.visible).size()


func _count_levels(menu: MainMenu) -> int:
	return menu._chapter_page._entries.filter(func(entry: MenuEntry) -> bool: return entry.visible).size()


func test_lost_gamepad_pauses_level() -> void:
	GameSession.play_sandbox()
	await _until(_is_in_scene.bind("Sandbox"), "Testgelände lädt")
	await _press(JOY_BUTTON_DPAD_UP)
	Input.joy_connection_changed.emit(0, false)
	await _frames(2)
	check(get_tree().paused, "Pause nach Verbindungsverlust")
	get_tree().paused = false


func _check_camera_movement() -> void:
	var camera := get_viewport().get_camera_3d()
	var player := (get_tree().current_scene as Level).player
	var start := player.position
	var yaw := camera.rotation.y
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	_axis(JOY_AXIS_RIGHT_X, 1.0)
	await get_tree().create_timer(0.4).timeout
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	_axis(JOY_AXIS_RIGHT_X, 0.0)
	check(player.position.z < start.z - 0.5, "Linker Stick bewegt nach vorn")
	check(camera.rotation.y < yaw - 0.3, "Rechter Stick dreht nach rechts")


func _check_settings() -> void:
	var before := Settings.get_int(Settings.QUALITY)
	await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(Settings.get_int(Settings.QUALITY), before + 1, "Rechts erhöht um genau eine Stufe")
	await _screenshot("05_einstellungen")
	await _press(JOY_BUTTON_DPAD_LEFT)
	check_equal(Settings.get_int(Settings.QUALITY), before, "Links verringert")
	await _press(JOY_BUTTON_DPAD_DOWN)
	var row := get_viewport().gui_get_focus_owner()
	check(row is SettingRow, "Nächste Zeile hat den Fokus")
	Settings.set_value(Settings.VOLUME_MASTER, 0.5)
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	await _screenshot("05_einstellungen_audio")
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(Settings.get_float(Settings.VOLUME_MASTER) < 0.5, "Schultertaste wechselt zu Audio")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(Settings.get_int(Settings.QUALITY), before + 1, "Zurück zu Grafik, erste Zeile gewählt")
	await _press(JOY_BUTTON_DPAD_LEFT)
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	check(get_viewport().gui_get_focus_owner() is TabStrip, "Steuerung: Unterreiter sind gewählt")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _screenshot("05_tastatur")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _screenshot("05_controller")
	check((get_viewport().gui_get_focus_owner() as TabStrip).current == 2, "Rechts öffnet die Controllerbelegung")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Back", "Von der Belegung geht es nach unten zu Zurück")


## Speichert auf Platz 1, überschreibt ihn nach Rückfrage und lädt ihn wieder.
func _check_save_slots() -> void:
	check_equal(_focus_name(), "SaveButton", "Speichern erreichbar")
	# Der längste Menüpunkt darf das Fenster bei Auswahl nicht verbreitern.
	var entry := get_viewport().gui_get_focus_owner() as MenuEntry
	await get_tree().create_timer(0.3).timeout
	var width := entry.get_combined_minimum_size().x
	entry._set_reveal(0.0)
	check_close(entry.get_combined_minimum_size().x, width, "Breite mit und ohne Auswahl")
	entry._set_reveal(1.0)
	await _screenshot("04_pause_speichern")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Erster Platz ist gewählt")
	await _press(JOY_BUTTON_A)
	check(SaveService.load_slot(1) != null, "Platz 1 ist belegt")
	var slot := get_viewport().gui_get_focus_owner() as SaveSlot
	check(slot._play_time.is_visible_in_tree() and not slot._play_time.text.is_empty(), "Die Spielzeit steht sofort da")
	await _screenshot("04_speichern")
	GameSession.progress.cores = 77
	await _press(JOY_BUTTON_A)
	check(SaveService.load_slot(1).cores != 77, "Überschreiben fragt nach")
	await _press(JOY_BUTTON_A)
	check_equal(SaveService.load_slot(1).cores, 77, "Der zweite Druck überschreibt")
	await _press(JOY_BUTTON_B)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "LoadButton", "Laden erreichbar")
	GameSession.progress.cores = 5
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_A)
	await _screenshot("04_laden")
	var before := get_tree().current_scene.get_instance_id()
	await _press(JOY_BUTTON_A)
	await _until(func() -> bool: return _is_in_scene("Level01") and get_tree().current_scene.get_instance_id() != before, "Spielstand lädt")
	check_equal(GameSession.progress.cores, 77, "Der geladene Stand gilt")
	check(not get_tree().paused, "Nach dem Laden läuft das Spiel")
	Settings.set_value(Settings.SHOW_FPS, true)
	check(DebugOverlay._fps.visible, "FPS-Anzeige an")
	await get_tree().create_timer(6.0).timeout
	await _screenshot("07_fps")
	Settings.set_value(Settings.SHOW_FPS, false)
	check(not DebugOverlay._fps.visible, "FPS-Anzeige aus")
	await _press(JOY_BUTTON_START)
	check_equal(_focus_name(), "Resume", "Pause nach dem Laden")
	for k in 6:
		await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "LoadButton", "Wieder bei Laden")


func _press(button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 0
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(3)


func _axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _until(condition: Callable, message: String) -> void:
	var limit := Time.get_ticks_msec() + TIMEOUT_MS
	while not condition.call():
		if Time.get_ticks_msec() > limit:
			check(false, "Zeitüberschreitung: %s" % message)
			return
		await get_tree().process_frame
	await _frames(3)


func _is_in_scene(scene_name: String) -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.name == scene_name and not SceneRouter.is_busy \
			and not (SceneRouter.get_node(^"Curtain") as Control).visible


func _focus_name() -> String:
	var focus := get_viewport().gui_get_focus_owner()
	return str(focus.name) if focus else ""


func _screenshot(title: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://tests/output")
	# Verhindert, dass der Editor die Bildschirmfotos importiert.
	FileAccess.open("res://tests/output/.gdignore", FileAccess.WRITE)
	get_viewport().get_texture().get_image().save_png("res://tests/output/%s.png" % title)

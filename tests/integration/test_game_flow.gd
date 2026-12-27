extends TestCase
## Spielt den Ablauf Menü -> Level -> Pause -> Menü nur mit Gamepad-Eingaben durch.
## Mit Fenster (ohne --headless) entstehen Bildschirmfotos in tests/output.

const TIMEOUT_MS := 15000


func before_each() -> void:
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))
	GameSession.progress = null
	GameSession.return_to_menu()
	await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")


func test_full_flow_with_gamepad() -> void:
	await _screenshot("01_hauptmenue")
	check_equal(_focus_name(), "NewCampaign", "Erster Fokus ohne Spielstand")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Normal", "Schwierigkeitsgrad")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Hard", "Navigation nach unten")
	await _screenshot("02_schwierigkeit")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level01"), "Level 1 lädt")
	check(SaveService.has_save(), "Kampagnenstart speichert automatisch")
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
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Zurück ins Hauptmenü")
	check(not get_tree().paused, "Hauptmenü läuft")

	check_equal(_focus_name(), "Continue", "Fortsetzen ist verfügbar")
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_A)
	await _frames(5)
	await _screenshot("06_kapitel")
	check(get_viewport().gui_get_focus_owner() is MenuEntry, "Level 1 ist wählbar")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	check(get_viewport().gui_get_focus_owner() is MenuEntry, "Blättern behält die Auswahl")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level01"), "Level aus der Kapitelwahl startet")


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

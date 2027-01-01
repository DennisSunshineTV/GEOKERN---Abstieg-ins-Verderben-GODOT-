extends TestCase
## Spielt den Ablauf Menü -> Level -> Pause -> Menü nur mit Gamepad-Eingaben durch.
## Mit Fenster (ohne --headless) entstehen Bildschirmfotos in tests/output.

const TIMEOUT_MS := 15000


func before_each() -> void:
	# Die echte Maus über dem Testfenster würde sonst Menüpunkte auswählen.
	get_window().mouse_passthrough = true
	PauseMenu.pauses_in_background = false
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))
	SaveService.delete_campaign()
	GameSession.progress = null
	GameSession.return_to_menu()
	await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")


func test_full_flow_with_gamepad() -> void:
	Settings.set_value(Settings.ADMIN_MODE, false)
	await _screenshot("01_hauptmenue")
	check_equal(_focus_name(), "NewCampaign", "Erster Fokus ohne Spielstand")
	check(not (get_tree().current_scene.get_node(^"%Continue") as Control).visible, "Fortsetzen fehlt ohne Spielstand")
	check((get_tree().current_scene.get_node(^"%LoadButton") as Control).visible, "Laden geht immer, etwa für Stände von einem anderen PC")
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

	await _skip_intro()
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
	check_equal(_focus_name(), "ProgressButton", "Fortschritt erreichbar")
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
	var info := get_tree().root.find_child("Info", true, false) as RichTextLabel
	check(info and info.is_visible_in_tree() and info.get_parsed_text().contains(WorkshopMenu.INFO), "Werkstatt erklärt die Kernsplitter")
	check(info and info.get_line_count() <= 2, "Info der Werkstatt passt in zwei Zeilen")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("04_werkstatt")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	check(get_tree().root.find_child("shotgun_pump", true, false) != null, "Auch die Shotgun lässt sich verbessern")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("04_werkstatt_waffen")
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
	check_equal(_focus_name(), "BossFight", "Boss Kampf steht unter Neue Kampagne")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "LoadButton", "Danach folgt Laden")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("06_menue")
	check(get_tree().current_scene.find_child("WorkshopButton", true, false) == null, "Die Werkstatt gibt es nur im Spiel")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Speicherplätze sind offen")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("06_laden")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "LoadButton", "Zurück aus den Speicherplätzen")
	await _press(JOY_BUTTON_DPAD_DOWN)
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
	check_equal(menu._chapter_page._briefing._time_values[SaveData.Difficulty.HARD].text, "–", "Ohne Bestzeit steht ein Strich")
	var shards := menu._chapter_page._briefing._values[2]
	check((menu.get_node(^"%Shards") as Control).visible, "Gesamtzahl der Kernsplitter auch ohne Admin-Modus")
	check(shards.is_visible_in_tree() and shards.text.begins_with("0 / ") and not shards.text.ends_with(" 0"), "Kernsplitter auch ohne Admin-Modus")
	check_equal(menu._chapter_page._total.text, "1 von 5 Kapiteln   ·   11 von 50 Leveln   ·   0,00 %", "Gesamtfortschritt")
	await _screenshot("08_kapitel_normal")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	check_equal(_count_levels(menu), 10, "Weiterblättern überspringt gesperrte Kapitel")
	await _press(JOY_BUTTON_B)
	(menu.get_node(^"%LicensesButton") as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "AdminMode", "Admin-Modus steht unter Lizenzen")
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


## Bossauswahl, Kampf, Auswertung und zurück. Die Kampagne auf Leicht bleibt unberührt.
func test_boss_fight() -> void:
	Settings.set_value(Settings.ADMIN_MODE, false)
	GameSession.best_times = BestTimes.new()
	GameSession.boss_times = BestTimes.new()
	for number in 3:
		GameSession.best_times.add(SaveData.Difficulty.HARD, number + 1, 100.0)
	GameSession.best_times.add(SaveData.Difficulty.EASY, 1, 100.0)
	GameSession.boss_times.add(SaveData.Difficulty.HARD, 1, 9999.0)
	GameSession.progress = SaveData.new()
	GameSession.progress.difficulty = SaveData.Difficulty.EASY
	GameSession.progress.cores = 12
	var campaign := GameSession.progress
	var menu := get_tree().current_scene as MainMenu
	menu._show_progress()
	(menu.get_node(^"%BossFight") as Control).grab_focus()
	await get_tree().create_timer(1.6).timeout
	await _screenshot("12_menue")
	await _press(JOY_BUTTON_A)
	var page := menu._boss_page
	check_equal(get_viewport().gui_get_focus_owner(), page._entries[2], "Der weiteste freie Boss ist gewählt")
	var info := page._info.get_global_rect()
	check(page._info.is_visible_in_tree() and info.size.y > 20.0 and get_viewport().get_visible_rect().grow(-30.0).encloses(info), "Die Info zu den drei Spielständen passt unten ins Bild")
	check(page._entries[3].disabled and page._entries[3].text.contains(BossPage.UNKNOWN), "Boss 4 ist noch geheim")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("12_bosse")
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_A)
	check_equal(get_viewport().gui_get_focus_owner(), page._entries[3], "Ein gesperrter Boss öffnet nichts")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("12_gesperrt")
	for k in 3:
		await _press(JOY_BUTTON_DPAD_UP)
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Leicht", "Der Schwierigkeitsgrad der Kampagne ist vorgewählt")
	await _press(JOY_BUTTON_B)
	check_equal(get_viewport().gui_get_focus_owner(), page._entries[0], "Zurück führt zur Liste")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Mittel", "Auch gesperrte Grade sind anwählbar")
	await _press(JOY_BUTTON_A)
	check(not SceneRouter.is_busy, "Mittel ist gesperrt")
	await _press(JOY_BUTTON_DPAD_DOWN)
	await get_tree().create_timer(0.4).timeout
	await _screenshot("12_auswahl")
	await _press(JOY_BUTTON_A)
	await _frames(20)
	await _screenshot("12_laden")
	await _until(_is_in_scene.bind("Level01"), "Bosskampf lädt")
	var level := get_tree().current_scene as Level
	await _until(func() -> bool: return level.director.cinematic.is_playing, "Der Boss stellt sich vor")
	level.director.cinematic._is_skipped = true
	await _until(func() -> bool: return level.director.stage == LevelDirector.Stage.BOSS, "Der Kampf beginnt")
	level.player.health.max_health = 100000.0
	level.player.health.health = 100000.0
	await get_tree().create_timer(2.2).timeout
	await _screenshot("12_kampf")
	await _press(JOY_BUTTON_START)
	check(not (level.find_child("SaveButton", true, false) as Control).visible, "Im Bosskampf gibt es kein Speichern")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("12_pause")
	await _press(JOY_BUTTON_B)
	level.director.boss.health.hurt(1000000.0)
	await _until(func() -> bool: return level.director.cinematic.is_playing, "Siegerpose")
	level.director.cinematic._is_skipped = true
	await _until(func() -> bool: return _focus_name() == "Again", "Auswertung")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("12_auswertung")
	check(level.director.is_record, "Schneller als vorher")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Bosses", "Zur Bossauswahl")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Zurück im Menü")
	menu = get_tree().current_scene as MainMenu
	check(menu._boss_page.visible, "Die Bossauswahl ist wieder offen")
	check_equal(get_viewport().gui_get_focus_owner(), menu._boss_page._entries[0], "Derselbe Boss ist gewählt")
	check(GameSession.progress == campaign and campaign.cores == 12, "Die Kampagne ist unverändert")
	await get_tree().create_timer(0.8).timeout
	await _screenshot("12_zurueck")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "BossFight", "Zurück ins Hauptmenü")
	GameSession.best_times = BestTimes.new()
	GameSession.boss_times = BestTimes.new()


## Eine neue Kampagne lässt den alten Stand in Ruhe, bis von Hand gespeichert wird.
func test_new_campaign_keeps_old_save() -> void:
	var old := SaveData.new()
	old.cores = 55
	SaveService.save_slot(1, old)
	SaveService.save_campaign(old)
	GameSession.start_new_campaign(SaveData.Difficulty.HARD)
	await _until(_is_in_scene.bind("Level01"), "Neue Kampagne lädt")
	await _frames(10)
	GameSession.progress.set_checkpoint(1, 0)
	GameSession.save()
	check_equal(SaveService.load_campaign().cores, 55, "Rücksetzpunkte überschreiben nichts")
	(get_tree().current_scene as Level).director.hud.toast("Checkpoint erreicht", (get_tree().current_scene as Level).director._get_save_note())
	await get_tree().create_timer(0.8).timeout
	await _screenshot("09_hinweis")
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await get_tree().create_timer(0.3).timeout
	await _screenshot("09_rueckfrage")
	check(_is_in_scene("Level01"), "Verlassen fragt nach")
	check_equal(_focus_name(), "Yes", "Ja, speichern ist vorgewählt")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "Quit", "Zurück führt ins Pausenmenü")
	check(get_tree().paused, "Das Pausenmenü bleibt offen")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "No", "Darunter: Nein, nicht speichern")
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


## Sieg, Auswertung, nächstes Level: mit A und mit der Leertaste, ohne vorher etwas auszuwählen.
func test_next_level_after_results() -> void:
	GameSession.progress = SaveData.new()
	GameSession.progress.highest_unlocked_level = 6
	GameSession.play_level(6)
	for number: int in [6, 7]:
		await _until(_is_in_scene.bind("Level%02d" % number), "Level %d lädt" % number)
		await _until(func() -> bool: return not SceneRouter.is_busy, "Blende vorbei")
		var level := get_tree().current_scene as Level
		check(level.director.encounters.size() > 0 and not level.director.encounters[0].waves.is_empty(), "Gegner stehen bereit")
		GameSession.complete_level()
		level.director.hud.show_results(level.director)
		await _frames(3)
		check_equal(_focus_name(), "Next", "Nächstes Level ist vorgewählt")
		if number == 6:
			await _press(JOY_BUTTON_A)
		else:
			for pressed: bool in [true, false]:
				var key := InputEventKey.new()
				key.keycode = KEY_SPACE
				key.physical_keycode = KEY_SPACE
				key.pressed = pressed
				Input.parse_input_event(key)
				await _frames(3)
	await _until(_is_in_scene.bind("Level08"), "Die Leertaste führt in Level 8")


## Von der Frage vor dem Hauptmenü zu den Speicherplätzen, im Pausenmenü und in der Auswertung.
func test_save_before_leaving() -> void:
	var old := SaveData.new()
	old.cores = 55
	SaveService.save_slot(1, old)
	SaveService.save_campaign(old)
	GameSession.start_new_campaign(SaveData.Difficulty.HARD)
	await _until(_is_in_scene.bind("Level01"), "Neue Kampagne lädt")
	await _until(func() -> bool: return GameInput.gameplay_active, "Spielbereit")
	GameSession.progress.cores = 21
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Ja führt zu den Speicherplätzen")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "Yes", "Zurück führt wieder zur Frage")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Slot2", "Ein freier Platz")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("09_speichern_vor_hauptmenue")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Nach dem Speichern geht es ins Hauptmenü")
	check_equal(SaveService.load_slot(2).cores, 21, "Der Stand liegt auf dem Platz")
	check_equal(SaveService.load_slot(1).cores, 55, "Der andere Platz bleibt")
	check_equal(GameSession.progress.cores, 21, "Fortsetzen führt zur neuen Kampagne")

	GameSession.continue_campaign()
	await _until(_is_in_scene.bind("Level01"), "Gespeicherte Kampagne lädt")
	await _until(func() -> bool: return GameInput.gameplay_active, "Spielbereit")
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Gespeichert geht es ohne Frage ins Hauptmenü")

	GameSession.start_new_campaign(SaveData.Difficulty.EASY)
	await _until(_is_in_scene.bind("Level01"), "Dritte Kampagne lädt")
	var level := get_tree().current_scene as Level
	level.director.hud.show_results(level.director)
	await _frames(3)
	var results: ResultsScreen = get_tree().root.find_children("*", "ResultsScreen", true, false)[0]
	(results.find_child("Workshop", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await get_tree().create_timer(0.4).timeout
	var shop := results._page
	check(shop.get_viewport_rect().encloses(shop.get_global_rect()), "Die Werkstatt passt ins Bild: %s" % shop.get_global_rect())
	await _screenshot("09_werkstatt_auswertung")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "Workshop", "Zurück aus der Werkstatt")
	(results.find_child("Next", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Restart", "Unter dem nächsten Level steht der Neustart")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "No", "Der Neustart fragt nach, Nein ist vorgewählt")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("09_neustart_auswertung")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "Restart", "Zurück gilt als Nein")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Restart", "Nein führt zurück zur Auswertung")
	check_equal(get_tree().current_scene, level, "Das Level läuft noch")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_LEFT)
	await _press(JOY_BUTTON_A)
	await _until(func() -> bool: return get_tree().current_scene != level and _is_in_scene("Level01") and GameInput.gameplay_active, "Ja startet das Level neu")
	check(GameSession.level_time < 5.0, "Die Zeit beginnt von vorn")
	level = get_tree().current_scene as Level
	level.director.hud.show_results(level.director)
	await _frames(3)
	results = get_tree().root.find_children("*", "ResultsScreen", true, false)[0]
	(results.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Yes", "Auch die Auswertung fragt nach")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("09_rueckfrage_auswertung")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "Quit", "Zurück zur Auswertung")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Nein führt ohne Speichern ins Hauptmenü")
	check_equal(GameSession.progress.cores, 21, "Der gespeicherte Stand gilt wieder")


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


## Auf einem anderen PC gibt es noch nichts. Die Datei kommt erst in den Ordner, wenn die Seite
## schon offen ist.
func test_save_file_from_another_pc() -> void:
	var data := SaveData.new()
	data.highest_unlocked_level = 6
	data.best_times = {5: 100.0}
	data.checkpoint_level = 6
	SaveService.save_slot(1, data)
	var content := FileAccess.get_file_as_string(SaveService.directory.path_join("savegame01.json"))
	SaveService.delete_slot(1)
	GameSession.best_times = BestTimes.new()
	var menu := get_tree().current_scene as MainMenu
	menu._show_progress()
	check(not (menu.get_node(^"%Continue") as Control).visible, "Noch kein Fortsetzen")
	(menu.get_node(^"%LoadButton") as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Auch ohne Spielstand öffnet sich die Seite")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("12_anderer_pc_leer")
	var page := menu._overlay as SaveMenu
	(page._slots[4] as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Back", "Unter den Plätzen steht Zurück")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(_focus_name(), "Folder", "Rechts daneben: Ordner öffnen")
	# Auf Platz 3 statt 1: Der Spieler darf die Datei umbenennen.
	FileAccess.open(SaveService.directory.path_join("savegame03.json"), FileAccess.WRITE).store_string(content)
	# Wer den ganzen Ordner kopiert, bringt von älteren Versionen auch den Durchgang mit.
	FileAccess.open(SaveService.directory.path_join("campaign.json"), FileAccess.WRITE).store_string(content)
	page.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await get_tree().create_timer(0.4).timeout
	await _screenshot("12_anderer_pc")
	check(page._saves[2] != null and page._deletes[2].visible, "Die Datei erscheint ohne Neustart")
	await _press(JOY_BUTTON_B)
	check(not (menu.get_node(^"%Continue") as Control).visible, "Kopieren allein bringt kein Fortsetzen")
	check(not SaveService.has_save(), "Auch nicht nach einem Neustart")
	await _screenshot("12_anderer_pc_menue")
	await _press(JOY_BUTTON_A)
	page = menu._overlay as SaveMenu
	(page._slots[2] as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("Level06"), "Es geht im gespeicherten Level weiter")
	check_equal(GameSession.progress.slot, 3, "Der neue Platz gilt")
	check_equal(GameSession.best_times.get_time(data.difficulty, 5), 100.0, "Die Bestzeiten kommen mit")
	await _until(func() -> bool: return GameInput.gameplay_active, "Spielbereit")
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("Quit", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Zurück ins Hauptmenü")
	menu = get_tree().current_scene as MainMenu
	check_equal(_focus_name(), "Continue", "Nach dem Laden steht Fortsetzen da")
	check(menu._continue._chapter.text.begins_with("Level 6 "), "Fortsetzen zeigt das geladene Level")
	check(SaveService.has_save(), "Auch nach einem Neustart")
	await get_tree().create_timer(1.6).timeout
	await _screenshot("12_anderer_pc_fortsetzen")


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
			check_equal(_focus_name(), "LoadButton", "Zurück beim Menüpunkt")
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


func test_load_and_return_to_menu() -> void:
	var data := SaveData.new()
	data.cores = 33
	data.set_checkpoint(2, 1)
	SaveService.save_slot(2, data)
	GameSession.progress = SaveData.new()
	GameSession.play_level(1)
	await _until(_is_in_scene.bind("Level01"), "Level lädt")
	await _until(func() -> bool: return GameInput.gameplay_active, "Spielbereit")
	await _press(JOY_BUTTON_START)
	(get_tree().current_scene.find_child("LoadButton", true, false) as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot2", "Der belegte Platz ist vorgewählt")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "No", "Nein ist vorgewählt")
	await _press(JOY_BUTTON_DPAD_LEFT)
	check_equal(_focus_name(), "Yes", "Links steht Ja")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Extra", "Darunter geht es ins Hauptmenü")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("14_laden_hauptmenue")
	await _press(JOY_BUTTON_A)
	await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")
	check(not get_tree().paused, "Das Hauptmenü läuft")
	check_equal(GameSession.progress.cores, 33, "Der geladene Stand gilt")
	check_equal(SaveService.load_campaign().cores, 33, "Er liegt auch unter Fortsetzen")
	check_equal(_focus_name(), "Continue", "Fortsetzen ist gewählt")
	check((get_tree().current_scene as MainMenu)._continue._chapter.text.begins_with("Level 2 "), "Fortsetzen zeigt das geladene Level")
	await get_tree().create_timer(1.6).timeout
	await _screenshot("14_menue")


## Am Checkpoint speichern und laden, im Level und über das Hauptmenü.
func test_save_and_load_at_checkpoint() -> void:
	GameSession.progress = SaveData.new()
	GameSession.play_level(3)
	await _until(_is_in_scene.bind("Level03"), "Level lädt")
	await _until(func() -> bool: return GameInput.gameplay_active, "Spielbereit")
	await _skip_intro()
	var level := get_tree().current_scene as Level
	var spot := level.get_checkpoints()[0].origin
	for encounter in level.director.encounters:
		encounter.skip()
	level.player.teleport(level.get_checkpoints()[0])
	await _until(func() -> bool: return GameSession.progress.checkpoint_index == 0, "Der Checkpoint zählt")
	GameSession.level_time = 59.0
	check_equal(GameSession.save_to_slot(1), OK, "Speichern")
	for way in 3:
		if way == 0:
			GameSession.load_from_slot(1)
		elif way == 1:
			GameSession.load_slot_to_menu(1)
		else:
			GameSession.return_to_menu()
		if way > 0:
			await _until(_is_in_scene.bind("MainMenu"), "Hauptmenü lädt")
			GameSession.continue_campaign()
		var old := level
		await _until(func() -> bool: return get_tree().current_scene != old and _is_in_scene("Level03"), "Der Stand lädt")
		level = get_tree().current_scene as Level
		check(level.player.global_position.distance_to(spot) < 1.5, "Weg %d: Es geht am Checkpoint weiter" % way)
		check(GameSession.level_time >= 59.0 and GameSession.level_time < 75.0, "Weg %d: Die Zeit läuft weiter: %.1f" % [way, GameSession.level_time])
	GameSession.restart_level()
	var last := level
	await _until(func() -> bool: return get_tree().current_scene != last and _is_in_scene("Level03"), "Neustart lädt")
	level = get_tree().current_scene as Level
	check(level.start_index < 0 and GameSession.level_time < 30.0, "Der Neustart beginnt vorn und bei null")


func test_story_from_main_menu() -> void:
	SaveService.save_slot(1, SaveData.new())
	var menu := get_tree().current_scene as MainMenu
	menu._show_progress()
	(menu.get_node(^"%LoadButton") as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "StoryButton", "Geschichte steht unter Spielstand laden")
	await get_tree().create_timer(1.6).timeout
	await _screenshot("15_menue")
	await _press(JOY_BUTTON_A)
	var page := menu._overlay as StoryPage
	for index in 4:
		check(page._pages[index].visible, "Seite %d ist offen" % index)
		await get_tree().create_timer(0.4).timeout
		await _screenshot("15_geschichte_%d" % index)
		if index in [0, 3]:
			Input.action_press(&"ui_down")
			var bar := page._scroll.get_v_scroll_bar()
			await get_tree().create_timer(bar.max_value / StoryPage.SCROLL_SPEED).timeout
			Input.action_release(&"ui_down")
			check(page._scroll.scroll_vertical > 0 and absf(page._scroll.scroll_vertical + bar.page - bar.max_value) < 2.0, "Runter rollt bis zum Ende")
			await _screenshot("15_geschichte_%d_ende" % index)
		await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(_focus_name(), "Back", "Die Auswahl bleibt auf Zurück")
	var weapons := page._pages[3].find_children("", "WeaponCard", true, false).map(func(card: WeaponCard) -> StringName: return card._weapon.id)
	check_equal(weapons.size(), PlayerCombat.WEAPONS.size(), "Jede Waffe hat ihre Karte")
	check_equal(weapons.slice(0, 3), [&"pulse_rifle", &"shotgun", &"scattergun"], "Das Impulsgewehr steht ganz oben")
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "StoryButton", "Zurück zum Menüpunkt")

	GameSession.progress = SaveData.new()
	for number in 49:
		GameSession.progress.complete_level(number + 1, 100.0)
	await _press(JOY_BUTTON_A)
	page = menu._overlay as StoryPage
	var texts := page._pages[0].find_children("", "Label", true, false).map(func(label: Label) -> String: return label.text)
	check(Journey.PARTS[49] in texts, "Geschaffte Level sind erzählt")
	check(not Journey.PARTS[50] in texts, "Das Ende bleibt geheim")
	for step in 2:
		await _press(JOY_BUTTON_LEFT_SHOULDER)
	check(page._pages[2].visible, "Alle Kapitel erreicht")
	check_equal(page._scroll.scroll_vertical, 0, "Eine neue Seite beginnt oben")
	check(not page._hint.visible, "Alle fünf Kapitel passen ohne Rollen ins Fenster")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("15_geschichte_alle")
	await _press(JOY_BUTTON_B)
	GameSession.progress = null


func test_licenses_from_main_menu() -> void:
	var menu := get_tree().current_scene as MainMenu
	(menu.get_node(^"%AdminMode") as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_UP)
	check_equal(_focus_name(), "LicensesButton", "Lizenzen stehen über dem Admin-Modus")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("16_menue")
	await _press(JOY_BUTTON_A)
	var page := menu._overlay as CreditsPage
	for index in 3:
		check(page._pages[index].visible, "Seite %d ist offen" % index)
		await get_tree().create_timer(0.4).timeout
		await _screenshot("16_lizenzen_%d" % index)
		check_equal(_focus_name(), "Back", "Die Auswahl bleibt auf Zurück")
		if index < 2:
			await _press(JOY_BUTTON_DPAD_RIGHT)
	var texts := "\n".join(page.find_children("", "Label", true, false).map(func(label: Label) -> String: return label.text))
	check(texts.contains(Credits.DEVELOPER), "Der Entwickler steht darin")
	check(texts.contains(Engine.get_license_text().strip_edges()), "Die Lizenz von Godot steht darin")
	check(texts.contains("Open Sans"), "Die Schrift steht darin")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "LicensesButton", "Zurück zum Menüpunkt")


func test_credits_roll_from_main_menu() -> void:
	var menu := get_tree().current_scene as MainMenu
	(menu.get_node(^"%LicensesButton") as Control).grab_focus()
	await _press(JOY_BUTTON_A)
	var page := menu._overlay as CreditsPage
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	check(page._pages[CreditsPage.ROLL].visible, "Der Abspann ist der letzte Reiter")
	check_equal(_focus_name(), "PlayRoll", "Ansehen ist vorgewählt")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("17_abspann_seite")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Back", "Runter führt zu Zurück")
	await _press(JOY_BUTTON_DPAD_UP)
	check_equal(_focus_name(), "PlayRoll", "Hoch führt zum Abspann")
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(page._pages[CreditsPage.LICENSES].visible, "Links blättert auch von hier")
	check_equal(_focus_name(), "Back", "Auf den anderen Seiten bleibt nur Zurück")
	await _press(JOY_BUTTON_DPAD_RIGHT)

	await _press(JOY_BUTTON_A)
	var roll := menu.find_children("", "CreditsRoll", true, false)[0] as CreditsRoll
	check(not page.visible, "Der Abspann läuft allein")
	await _until(func() -> bool: return roll._rows.visible, "Der Abspann beginnt")
	var screen := get_viewport().get_visible_rect().size
	check_equal(roll._root.size, screen, "Der Abspann füllt das Bild")
	var start := roll._rows.position.y
	await _frames(20)
	check(roll._rows.position.y < start, "Er läuft nach oben")
	check(absf(roll._rows.get_rect().get_center().x - screen.x * 0.5) < 2.0, "Er steht in der Mitte")
	var names := roll._rows.find_children("", "Label", true, false).map(func(label: Label) -> String: return label.text)
	for text: String in [Credits.DEVELOPER, "Open Sans font", Engine.get_license_text().strip_edges()]:
		check(text in names, "Im Abspann steht: %s" % text.left(30))
	await _check_cancel_does_nothing(roll)
	check(roll._rows.visible and not roll.is_thanking(), "Die Liste läuft weiter")
	# Verschiedene Stellen ansehen, ohne minutenlang zu warten.
	for index in 6:
		roll._rows.position.y = 60.0 - index * (roll._rows.size.y - 900.0) / 5.0
		await _frames(2)
		await _screenshot("17_abspann_%d" % index)
	roll._rows.position.y = 10.0 - roll._rows.size.y
	await _until(roll.is_thanking, "Nach der Liste kommt der Dank")
	await get_tree().create_timer(CreditsRoll.THANKS_FADE + 0.3).timeout
	check((roll._thanks.find_children("", "Label", true, false)[0] as Label).text == Credits.THANKS, "Der Dank steht groß im Bild")
	await _screenshot("17_abspann_danke")
	await _check_cancel_does_nothing(roll)
	check(roll.is_thanking() and not page.visible, "Auch der Dank bleibt stehen")
	Engine.time_scale = 10.0
	await _until(func() -> bool: return page.visible, "Danach ist die Seite wieder da")
	Engine.time_scale = 1.0
	check(menu._overlay == page, "Nur der Abspann ist zu Ende")
	check_equal(_focus_name(), "PlayRoll", "Die Auswahl kehrt zurück")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "LicensesButton", "Zurück zum Menüpunkt")


func _check_cancel_does_nothing(roll: CreditsRoll) -> void:
	await _press(JOY_BUTTON_B)
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ESCAPE
		event.physical_keycode = KEY_ESCAPE
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(3)
	await _frames(20)
	check(is_instance_valid(roll) and roll.is_inside_tree(), "Esc und B überspringen den Abspann nicht")


func test_progress_from_main_menu() -> void:
	GameSession.progress = SaveData.new()
	GameSession.progress.complete_level(1, 100.0)
	var menu := get_tree().current_scene as MainMenu
	menu._show_progress()
	check(menu.get_node_or_null(^"%ArchiveButton") == null, "Das Archiv steht nicht mehr im Hauptmenü")
	(menu.get_node(^"%Chapters") as Control).grab_focus()
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "ProgressButton", "Fortschritt steht unter Kapitel")
	await get_tree().create_timer(0.4).timeout
	await _screenshot("13_menue")
	await _press(JOY_BUTTON_A)
	check(menu._overlay is ProgressMenu, "Fortschritt ist offen")
	await get_tree().create_timer(0.6).timeout
	await _screenshot("13_fortschritt")
	var page := menu._overlay as ProgressMenu
	check_equal(get_viewport().gui_get_focus_owner(), page._chapters[0], "Das aktuelle Kapitel ist gewählt")
	check(page._chapters[0].is_open and page._lists[0].get_child_count() == 10, "Seine zehn Level stehen darunter")
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(get_viewport().gui_get_focus_owner(), page._lists[0].get_child(0), "Runter führt zum ersten Level")
	for k in 10:
		await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(get_viewport().gui_get_focus_owner(), page._chapters[1], "Nach den Leveln kommt Kapitel 2")
	await _press(JOY_BUTTON_A)
	check(page._chapters[1].is_open and not page._chapters[0].is_open and not page._lists[0].visible, "Kapitel 2 geht auf, Kapitel 1 zu")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("13_kapitel_2")
	await _press(JOY_BUTTON_A)
	check(not page._lists[1].visible, "Noch einmal klappt es zu")
	for k in 4:
		await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "Back", "Ganz unten steht Zurück")
	await _press(JOY_BUTTON_B)
	check_equal(_focus_name(), "ProgressButton", "Zurück zum Menüpunkt")
	GameSession.progress = null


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


## Während der Kamerafahrt am Levelanfang ist die Steuerung gesperrt. A überspringt sie.
func _skip_intro() -> void:
	var level := get_tree().current_scene as Level
	await _until(func() -> bool: return level.director.cinematic.is_playing, "Die Kamerafahrt beginnt")
	check(not level.player.is_controllable, "Während der Kamerafahrt ist die Steuerung gesperrt")
	await get_tree().create_timer(0.4).timeout
	await _press(JOY_BUTTON_A)
	await _until(func() -> bool: return not level.director.cinematic.is_playing, "A überspringt die Kamerafahrt")
	check(level.player.is_controllable, "Danach lässt sich die Figur steuern")
	await _frames(5)


func _check_camera_movement() -> void:
	var camera := get_viewport().get_camera_3d()
	var player := (get_tree().current_scene as Level).player
	var start := player.position
	var yaw := camera.rotation.y
	# Nacheinander, sonst läuft die Figur eine Kurve.
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	await get_tree().create_timer(0.5).timeout
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	_axis(JOY_AXIS_RIGHT_X, 1.0)
	await get_tree().create_timer(0.4).timeout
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
	for k in 2:
		await _press(JOY_BUTTON_RIGHT_SHOULDER)
	for k in 5:
		await _press(JOY_BUTTON_DPAD_DOWN)
	var view_row := get_viewport().gui_get_focus_owner()
	check(view_row is SettingRow and view_row.get_index() == view_row.get_parent().get_child_count() - 1,
			"Kamera: ganz unten steht die Ansicht")
	check_equal(Settings.get_int(Settings.CAMERA_VIEW), Settings.View.THIRD_PERSON, "Kamera: Third Person ist eingestellt")
	await _screenshot("05_einstellungen_kamera")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	check_equal(Settings.get_int(Settings.CAMERA_VIEW), Settings.View.FIRST_PERSON, "Kamera: First Person wählbar")
	await _press(JOY_BUTTON_DPAD_LEFT)
	check_equal(Settings.get_int(Settings.CAMERA_VIEW), Settings.View.THIRD_PERSON, "Kamera: zurück zu Third Person")
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(not Settings.get_bool(Settings.SHOW_LEVEL), "HUD: Kapitel und Level ausblenden")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(not Settings.get_bool(Settings.SHOW_SHARDS), "HUD: Kernsplitter ausblenden")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(not Settings.get_bool(Settings.SHOW_TIME), "HUD: Spielzeit ausblenden")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(not Settings.get_bool(Settings.SHOW_BEST_TIME), "HUD: Bestzeit ausblenden")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_DPAD_DOWN)
	await _press(JOY_BUTTON_DPAD_LEFT)
	check(not Settings.get_bool(Settings.SHOW_COMPASS), "HUD: Kompass ausblenden")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("05_einstellungen_hud")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	await _press(JOY_BUTTON_RIGHT_SHOULDER)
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
	check_equal(_focus_name(), "No", "Überschreiben fragt nach")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("04_ueberschreiben")
	await _press(JOY_BUTTON_A)
	check(SaveService.load_slot(1).cores != 77, "Nein überschreibt nichts")
	check_equal((get_tree().current_scene.find_child("DifficultyName", true, false) as Label).text, "SCHWER", "Pausenmenü nennt den Schwierigkeitsgrad")
	check_equal(_focus_name(), "Slot1", "Nein führt zurück zum Platz")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_LEFT)
	await _press(JOY_BUTTON_A)
	check_equal(SaveService.load_slot(1).cores, 77, "Ja überschreibt")
	check_equal(slot._info.text, "Gespeichert", "Die Meldung bestätigt es")
	await _press(JOY_BUTTON_B)
	await _press(JOY_BUTTON_DPAD_DOWN)
	check_equal(_focus_name(), "LoadButton", "Laden erreichbar")
	GameSession.progress.cores = 5
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "No", "Laden fragt nach, Nein ist vorgewählt")
	await get_tree().create_timer(0.3).timeout
	await _screenshot("04_laden")
	var before := get_tree().current_scene.get_instance_id()
	await _press(JOY_BUTTON_A)
	check_equal(_focus_name(), "Slot1", "Nein führt zurück zum Platz")
	check_equal(GameSession.progress.cores, 5, "Nein lädt nichts")
	await _press(JOY_BUTTON_A)
	await _press(JOY_BUTTON_DPAD_LEFT)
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

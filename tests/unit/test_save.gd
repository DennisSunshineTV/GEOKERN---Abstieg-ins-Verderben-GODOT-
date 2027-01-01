extends TestCase

const MAIN := "campaign.json"
const BACKUP := "campaign.backup.json"


func before_each() -> void:
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))
	SaveService.delete_campaign()


func after_each() -> void:
	before_each()


func test_round_trip() -> void:
	var data := SaveData.new()
	data.difficulty = SaveData.Difficulty.HARD
	data.complete_level(1, 512.5)
	data.play_time_seconds = 600.0
	check_equal(SaveService.save_campaign(data), OK, "Speichern")
	var loaded := SaveService.load_campaign()
	check(loaded != null, "Laden")
	if loaded:
		check_equal(loaded.to_dictionary(), data.to_dictionary(), "Inhalt")


func test_level_completion_unlocks_next() -> void:
	var data := SaveData.new()
	check(not data.is_level_unlocked(2), "Level 2 ist anfangs gesperrt")
	data.complete_level(1, 300.0)
	data.complete_level(1, 400.0)
	check(data.is_level_unlocked(2), "Level 2 freigeschaltet")
	check_close(data.best_times[1], 300.0, "Bestzeit bleibt erhalten")
	data.highest_unlocked_level = 14
	data.complete_level(14, 100.0, 21)
	check_equal(data.last_played_level, 21, "Ein genanntes Level wird frei")
	data.highest_unlocked_level = 50
	data.complete_level(50, 100.0)
	check_equal(data.highest_unlocked_level, 50, "Kein Level 51")


func test_best_times_per_difficulty() -> void:
	var easy := SaveData.new()
	easy.difficulty = SaveData.Difficulty.EASY
	easy.complete_level(1, 446.0)
	SaveService.save_slot(1, easy)
	var hard := SaveData.new()
	hard.difficulty = SaveData.Difficulty.HARD
	hard.complete_level(1, 700.0)
	SaveService.save_slot(2, hard)
	var times := SaveService.load_best_times()
	check_close(times.get_time(SaveData.Difficulty.EASY, 1), 446.0, "Leicht")
	check_close(times.get_time(SaveData.Difficulty.NORMAL, 1), -1.0, "Mittel fehlt noch")
	check_close(times.get_time(SaveData.Difficulty.HARD, 1), 700.0, "Schwer")
	times.add(SaveData.Difficulty.HARD, 1, 650.0)
	times.add(SaveData.Difficulty.HARD, 1, 900.0)
	check_equal(SaveService.save_best_times(times), OK, "Speichern")
	SaveService.delete_slot(1)
	SaveService.delete_slot(2)
	times = SaveService.load_best_times()
	check_close(times.get_time(SaveData.Difficulty.EASY, 1), 446.0, "Bleibt nach dem Löschen")
	check_close(times.get_time(SaveData.Difficulty.HARD, 1), 650.0, "Nur die beste Zeit zählt")
	FileAccess.open(SaveService.directory.path_join(SaveService.BEST_TIMES), FileAccess.WRITE).store_string("[kaputt")
	check_close(SaveService.load_best_times().get_time(SaveData.Difficulty.HARD, 1), -1.0, "Defekte Datei")


func test_admin_mode_unlocks_everything() -> void:
	Settings.set_value(Settings.ADMIN_MODE, false)
	GameSession.progress = SaveData.new()
	check(not GameSession.is_level_unlocked(30), "Ohne Admin-Modus ist Level 30 gesperrt")
	Settings.set_value(Settings.ADMIN_MODE, true)
	check(GameSession.is_level_unlocked(30), "Im Admin-Modus ist es offen")
	GameSession.progress.complete_level(30, 100.0)
	Settings.set_value(Settings.ADMIN_MODE, false)
	check(GameSession.is_level_unlocked(30), "Geschafft bleibt geschafft")
	check(not GameSession.is_level_unlocked(2) and not GameSession.is_level_unlocked(31), "Übersprungene Level bleiben gesperrt")
	GameSession.progress = null


func test_replaying_old_level_keeps_progress() -> void:
	var data := SaveData.new()
	data.highest_unlocked_level = 9
	data.complete_level(2, 100.0)
	check_equal(data.highest_unlocked_level, 9, "Fortschritt")


func test_damaged_file_falls_back_to_backup() -> void:
	var data := SaveData.new()
	data.complete_level(1, 100.0)
	SaveService.save_campaign(data)
	data.complete_level(2, 100.0)
	SaveService.save_campaign(data)
	_write(MAIN, "{ kaputt")
	var loaded := SaveService.load_campaign()
	check(loaded != null and loaded.highest_unlocked_level == 2, "Sicherung wird geladen")
	SaveService.save_campaign(data)
	_write(MAIN, "")
	loaded = SaveService.load_campaign()
	check(loaded != null and loaded.highest_unlocked_level == 2,
			"Defekte Datei ersetzt die Sicherung nicht")


func test_play_time_runs_inside_levels_only() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 1
	GameSession._process(90.0)
	check_close(GameSession.progress.play_time_seconds, 90.0, "Zeit läuft im Level")
	GameSession.current_level = 0
	GameSession._process(90.0)
	check_close(GameSession.progress.play_time_seconds, 90.0, "Testgelände zählt nicht")
	GameSession.progress = null
	check_equal(SaveSlot.format_play_time(3599.0), "59 Minuten und 59 Sekunden", "Unter einer Stunde")
	check_equal(SaveSlot.format_play_time(45310.0), "12 Std. 35 Min. 10 Sek.", "Mit Stunden")
	check_equal(SaveSlot.format_play_time(61.0), "1 Minute und 1 Sekunde", "Einzahl")


func test_shards_count_once_per_place() -> void:
	var data := SaveData.new()
	for index in [4, 0, 4]:
		data.add_shard(3, index)
	var loaded := SaveData.from_dictionary(JSON.parse_string(JSON.stringify(data.to_dictionary())))
	check_equal(loaded.count_shards(3), 2, "Jeder Splitter zählt einmal, auch nach dem Laden")
	check_equal(loaded.count_shards(4), 0, "Andere Level")
	for chapter in GameSession.CAMPAIGN.chapters:
		for level in chapter.levels:
			check(level.count_shards() > 0, "Level %d hat Splitter" % level.number)


func test_slot_shows_difficulty() -> void:
	var row := SaveSlot.new()
	add_child(row)
	var data := SaveData.new()
	for difficulty: SaveData.Difficulty in UiPalette.DIFFICULTY:
		data.difficulty = difficulty
		row.show_save(1, data)
		check_equal(row._difficulty.text, ["LEICHT", "MITTEL", "SCHWER"][difficulty], "Name")
		check_equal(row._difficulty.get_theme_color(&"font_color"), UiPalette.DIFFICULTY[difficulty], "Farbe")
	row.show_save(1, null)
	check(not row._difficulty.visible, "Ein leerer Platz zeigt keinen Schwierigkeitsgrad")
	row.queue_free()


func test_slot_shows_chapter() -> void:
	var row := SaveSlot.new()
	add_child(row)
	var data := SaveData.new()
	for pair: Array in [[1, "Kapitel I", "Erdoberfläche"], [23, "Kapitel III", "Oberer Erdmantel"]]:
		data.checkpoint_level = pair[0]
		row.show_save(1, data)
		check(row._chapter.visible, "Das Kapitel steht da")
		check_equal(row._chapter.text, pair[1], "Kapitel")
		check_equal(row._chapter.get_theme_color(&"font_color"), UiPalette.AMBER, "Orange")
		check_equal(row._info.text, "   ·   " + pair[2], "Name des Kapitels")
		check_close(row._info.position.x, row._chapter.position.x + row._chapter.get_minimum_size().x, "Der Stand folgt direkt")
	data.checkpoint_index = 3
	row.show_save(1, data)
	check_equal(row._info.text, "   ·   Oberer Erdmantel   ·   Checkpoint 4", "Mit Checkpoint")
	row.show_message("Gespeichert")
	check(not row._chapter.visible and row._info.position.x == SaveSlot.TEXT_LEFT, "Die Meldung steht allein")
	row.show_save(1, null)
	check(not row._chapter.visible, "Ein leerer Platz hat kein Kapitel")
	check_equal(row._info.text, "Leer", "Leerer Platz ohne Dateinamen")
	row.queue_free()


func test_slot_shows_total_progress() -> void:
	var row := SaveSlot.new()
	add_child(row)
	var data := SaveData.new()
	for number in 12:
		data.complete_level(number + 1, 100.0)
		_collect_all(data, number + 1)
	data.add_data_core(13, 0)
	row.show_save(1, data)
	check_equal(row._total.text, "Gesamtfortschritt   ·   12 von 50 Leveln", "Text")
	check_equal(row._percent.text, "24,20 %", "Prozent")
	check_close(row._total_bar.value, 24.2, "Balken")
	row.show_save(1, null)
	check(not row._total.visible and not row._total_bar.visible, "Ein leerer Platz zeigt keinen Fortschritt")
	row.queue_free()


func test_slot_shows_finds() -> void:
	var row := SaveSlot.new()
	add_child(row)
	var data := SaveData.new()
	data.add_data_core(1, 0)
	data.add_data_core(12, 2)
	for index in 3:
		data.add_shard(2, index)
	row.show_save(1, data)
	var total := CampaignData.count_shards(GameSession.CAMPAIGN.get_all_levels())
	check_equal(row._finds.text, "Datenkerne (2 von 150)   ·   Kernsplitter (3 von %d)" % total, "Anzahl")
	row.show_save(1, null)
	check(not row._finds.visible, "Ein leerer Platz zeigt keine Funde")
	row.queue_free()


func test_slots_are_independent() -> void:
	check(SaveService.load_slot(1) == null, "Platz 1 ist anfangs leer")
	for slot in range(1, SaveService.SLOT_COUNT + 1):
		var data := SaveData.new()
		data.cores = slot * 10
		check_equal(SaveService.save_slot(slot, data), OK, "Platz %d speichern" % slot)
	for slot in range(1, SaveService.SLOT_COUNT + 1):
		check_equal(SaveService.load_slot(slot).cores, slot * 10, "Platz %d" % slot)
	check(SaveService.load_campaign() == null, "Der laufende Durchgang bleibt unberührt")


func test_slot_file_names() -> void:
	for slot in range(1, SaveService.SLOT_COUNT + 1):
		SaveService.save_slot(slot, SaveData.new())
	check_equal(Array(DirAccess.get_files_at(SaveService.directory)), ["savegame01.json", "savegame02.json",
			"savegame03.json", "savegame04.json", "savegame05.json"], "Jeder Platz ist eine eigene Datei")


func test_old_slot_files_are_renamed() -> void:
	var folder := SaveService.directory
	for cores: int in [10, 20]:
		var data := SaveData.new()
		data.cores = cores
		SaveService.save_slot(2, data)
		SaveService.save_slot(4, data)
	for pair: Array in [["savegame02", "slot_2"], ["savegame04", "slot_4"]]:
		for ending: String in [".json", ".backup.json"]:
			DirAccess.rename_absolute(folder.path_join(pair[0] + ending), folder.path_join(pair[1] + ending))
	var fresh := SaveData.new()
	fresh.cores = 99
	SaveService.save_slot(4, fresh)
	SaveService.rename_old_slots()
	check_equal(SaveService.load_slot(2).cores, 20, "Der alte Stand liegt auf demselben Platz")
	check(not FileAccess.file_exists(folder.path_join("slot_2.json")), "Unter dem alten Namen ist nichts mehr")
	DirAccess.remove_absolute(folder.path_join("savegame02.json"))
	check_equal(SaveService.load_slot(2).cores, 10, "Die Sicherung ist mitgekommen")
	check_equal(SaveService.load_slot(4).cores, 99, "Ein neuer Stand wird nicht ersetzt")
	check(FileAccess.file_exists(folder.path_join("slot_4.json")), "Der alte geht dabei nicht verloren")


func test_deleted_slot_stays_empty() -> void:
	for k in 2:
		SaveService.save_slot(4, SaveData.new())
		SaveService.save_slot(5, SaveData.new())
	check_equal(SaveService.delete_slot(4), OK, "Löschen")
	check(SaveService.load_slot(4) == null, "Auch die Sicherung ist weg")
	check(SaveService.load_slot(5) != null, "Andere Plätze bleiben")
	check_equal(SaveService.delete_slot(4), OK, "Ein leerer Platz stört nicht")


func test_deleting_own_slot_removes_campaign() -> void:
	GameSession.progress = SaveData.new()
	GameSession.save_to_slot(1)
	GameSession.save_to_slot(2)
	check_equal(SaveService.load_campaign().slot, 2, "Der Autospeicher kennt seinen Platz")
	GameSession.delete_slot(1)
	check(SaveService.load_campaign() != null and GameSession.progress != null, "Ein fremder Platz ändert nichts")
	GameSession.delete_slot(2)
	check(SaveService.load_campaign() == null and GameSession.progress == null, "Mit dem eigenen Platz verschwindet Fortsetzen")


func test_old_campaign_without_slot() -> void:
	var old := SaveData.new()
	old.slot = SaveData.from_dictionary({"version": 3}).slot
	check_equal(old.slot, -1, "Ältere Stände kennen keinen Platz")
	SaveService.save_campaign(old)
	SaveService.save_slot(1, old)
	SaveService.save_slot(2, old)
	check(not GameSession.is_campaign_in_slot(1), "Solange ein anderer Platz belegt ist, bleibt Fortsetzen")
	SaveService.delete_slot(2)
	check(GameSession.is_campaign_in_slot(1), "Der letzte Platz nimmt Fortsetzen mit")
	var fresh := SaveData.new()
	SaveService.save_campaign(fresh)
	check(not GameSession.is_campaign_in_slot(1), "Eine eigene, nie abgelegte Kampagne bleibt")


func test_continue_needs_its_slot() -> void:
	var folder := SaveService.directory
	# So sieht ein Rest aus der Zeit vor den Speicherplätzen aus.
	_write(MAIN, JSON.stringify({"version": 3, "last_played_level": 4, "cores": 10}))
	check(SaveService.load_campaign() != null, "Der Rest ist lesbar")
	check(not SaveService.has_save(), "Ohne Speicherplatz gibt es kein Fortsetzen")
	SaveService.save_slot(1, SaveData.new())
	check(not SaveService.has_save(), "Eine Datei von einem anderen PC belebt den Rest nicht wieder")
	GameSession.progress = SaveData.new()
	GameSession.save_to_slot(2)
	check(SaveService.has_save(), "Nach dem Speichern gibt es Fortsetzen")
	var path := folder.path_join(SaveService.get_slot_name(2) + ".json")
	FileAccess.open(path, FileAccess.WRITE).store_string("kaputt")
	check(SaveService.has_save(), "Ein beschädigter Platz nimmt Fortsetzen nicht mit")
	DirAccess.remove_absolute(path)
	check(not SaveService.has_save(), "Ohne den eigenen Platz verschwindet Fortsetzen")
	check(SaveService.load_campaign() != null, "Gelöscht wird dabei nichts")
	GameSession.progress = null


func test_old_campaign_moves_only_once() -> void:
	var folder := SaveService.directory
	var autosave := SaveService.get_autosave_directory()
	GameSession.progress = SaveData.new()
	for cores: int in [10, 20]:
		GameSession.progress.cores = cores
		GameSession.save_to_slot(1)
	GameSession.progress = null
	# So lagen die Dateien früher: alles in einem Ordner.
	for file: String in [MAIN, BACKUP]:
		DirAccess.rename_absolute(autosave.path_join(file), folder.path_join(file))
	check_equal(DirAccess.remove_absolute(autosave), OK, "Den neuen Ordner gibt es noch nicht")
	SaveService.move_old_campaign()
	check(SaveService.has_save() and SaveService.load_continue().cores == 20, "Fortsetzen übersteht den Umzug")
	check(FileAccess.file_exists(autosave.path_join(BACKUP)), "Die Sicherung zieht mit um")
	check(not FileAccess.file_exists(folder.path_join(MAIN)), "Im alten Ordner bleiben nur die Speicherplätze")
	# Ab jetzt kommt eine solche Datei von einem anderen PC.
	DirAccess.rename_absolute(autosave.path_join(MAIN), folder.path_join(MAIN))
	SaveService.delete_campaign()
	SaveService.move_old_campaign()
	check(not SaveService.has_save(), "Ein mitkopierter Durchgang bringt kein Fortsetzen")


func test_slot_remembers_level_without_checkpoint() -> void:
	GameSession.progress = SaveData.new()
	GameSession.progress.last_played_level = 7
	check_equal(GameSession.save_to_slot(2), OK, "Speichern")
	check_equal(GameSession.progress.checkpoint_level, 0, "Der laufende Stand bleibt unverändert")
	check_equal(SaveService.load_slot(2).checkpoint_level, 7, "Der Platz merkt sich das Level")
	check(not GameSession.load_from_slot(3), "Ein leerer Platz lädt nichts")
	GameSession.progress = null


func test_level_progress_needs_everything() -> void:
	var level := GameSession.CAMPAIGN.get_level(1)
	var data := SaveData.new()
	check_close(data.get_level_percent(level), 0.0, "Anfang")
	data.complete_level(1, 100.0)
	check_close(data.get_level_percent(level), 0.0, "Nur das Eingesammelte zählt")
	for index in LevelData.DATA_CORES:
		data.add_data_core(1, index)
		check_close(data.get_level_percent(level), 10.0 * (index + 1), "Jeder Datenkern zählt 10 %")
	for index in level.count_shards() - 1:
		data.add_shard(1, index)
		check_close(data.get_level_percent(level), 30.0 + floorf(7000.0 * (index + 1) / level.count_shards()) / 100.0, "Jeder Splitter zählt gleich viel")
	check_close(data.get_level_percent(level), 99.33, "Ein Splitter fehlt")
	data.add_shard(1, level.count_shards() - 1)
	check_close(data.get_level_percent(level), 100.0, "Alles eingesammelt")


func test_chapter_progress_in_percent() -> void:
	var data := SaveData.new()
	var chapters := GameSession.CAMPAIGN.chapters
	check_close(data.get_percent(chapters[0].levels), 0.0, "Anfang")
	for number in [1, 2, 3, 11]:
		_collect_all(data, number)
	check_close(data.get_percent(chapters[0].levels), 30.0, "Kapitel I")
	check_close(data.get_percent(chapters[1].levels), 10.0, "Kapitel II")
	check_close(data.get_percent(GameSession.CAMPAIGN.get_all_levels()), 8.0, "Insgesamt")
	for number in SaveData.LEVEL_COUNT:
		_collect_all(data, number + 1)
	check_equal(PercentRing.format(data.get_percent(GameSession.CAMPAIGN.get_all_levels())), "100,00 %", "Alles eingesammelt")


func _collect_all(data: SaveData, number: int) -> void:
	for index in LevelData.DATA_CORES:
		data.add_data_core(number, index)
	for index in GameSession.CAMPAIGN.get_level(number).count_shards():
		data.add_shard(number, index)


func test_invalid_content_is_rejected_or_clamped() -> void:
	check(SaveData.from_dictionary({}) == null, "Leere Daten")
	check(SaveData.from_dictionary({"version": SaveData.VERSION + 1}) == null, "Neuere Version")
	var data := SaveData.from_dictionary({"version": 3, "highest_unlocked_level": 999,
			"difficulty": "x", "best_times": {"77": 1, "3": 5}})
	check_equal(data.highest_unlocked_level, 50, "Begrenzung")
	check_equal(data.difficulty, SaveData.Difficulty.NORMAL, "Falscher Typ")
	check_equal(data.best_times.keys(), [3], "Unbekannte Level")


func _write(file: String, content: String) -> void:
	var folder := SaveService.get_autosave_directory() if file == MAIN else SaveService.directory
	DirAccess.make_dir_recursive_absolute(folder)
	FileAccess.open(folder.path_join(file), FileAccess.WRITE).store_string(content)

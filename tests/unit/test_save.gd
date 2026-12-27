extends TestCase

const MAIN := "campaign.json"
const BACKUP := "campaign.backup.json"


func before_each() -> void:
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))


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
	check_equal(SaveSlot.format_play_time(3599.0), "59 Min.", "Unter einer Stunde")
	check_equal(SaveSlot.format_play_time(45300.0), "12 Std. 35 Min.", "Mit Stunden")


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


func test_slots_are_independent() -> void:
	check(SaveService.load_slot(1) == null, "Platz 1 ist anfangs leer")
	for slot in range(1, SaveService.SLOT_COUNT + 1):
		var data := SaveData.new()
		data.cores = slot * 10
		check_equal(SaveService.save_slot(slot, data), OK, "Platz %d speichern" % slot)
	for slot in range(1, SaveService.SLOT_COUNT + 1):
		check_equal(SaveService.load_slot(slot).cores, slot * 10, "Platz %d" % slot)
	check(SaveService.load_campaign() == null, "Der laufende Durchgang bleibt unberührt")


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


func test_slot_remembers_level_without_checkpoint() -> void:
	GameSession.progress = SaveData.new()
	GameSession.progress.last_played_level = 7
	check_equal(GameSession.save_to_slot(2), OK, "Speichern")
	check_equal(GameSession.progress.checkpoint_level, 0, "Der laufende Stand bleibt unverändert")
	check_equal(SaveService.load_slot(2).checkpoint_level, 7, "Der Platz merkt sich das Level")
	check(not GameSession.load_from_slot(3), "Ein leerer Platz lädt nichts")
	GameSession.progress = null


func test_chapter_progress_in_percent() -> void:
	var data := SaveData.new()
	var chapters := GameSession.CAMPAIGN.chapters
	check_equal(ProgressMenu.get_percent(chapters[0].levels, data), 0, "Anfang")
	for number in [1, 2, 3, 11]:
		data.complete_level(number, 100.0)
	check_equal(ProgressMenu.get_percent(chapters[0].levels, data), 30, "Kapitel I")
	check_equal(ProgressMenu.get_percent(chapters[1].levels, data), 10, "Kapitel II")


func test_invalid_content_is_rejected_or_clamped() -> void:
	check(SaveData.from_dictionary({}) == null, "Leere Daten")
	check(SaveData.from_dictionary({"version": SaveData.VERSION + 1}) == null, "Neuere Version")
	var data := SaveData.from_dictionary({"version": 3, "highest_unlocked_level": 999,
			"difficulty": "x", "best_times": {"77": 1, "3": 5}})
	check_equal(data.highest_unlocked_level, 50, "Begrenzung")
	check_equal(data.difficulty, SaveData.Difficulty.NORMAL, "Falscher Typ")
	check_equal(data.best_times.keys(), [3], "Unbekannte Level")


func _write(file: String, content: String) -> void:
	FileAccess.open(SaveService.directory.path_join(file), FileAccess.WRITE).store_string(content)

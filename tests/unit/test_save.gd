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
	data.complete_level(14, 100.0, 21)
	check_equal(data.last_played_level, 21, "Ein genanntes Level wird frei")
	data.complete_level(50, 100.0)
	check_equal(data.highest_unlocked_level, 50, "Kein Level 51")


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

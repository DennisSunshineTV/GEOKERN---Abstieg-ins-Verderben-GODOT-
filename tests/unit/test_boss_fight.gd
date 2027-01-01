extends TestCase
## Einzelne Bosskämpfe: Freischaltung, Bestzeiten und Schutz der Kampagne.

const EASY := SaveData.Difficulty.EASY
const HARD := SaveData.Difficulty.HARD


func before_each() -> void:
	GameSession._end_boss_fight()
	GameSession.progress = null
	GameSession.is_unsaved = false
	GameSession.best_times = BestTimes.new()
	GameSession.boss_times = BestTimes.new()
	Settings.set_value(Settings.ADMIN_MODE, false)
	for file in DirAccess.get_files_at(SaveService.directory):
		DirAccess.remove_absolute(SaveService.directory.path_join(file))
	SaveService.delete_campaign()


func after_each() -> void:
	before_each()


func test_names_match_bosses() -> void:
	check_equal(BossNames.ENTRIES.size(), SaveData.LEVEL_COUNT, "Anzahl")
	for file in ResourceLoader.list_directory("res://src/bosses/types"):
		if not file.begins_with("boss_") or file.get_extension() != "gd":
			continue
		var number := file.get_slice("_", 1).to_int()
		var source := FileAccess.get_file_as_string("res://src/bosses/types/" + file)
		check(source.contains("display_name = \"%s\"" % BossNames.get_title(number)), "Name von Boss %d" % number)
		check(source.contains("epithet = \"%s\"" % BossNames.get_epithet(number)), "Beiname von Boss %d" % number)
		check(ResourceLoader.exists(BossNames.PICTURE % number), "Bild von Boss %d" % number)
		check(BossNames.get_description(number).length() > 100, "Beschreibung von Boss %d" % number)
		check(BossNames.get_weakness(number).length() > 5, "Schwachstelle von Boss %d" % number)


func test_unlocks_per_difficulty() -> void:
	check(not GameSession.is_boss_unlocked(1, HARD), "Anfangs gesperrt")
	GameSession.best_times.add(HARD, 1, 200.0)
	check(GameSession.is_boss_unlocked(1, HARD), "Auf Schwer geschafft")
	check(not GameSession.is_boss_unlocked(1, EASY), "Leicht bleibt gesperrt")
	check(not GameSession.is_boss_unlocked(2, HARD), "Der nächste Boss bleibt gesperrt")
	Settings.set_value(Settings.ADMIN_MODE, true)
	check(GameSession.is_boss_unlocked(30, EASY), "Der Admin-Modus öffnet alle")


func test_campaign_stays_untouched() -> void:
	var campaign := SaveData.new()
	campaign.difficulty = EASY
	campaign.cores = 40
	campaign.upgrades[&"armor"] = 2
	campaign.set_checkpoint(3, 1)
	GameSession.progress = campaign
	GameSession.save()
	# Der Zustand, den start_boss_fight() herstellt, ohne die Szene zu wechseln.
	GameSession._enter_boss_fight(1, HARD)
	check_equal(GameSession.progress.difficulty, HARD, "Gewählter Schwierigkeitsgrad")
	check_equal(GameSession.progress.upgrades.get(&"armor", 0), 2, "Verbesserungen gelten auch hier")
	GameSession.progress.cores = 999
	GameSession.save()
	check(GameSession.complete_boss_fight(80.0), "Die erste Zeit ist eine Bestzeit")
	GameSession._enter_boss_fight(1, HARD)
	check(not GameSession.complete_boss_fight(90.0), "Langsamer zählt nicht")
	GameSession._end_boss_fight()
	check(GameSession.progress == campaign, "Die Kampagne geht weiter")
	check_equal(campaign.checkpoint_level, 3, "Rücksetzpunkt")
	check(not campaign.is_level_completed(1), "Der Bosskampf schafft kein Level")
	check_equal(SaveService.load_campaign().cores, 40, "Der Spielstand auf der Platte bleibt")


func test_boss_times_are_separate() -> void:
	GameSession._enter_boss_fight(4, HARD)
	GameSession.complete_boss_fight(83.46)
	var stored := SaveService.load_boss_times()
	check_close(stored.get_time(HARD, 4), 83.46, "Gespeicherte Zeit")
	check_equal(stored.get_time(EASY, 4), -1.0, "Je Schwierigkeitsgrad getrennt")
	check_equal(SaveService.load_best_times().get_time(HARD, 4), -1.0, "Levelzeiten bleiben unberührt")
	check_equal(BestTimes.format(83.46), "1:23,460", "Anzeige mit Tausendsteln")
	check_equal(BestTimes.format(0.0), "0:00,000", "Beginn der Uhr")
	check_equal(BestTimes.format(-1.0), "–", "Noch keine Zeit")

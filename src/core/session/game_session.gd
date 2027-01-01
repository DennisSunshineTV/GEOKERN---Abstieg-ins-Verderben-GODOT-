extends Node
## Autoload "GameSession": der laufende Durchgang, vom Kampagnenstart bis zum Levelende.

## In der Werkstatt wurde etwas gekauft.
signal upgrade_bought

const CAMPAIGN: CampaignData = preload("res://src/campaign/campaign.tres")
const MAIN_MENU := "res://src/ui/main_menu/main_menu.tscn"
const SANDBOX := "res://src/levels/sandbox/sandbox.tscn"

## Null, solange weder eine Kampagne gestartet noch geladen wurde.
var progress: SaveData
## Gilt für alle Durchgänge zusammen, auch für nie gespeicherte.
var best_times := BestTimes.new()
## Bestzeiten der einzelnen Bosskämpfe.
var boss_times := BestTimes.new()
## 0 = Testgelände, sonst Levelnummer.
var current_level := 0
var level_time := 0.0
## So oft wurde die Figur in diesem Durchgang des Levels besiegt. Ein Neustart beginnt bei 0.
var level_deaths := 0
## Nach dem Sieg über den Boss steht die Levelzeit, die Spielzeit der Kampagne läuft weiter.
var _is_level_done := false
## True, solange eine Kampagne läuft, die noch nie von Hand gespeichert wurde. So lange
## ruht das automatische Speichern, und ein bisheriger Spielstand bleibt unberührt.
var is_unsaved := false
## True, solange ein einzelner Bosskampf läuft. [member progress] ist dann eine Kopie mit
## dem gewählten Schwierigkeitsgrad, die Kampagne selbst bleibt unberührt.
var is_boss_fight := false
## Nach einem Bosskampf öffnet das Hauptmenü die Bossauswahl bei diesem Level. 0 = nicht.
var returning_boss := 0

var _start_index := -1
## Der Durchgang, der während eines Bosskampfs wartet.
var _campaign: SaveData


func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	set_process(false)
	progress = SaveService.load_continue()
	best_times = SaveService.load_best_times()
	boss_times = SaveService.load_boss_times()


func _process(delta: float) -> void:
	if not _is_level_done:
		level_time += delta
	# Laufend, damit auch abgebrochene Versuche und Speichern mitten im Level zählen.
	if progress and current_level > 0:
		progress.play_time_seconds += delta


func start_new_campaign(difficulty: SaveData.Difficulty) -> void:
	_end_boss_fight()
	progress = SaveData.new()
	progress.difficulty = difficulty
	is_unsaved = true
	play_level(1)


func continue_campaign() -> void:
	if progress == null:
		return
	if progress.checkpoint_level > 0:
		_start_index = progress.checkpoint_index
		play_level(progress.checkpoint_level, true)
	else:
		play_level(progress.last_played_level)


## Rücksetzpunkt für das startende Level. Gilt nur einmal.
func take_start_index() -> int:
	var index := _start_index
	_start_index = -1
	return index


## Merkt sich die Levelzeit zum Rücksetzpunkt. Ohne ihn beginnt das Level von vorn, die Zeit auch.
func _keep_time() -> void:
	if progress and is_processing() and not is_boss_fight and current_level > 0 \
			and progress.checkpoint_level == current_level and progress.checkpoint_index >= 0:
		progress.checkpoint_time = level_time
		progress.checkpoint_deaths = level_deaths


## Automatisches Speichern.
func save() -> void:
	_keep_time()
	if progress and not is_unsaved and not is_boss_fight:
		SaveService.save_campaign(progress)


## Legt den Fortschritt auf einen Speicherplatz. Geladen wird am letzten Rücksetzpunkt,
## ohne Rücksetzpunkt am Anfang des Levels. Eine neue Kampagne löst damit die bisherige
## unter "Fortsetzen" ab und speichert ab jetzt automatisch.
func save_to_slot(slot: int) -> Error:
	if progress == null:
		return ERR_UNAVAILABLE
	_keep_time()
	var had_checkpoint := progress.checkpoint_level > 0
	if not had_checkpoint:
		progress.set_checkpoint(progress.last_played_level, -1)
	# Vorher sichern: Der überschriebene Stand könnte die einzige Quelle seiner Zeiten sein.
	SaveService.save_best_times(best_times)
	var error := SaveService.save_slot(slot, progress)
	if not had_checkpoint:
		progress.clear_checkpoint()
	if error == OK:
		progress.slot = slot
		is_unsaved = false
		save()
	return error


## True, wenn der Stand unter "Fortsetzen" zu diesem Platz gehört und mit ihm verschwindet.
## Bei älteren Ständen ohne diese Angabe gilt das für den letzten belegten Platz.
func is_campaign_in_slot(slot: int) -> bool:
	var campaign := SaveService.load_continue()
	if campaign == null:
		return false
	if campaign.slot >= 0:
		return campaign.slot == slot
	for other in range(1, SaveService.SLOT_COUNT + 1):
		if other != slot and SaveService.load_slot(other):
			return false
	return true


## Löscht den Platz und den Stand unter "Fortsetzen", falls er dazugehört. Ein laufendes
## Level geht weiter, gilt danach aber als nicht gespeichert.
func delete_slot(slot: int) -> Error:
	var has_campaign := is_campaign_in_slot(slot)
	SaveService.save_best_times(best_times)
	var error := SaveService.delete_slot(slot)
	if error != OK or not has_campaign:
		return error
	error = SaveService.delete_campaign()
	if error == OK:
		if get_tree().current_scene is Level and current_level > 0:
			is_unsaved = true
			progress.slot = 0
		else:
			progress = null
	return error


## Ersetzt den laufenden Durchgang und spielt sofort weiter. Liefert false, wenn der Platz
## leer oder unlesbar ist.
func load_from_slot(slot: int) -> bool:
	if not _take_slot(slot):
		return false
	if progress.checkpoint_index < 0 and progress.checkpoint_level > 0:
		play_level(progress.checkpoint_level)
	else:
		continue_campaign()
	return true


## Wie [method load_from_slot], führt aber ins Hauptmenü. Der geladene Stand liegt dort unter
## "Fortsetzen".
func load_slot_to_menu(slot: int) -> bool:
	if not _take_slot(slot):
		return false
	# Ohne Rücksetzpunkt geht es am Anfang des Levels weiter.
	if progress.checkpoint_level > 0 and progress.checkpoint_index < 0:
		progress.last_played_level = progress.checkpoint_level
		progress.clear_checkpoint()
	save()
	return_to_menu()
	return true


func _take_slot(slot: int) -> bool:
	var data := SaveService.load_slot(slot)
	if data == null:
		return false
	# Die Spielzeit des bisherigen Durchgangs zählt nicht für den geladenen.
	set_process(false)
	_end_boss_fight()
	progress = data
	progress.slot = slot
	# Ein Stand von einem anderen PC bringt seine Bestzeiten mit.
	best_times.merge(data)
	is_unsaved = false
	return true


## Admin-Modus aus dem Hauptmenü: Zum Testen sind alle Level wählbar. Im exportierten
## Spiel (Release) hat er keine Wirkung.
func is_admin() -> bool:
	return OS.is_debug_build() and Settings.get_bool(Settings.ADMIN_MODE)


## Wählbar sind geschaffte Level und das nächste, im Admin-Modus alle.
func is_level_unlocked(number: int) -> bool:
	return is_admin() or progress != null and progress.is_level_unlocked(number)


## Startet ein Level. Noch nicht gebaute Level führen ins Testgelände.
func play_level(number: int, resume := false) -> void:
	_end_boss_fight()
	# Ladezeit ist keine Spielzeit.
	set_process(false)
	if not resume:
		_start_index = -1
		if progress:
			progress.clear_checkpoint()
	var level := CAMPAIGN.get_level(number)
	if not level.is_built():
		play_sandbox()
		return
	if progress == null:
		progress = SaveData.new()
		is_unsaved = true
	progress.last_played_level = number
	save()
	current_level = number
	SceneRouter.go_to(level.scene_path, level.get_display_name(), level.get_preview())


func play_sandbox() -> void:
	_end_boss_fight()
	set_process(false)
	current_level = 0
	SceneRouter.go_to(SANDBOX, "Testgelände")


func restart_level() -> void:
	if current_level == 0:
		play_sandbox()
	elif is_boss_fight:
		start_boss_fight(current_level, progress.difficulty)
	else:
		play_level(current_level)


## Einen Boss gibt es einzeln, sobald sein Level auf demselben Schwierigkeitsgrad geschafft
## ist, egal in welchem Durchgang. Im Admin-Modus sind alle frei.
func is_boss_unlocked(number: int, difficulty: SaveData.Difficulty) -> bool:
	return CAMPAIGN.get_level(number).is_built() \
			and (is_admin() or best_times.get_time(difficulty, number) >= 0.0)


## Startet nur den Bosskampf eines Levels, mit den Waffen und Verbesserungen der Kampagne.
func start_boss_fight(number: int, difficulty: SaveData.Difficulty) -> void:
	_enter_boss_fight(number, difficulty)
	SceneRouter.go_to(CAMPAIGN.get_level(number).scene_path, "Bosskampf: " + BossNames.get_title(number),
			BossNames.get_picture(number))


func _enter_boss_fight(number: int, difficulty: SaveData.Difficulty) -> void:
	set_process(false)
	if not is_boss_fight:
		_campaign = progress
	progress = SaveData.from_dictionary(_campaign.to_dictionary()) if _campaign else SaveData.new()
	progress.difficulty = difficulty
	progress.clear_checkpoint()
	is_boss_fight = true
	_start_index = -1
	current_level = number


## Trägt die Zeit in die Bestenliste ein. Liefert true bei einer neuen Bestzeit.
func complete_boss_fight(seconds: float) -> bool:
	set_process(false)
	var best := boss_times.get_time(progress.difficulty, current_level)
	boss_times.add(progress.difficulty, current_level, seconds)
	SaveService.save_boss_times(boss_times)
	return best < 0.0 or seconds < best


## Gibt der Kampagne ihren Durchgang zurück.
func _end_boss_fight() -> void:
	if is_boss_fight:
		is_boss_fight = false
		progress = _campaign
		_campaign = null


## Wird von [Level] aufgerufen, sobald die Szene spielbereit ist. Mit [param is_resumed] läuft
## die Uhr dort weiter, wo gespeichert wurde.
func begin_level(is_resumed := false) -> void:
	level_time = progress.checkpoint_time if is_resumed and progress and not is_boss_fight else 0.0
	level_deaths = progress.checkpoint_deaths if is_resumed and progress and not is_boss_fight else 0
	_is_level_done = false
	set_process(true)


## Zählt eine Niederlage und speichert sie, damit auch ein Neuladen sie nicht löscht.
func count_death() -> void:
	level_deaths += 1
	save()


## Hält die Levelzeit an, bis das nächste Level beginnt.
func stop_clock() -> void:
	_is_level_done = true


## Bis zu diesem Level sind Waffen freigeschaltet.
func get_weapon_level() -> int:
	var highest := progress.highest_unlocked_level if progress else 1
	return maxi(maxi(highest, current_level), 1)


## Liefert true bei einer neuen Bestzeit.
func complete_level() -> bool:
	set_process(false)
	if current_level == 0 or progress == null:
		return false
	var best := best_times.get_time(progress.difficulty, current_level)
	progress.complete_level(current_level, level_time, CAMPAIGN.get_next_built(current_level))
	best_times.add(progress.difficulty, current_level, level_time)
	SaveService.save_best_times(best_times)
	save()
	_start_index = -1
	return best < 0.0 or level_time < best


## Eine nicht gespeicherte Kampagne endet hier, der bisherige Spielstand gilt wieder.
func return_to_menu() -> void:
	_keep_time()
	set_process(false)
	returning_boss = current_level if is_boss_fight else 0
	_end_boss_fight()
	if is_unsaved:
		is_unsaved = false
		progress = SaveService.load_continue()
	SceneRouter.go_to(MAIN_MENU)

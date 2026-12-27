extends Node
## Autoload "GameSession": der laufende Durchgang, vom Kampagnenstart bis zum Levelende.

const CAMPAIGN: CampaignData = preload("res://src/campaign/campaign.tres")
const MAIN_MENU := "res://src/ui/main_menu/main_menu.tscn"
const SANDBOX := "res://src/levels/sandbox/sandbox.tscn"

## Null, solange weder eine Kampagne gestartet noch geladen wurde.
var progress: SaveData
## 0 = Testgelände, sonst Levelnummer.
var current_level := 0
var level_time := 0.0
## True, solange eine Kampagne läuft, die noch nie von Hand gespeichert wurde. So lange
## ruht das automatische Speichern, und ein bisheriger Spielstand bleibt unberührt.
var is_unsaved := false

var _start_index := -1


func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	set_process(false)
	progress = SaveService.load_campaign()


func _process(delta: float) -> void:
	level_time += delta
	# Laufend, damit auch abgebrochene Versuche und Speichern mitten im Level zählen.
	if progress and current_level > 0:
		progress.play_time_seconds += delta


func start_new_campaign(difficulty: SaveData.Difficulty) -> void:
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


## Automatisches Speichern.
func save() -> void:
	if progress and not is_unsaved:
		SaveService.save_campaign(progress)


## Legt den Fortschritt auf einen Speicherplatz. Geladen wird am letzten Rücksetzpunkt,
## ohne Rücksetzpunkt am Anfang des Levels. Eine neue Kampagne löst damit die bisherige
## unter "Fortsetzen" ab und speichert ab jetzt automatisch.
func save_to_slot(slot: int) -> Error:
	if progress == null:
		return ERR_UNAVAILABLE
	var had_checkpoint := progress.checkpoint_level > 0
	if not had_checkpoint:
		progress.set_checkpoint(progress.last_played_level, -1)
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
	var campaign := SaveService.load_campaign()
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


## Ersetzt den laufenden Durchgang. Liefert false, wenn der Platz leer oder unlesbar ist.
func load_from_slot(slot: int) -> bool:
	var data := SaveService.load_slot(slot)
	if data == null:
		return false
	progress = data
	progress.slot = slot
	is_unsaved = false
	if progress.checkpoint_index < 0 and progress.checkpoint_level > 0:
		play_level(progress.checkpoint_level)
	else:
		continue_campaign()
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
	set_process(false)
	current_level = 0
	SceneRouter.go_to(SANDBOX, "Testgelände")


func restart_level() -> void:
	if current_level == 0:
		play_sandbox()
	else:
		play_level(current_level)


## Wird von [Level] aufgerufen, sobald die Szene spielbereit ist.
func begin_level() -> void:
	level_time = 0.0
	set_process(true)


## Bis zu diesem Level sind Waffen freigeschaltet.
func get_weapon_level() -> int:
	var highest := progress.highest_unlocked_level if progress else 1
	return maxi(maxi(highest, current_level), 1)


func complete_level() -> void:
	set_process(false)
	if current_level == 0 or progress == null:
		return
	progress.complete_level(current_level, level_time, CAMPAIGN.get_next_built(current_level))
	save()
	_start_index = -1


## Eine nicht gespeicherte Kampagne endet hier, der bisherige Spielstand gilt wieder.
func return_to_menu() -> void:
	set_process(false)
	if is_unsaved:
		is_unsaved = false
		progress = SaveService.load_campaign()
	SceneRouter.go_to(MAIN_MENU)

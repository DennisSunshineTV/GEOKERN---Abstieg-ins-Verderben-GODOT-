extends Node
## Autoload "GameSession": der laufende Durchgang, vom Kampagnenstart bis zum Levelende.

const CAMPAIGN: CampaignData = preload("res://src/campaign/campaign.tres")
const MAIN_MENU := "res://src/ui/main_menu/main_menu.tscn"
const SANDBOX := "res://src/levels/sandbox/sandbox.tscn"
## Zum Testen sind alle Level wählbar. Der Spielstand bleibt davon unberührt, und im
## exportierten Spiel (Release) hat der Schalter keine Wirkung.
const UNLOCK_ALL_LEVELS := true

## Null, solange weder eine Kampagne gestartet noch geladen wurde.
var progress: SaveData
## 0 = Testgelände, sonst Levelnummer.
var current_level := 0
var level_time := 0.0

var _start_index := -1


func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	set_process(false)
	progress = SaveService.load_campaign()


func _process(delta: float) -> void:
	level_time += delta


func start_new_campaign(difficulty: SaveData.Difficulty) -> void:
	progress = SaveData.new()
	progress.difficulty = difficulty
	SaveService.save_campaign(progress)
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


func save() -> void:
	if progress:
		SaveService.save_campaign(progress)


func is_level_unlocked(number: int) -> bool:
	if progress == null or number < 1 or number > SaveData.LEVEL_COUNT:
		return false
	return (UNLOCK_ALL_LEVELS and OS.is_debug_build()) or progress.is_level_unlocked(number)


## Startet ein freigeschaltetes Level. Noch nicht gebaute Level führen ins Testgelände.
func play_level(number: int, resume := false) -> void:
	if not resume:
		_start_index = -1
		if progress:
			progress.clear_checkpoint()
	if not is_level_unlocked(number):
		push_warning("Level %d ist nicht freigeschaltet." % number)
		return
	var level := CAMPAIGN.get_level(number)
	if not level.is_built():
		play_sandbox()
		return
	progress.last_played_level = number
	SaveService.save_campaign(progress)
	current_level = number
	SceneRouter.go_to(level.scene_path, level.get_display_name(), level.get_preview())


func play_sandbox() -> void:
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
	progress.play_time_seconds += level_time
	progress.complete_level(current_level, level_time, CAMPAIGN.get_next_built(current_level))
	SaveService.save_campaign(progress)
	_start_index = -1


func return_to_menu() -> void:
	set_process(false)
	SceneRouter.go_to(MAIN_MENU)

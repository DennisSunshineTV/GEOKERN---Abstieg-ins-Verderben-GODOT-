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
	if progress:
		play_level(progress.last_played_level)


## Startet ein freigeschaltetes Level. Noch nicht gebaute Level führen ins Testgelände.
func play_level(number: int) -> void:
	if progress == null or not progress.is_level_unlocked(number):
		push_warning("Level %d ist nicht freigeschaltet." % number)
		return
	var level := CAMPAIGN.get_level(number)
	if not level.is_built():
		play_sandbox()
		return
	progress.last_played_level = number
	SaveService.save_campaign(progress)
	current_level = number
	SceneRouter.go_to(level.scene_path, level.get_display_name())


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


func complete_level() -> void:
	set_process(false)
	if current_level == 0 or progress == null:
		return
	progress.play_time_seconds += level_time
	progress.complete_level(current_level, level_time)
	SaveService.save_campaign(progress)


func return_to_menu() -> void:
	set_process(false)
	SceneRouter.go_to(MAIN_MENU)

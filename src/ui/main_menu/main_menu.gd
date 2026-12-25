extends Control
## Hauptmenü mit Seiten für Schwierigkeitsgrad, Kapitelwahl und Einstellungen.

var _page: Control
var _chapter_index := 0
var _overlay: Control

@onready var _background: ColorRect = %Background
@onready var _main_page: Control = %MainPage
@onready var _difficulty_page: Control = %DifficultyPage
@onready var _chapter_page: Control = %ChapterPage
@onready var _settings_page: SettingsMenu = %SettingsPage
@onready var _continue: Button = %Continue
@onready var _new_campaign: Button = %NewCampaign
@onready var _chapters_button: Button = %Chapters
@onready var _normal: Button = %Normal
@onready var _chapter_list: VBoxContainer = %ChapterList
@onready var _level_list: VBoxContainer = %LevelList
@onready var _region: Label = %Region


func _ready() -> void:
	GameInput.gameplay_active = false
	Sound.play_music(&"menu")
	Sound.play_ambience(-1)
	resized.connect(_update_background_size)
	_update_background_size()
	var has_progress := GameSession.progress != null
	_continue.visible = has_progress
	%WorkshopButton.visible = has_progress
	%ArchiveButton.visible = has_progress
	_chapters_button.visible = has_progress
	%OverwriteWarning.visible = has_progress
	%Sandbox.visible = OS.is_debug_build()

	_continue.pressed.connect(GameSession.continue_campaign)
	_new_campaign.pressed.connect(_show_page.bind(_difficulty_page))
	_chapters_button.pressed.connect(_show_page.bind(_chapter_page))
	%SettingsButton.pressed.connect(_show_page.bind(_settings_page))
	%WorkshopButton.pressed.connect(_open_overlay.bind(WorkshopMenu, %WorkshopButton))
	%ArchiveButton.pressed.connect(_open_overlay.bind(ArchiveMenu, %ArchiveButton))
	%Sandbox.pressed.connect(GameSession.play_sandbox)
	%Quit.pressed.connect(get_tree().quit)
	%Easy.pressed.connect(GameSession.start_new_campaign.bind(SaveData.Difficulty.EASY))
	_normal.pressed.connect(GameSession.start_new_campaign.bind(SaveData.Difficulty.NORMAL))
	%Hard.pressed.connect(GameSession.start_new_campaign.bind(SaveData.Difficulty.HARD))
	_settings_page.closed.connect(_show_page.bind(_main_page))
	if has_progress:
		_build_chapter_list()
		var progress := GameSession.progress
		var next := progress.checkpoint_level if progress.checkpoint_level > 0 else progress.last_played_level
		_continue.text = "Fortsetzen: Level %d" % next
	_show_page(_main_page)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and _page != _main_page and _overlay == null:
		get_viewport().set_input_as_handled()
		_show_page(_main_page)


## Werkstatt oder Archiv liegen über der Hauptseite.
func _open_overlay(type: GDScript, source: Button) -> void:
	_main_page.hide()
	_overlay = type.new()
	%Pages.add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	_overlay.position.y = -40.0
	_overlay.connect(&"closed", func() -> void:
		_overlay.queue_free()
		_overlay = null
		_main_page.show()
		source.grab_focus())
	_overlay.call(&"focus_first")


func _show_page(page: Control) -> void:
	var previous := _page
	_page = page
	for candidate: Control in [_main_page, _difficulty_page, _chapter_page, _settings_page]:
		candidate.visible = candidate == page
	match page:
		_main_page:
			_highlight_layer(0)
			_get_main_focus(previous).grab_focus()
		_difficulty_page:
			_normal.grab_focus()
		_chapter_page:
			(_chapter_list.get_child(_chapter_index) as Button).grab_focus()
			_select_chapter(_chapter_index)
		_settings_page:
			_settings_page.focus_first()


## Beim Zurückgehen landet der Fokus auf dem Punkt, von dem man kam.
func _get_main_focus(previous: Control) -> Button:
	match previous:
		_difficulty_page:
			return _new_campaign
		_chapter_page:
			return _chapters_button
		_settings_page:
			return %SettingsButton
	return _continue if _continue.visible else _new_campaign


func _build_chapter_list() -> void:
	var chapters := GameSession.CAMPAIGN.chapters
	_chapter_index = GameSession.CAMPAIGN.get_chapter_index(
			GameSession.progress.last_played_level)
	for index in chapters.size():
		var button := Button.new()
		button.text = "%s  –  %s" % [chapters[index].numeral, chapters[index].title]
		button.focus_entered.connect(_select_chapter.bind(index))
		button.pressed.connect(_focus_first_level)
		_chapter_list.add_child(button)


func _select_chapter(index: int) -> void:
	_chapter_index = index
	var chapter := GameSession.CAMPAIGN.chapters[index]
	_region.text = chapter.region
	_highlight_layer(index + 1)
	for child in _level_list.get_children():
		_level_list.remove_child(child)
		child.queue_free()
	for level in chapter.levels:
		_level_list.add_child(_create_level_button(level))


func _create_level_button(level: LevelData) -> Button:
	var button := Button.new()
	var suffix := ""
	if not GameSession.is_level_unlocked(level.number):
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
	elif not level.is_built():
		suffix = "  (Test)"
	elif GameSession.progress.is_level_completed(level.number):
		var seconds := int(GameSession.progress.best_times[level.number])
		suffix = "   %d:%02d   %d/3" % [seconds / 60, seconds % 60, GameSession.progress.count_data_cores(level.number)]
	button.text = level.get_display_name() + suffix
	button.pressed.connect(GameSession.play_level.bind(level.number))
	return button


func _focus_first_level() -> void:
	for button: Button in _level_list.get_children():
		if not button.disabled:
			button.grab_focus()
			return


func _highlight_layer(layer: int) -> void:
	(_background.material as ShaderMaterial).set_shader_parameter(&"highlight", float(layer))


func _update_background_size() -> void:
	(_background.material as ShaderMaterial).set_shader_parameter(&"rect_size", size)

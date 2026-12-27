class_name MainMenu
extends Control
## Hauptmenü. Im Hintergrund läuft die [MenuStage], jede Seite hat dort ihre eigene
## Kameraeinstellung. Unterseiten dunkeln das Bild ab und blenden den Schriftzug aus.

const PAGE_TIME := 0.22
const ENTRY_DELAY := 0.035
const LOGO_TIME := 1.1
## Abdunklung der Unterseiten je Kameraeinstellung. In der Werkstatt bleibt Taven sichtbar.
const DIM: Dictionary[StringName, float] = {&"mission": 1.0, &"workshop": 0.3}
const DIFFICULTIES: Dictionary[StringName, Array] = {
	&"Easy": [SaveData.Difficulty.EASY, "Gegner und Schaden im Gleichgewicht, Heilung liegt reichlich bereit. Für alle, denen die Geschichte wichtig ist."],
	&"Normal": [SaveData.Difficulty.NORMAL, "Treffer schmerzen anderthalbmal so stark, Gegner und Bosse halten mehr aus, Heilung ist knapper. So ist GEOKERN gedacht."],
	&"Hard": [SaveData.Difficulty.HARD, "Treffer schmerzen doppelt so stark, mehr Gegner greifen zugleich an, Bosse halten doppelt so lange durch. Heilung ist selten."],
}

const SAVE_NOTE_NEW := "Speichere im Pausenmenü. Ohne Speichern geht die Kampagne beim Verlassen verloren."
const SAVE_NOTE_OLD := "Dein bisheriger Spielstand bleibt erhalten, bis du die neue Kampagne im Spiel selbst speicherst."

var _page: Control
var _overlay: Control
var _motion: Tween

@onready var _stage: MenuStage = %Stage
@onready var _pages: Control = %Pages
@onready var _main_page: Control = %MainPage
@onready var _difficulty_page: Control = %DifficultyPage
@onready var _chapter_page: ChapterPage = %ChapterPage
@onready var _boss_page: BossPage = %BossPage
@onready var _settings_page: SettingsMenu = %SettingsPage
@onready var _continue: MissionCard = %Continue
@onready var _new_campaign: Button = %NewCampaign
@onready var _chapters_button: Button = %Chapters
## Von welchem Punkt eine Seite geöffnet wurde. Dorthin kehrt die Auswahl zurück.
@onready var _source: Button = _new_campaign


func _ready() -> void:
	GameInput.gameplay_active = false
	Sound.play_music(&"menu")
	Sound.play_ambience(-1)
	_show_progress()
	%Sandbox.visible = OS.is_debug_build()
	%AdminMode.visible = OS.is_debug_build()
	_show_admin_mode()

	_continue.pressed.connect(GameSession.continue_campaign)
	_new_campaign.pressed.connect(_open_page.bind(_difficulty_page, _new_campaign))
	%BossFight.pressed.connect(_open_page.bind(_boss_page, %BossFight))
	_chapters_button.pressed.connect(_open_page.bind(_chapter_page, _chapters_button))
	%SettingsButton.pressed.connect(_open_page.bind(_settings_page, %SettingsButton))
	%LoadButton.pressed.connect(func() -> void: _open_overlay(SaveMenu.new(SaveMenu.Mode.LOAD), %LoadButton))
	%WorkshopButton.pressed.connect(func() -> void: _open_overlay(WorkshopMenu.new(), %WorkshopButton))
	%ArchiveButton.pressed.connect(func() -> void: _open_overlay(ArchiveMenu.new(), %ArchiveButton))
	%Sandbox.pressed.connect(GameSession.play_sandbox)
	%AdminMode.pressed.connect(func() -> void:
		Settings.set_value(Settings.ADMIN_MODE, not Settings.get_bool(Settings.ADMIN_MODE))
		_show_admin_mode())
	%Quit.pressed.connect(get_tree().quit)
	for id in DIFFICULTIES:
		var button := get_node("%" + id) as Button
		button.pressed.connect(GameSession.start_new_campaign.bind(DIFFICULTIES[id][0]))
		button.focus_entered.connect(%DifficultyText.set_text.bind(DIFFICULTIES[id][1]))
	_settings_page.closed.connect(func() -> void:
		# "Standardwerte" setzt auch den Admin-Modus zurück.
		_show_admin_mode()
		_show_page(_main_page))
	if GameSession.progress:
		_source = _continue
	if GameSession.returning_boss > 0:
		_open_page(_boss_page, %BossFight)
	else:
		_show_page(_main_page)
	_play_intro()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and _page != _main_page and _overlay == null:
		get_viewport().set_input_as_handled()
		_show_page(_main_page)


## Zeigt den Spielstand. Ohne Spielstand bleiben nur die Punkte, die etwas bewirken.
func _show_progress() -> void:
	var progress := GameSession.progress
	%LoadButton.visible = SaveService.has_slots()
	for node: Control in [_continue, _chapters_button, %WorkshopButton, %ArchiveButton, %Status]:
		node.visible = progress != null
	%SaveNote.text = SAVE_NOTE_NEW if progress == null else SAVE_NOTE_OLD
	if progress == null:
		return
	var is_resumed := progress.checkpoint_level > 0
	var number := progress.checkpoint_level if is_resumed else progress.last_played_level
	var campaign := GameSession.CAMPAIGN
	_continue.show_level(campaign.get_level(number), campaign.chapters[maxi(campaign.get_chapter_index(number), 0)],
			progress.best_times.size(), is_resumed)
	%LevelsDone.show_value(str(progress.best_times.size()), str(SaveData.LEVEL_COUNT))
	%DataCores.show_value(str(progress.count_data_cores()), str(SaveData.LEVEL_COUNT * LevelData.DATA_CORES))
	%Cores.show_value(str(progress.cores))
	%Difficulty.show_value(progress.get_difficulty_name())
	%Difficulty.color_value(UiPalette.DIFFICULTY[progress.difficulty])


## Im Admin-Modus ist die Kapitelwahl auch ohne Spielstand offen.
func _show_admin_mode() -> void:
	(%AdminMode as MenuEntry).detail = "AN" if Settings.get_bool(Settings.ADMIN_MODE) else "AUS"
	_chapters_button.visible = GameSession.progress != null or GameSession.is_admin()
	%Shards.visible = GameSession.is_admin()
	if GameSession.is_admin() and GameSession.progress:
		var found := 0
		var total := 0
		for chapter in GameSession.CAMPAIGN.chapters:
			for level in chapter.levels:
				found += GameSession.progress.count_shards(level.number)
				total += level.count_shards()
		%Shards.show_value(str(found), str(total))


func _open_page(page: Control, source: Button) -> void:
	_source = source
	_show_page(page)


## Speicherplätze, Werkstatt und Archiv liegen über der Hauptseite.
func _open_overlay(overlay: Control, source: Button) -> void:
	_source = source
	_main_page.hide()
	_overlay = overlay
	_pages.add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(PRESET_CENTER_LEFT)
	_overlay.grow_horizontal = GROW_DIRECTION_END
	_overlay.grow_vertical = GROW_DIRECTION_BOTH
	_overlay.connect(&"closed", _close_overlay)
	_overlay.call(&"focus_first")
	_set_scene(false, &"workshop" if overlay is WorkshopMenu else &"mission")
	_animate_page(_overlay)


func _close_overlay() -> void:
	# Sonst könnte die Maus im selben Bild noch eine Zeile darin auswählen.
	_overlay.hide()
	_overlay.queue_free()
	_overlay = null
	_show_progress()
	_show_admin_mode()
	_show_page(_main_page)


func _show_page(page: Control) -> void:
	_page = page
	for candidate: Control in [_main_page, _difficulty_page, _chapter_page, _boss_page, _settings_page]:
		candidate.visible = candidate == page
	_set_scene(page == _main_page or page == _difficulty_page, &"main" if page == _main_page else &"mission")
	_animate_page(page)
	match page:
		_main_page:
			# Nach dem Löschen des letzten Spielstands fehlt der Punkt, von dem man kam.
			(_source if _source.visible else _new_campaign).grab_focus()
		_difficulty_page:
			%Normal.grab_focus()
		_chapter_page:
			_chapter_page.open()
		_boss_page:
			_boss_page.open()
		_settings_page:
			_settings_page.focus_first()


## Schriftzug, Abdunklung und Kamera passend zur Seite.
func _set_scene(has_logo: bool, view: StringName) -> void:
	_stage.show_view(view)
	%CancelHint.visible = view != &"main"
	var tween := create_tween().set_parallel()
	tween.tween_property(%Brand, ^"modulate:a", 1.0 if has_logo else 0.0, PAGE_TIME)
	tween.tween_property(%Dim, ^"modulate:a", 0.0 if has_logo else DIM[view], PAGE_TIME)
	tween.tween_property(%Status, ^"modulate:a", 1.0 if view == &"main" else 0.0, PAGE_TIME)


## Die Seite gleitet herein, Listenpunkte folgen kurz nacheinander. Bedienbar ist sofort.
func _animate_page(page: Control) -> void:
	if _motion:
		_motion.custom_step(10.0)
		_motion.kill()
	_motion = create_tween().set_parallel()
	if page is VBoxContainer:
		var order := 0
		for child: Control in page.get_children():
			if child.visible:
				_motion.tween_property(child, ^"modulate:a", 1.0, PAGE_TIME).from(0.0).set_delay(order * ENTRY_DELAY)
				order += 1
	else:
		_motion.tween_property(page, ^"modulate:a", 1.0, PAGE_TIME).from(0.0)


func _play_intro() -> void:
	var logo := %Logo.material as ShaderMaterial
	var tween := create_tween().set_parallel()
	tween.tween_method(func(value: float) -> void: logo.set_shader_parameter(&"reveal", value), 0.0, 1.0, LOGO_TIME)
	tween.tween_property(%Subtitle, ^"modulate:a", 1.0, 0.6).from(0.0).set_delay(0.6)

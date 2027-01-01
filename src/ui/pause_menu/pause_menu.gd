class_name PauseMenu
extends CanvasLayer
## Pausiert das Spiel. Öffnet sich auch bei Fokusverlust und getrenntem Gamepad.

## Deckkraft der Abdunkelung. Bei den HUD-Einstellungen bleibt das HUD dahinter gut sichtbar.
const DIM := 0.7
const DIM_HUD := 0.2

## Tests schalten das ab, damit ein anderes Fenster im Vordergrund sie nicht anhält.
static var pauses_in_background := true

@onready var _dim: ColorRect = $Dim
@onready var _menu: Control = %Menu
@onready var _resume: Button = %Resume
@onready var _settings_button: Button = %SettingsButton
@onready var _settings: SettingsMenu = %SettingsMenu
@onready var _workshop_button: Button = %WorkshopButton

## Offene Unterseite: Fortschritt, Werkstatt, Speicherplätze oder die Frage vor dem Verlassen.
var _page: Control
## Menüpunkt, der sie geöffnet hat. Dorthin kehrt die Auswahl zurück.
var _source: Button


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	%Restart.pressed.connect(GameSession.restart_level)
	_settings_button.pressed.connect(_open_settings)
	if GameSession.is_boss_fight:
		%Restart.text = "KAMPF NEU STARTEN"
		%Quit.text = "ZUR BOSSAUSWAHL"
	%Quit.pressed.connect(_leave)
	_settings.closed.connect(_close_settings)
	_settings.category_changed.connect(_update_dim)
	_settings.visibility_changed.connect(_update_dim)
	# Im Testgelände gibt es keinen Durchgang, den man speichern könnte.
	var is_campaign := GameSession.progress != null and GameSession.current_level > 0
	for button: Button in [_workshop_button, %ProgressButton, %SaveButton]:
		button.visible = is_campaign and not GameSession.is_boss_fight
	%LoadButton.visible = not GameSession.is_boss_fight
	%Difficulty.visible = is_campaign
	if is_campaign:
		%DifficultyName.text = GameSession.progress.get_difficulty_name()
		%DifficultyName.add_theme_color_override(&"font_color", UiPalette.DIFFICULTY[GameSession.progress.difficulty])
	%ProgressButton.pressed.connect(func() -> void: _open_page(ProgressMenu.new(), %ProgressButton))
	_workshop_button.pressed.connect(func() -> void: _open_page(WorkshopMenu.new(), _workshop_button))
	%SaveButton.pressed.connect(func() -> void: _open_page(SaveMenu.new(SaveMenu.Mode.SAVE), %SaveButton))
	%LoadButton.pressed.connect(func() -> void: _open_page(SaveMenu.new(SaveMenu.Mode.LOAD), %LoadButton))
	GameInput.active_gamepad_lost.connect(open)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and pauses_in_background and is_node_ready():
		open()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.PAUSE):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if _settings.visible:
			_close_settings()
		elif _page:
			_close_page()
		else:
			close()


func open() -> void:
	if visible or SceneRouter.is_busy or Ending.is_running or not GameInput.gameplay_active:
		return
	get_tree().paused = true
	GameInput.gameplay_active = false
	_settings.hide()
	_menu.show()
	show()
	_resume.grab_focus()


func close() -> void:
	if _page:
		_close_page()
	hide()
	GameInput.gameplay_active = true
	get_tree().paused = false


func _update_dim() -> void:
	_dim.color.a = DIM_HUD if _settings.is_showing_hud() else DIM


func _open_settings() -> void:
	_menu.hide()
	_settings.show()
	_settings.focus_first()


func _leave() -> void:
	if LeaveMenu.is_needed():
		_open_page(LeaveMenu.new(), %Quit)
	else:
		GameSession.return_to_menu()


## [param page] braucht das Signal closed und die Methode focus_first().
func _open_page(page: Control, source: Button) -> void:
	_menu.hide()
	_page = page
	_source = source
	%Center.add_child(page)
	page.connect(&"closed", _close_page)
	page.call(&"focus_first")


func _close_page() -> void:
	# Sonst könnte die Maus im selben Bild noch eine Zeile darin auswählen.
	_page.hide()
	_page.queue_free()
	_page = null
	_menu.show()
	_source.grab_focus()


func _close_settings() -> void:
	_settings.hide()
	_menu.show()
	_settings_button.grab_focus()

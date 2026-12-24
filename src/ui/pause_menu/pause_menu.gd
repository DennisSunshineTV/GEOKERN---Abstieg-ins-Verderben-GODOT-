class_name PauseMenu
extends CanvasLayer
## Pausiert das Spiel. Öffnet sich auch bei Fokusverlust und getrenntem Gamepad.

@onready var _menu: Control = %Menu
@onready var _resume: Button = %Resume
@onready var _settings_button: Button = %SettingsButton
@onready var _settings: SettingsMenu = %SettingsMenu


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	%Restart.pressed.connect(GameSession.restart_level)
	_settings_button.pressed.connect(_open_settings)
	%Quit.pressed.connect(GameSession.return_to_menu)
	_settings.closed.connect(_close_settings)
	GameInput.active_gamepad_lost.connect(open)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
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
		else:
			close()


func open() -> void:
	if visible or SceneRouter.is_busy:
		return
	get_tree().paused = true
	GameInput.gameplay_active = false
	_settings.hide()
	_menu.show()
	show()
	_resume.grab_focus()


func close() -> void:
	hide()
	GameInput.gameplay_active = true
	get_tree().paused = false


func _open_settings() -> void:
	_menu.hide()
	_settings.show()
	_settings.focus_first()


func _close_settings() -> void:
	_settings.hide()
	_menu.show()
	_settings_button.grab_focus()

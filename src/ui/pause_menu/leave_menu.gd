class_name LeaveMenu
extends CenterContainer
## Frage vor dem Hauptmenü, solange die Kampagne noch nie gespeichert wurde. „Ja“ führt zu
## den Speicherplätzen und von dort weiter ins Hauptmenü, „Nein“ geht ohne Speichern.

signal closed

var _question := PanelContainer.new()
var _yes := MenuEntry.new()
var _save_menu: SaveMenu


## Beim Verlassen eines Bosskampfs geht nichts verloren.
static func is_needed() -> bool:
	return GameSession.is_unsaved and GameSession.progress != null and not GameSession.is_boss_fight


func _ready() -> void:
	add_child(_question)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 14)
	_question.add_child(box)
	var heading := Label.new()
	heading.text = "NOCH NICHT GESPEICHERT"
	heading.theme_type_variation = &"SectionLabel"
	box.add_child(heading)
	var message := Label.new()
	message.text = "Möchtest du deinen Spielstand speichern, bevor du ins Hauptmenü gehst? Ohne Speichern geht dein Fortschritt verloren."
	message.custom_minimum_size.x = ConfirmDialog.TEXT_WIDTH
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(message)
	_add_entry(box, _yes, "Yes", "JA, SPEICHERN", _open_slots)
	_add_entry(box, MenuEntry.new(), "No", "NEIN, NICHT SPEICHERN", GameSession.return_to_menu)
	_add_entry(box, MenuEntry.new(), "Back", "ZURÜCK", closed.emit)


func focus_first() -> void:
	_yes.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Bei offenen Speicherplätzen kümmert sich deren Seite selbst darum.
	if _question.is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _add_entry(box: Control, entry: MenuEntry, title: String, text: String, action: Callable) -> void:
	entry.theme_type_variation = &"MenuEntrySlim"
	entry.name = title
	entry.text = text
	entry.pressed.connect(action)
	box.add_child(entry)


func _open_slots() -> void:
	_question.hide()
	_save_menu = SaveMenu.new(SaveMenu.Mode.SAVE)
	_save_menu.closed.connect(_close_slots)
	_save_menu.saved.connect(GameSession.return_to_menu)
	add_child(_save_menu)
	_save_menu.focus_first()


func _close_slots() -> void:
	_save_menu.hide()
	_save_menu.queue_free()
	_question.show()
	focus_first()

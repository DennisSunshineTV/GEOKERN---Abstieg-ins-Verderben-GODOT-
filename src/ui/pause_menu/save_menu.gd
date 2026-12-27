class_name SaveMenu
extends PanelContainer
## Fünf Speicherplätze zum Speichern, Laden und Löschen. Was etwas überschreibt, fragt vorher nach:
## Erst der zweite Druck auf denselben Platz führt es aus.

signal closed

enum Mode { SAVE, LOAD }

const DELETE_WIDTH := 190.0
const GAP := 8

var _mode: Mode
var _slots: Array[SaveSlot] = []
var _saves: Array[SaveData] = []
## Löschknopf neben jedem Platz, nur bei belegten sichtbar.
var _deletes: Array[MenuEntry] = []
var _dialog: ConfirmDialog
## Platz mit offener Rückfrage, -1 = keiner.
var _asked := -1
var _back := MenuEntry.new()


func _init(mode: Mode) -> void:
	_mode = mode


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	add_child(box)
	var title := Label.new()
	title.text = "SPIELSTAND SPEICHERN" if _mode == Mode.SAVE else "SPIELSTAND LADEN"
	title.theme_type_variation = &"HeadingLabel"
	box.add_child(title)
	var note := Label.new()
	note.text = "Nach dem Laden geht es am letzten Rücksetzpunkt weiter."
	if _mode == Mode.SAVE and GameSession.is_unsaved and SaveService.has_save():
		note.text = "Beim Speichern ersetzt diese Kampagne die bisherige unter „Fortsetzen“."
	note.theme_type_variation = &"HintLabel"
	box.add_child(note)
	for index in SaveService.SLOT_COUNT:
		var slot := SaveSlot.new()
		slot.name = "Slot%d" % (index + 1)
		slot.pressed.connect(_press.bind(index))
		slot.focus_exited.connect(_withdraw.bind(index))
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", GAP)
		# Der Platz für den Knopf bleibt frei, damit das Fenster nicht springt.
		row.custom_minimum_size.x = SaveSlot.SIZE.x + GAP + DELETE_WIDTH
		row.add_child(slot)
		var delete := MenuEntry.new()
		delete.theme_type_variation = &"MenuEntrySlim"
		delete.name = "Delete%d" % (index + 1)
		delete.text = "LÖSCHEN"
		delete.custom_minimum_size.x = DELETE_WIDTH
		delete.size_flags_vertical = SIZE_SHRINK_CENTER
		delete.pressed.connect(_ask_to_delete.bind(index))
		row.add_child(delete)
		box.add_child(row)
		_slots.append(slot)
		_deletes.append(delete)
		_saves.append(null)
		_show_slot(index)
	_back.theme_type_variation = &"MenuEntrySlim"
	_back.name = "Back"
	_back.text = "ZURÜCK"
	_back.pressed.connect(closed.emit)
	box.add_child(_back)


## Beim Laden ist der neueste Stand vorgewählt.
func focus_first() -> void:
	var best := 0
	if _mode == Mode.LOAD:
		for index in _saves.size():
			if _saves[index] and (_saves[best] == null or _saves[index].saved_at > _saves[best].saved_at):
				best = index
	_slots[best].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if _dialog:
			_dialog.answered.emit(false)
		else:
			closed.emit()


func _press(index: int) -> void:
	if _mode == Mode.LOAD and _saves[index] == null:
		Sound.play_ui(&"ui_denied", -6.0)
		return
	# Ohne laufenden Durchgang geht beim Laden nichts verloren.
	var replaces := _saves[index] != null and (_mode == Mode.SAVE or GameSession.progress != null)
	if replaces and _asked != index:
		_asked = index
		_slots[index].show_message("Überschreiben? Noch einmal drücken." if _mode == Mode.SAVE
				else "Fortschritt ersetzen? Noch einmal drücken.")
		return
	_asked = -1
	if _mode == Mode.SAVE:
		_save(index)
	elif not GameSession.load_from_slot(index + 1):
		_slots[index].show_message("Dieser Spielstand lässt sich nicht laden.")
		Sound.play_ui(&"ui_denied", -6.0)


func _save(index: int) -> void:
	var error := GameSession.save_to_slot(index + 1)
	_show_slot(index)
	_slots[index].show_message("Gespeichert" if error == OK else "Speichern fehlgeschlagen")
	Sound.play_ui(&"checkpoint" if error == OK else &"ui_denied", -6.0)


func _ask_to_delete(index: int) -> void:
	var text := "Den Spielstand wirklich löschen? Das kann nicht mehr rückgängig gemacht werden."
	if GameSession.is_campaign_in_slot(index + 1):
		text += " „Fortsetzen“ im Hauptmenü wird ebenfalls entfernt."
	_dialog = ConfirmDialog.new("PLATZ %d LÖSCHEN" % (index + 1), text)
	add_child(_dialog)
	_dialog.answered.connect(_close_dialog.bind(index))


func _close_dialog(is_yes: bool, index: int) -> void:
	_dialog.hide()
	_dialog.queue_free()
	_dialog = null
	if not is_yes:
		_deletes[index].grab_focus()
		return
	var error := GameSession.delete_slot(index + 1)
	_show_slot(index)
	_slots[index].grab_focus()
	if error != OK:
		_slots[index].show_message("Löschen fehlgeschlagen")


## Wer weitergeht, nimmt die Rückfrage zurück.
func _withdraw(index: int) -> void:
	if _asked == index:
		_asked = -1
	_slots[index].show_message("")


func _show_slot(index: int) -> void:
	_saves[index] = SaveService.load_slot(index + 1)
	_slots[index].show_save(index + 1, _saves[index])
	_deletes[index].visible = _saves[index] != null

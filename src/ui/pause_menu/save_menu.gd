class_name SaveMenu
extends PanelContainer
## Fünf Speicherplätze zum Speichern, Laden und Löschen. Wobei etwas verloren gehen
## kann, das fragt vorher mit Ja und Nein nach.

signal closed
## Der Stand liegt sicher auf einem Platz.
signal saved

enum Mode { SAVE, LOAD }

const DELETE_WIDTH := 190.0
const GAP := 8

var _mode: Mode
var _slots: Array[SaveSlot] = []
var _saves: Array[SaveData] = []
## Löschknopf neben jedem Platz, nur bei belegten sichtbar.
var _deletes: Array[MenuEntry] = []
var _dialog: ConfirmDialog
var _back := MenuEntry.new()
var _folder := MenuEntry.new()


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
	# Fester Umbruch: Ein automatischer macht das Fenster im Hauptmenü viel zu hoch.
	note.text += "\nWenn der Spielstand auf einen anderen PC übertragen werden soll, müssen die Dateien aus dem Ordner kopiert" \
			+ "\nund in denselben Ordner des anderen PCs eingefügt werden."
	note.theme_type_variation = &"HintLabel"
	box.add_child(note)
	for index in SaveService.SLOT_COUNT:
		var slot := SaveSlot.new()
		slot.name = "Slot%d" % (index + 1)
		slot.pressed.connect(_press.bind(index))
		slot.focus_exited.connect(_clear_message.bind(index))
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
	_folder.theme_type_variation = &"MenuEntrySlim"
	_folder.name = "Folder"
	_folder.text = "ORDNER ÖFFNEN"
	_folder.pressed.connect(SaveService.open_folder)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 20)
	for button: MenuEntry in [_back, _folder]:
		button.custom_minimum_size.x = 340.0
		footer.add_child(button)
	box.add_child(footer)
	_slots[-1].focus_neighbor_bottom = _slots[-1].get_path_to(_back)


## Wer aus dem Ordner zurückkommt, sieht dort abgelegte Dateien sofort.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready() and _dialog == null:
		for index in _slots.size():
			_show_slot(index)
		if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null:
			focus_first()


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
			_dialog.answered.emit(ConfirmDialog.Answer.NO)
		else:
			closed.emit()


func _press(index: int) -> void:
	if _mode == Mode.LOAD:
		_press_load(index)
	elif _saves[index]:
		_ask("PLATZ %d ÜBERSCHREIBEN" % (index + 1), "Auf diesem Platz liegt schon ein Spielstand. "
				+ "Er wird durch den neuen ersetzt.\n\nFortfahren?", _slots[index], _save.bind(index))
	else:
		_save(index)


func _press_load(index: int) -> void:
	if _saves[index] == null:
		Sound.play_ui(&"ui_denied", -6.0)
	elif GameSession.progress:
		_ask("SPIELSTAND LADEN", "Möchtest du einen anderen Spielstand laden? "
				+ "Nicht gespeicherter Fortschritt geht dabei verloren.\n\nFortfahren?", _slots[index], _load.bind(index),
				"JA & ZURÜCK INS HAUPTMENÜ", _load.bind(index, true))
	else:
		# Ohne laufenden Durchgang geht nichts verloren.
		_load(index)


func _load(index: int, to_menu := false) -> void:
	var is_loaded := GameSession.load_slot_to_menu(index + 1) if to_menu else GameSession.load_from_slot(index + 1)
	if not is_loaded:
		_slots[index].show_message("Dieser Spielstand lässt sich nicht laden.")
		Sound.play_ui(&"ui_denied", -6.0)


func _save(index: int) -> void:
	var error := GameSession.save_to_slot(index + 1)
	_show_slot(index)
	_slots[index].show_message("Gespeichert" if error == OK else "Speichern fehlgeschlagen")
	Sound.play_ui(&"checkpoint" if error == OK else &"ui_denied", -6.0)
	if error == OK:
		saved.emit()


func _ask_to_delete(index: int) -> void:
	var text := "Den Spielstand wirklich löschen? Das kann nicht mehr rückgängig gemacht werden."
	if GameSession.is_campaign_in_slot(index + 1):
		text += " „Fortsetzen“ im Hauptmenü wird ebenfalls entfernt."
	_ask("PLATZ %d LÖSCHEN" % (index + 1), text, _deletes[index], _delete.bind(index))


func _delete(index: int) -> void:
	var error := GameSession.delete_slot(index + 1)
	_slots[index].grab_focus()
	_show_slot(index)
	if error != OK:
		_slots[index].show_message("Löschen fehlgeschlagen")


## Rückfrage mit Ja und Nein. Danach ist wieder [param source] gewählt, bei Ja läuft
## [param action]. Eine dritte Antwort [param extra] löst [param extra_action] aus.
func _ask(title: String, text: String, source: Control, action: Callable, extra := "", extra_action := Callable()) -> void:
	_dialog = ConfirmDialog.new(title, text, extra)
	add_child(_dialog)
	_dialog.answered.connect(func(answer: ConfirmDialog.Answer) -> void:
		_dialog.hide()
		_dialog.queue_free()
		_dialog = null
		source.grab_focus()
		if answer == ConfirmDialog.Answer.YES:
			action.call()
		elif answer == ConfirmDialog.Answer.EXTRA:
			extra_action.call())


## Wer weitergeht, sieht statt der Meldung wieder die Angaben zum Spielstand.
func _clear_message(index: int) -> void:
	_slots[index].show_message("")


func _show_slot(index: int) -> void:
	_saves[index] = SaveService.load_slot(index + 1)
	_slots[index].show_save(index + 1, _saves[index])
	_deletes[index].visible = _saves[index] != null

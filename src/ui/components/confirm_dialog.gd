class_name ConfirmDialog
extends Control
## Rückfrage mit Ja und Nein über einer abgedunkelten Seite. "Nein" ist vorgewählt, und
## Zurück gilt als Nein.

signal answered(is_yes: bool)

const TEXT_WIDTH := 640.0

var _yes := MenuEntry.new()
var _no := MenuEntry.new()


func _init(title: String, text: String) -> void:
	var shade := ColorRect.new()
	shade.color = Color(UiPalette.INK, 0.8)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 14)
	panel.add_child(box)
	var heading := Label.new()
	heading.text = title
	heading.theme_type_variation = &"SectionLabel"
	box.add_child(heading)
	var message := Label.new()
	message.text = text
	message.custom_minimum_size.x = TEXT_WIDTH
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(message)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	box.add_child(buttons)
	for entry: MenuEntry in [_yes, _no]:
		entry.theme_type_variation = &"MenuEntrySlim"
		entry.size_flags_horizontal = SIZE_EXPAND_FILL
		entry.pressed.connect(func() -> void: answered.emit(entry == _yes))
		buttons.add_child(entry)
	_yes.name = "Yes"
	_yes.text = "JA"
	_no.name = "No"
	_no.text = "NEIN"


func _ready() -> void:
	# Die Auswahl bleibt in der Rückfrage und wandert nicht auf die Seite dahinter.
	for entry: MenuEntry in [_yes, _no]:
		var other := (_no if entry == _yes else _yes).get_path()
		entry.focus_neighbor_left = other
		entry.focus_neighbor_right = other
		entry.focus_neighbor_top = entry.get_path()
		entry.focus_neighbor_bottom = entry.get_path()
		entry.focus_next = other
		entry.focus_previous = other
	_no.grab_focus()

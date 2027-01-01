class_name ControlsPage
extends VBoxContainer
## Kategorie „Steuerung“: Optionen und die Tastenbelegung für Tastatur und Controller.
## Die Tasten kommen aus der Input Map, die Übersicht stimmt daher immer mit dem Spiel überein.

const TITLES: PackedStringArray = ["Allgemein", "Tastatur/Maus", "Controller"]
const COLUMNS := 2
const ROW_HEIGHT := 42.0
## Was die Übersicht zeigt, in zwei Spalten: links Bewegung, rechts Kampf.
const ENTRIES: Array[Array] = [
	["Bewegen", [InputActions.MOVE_FORWARD, InputActions.MOVE_LEFT, InputActions.MOVE_BACK, InputActions.MOVE_RIGHT]],
	["Zielen", [InputActions.AIM]],
	["Umsehen", [InputActions.LOOK_UP, InputActions.LOOK_LEFT, InputActions.LOOK_DOWN, InputActions.LOOK_RIGHT]],
	["Schießen", [InputActions.FIRE]],
	["Kamera ausrichten", [InputActions.CAMERA_RESET]],
	["Nachladen", [InputActions.RELOAD]],
	["Springen", [InputActions.JUMP]],
	["Nächste Waffe", [InputActions.WEAPON_NEXT]],
	["Rennen", [InputActions.SPRINT]],
	["Vorige Waffe", [InputActions.WEAPON_PREVIOUS]],
	["Ausweichrolle", [InputActions.DODGE]],
	["Druckwelle", [InputActions.ABILITY_PRIMARY]],
	["Interagieren", [InputActions.INTERACT]],
	["Schild auffüllen", [InputActions.ABILITY_SECONDARY]],
	["Ziel hervorheben", [InputActions.OBJECTIVES]],
	["Pause", [InputActions.PAUSE]],
	["Schleichen", [InputActions.SNEAK]],
	["Waffe wählen", InputActions.WEAPON_SLOTS],
]

## Dorthin geht es von der Tastenübersicht nach unten.
var below: Control
var _tabs := TabStrip.new()
var _options := VBoxContainer.new()
var _keys := GridContainer.new()


func setup(options: Array, row_gap: int) -> void:
	add_theme_constant_override(&"separation", 12)
	_tabs.is_nested = true
	_tabs.setup(TITLES, 21)
	add_child(_tabs)
	_options.add_theme_constant_override(&"separation", row_gap)
	for row: SettingRow in options:
		_options.add_child(row)
	add_child(_options)
	_keys.columns = COLUMNS
	_keys.add_theme_constant_override(&"h_separation", 12)
	_keys.add_theme_constant_override(&"v_separation", 4)
	add_child(_keys)
	_tabs.selected.connect(_show_tab)
	_tabs.select(0, true)


func _ready() -> void:
	# Ein anderes Gamepad heißt: andere Tastennamen.
	GameInput.device_changed.connect(func() -> void: _show_tab(_tabs.current))


func _show_tab(index: int) -> void:
	_options.visible = index == 0
	_keys.visible = index > 0
	_tabs.focus_neighbor_bottom = _tabs.get_path_to(below) if index > 0 else ^""
	if index == 0:
		return
	for row in _keys.get_children():
		_keys.remove_child(row)
		row.queue_free()
	var device := GameInput.Device.KEYBOARD if index == 1 else GameInput.get_gamepad_type()
	for entry in ENTRIES:
		var labels := _get_labels(entry[1], device)
		# Die Zahlentasten haben auf dem Controller kein Gegenstück.
		if not labels.is_empty():
			_keys.add_child(_create_row(entry[0], labels))


## Jede Taste nur einmal: Alle vier Richtungen liegen auf demselben Stick.
func _get_labels(actions: Array, device: GameInput.Device) -> PackedStringArray:
	# Die Maus steht für das Umsehen nicht in der Input Map.
	if device == GameInput.Device.KEYBOARD and actions.has(InputActions.LOOK_UP):
		return ["Maus", "Pfeiltasten"]
	var labels := PackedStringArray()
	for action: StringName in actions:
		for label in GameInput.get_action_labels(action, device):
			if not labels.has(label):
				labels.append(label)
	return labels


func _create_row(title: String, labels: PackedStringArray) -> PanelContainer:
	var row := PanelContainer.new()
	row.theme_type_variation = &"SettingRow"
	row.size_flags_horizontal = SIZE_EXPAND_FILL
	row.custom_minimum_size.y = ROW_HEIGHT
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override(&"separation", 8)
	row.add_child(layout)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override(&"font_size", 22)
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	layout.add_child(name_label)
	for label in labels:
		var badge := Label.new()
		badge.theme_type_variation = &"KeyBadge"
		badge.text = label
		badge.size_flags_vertical = SIZE_SHRINK_CENTER
		layout.add_child(badge)
	return row

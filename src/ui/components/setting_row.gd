class_name SettingRow
extends PanelContainer
## Eine Zeile im Einstellungsmenü. Links und rechts ändern den Wert, auf dem
## Gamepad mit Wiederholung beim Halten.

const REPEAT_DELAY := 0.35
const REPEAT_RATE := 0.07

var _key: StringName
var _values: Array = []
var _labels: PackedStringArray = []
var _is_slider := false
var _bar := ProgressBar.new()
var _value_label := Label.new()
var _repeat_timer := 0.0
var _direction := 0


## Auswahl aus festen Werten.
static func choice(key: StringName, title: String, values: Array,
		labels: PackedStringArray) -> SettingRow:
	var row := SettingRow.new()
	row._setup(key, title, values, labels)
	return row


static func toggle(key: StringName, title: String) -> SettingRow:
	return choice(key, title, [false, true], ["Aus", "An"])


## Prozentregler über den in [code]Settings.RANGES[/code] erlaubten Bereich.
static func slider(key: StringName, title: String) -> SettingRow:
	var limits: Vector2 = Settings.RANGES[key]
	var values := []
	var labels := PackedStringArray()
	for percent in range(roundi(limits.x * 100), roundi(limits.y * 100) + 1, 5):
		values.append(percent / 100.0)
		labels.append("%d %%" % percent)
	var row := SettingRow.new()
	row._is_slider = true
	row._setup(key, title, values, labels)
	return row


func _setup(key: StringName, title: String, values: Array, labels: PackedStringArray) -> void:
	_key = key
	_values = values
	_labels = labels
	theme_type_variation = &"SettingRow"
	focus_mode = Control.FOCUS_ALL

	var layout := HBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override(&"separation", 20)
	add_child(layout)
	var name_label := Label.new()
	name_label.text = title
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(name_label)
	_bar.custom_minimum_size = Vector2(220, 8)
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar.show_percentage = false
	_bar.max_value = values.size() - 1
	_bar.visible = _is_slider
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(_bar)
	_value_label.custom_minimum_size.x = 130 if _is_slider else 370
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_value_label)


func _ready() -> void:
	Settings.changed.connect(func(key: StringName) -> void:
		if key == _key:
			_refresh())
	focus_entered.connect(_on_focus_changed)
	focus_exited.connect(_on_focus_changed)
	mouse_entered.connect(grab_focus)
	_on_focus_changed()
	_refresh()


func _process(delta: float) -> void:
	var direction := int(Input.is_action_pressed(&"ui_right")) \
			- int(Input.is_action_pressed(&"ui_left"))
	if direction != _direction:
		_direction = direction
		_repeat_timer = REPEAT_DELAY
		_step(direction)
	elif direction != 0:
		_repeat_timer -= delta
		if _repeat_timer <= 0.0:
			_repeat_timer = REPEAT_RATE if _is_slider else REPEAT_DELAY
			_step(direction)


func _gui_input(event: InputEvent) -> void:
	# Links und rechts gehören dem Wert (siehe _process), nicht der Fokusnavigation.
	if event.is_action(&"ui_left") or event.is_action(&"ui_right"):
		accept_event()
	elif event.is_action_pressed(&"ui_accept"):
		_set_index(wrapi(_get_index() + 1, 0, _values.size()))
		accept_event()
	elif event is InputEventMouse:
		_handle_mouse(event as InputEventMouse)


func _handle_mouse(event: InputEventMouse) -> void:
	var area: Control = _bar if _is_slider else _value_label
	var ratio := (event.position.x - area.global_position.x + global_position.x) / area.size.x
	var clicked := event is InputEventMouseButton and event.is_pressed() \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	var dragged := event is InputEventMouseMotion \
			and event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0
	if _is_slider and (clicked or dragged):
		_set_index(roundi(ratio * (_values.size() - 1)))
	elif clicked and ratio >= 0.0:
		_step(-1 if ratio < 0.5 else 1)


func _on_focus_changed() -> void:
	theme_type_variation = &"SettingRowFocused" if has_focus() else &"SettingRow"
	set_process(has_focus())
	_direction = 0


func _step(direction: int) -> void:
	if direction != 0:
		_set_index(_get_index() + direction)


func _set_index(index: int) -> void:
	Settings.set_value(_key, _values[clampi(index, 0, _values.size() - 1)])


## Nächstgelegener Eintrag, auch wenn die Datei einen Zwischenwert enthält.
func _get_index() -> int:
	var current := float(Settings.get_value(_key))
	var best := 0
	for index in _values.size():
		if absf(float(_values[index]) - current) < absf(float(_values[best]) - current):
			best = index
	return best


func _refresh() -> void:
	var index := _get_index()
	_bar.value = index
	_value_label.text = _labels[index] if _is_slider else "‹  %s  ›" % _labels[index]

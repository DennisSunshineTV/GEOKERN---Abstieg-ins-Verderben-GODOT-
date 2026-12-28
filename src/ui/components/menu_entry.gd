class_name MenuEntry
extends Button
## Menüpunkt ohne Kasten. Bei Auswahl fährt eine helle Platte hinter die Schrift. Der
## Mauszeiger wählt aus wie der Stick, damit nie zwei Punkte zugleich hervorgehoben sind.

const PLATE_TIME := 0.13
const SHIFT := 14.0

## Kleiner Text am rechten Rand, etwa eine Bestzeit.
@export var detail := "":
	set(value):
		detail = value
		_detail.text = value

## Breite einer Spalte am rechten Rand, in der [member detail] mittig steht. 0 = rechtsbündig.
var detail_width := 0.0

## Schriftfarbe ohne Auswahl.
var tint := UiPalette.PAPER

var _plate := Panel.new()
var _detail := Label.new()
var _margin := StyleBoxEmpty.new()
var _base_margin := 0.0
var _right_margin := 0.0
var _reveal := 0.0
var _motion: Tween


func _init() -> void:
	# In Szenen kann vor dem Skript schon eine andere Größe eingetragen sein.
	if theme_type_variation.is_empty():
		theme_type_variation = &"MenuEntry"
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	_plate.theme_type_variation = &"MenuPlate"
	_plate.show_behind_parent = true
	_plate.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_plate, false, INTERNAL_MODE_FRONT)
	_detail.mouse_filter = MOUSE_FILTER_IGNORE
	_detail.theme_type_variation = &"HintLabel"
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_detail, false, INTERNAL_MODE_FRONT)


func _ready() -> void:
	var source := get_theme_stylebox(&"normal")
	_base_margin = source.content_margin_left
	_margin.content_margin_left = _base_margin
	_margin.content_margin_top = source.content_margin_top
	_right_margin = source.content_margin_right
	_margin.content_margin_bottom = source.content_margin_bottom
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		add_theme_stylebox_override(state, _margin)
	_detail.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_detail.offset_right = -source.content_margin_right
	focus_entered.connect(_animate.bind(1.0))
	focus_exited.connect(_animate.bind(0.0))
	follow_mouse(self)
	resized.connect(_apply)
	_reveal = 1.0 if has_focus() else 0.0
	_apply()


## Führt [param action] beim Drücken aus. Liefert [param needs_question] true, erscheint
## erst [param question] als Text, und nur ein zweiter Druck führt sie aus.
func connect_confirmed(action: Callable, needs_question: Callable, question: String) -> void:
	var title := text
	pressed.connect(func() -> void:
		if text == title and needs_question.call():
			text = question
		else:
			action.call())
	focus_exited.connect(func() -> void: text = title)


## Nach einer Änderung von [member BaseButton.disabled] aufrufen.
func refresh() -> void:
	if is_node_ready():
		_apply()


## Der Mauszeiger wählt [param control] aus, aber nur, wenn er sich wirklich bewegt. Ein
## ruhender Zeiger unter einer neuen Seite nimmt dem Controller die Auswahl nicht weg.
static func follow_mouse(control: Control) -> void:
	control.gui_input.connect(func(event: InputEvent) -> void:
		var motion := event as InputEventMouseMotion
		if motion and not motion.relative.is_zero_approx() and not control.has_focus():
			control.grab_focus())


func _animate(target: float) -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween()
	_motion.tween_method(_set_reveal, _reveal, target, PLATE_TIME) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _set_reveal(value: float) -> void:
	_reveal = value
	_apply()


func _apply() -> void:
	_plate.visible = _reveal > 0.001
	_plate.position = Vector2.ZERO
	_plate.size = Vector2(size.x * lerpf(0.55, 1.0, _reveal), size.y)
	_plate.modulate = Color(1.0, 1.0, 1.0, _reveal * (0.35 if disabled else 1.0))
	_margin.content_margin_left = _base_margin + SHIFT * _reveal
	# Der Platz zum Einrücken ist immer eingerechnet, sonst würde das Menü bei Auswahl breiter.
	_margin.content_margin_right = _right_margin + SHIFT * (1.0 - _reveal)
	var idle := UiPalette.FAINT if disabled else tint
	var text_color := idle if disabled else idle.lerp(UiPalette.INK, _reveal)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_disabled_color"]:
		add_theme_color_override(state, text_color)
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if detail_width > 0.0 else HORIZONTAL_ALIGNMENT_RIGHT
	_detail.offset_left = size.x + _detail.offset_right - detail_width if detail_width > 0.0 else 0.0
	_detail.add_theme_color_override(&"font_color", UiPalette.FAINT if disabled else UiPalette.MUTED.lerp(UiPalette.INK, _reveal))

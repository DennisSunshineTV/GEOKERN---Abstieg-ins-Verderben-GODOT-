class_name UpgradeCard
extends Button
## Karte einer Verbesserung in der Werkstatt: Name, Stufen, Wirkung und Preis.

const TEAL := Color(0.25, 0.84, 0.82)
const BRONZE := Color(0.95, 0.68, 0.38)
const MUTED := Color(0.62, 0.68, 0.73)
const SIZE := Vector2(620, 78)

var _title := Label.new()
var _effect := Label.new()
var _cost := Label.new()
var _level := 0
var _max := 1


func _init() -> void:
	custom_minimum_size = SIZE
	size_flags_horizontal = SIZE_EXPAND_FILL
	for label: Label in [_title, _effect, _cost]:
		label.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(label)
	_title.position = Vector2(24, 4)
	_title.add_theme_font_size_override(&"font_size", 26)
	_effect.position = Vector2(24, 40)
	_effect.add_theme_font_size_override(&"font_size", 21)
	_effect.add_theme_color_override(&"font_color", MUTED)
	_cost.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	_cost.offset_right = -24
	_cost.offset_top = -38
	_cost.offset_bottom = -8
	_cost.grow_horizontal = GROW_DIRECTION_BEGIN
	_cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cost.add_theme_font_size_override(&"font_size", 22)


func show_state(entry: Dictionary, level: int, cost: int, affordable: bool) -> void:
	_title.text = entry.title
	_effect.text = entry.effect
	_level = level
	_max = entry.max
	_cost.text = "Voll ausgebaut" if cost < 0 else "%d Kerne" % cost
	_cost.add_theme_color_override(&"font_color", TEAL if cost < 0 else (BRONZE if affordable else MUTED))
	_title.modulate.a = 1.0 if affordable or cost < 0 else 0.6
	queue_redraw()


func _draw() -> void:
	for k in _max:
		var at := Vector2(size.x - 24.0 - (_max - k) * 34.0 + 6.0, 17.0)
		var points := PackedVector2Array([at + Vector2(4, 0), at + Vector2(28, 0), at + Vector2(24, 11), at + Vector2(0, 11)])
		draw_colored_polygon(points, TEAL if k < _level else Color(1, 1, 1, 0.14))

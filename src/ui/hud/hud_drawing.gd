class_name HudDrawing
extends Control
## Farben und Zeichenwerkzeug der Anzeige im Level.
## Schlicht wie in docs/referenz/Grafikvorbild/apocalypse.png.

const TEXT := UiPalette.PAPER
const MUTED := UiPalette.MUTED
const AMBER := UiPalette.AMBER
const RED := Color(1.0, 0.33, 0.2)
## Schild und Energie
const STEEL := Color(0.62, 0.80, 0.86)
const DATA := Color(0.76, 0.62, 0.95)
const TRACK := Color(1.0, 0.97, 0.92, 0.20)
const MARGIN := 56.0

var director: LevelDirector
## Deckkraft von allem, was mit [method _fade] gezeichnet wird.
var vitals := 1.0
var boss: Boss

var _font: Font
var _bold: Font
var _display: Font
var _badge: StyleBox


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_font = get_theme_default_font()
	_bold = get_theme_font(&"font", &"KeyBadge")
	_display = get_theme_font(&"font", &"HeadingLabel")
	_badge = get_theme_stylebox(&"normal", &"KeyBadge")


func has_boss() -> bool:
	return boss != null and is_instance_valid(boss)


func _gradient(box: Rect2, a: Color, b: Color, c: Color, d: Color) -> void:
	draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
			PackedColorArray([a, b, c, d]))


## Balken, gefüllt bis [param ratio].
func _bar(at: Vector2, box: Vector2, ratio: float, color: Color) -> void:
	var width := box.x * clampf(ratio, 0.0, 1.0)
	if width >= 0.5:
		draw_rect(Rect2(at, Vector2(width, box.y)), _fade(color))


func _diamond(at: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(_get_diamond(at, radius), _fade(color))


func _diamond_line(at: Vector2, radius: float, color: Color, width: float) -> void:
	var points := _get_diamond(at, radius)
	points.append(points[0])
	points.append(points[1])
	draw_polyline(points, _fade(color), width, true)


func _get_diamond(at: Vector2, radius: float) -> PackedVector2Array:
	return [at + Vector2(0, -radius), at + Vector2(radius * 0.86, 0), at + Vector2(0, radius), at + Vector2(-radius * 0.86, 0)]


func _text(at: Vector2, text: String, font_size: int, color: Color, font: Font = null) -> void:
	var used := font if font else _font
	draw_string_outline(used, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, _fade(Color(0, 0, 0, 0.45 * color.a)))
	draw_string(used, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _fade(color))


func _text_right(at: Vector2, text: String, font_size: int, color: Color, font: Font = null) -> void:
	var used := font if font else _font
	_text(at - Vector2(used.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x, 0), text, font_size, color, font)


func _fade(color: Color) -> Color:
	color.a *= vitals
	return color

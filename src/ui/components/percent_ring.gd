class_name PercentRing
extends Control
## Prozentzahl mit zwei Nachkommastellen in einem gelben Kreis. Der kräftige Teil des Rings wächst mit dem Wert.

const DIAMETER := 144.0
const WIDTH := 8.0
const FONT_SIZE := 27
const COLOR := Color(1.0, 0.83, 0.2)

var percent := 0.0:
	set(value):
		percent = clampf(value, 0.0, 100.0)
		queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2.ONE * DIAMETER


## Zum Beispiel „76,22 %“. Alle Anzeigen des Fortschritts schreiben ihn so.
static func format(value: float) -> String:
	var hundredths := roundi(value * 100.0)
	return "%d,%02d %%" % [hundredths / 100, hundredths % 100]


func _draw() -> void:
	var center := size * 0.5
	var radius := (DIAMETER - WIDTH) * 0.5
	draw_circle(center, radius, Color(UiPalette.INK, 0.78), true, -1.0, true)
	draw_arc(center, radius, 0.0, TAU, 96, Color(COLOR, 0.3), WIDTH, true)
	if percent > 0.0:
		draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * percent / 100.0, 96, COLOR, WIDTH, true)
	var font := get_theme_font(&"font", &"KeyBadge")
	var text := format(percent)
	var baseline := center.y + (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) * 0.5
	draw_string(font, Vector2(0.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, FONT_SIZE, UiPalette.PAPER)

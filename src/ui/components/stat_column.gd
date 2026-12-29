class_name StatColumn
extends VBoxContainer
## Kennzahl mit Überschrift, zum Beispiel „DATENKERNE 12 / 150“. Eine feine Linie trennt
## sie vom linken Nachbarn, eine Linie darunter zeigt den Anteil an der Gesamtzahl.

const LINE_GAP := 26.0
const MARK_RADIUS := 13.0
## Platz unter der Zahl für die Linie. Er bleibt auch ohne Linie frei, damit alle Zahlen gleich hoch stehen.
const BAR_SPACE := 14.0
const BAR_HEIGHT := 3.0
const STEP_GAP := 5.0

@export var title := ""
## Farbe des Sammelstücks im Level, für die Raute vor der Zahl, die Überschrift und die Linie.
## Durchsichtig = keine Raute.
@export var mark := Color.TRANSPARENT
## Farbe für Überschrift und Linie, wenn es keine Raute gibt.
@export var tint := Color.TRANSPARENT
## Schmaler Kristall der Kernsplitter statt der breiten Raute.
@export var is_shard := false

## Gefüllter Anteil der Linie. Negativ = keine Linie.
var _ratio := -1.0
var _steps := 1
var _bar_color := UiPalette.PAPER
var _row := HBoxContainer.new()
var _value := Label.new()
var _total := Label.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", -4)
	var heading := Label.new()
	heading.theme_type_variation = &"StatTitle"
	heading.text = title
	var color := mark if mark.a > 0.0 else tint
	if color.a > 0.0:
		_bar_color = color
		heading.add_theme_color_override(&"font_color", color)
	add_child(heading)
	_row.mouse_filter = MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", 9)
	_row.item_rect_changed.connect(queue_redraw)
	add_child(_row)
	if mark.a > 0.0:
		var space := Control.new()
		space.mouse_filter = MOUSE_FILTER_IGNORE
		space.custom_minimum_size.x = MARK_RADIUS * 2.0
		_row.add_child(space)
	_value.theme_type_variation = &"StatValue"
	_row.add_child(_value)
	_total.theme_type_variation = &"StatTotal"
	_total.size_flags_vertical = SIZE_SHRINK_END
	_row.add_child(_total)
	var bar := Control.new()
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.custom_minimum_size.y = BAR_SPACE
	add_child(bar)


## [param total] steht klein dahinter, etwa die Anzahl aller Level.
func show_value(value: String, total := "") -> void:
	_value.text = value
	_total.text = "/ " + total
	_total.visible = not total.is_empty()
	_ratio = value.to_float() / maxf(total.to_float(), 1.0) if _total.visible else -1.0
	queue_redraw()


## Färbt den Wert, etwa den Schwierigkeitsgrad.
func color_value(color: Color) -> void:
	_value.add_theme_color_override(&"font_color", color)
	_bar_color = color
	queue_redraw()


## Teilt die Linie in Stufen, etwa zwei von drei beim Schwierigkeitsgrad Mittel.
func show_steps(filled: int, steps: int) -> void:
	_steps = steps
	_ratio = float(filled) / steps
	queue_redraw()


func _draw() -> void:
	if get_index() > 0:
		draw_line(Vector2(-LINE_GAP, 5), Vector2(-LINE_GAP, size.y - 6), Color(UiPalette.PAPER, 0.28), 1.5)
	if mark.a > 0.0:
		var center := Vector2(MARK_RADIUS * Gem.WIDTH, _row.position.y + _row.size.y * 0.5 + 1.0)
		Gem.draw(self, center, MARK_RADIUS, mark, UiPalette.SHARD_WIDTH if is_shard else Gem.WIDTH)
	if _ratio >= 0.0:
		_draw_bar()


func _draw_bar() -> void:
	var width := (size.x - STEP_GAP * (_steps - 1)) / _steps
	for k in _steps:
		var box := Rect2((width + STEP_GAP) * k, size.y - BAR_HEIGHT - 3.0, width, BAR_HEIGHT)
		draw_rect(box.grow(1.0), Color(UiPalette.INK, 0.45))
		draw_rect(box, Color(UiPalette.PAPER, 0.2))
		box.size.x *= clampf(_ratio * _steps - k, 0.0, 1.0)
		if box.size.x > 0.0:
			# Auch der erste Fund soll schon zu sehen sein.
			box.size.x = maxf(box.size.x, BAR_HEIGHT)
			draw_rect(box, _bar_color)

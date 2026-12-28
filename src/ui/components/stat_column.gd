class_name StatColumn
extends VBoxContainer
## Kennzahl mit Überschrift, zum Beispiel „DATENKERNE 12 / 150“. Eine feine Linie trennt
## sie vom linken Nachbarn.

const LINE_GAP := 26.0
const MARK_RADIUS := 11.0

@export var title := ""
## Raute vor der Zahl, in der Farbe des Sammelstücks im Level. Durchsichtig = keine Raute.
@export var mark := Color.TRANSPARENT
## Schmaler Kristall der Kernsplitter statt der breiten Raute.
@export var is_shard := false

var _row := HBoxContainer.new()
var _value := Label.new()
var _total := Label.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", -4)
	var heading := Label.new()
	heading.theme_type_variation = &"StatTitle"
	heading.text = title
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


## [param total] steht klein dahinter, etwa die Anzahl aller Level.
func show_value(value: String, total := "") -> void:
	_value.text = value
	_total.text = "/ " + total
	_total.visible = not total.is_empty()


## Färbt den Wert, etwa den Schwierigkeitsgrad.
func color_value(color: Color) -> void:
	_value.add_theme_color_override(&"font_color", color)


func _draw() -> void:
	if get_index() > 0:
		draw_line(Vector2(-LINE_GAP, 5), Vector2(-LINE_GAP, size.y - 6), Color(UiPalette.PAPER, 0.28), 1.5)
	if mark.a > 0.0:
		var center := Vector2(MARK_RADIUS * 0.86, _row.position.y + _row.size.y * 0.5 + 1.0)
		_draw_diamond(center + Vector2(0, 1.5), MARK_RADIUS + 2.0, Color(UiPalette.INK, 0.55))
		_draw_diamond(center, MARK_RADIUS, mark)


func _draw_diamond(center: Vector2, radius: float, color: Color) -> void:
	var half := radius * (UiPalette.SHARD_WIDTH if is_shard else 0.86)
	draw_colored_polygon([center + Vector2(0, -radius), center + Vector2(half, 0),
			center + Vector2(0, radius), center + Vector2(-half, 0)], color)

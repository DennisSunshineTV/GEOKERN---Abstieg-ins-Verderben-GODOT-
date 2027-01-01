class_name ResultRow
extends PanelContainer
## Zeile der Auswertung: Zeichen, Bezeichnung und rechts der Wert, zum Beispiel „12 von 106“.

enum Mark { NONE, TIME, BEST, CORE, SHARD, DATA, NEW, DEATH }

const GAP := 16
const MARK_WIDTH := 30.0
const PADDING := 5.0
const TITLE_SIZE := 25
const VALUE_SIZE := 29
const TOTAL_SIZE := 23

var _mark := Mark.NONE
var _icon := Control.new()
var _layout := HBoxContainer.new()
var _value := Label.new()


static func create(mark: Mark, title: String, value: String) -> ResultRow:
	var row := ResultRow.new()
	row._mark = mark
	row._icon.visible = mark != Mark.NONE
	var label := row._add_label(title, TITLE_SIZE, Color(UiPalette.PAPER, 0.82))
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	row._value.text = value
	row._layout.add_child(row._value)
	return row


## „12 von 106“ in der Farbe des Sammelstücks, die Gesamtzahl kleiner.
static func create_count(mark: Mark, title: String, found: int, total: int) -> ResultRow:
	var row := create(mark, title, str(found))
	row.color_value(_get_color(mark))
	row._layout.add_theme_constant_override(&"separation", 8)
	row._icon.custom_minimum_size.x = MARK_WIDTH + GAP - 8
	row._add_label("von %d" % total, TOTAL_SIZE, _get_color(mark))
	return row


func _init() -> void:
	theme_type_variation = &"SettingRow"
	mouse_filter = MOUSE_FILTER_IGNORE
	_layout.add_theme_constant_override(&"separation", GAP)
	add_child(_layout)
	_icon.custom_minimum_size.x = MARK_WIDTH
	_icon.draw.connect(_draw_mark)
	_layout.add_child(_icon)
	_value.add_theme_font_size_override(&"font_size", VALUE_SIZE)


func _ready() -> void:
	_value.add_theme_font_override(&"font", get_theme_font(&"font", &"KeyBadge"))
	var style := get_theme_stylebox(&"panel").duplicate() as StyleBox
	style.content_margin_left = 16.0
	style.content_margin_right = 18.0
	style.content_margin_top = PADDING
	style.content_margin_bottom = PADDING
	add_theme_stylebox_override(&"panel", style)


func color_value(color: Color) -> void:
	_value.add_theme_color_override(&"font_color", color)


## Kleiner Hinweis links neben dem Wert, etwa für eine neue Bestzeit.
func add_note(text: String, color: Color) -> void:
	var note := Label.new()
	note.text = text
	note.theme_type_variation = &"SectionLabel"
	note.add_theme_color_override(&"font_color", color)
	note.size_flags_vertical = SIZE_SHRINK_CENTER
	_layout.add_child(note)
	_layout.move_child(note, _value.get_index())


func _add_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.size_flags_vertical = SIZE_SHRINK_CENTER
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	_layout.add_child(label)
	return label


static func _get_color(mark: Mark) -> Color:
	match mark:
		Mark.SHARD:
			return UiPalette.SHARD
		Mark.DATA:
			return HudDrawing.DATA
		Mark.TIME, Mark.DEATH:
			return UiPalette.PAPER
	return UiPalette.AMBER


## Dieselben Zeichen wie in der Anzeige im Level.
func _draw_mark() -> void:
	var center := Vector2(MARK_WIDTH, _icon.size.y) * 0.5
	var color := _get_color(_mark)
	match _mark:
		Mark.TIME:
			_icon.draw_arc(center, 10.5, 0.0, TAU, 32, color, 2.4, true)
			_icon.draw_polyline([center + Vector2(0, -6.5), center, center + Vector2(5, 0)], color, 2.4, true)
		Mark.BEST:
			var star := PackedVector2Array()
			for k in 10:
				star.append(center + Vector2(0, -12.5 if k % 2 == 0 else -5.4).rotated(TAU * k / 10.0))
			_icon.draw_colored_polygon(star, color)
		Mark.CORE, Mark.DATA, Mark.SHARD:
			Gem.draw(_icon, center, 13.0, color, UiPalette.SHARD_WIDTH if _mark == Mark.SHARD else Gem.WIDTH)
		Mark.DEATH:
			# Totenkopf: Schädel, Kiefer und zwei Augen.
			_icon.draw_circle(center + Vector2(0, -2.5), 9.5, color, true, -1.0, true)
			_icon.draw_rect(Rect2(center + Vector2(-5.5, 4), Vector2(11, 7)), color)
			for side: float in [-1.0, 1.0]:
				_icon.draw_circle(center + Vector2(side * 3.9, -2), 2.6, UiPalette.INK, true, -1.0, true)
				_icon.draw_line(center + Vector2(side * 1.9, 7), center + Vector2(side * 1.9, 11), UiPalette.INK, 1.4)
		Mark.NEW:
			_icon.draw_line(center - Vector2(9, 0), center + Vector2(9, 0), color, 4.0)
			_icon.draw_line(center - Vector2(0, 9), center + Vector2(0, 9), color, 4.0)

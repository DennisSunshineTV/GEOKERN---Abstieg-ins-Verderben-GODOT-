class_name LevelBriefing
extends Control
## Einsatzvorschau: Levelbild mit Auftrag, Gegnerklasse, Datenkernen, Kernsplittern und den Bestzeiten.
## Unten rechts steht der Fortschritt in diesem Level.

## Gleiche Spaltenbreite in beiden Zeilen, damit die Angaben bündig untereinander stehen.
const COLUMN_WIDTH := 180.0

var _picture := PreviewImage.new()
var _over := Label.new()
var _title := Label.new()
var _objective := Label.new()
var _facts := HBoxContainer.new()
var _values: Array[Label] = []
var _times := HBoxContainer.new()
## Schwierigkeitsgrad -> Bestzeit
var _time_values: Dictionary[SaveData.Difficulty, Label] = {}
var _ring := PercentRing.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_picture)
	_picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_picture.add_shade(Vector2(0.0, 1.0), Vector2(0.0, 0.25), 0.96)
	var text := VBoxContainer.new()
	text.alignment = BoxContainer.ALIGNMENT_END
	text.add_theme_constant_override(&"separation", 4)
	text.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(text)
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	text.offset_left = 36.0
	text.offset_right = -36.0
	text.offset_bottom = -28.0
	add_child(_ring)
	_ring.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	_ring.offset_left = -36.0 - PercentRing.DIAMETER
	_ring.offset_top = -32.0 - PercentRing.DIAMETER
	_ring.offset_right = -36.0
	_ring.offset_bottom = -32.0
	_over.theme_type_variation = &"SectionLabel"
	text.add_child(_over)
	_title.theme_type_variation = &"HeadingLabel"
	_title.add_theme_font_size_override(&"font_size", 64)
	text.add_child(_title)
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(_objective)
	var gap := Control.new()
	gap.custom_minimum_size.y = 14.0
	text.add_child(gap)
	for row: HBoxContainer in [_facts, _times]:
		row.add_theme_constant_override(&"separation", 36)
		text.add_child(row)
	_times.custom_minimum_size.y = 74.0
	for title: String in ["GEGNER", "DATENKERNE", "KERNSPLITTER"]:
		_values.append(_add_fact(_facts, title))
	var titles := {SaveData.Difficulty.EASY: "BESTZEIT LEICHT", SaveData.Difficulty.NORMAL: "BESTZEIT MITTEL", SaveData.Difficulty.HARD: "BESTZEIT SCHWER"}
	for difficulty: SaveData.Difficulty in titles:
		_time_values[difficulty] = _add_fact(_times, titles[difficulty], UiPalette.DIFFICULTY[difficulty])


func show_level(level: LevelData) -> void:
	var progress := GameSession.progress
	_picture.show_picture(level.get_preview() if level.is_built() else null)
	_over.text = "LEVEL %02d" % level.number
	_title.text = level.title.to_upper()
	if not level.is_built():
		_objective.text = "Dieser Einsatz folgt noch."
	else:
		_objective.text = Story.get_level(level.number).get("objective", "")
	_facts.visible = level.is_built()
	_times.visible = level.is_built()
	_ring.visible = level.is_built()
	_ring.percent = progress.get_level_percent(level) if progress else 0.0
	_values[0].text = "Hauptboss" if CampaignData.is_main_boss(level.number) else "Miniboss"
	for difficulty in _time_values:
		var seconds := GameSession.best_times.get_time(difficulty, level.number)
		_time_values[difficulty].text = _format_time(seconds) if seconds >= 0.0 else "–"
	_values[1].text = "%d / %d" % [progress.count_data_cores(level.number) if progress else 0, LevelData.DATA_CORES]
	_values[2].text = "%d / %d" % [progress.count_shards(level.number) if progress else 0, level.count_shards()]


## Kurzer Stand für die Levelliste.
static func get_state_text(level: LevelData) -> String:
	if not level.is_built():
		return "FOLGT"
	if GameSession.progress and GameSession.progress.is_level_completed(level.number):
		return _format_time(GameSession.progress.best_times[level.number])
	return ""


static func _format_time(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(UiPalette.INK, 0.7))


func _add_fact(row: HBoxContainer, title: String, color := UiPalette.MUTED) -> Label:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", -2)
	column.alignment = BoxContainer.ALIGNMENT_END
	column.custom_minimum_size.x = COLUMN_WIDTH
	row.add_child(column)
	var heading := Label.new()
	heading.text = title
	heading.theme_type_variation = &"HintLabel"
	heading.add_theme_font_size_override(&"font_size", 19)
	heading.add_theme_color_override(&"font_color", color)
	column.add_child(heading)
	var value := Label.new()
	value.add_theme_font_size_override(&"font_size", 30)
	column.add_child(value)
	return value

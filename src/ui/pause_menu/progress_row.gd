class_name ProgressRow
extends PanelContainer
## Zeile der Fortschrittstabelle: ein Kapitel, das sich auf- und zuklappen lässt, oder
## eines seiner Level.

signal pressed

const GAP := 20
## Spaltenbreiten der Tabelle. Der Name bekommt den Rest.
const ARROW := 20.0
const NUMERAL := 44.0
const LEVELS := 125.0
const CORES := 165.0
const SHARDS := 190.0
const BAR := 170.0
const PERCENT := 125.0
const LEVEL_FONT := 22
const LEVEL_MARGIN := 4.0

## Kapitel: Sind seine Level zu sehen?
var is_open := false:
	set(value):
		is_open = value
		_arrow.queue_redraw()

var _arrow := Control.new()
var _layout := HBoxContainer.new()
var _is_chapter := false


static func create_chapter(chapter: ChapterData, progress: SaveData) -> ProgressRow:
	var row := ProgressRow.new()
	row._is_chapter = true
	var levels := chapter.levels
	var percent := progress.get_percent(levels)
	var done := ProgressMenu.count_done(levels, progress)
	var color := UiPalette.PAPER if done > 0 or percent > 0.0 else UiPalette.MUTED
	row._add_name(chapter.numeral, UiPalette.AMBER, chapter.title, color)
	row._add_count(LEVELS, done, levels.size(), color)
	row._add_count(CORES, ProgressMenu.count_cores(levels, progress), levels.size() * LevelData.DATA_CORES, color)
	row._add_count(SHARDS, progress.count_shards_in(levels), CampaignData.count_shards(levels), color)
	row._add_percent(percent, color)
	return row


## Namen gesperrter Level bleiben wie in der Kapitelwahl geheim.
static func create_level(level: LevelData, progress: SaveData) -> ProgressRow:
	var row := ProgressRow.new()
	var percent := progress.get_level_percent(level)
	var is_done := progress.is_level_completed(level.number)
	var color := UiPalette.PAPER if is_done or percent > 0.0 else UiPalette.MUTED
	var title := level.title if GameSession.is_admin() or progress.is_level_unlocked(level.number) else BossPage.UNKNOWN
	row._add_name(str(level.number), UiPalette.MUTED, title, color)
	row._add_text("Geschafft" if is_done else "Offen", LEVELS, color if is_done else UiPalette.FAINT)
	row._add_count(CORES, progress.count_data_cores(level.number), LevelData.DATA_CORES, color)
	row._add_count(SHARDS, progress.count_shards(level.number), level.count_shards(), color)
	row._add_percent(percent, color)
	return row


func _init() -> void:
	focus_mode = FOCUS_ALL
	_layout.mouse_filter = MOUSE_FILTER_IGNORE
	_layout.add_theme_constant_override(&"separation", GAP)
	add_child(_layout)
	_arrow.custom_minimum_size.x = ARROW
	_arrow.mouse_filter = MOUSE_FILTER_IGNORE
	_arrow.draw.connect(_draw_arrow)
	_layout.add_child(_arrow)


func _ready() -> void:
	MenuEntry.follow_mouse(self)
	focus_entered.connect(_show_focus)
	focus_exited.connect(_show_focus)
	_show_focus()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if event.is_action_pressed(&"ui_accept") or click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()


func _show_focus() -> void:
	var variation := &"SettingRowFocused" if has_focus() else &"SettingRow"
	if _is_chapter:
		theme_type_variation = variation
		return
	# Level stehen enger und auf dunklerem Grund als ihr Kapitel.
	var style := get_theme_stylebox(&"panel", variation).duplicate() as StyleBoxFlat
	style.content_margin_top = LEVEL_MARGIN
	style.content_margin_bottom = LEVEL_MARGIN
	if not has_focus():
		style.bg_color = Color(UiPalette.INK, 0.5)
	add_theme_stylebox_override(&"panel", style)


## Zeigt nach rechts, aufgeklappt nach unten.
func _draw_arrow() -> void:
	if not _is_chapter:
		return
	var points: PackedVector2Array = [Vector2(-5, -8), Vector2(6, 0), Vector2(-5, 8)]
	_arrow.draw_colored_polygon(Transform2D(PI * 0.5 if is_open else 0.0, _arrow.size * 0.5) * points, UiPalette.AMBER)


func _add_name(number: String, number_color: Color, title: String, color: Color) -> void:
	_add_text(number, NUMERAL, number_color)
	_add_text(title, 0.0, color).size_flags_horizontal = SIZE_EXPAND_FILL


func _add_percent(percent: float, color: Color) -> void:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(BAR, 8.0 if _is_chapter else 5.0)
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.show_percentage = false
	bar.value = percent
	_layout.add_child(bar)
	_add_text(PercentRing.format(percent), PERCENT, color).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


## „3 / 30“, die Gesamtzahl tritt zurück.
func _add_count(width: float, value: int, total: int, color: Color) -> void:
	var cell := HBoxContainer.new()
	cell.mouse_filter = MOUSE_FILTER_IGNORE
	cell.custom_minimum_size.x = width
	cell.add_theme_constant_override(&"separation", 8)
	_layout.add_child(cell)
	_add_text(str(value), 0.0, color, cell)
	var rest := _add_text("/ %d" % total, 0.0, UiPalette.MUTED, cell)
	rest.add_theme_font_size_override(&"font_size", 23 if _is_chapter else 20)
	rest.size_flags_vertical = SIZE_SHRINK_CENTER


func _add_text(text: String, width: float, color: Color, parent: Control = _layout) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = width
	label.add_theme_color_override(&"font_color", color)
	if not _is_chapter:
		label.add_theme_font_size_override(&"font_size", LEVEL_FONT)
	parent.add_child(label)
	return label

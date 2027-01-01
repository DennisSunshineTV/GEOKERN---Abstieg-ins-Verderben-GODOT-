class_name SaveSlot
extends Button
## Ein Speicherplatz als Zeile: Levelbild, Name, Schwierigkeitsgrad, Kapitel, Stand, Zeitpunkt,
## Spielzeit, gefundene Datenkerne und Kernsplitter und Gesamtfortschritt.

const SIZE := Vector2(1200, 130)
const PICTURE_WIDTH := 178.0
const TEXT_LEFT := PICTURE_WIDTH + 24.0
const BAR_SIZE := Vector2(260, 7)
## Platz für „100,00 %“ rechts neben dem Balken.
const PERCENT_WIDTH := 118.0

var _picture := PreviewImage.new()
var _row := Panel.new()
var _title := Label.new()
var _difficulty := Label.new()
var _chapter := Label.new()
var _info := Label.new()
var _date := Label.new()
var _play_time := Label.new()
## Datenkerne und Kernsplitter der ganzen Kampagne.
var _finds := Label.new()
var _total := Label.new()
var _total_bar := ProgressBar.new()
var _percent := Label.new()
## Steht unter dem Namen hinter dem Kapitel, solange dort keine Meldung steht.
var _normal_info := ""


func _init() -> void:
	custom_minimum_size = SIZE
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_row.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_row)
	_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_picture)
	_picture.position = Vector2(5, 0)
	_picture.size = Vector2(PICTURE_WIDTH - 5.0, SIZE.y)
	_add_label(_title, &"", 2.0)
	_add_label(_difficulty, &"HintLabel", 4.0)
	# Steht immer direkt hinter dem Levelnamen.
	_title.resized.connect(func() -> void: _difficulty.position.x = TEXT_LEFT + _title.size.x + 22.0)
	_add_label(_chapter, &"HintLabel", 35.0)
	_chapter.add_theme_color_override(&"font_color", UiPalette.AMBER)
	_add_label(_info, &"HintLabel", 35.0)
	_chapter.resized.connect(_place_info)
	_add_right_label(_date, 4.0)
	_add_right_label(_play_time, 35.0)
	_add_label(_finds, &"HintLabel", 64.0)
	_add_label(_total, &"HintLabel", 93.0)
	_add_right_label(_percent, 93.0)
	_total_bar.show_percentage = false
	_total_bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_total_bar)
	_total_bar.position = Vector2(SIZE.x - 22.0 - PERCENT_WIDTH - BAR_SIZE.x, 106.0)
	_total_bar.size = BAR_SIZE


func _ready() -> void:
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	MenuEntry.follow_mouse(self)
	_refresh()


## [param data] null = freier Platz.
func show_save(slot: int, data: SaveData) -> void:
	_picture.visible = data != null
	for part: Control in [_difficulty, _finds, _total, _total_bar, _percent]:
		part.visible = data != null
	if data == null:
		_title.text = "Platz %d" % slot
		_date.text = ""
		_play_time.text = ""
		_chapter.text = ""
		_normal_info = "Leer"
	else:
		var campaign := GameSession.CAMPAIGN
		var number := maxi(data.checkpoint_level, 1)
		var chapter := campaign.chapters[maxi(campaign.get_chapter_index(number), 0)]
		_picture.show_picture(campaign.get_level(number).get_preview(), false)
		_title.text = campaign.get_level(number).get_display_name()
		_title.reset_size()
		_difficulty.text = data.get_difficulty_name()
		_difficulty.add_theme_color_override(&"font_color", UiPalette.DIFFICULTY[data.difficulty])
		_date.text = _format_date(data.saved_at)
		_play_time.text = "Spielzeit " + format_play_time(data.play_time_seconds)
		_chapter.text = "Kapitel " + chapter.numeral
		_chapter.reset_size()
		_normal_info = "   ·   " + chapter.region + _name_place(data.checkpoint_index)
		var levels := campaign.get_all_levels()
		_finds.text = "Datenkerne (%d von %d)   ·   Kernsplitter (%d von %d)" % [
				data.count_data_cores(), levels.size() * LevelData.DATA_CORES,
				data.count_shards_in(levels), CampaignData.count_shards(levels)]
		_total.text = "Gesamtfortschritt   ·   %d von %d Leveln" % [data.best_times.size(), SaveData.LEVEL_COUNT]
		var percent := data.get_percent(levels)
		_total_bar.value = percent
		_percent.text = PercentRing.format(percent)
	accessibility_name = "Platz %d: %s %s" % [slot, _title.text, _difficulty.text if data else "Leer"]
	show_message("")


## Meldung anstelle der Angaben. Leer = wieder die Angaben.
func show_message(text: String) -> void:
	_chapter.visible = text.is_empty() and not _chapter.text.is_empty()
	_info.text = _normal_info if text.is_empty() else text
	_info.add_theme_color_override(&"font_color", UiPalette.MUTED if text.is_empty() else UiPalette.AMBER)
	_place_info()


## Direkt hinter dem Kapitel, ohne Kapitel ganz links.
func _place_info() -> void:
	_info.position.x = TEXT_LEFT + (_chapter.size.x if _chapter.visible else 0.0)


## Ab einer Stunde abgekürzt, sonst stößt die Zeit an den Namen des Kapitels.
static func format_play_time(seconds: float) -> String:
	var total := int(seconds)
	if total >= 3600:
		return "%d Std. %d Min. %d Sek." % [total / 3600, total / 60 % 60, total % 60]
	return "%s und %s" % [_count(total / 60, "Minute"), _count(total % 60, "Sekunde")]


static func _count(number: int, unit: String) -> String:
	return "%d %s" % [number, unit if number == 1 else unit + "n"]


## Steht hinter dem Kapitelnamen. Am Anfang des Levels leer.
static func _name_place(checkpoint: int) -> String:
	if checkpoint < 0:
		return ""
	return "   ·   " + ("Steuerstand" if checkpoint >= FinalRepair.SAVE_INDEX else "Checkpoint %d" % (checkpoint + 1))


## Unixzeit in die Zeitzone des Rechners umgerechnet.
static func _format_date(time: int) -> String:
	var local := Time.get_datetime_dict_from_unix_time(time + int(Time.get_time_zone_from_system().bias) * 60)
	return "%02d.%02d.%d, %02d:%02d Uhr" % [local.day, local.month, local.year, local.hour, local.minute]


func _add_label(label: Label, variation: StringName, top: float) -> void:
	label.theme_type_variation = variation
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.position = Vector2(TEXT_LEFT, top)
	add_child(label)


func _add_right_label(label: Label, top: float) -> void:
	_add_label(label, &"HintLabel", top)
	label.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE)
	label.grow_horizontal = GROW_DIRECTION_BEGIN
	label.offset_top = top
	label.offset_right = -22.0


func _refresh() -> void:
	var variation := &"SettingRowFocused" if has_focus() else &"SettingRow"
	_row.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"panel", variation))

class_name SaveSlot
extends Button
## Ein Speicherplatz als Zeile: Levelbild, Name, Stand, Zeitpunkt und Spielzeit.

const SIZE := Vector2(1060, 100)
const PICTURE_WIDTH := 178.0
const TEXT_LEFT := PICTURE_WIDTH + 24.0

var _picture := PreviewImage.new()
var _row := Panel.new()
var _title := Label.new()
var _info := Label.new()
var _date := Label.new()
var _play_time := Label.new()
## Zeile unter dem Namen, solange keine Rückfrage offen ist.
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
	_add_label(_title, &"", 16.0)
	_add_label(_info, &"HintLabel", 54.0)
	_add_right_label(_date, 18.0)
	_add_right_label(_play_time, 54.0)


func _ready() -> void:
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	MenuEntry.follow_mouse(self)
	_refresh()


## [param data] null = freier Platz.
func show_save(slot: int, data: SaveData) -> void:
	_picture.visible = data != null
	if data == null:
		_title.text = "Platz %d" % slot
		_date.text = ""
		_play_time.text = ""
		_normal_info = "Leer"
	else:
		var campaign := GameSession.CAMPAIGN
		var number := maxi(data.checkpoint_level, 1)
		var chapter := campaign.chapters[maxi(campaign.get_chapter_index(number), 0)]
		_picture.show_picture(campaign.get_level(number).get_preview(), false)
		_title.text = campaign.get_level(number).get_display_name()
		_date.text = _format_date(data.saved_at)
		_play_time.text = "Spielzeit " + format_play_time(data.play_time_seconds)
		_normal_info = "Kapitel %s   ·   %s   ·   %d / %d Level" % [chapter.numeral, _name_place(data.checkpoint_index),
				data.best_times.size(), SaveData.LEVEL_COUNT]
	accessibility_name = "Platz %d: %s" % [slot, _title.text]
	show_message("")


## Rückfrage oder Meldung anstelle der Angaben. Leer = wieder die Angaben.
func show_message(text: String) -> void:
	_info.text = _normal_info if text.is_empty() else text
	_info.add_theme_color_override(&"font_color", UiPalette.MUTED if text.is_empty() else UiPalette.AMBER)


static func format_play_time(seconds: float) -> String:
	var minutes := int(seconds) / 60
	if minutes < 60:
		return "%d Min." % minutes
	return "%d Std. %02d Min." % [minutes / 60, minutes % 60]


static func _name_place(checkpoint: int) -> String:
	if checkpoint < 0:
		return "Levelanfang"
	return "Steuerstand" if checkpoint >= FinalRepair.SAVE_INDEX else "Rücksetzpunkt %d" % (checkpoint + 1)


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

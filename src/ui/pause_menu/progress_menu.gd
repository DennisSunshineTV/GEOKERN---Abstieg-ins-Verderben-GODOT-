class_name ProgressMenu
extends PanelContainer
## Fortschritt je Kapitel und insgesamt. Gezählt werden abgeschlossene Level.

signal closed

const WIDTH := 900.0

var _back := MenuEntry.new()


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	add_child(box)
	var title := Label.new()
	title.text = "KAPITELFORTSCHRITT"
	title.theme_type_variation = &"HeadingLabel"
	box.add_child(title)
	var progress := GameSession.progress if GameSession.progress else SaveData.new()
	var campaign := GameSession.CAMPAIGN
	var current := campaign.get_chapter_index(GameSession.current_level)
	var all: Array[LevelData] = []
	for index in campaign.chapters.size():
		var chapter := campaign.chapters[index]
		all.append_array(chapter.levels)
		box.add_child(_create_row("%s   %s" % [chapter.numeral, chapter.title], chapter.levels, progress, index == current))
	var heading := Label.new()
	heading.text = "GESAMTFORTSCHRITT"
	heading.theme_type_variation = &"SectionLabel"
	heading.custom_minimum_size.y = 46.0
	heading.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	box.add_child(heading)
	box.add_child(_create_row("Alle Kapitel", all, progress, false))
	_back.theme_type_variation = &"MenuEntrySlim"
	_back.name = "Back"
	_back.text = "ZURÜCK"
	_back.pressed.connect(closed.emit)
	box.add_child(_back)


func focus_first() -> void:
	_back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


## Anteil abgeschlossener Level in ganzen Prozent. 100 erst, wenn wirklich alle geschafft sind.
static func get_percent(levels: Array[LevelData], progress: SaveData) -> int:
	return floori(100.0 * _count_done(levels, progress) / maxi(levels.size(), 1))


static func _count_done(levels: Array[LevelData], progress: SaveData) -> int:
	return levels.filter(func(level: LevelData) -> bool: return progress.is_level_completed(level.number)).size()


func _create_row(title: String, levels: Array[LevelData], progress: SaveData, is_current: bool) -> PanelContainer:
	var row := PanelContainer.new()
	row.theme_type_variation = &"SettingRowFocused" if is_current else &"SettingRow"
	row.custom_minimum_size.x = WIDTH
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override(&"separation", 24)
	row.add_child(layout)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.add_theme_constant_override(&"separation", 0)
	layout.add_child(texts)
	var name_label := Label.new()
	name_label.text = title
	texts.add_child(name_label)
	var cores := 0
	for level in levels:
		cores += progress.count_data_cores(level.number)
	var info := Label.new()
	info.theme_type_variation = &"HintLabel"
	info.text = "%d von %d Leveln   ·   %d von %d Datenkernen" % [_count_done(levels, progress), levels.size(),
			cores, levels.size() * LevelBriefing.DATA_CORES]
	texts.add_child(info)
	var percent := get_percent(levels, progress)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(240, 8)
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.value = percent
	layout.add_child(bar)
	var value := Label.new()
	value.text = "%d %%" % percent
	value.custom_minimum_size.x = 90.0
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	layout.add_child(value)
	return row

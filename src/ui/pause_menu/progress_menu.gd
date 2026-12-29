class_name ProgressMenu
extends PanelContainer
## Fortschritt insgesamt, je Kapitel und je Level: was geschafft und eingesammelt ist.
## Höchstens ein Kapitel ist aufgeklappt, am Anfang das aktuelle.

signal closed

const WIDTH := 1330.0
## Höhe der Liste. Was nicht hineinpasst, wird gescrollt.
const LIST_HEIGHT := 594.0
## Platz rechts für den Rollbalken.
const SCROLL_SPACE := 18

var _back := MenuEntry.new()
var _scroll := ScrollContainer.new()
var _chapters: Array[ProgressRow] = []
## Die Level je Kapitel, nur eine Liste ist sichtbar.
var _lists: Array[VBoxContainer] = []
var _first := 0


func _ready() -> void:
	var progress := GameSession.progress if GameSession.progress else SaveData.new()
	var campaign := GameSession.CAMPAIGN
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = WIDTH
	box.add_theme_constant_override(&"separation", 6)
	add_child(box)
	box.add_child(_create_summary(campaign.get_all_levels(), progress))
	box.add_child(_create_space(10.0))
	box.add_child(_create_header())
	_scroll.custom_minimum_size.y = LIST_HEIGHT
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.follow_focus = true
	box.add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_right", SCROLL_SPACE - int(_scroll.get_v_scroll_bar().get_combined_minimum_size().x))
	_scroll.add_child(margin)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 6)
	margin.add_child(rows)
	for index in campaign.chapters.size():
		_add_chapter(rows, campaign.chapters[index], progress)
	box.add_child(_create_space(10.0))
	_back.theme_type_variation = &"MenuEntrySlim"
	_back.name = "Back"
	_back.text = "ZURÜCK"
	_back.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_back.custom_minimum_size.x = 300.0
	_back.pressed.connect(closed.emit)
	box.add_child(_back)
	# Im Hauptmenü gilt das Level, bei dem es weitergeht.
	var level := GameSession.current_level if get_tree().current_scene is Level else progress.last_played_level
	_first = maxi(campaign.get_chapter_index(level), 0)
	_toggle(_first)


func focus_first() -> void:
	_chapters[_first].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


static func count_done(levels: Array[LevelData], progress: SaveData) -> int:
	return levels.filter(func(level: LevelData) -> bool: return progress.is_level_completed(level.number)).size()


static func count_cores(levels: Array[LevelData], progress: SaveData) -> int:
	var count := 0
	for level in levels:
		count += progress.count_data_cores(level.number)
	return count


## Kopf der Seite: links die Kennzahlen aller Kapitel, rechts der Gesamtfortschritt im Ring.
func _create_summary(levels: Array[LevelData], progress: SaveData) -> HBoxContainer:
	var summary := HBoxContainer.new()
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.size_flags_vertical = SIZE_SHRINK_CENTER
	texts.add_theme_constant_override(&"separation", 14)
	summary.add_child(texts)
	var title := Label.new()
	title.text = "FORTSCHRITT"
	title.theme_type_variation = &"HeadingLabel"
	texts.add_child(title)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override(&"separation", int(StatColumn.LINE_GAP * 2.0))
	texts.add_child(stats)
	_add_stat(stats, "LEVEL", count_done(levels, progress), levels.size())
	_add_stat(stats, "DATENKERNE", count_cores(levels, progress), levels.size() * LevelData.DATA_CORES, HudDrawing.DATA)
	_add_stat(stats, "KERNSPLITTER", progress.count_shards_in(levels), CampaignData.count_shards(levels), UiPalette.SHARD)
	var total := VBoxContainer.new()
	total.add_theme_constant_override(&"separation", 6)
	summary.add_child(total)
	var heading := Label.new()
	heading.theme_type_variation = &"StatTitle"
	heading.text = "GESAMT"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total.add_child(heading)
	var ring := PercentRing.new()
	ring.percent = progress.get_percent(levels)
	ring.size_flags_horizontal = SIZE_SHRINK_CENTER
	total.add_child(ring)
	return summary


func _add_stat(parent: Control, title: String, value: int, total: int, mark := Color.TRANSPARENT) -> void:
	var column := StatColumn.new()
	column.title = title
	column.mark = mark
	column.tint = UiPalette.LEVEL
	column.is_shard = mark == UiPalette.SHARD
	parent.add_child(column)
	column.show_value(str(value), str(total))


func _create_header() -> MarginContainer:
	var header := MarginContainer.new()
	var style := get_theme_stylebox(&"panel", &"SettingRow")
	header.add_theme_constant_override(&"margin_left", int(style.get_margin(SIDE_LEFT)))
	header.add_theme_constant_override(&"margin_right", int(style.get_margin(SIDE_RIGHT)) + SCROLL_SPACE)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override(&"separation", ProgressRow.GAP)
	header.add_child(layout)
	var columns: Dictionary[String, float] = {"KAPITEL": 0.0, "LEVEL": ProgressRow.LEVELS, "DATENKERNE": ProgressRow.CORES,
			"KERNSPLITTER": ProgressRow.SHARDS, "FORTSCHRITT": ProgressRow.BAR + ProgressRow.GAP + ProgressRow.PERCENT}
	for text in columns:
		var label := Label.new()
		label.theme_type_variation = &"StatTitle"
		label.text = text
		label.custom_minimum_size.x = columns[text]
		if columns[text] <= 0.0:
			label.size_flags_horizontal = SIZE_EXPAND_FILL
		layout.add_child(label)
	return header


func _add_chapter(parent: Control, chapter: ChapterData, progress: SaveData) -> void:
	var row := ProgressRow.create_chapter(chapter, progress)
	row.pressed.connect(_toggle.bind(_chapters.size()))
	parent.add_child(row)
	_chapters.append(row)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 2)
	list.hide()
	for level in chapter.levels:
		list.add_child(ProgressRow.create_level(level, progress))
	parent.add_child(list)
	_lists.append(list)


## Klappt ein Kapitel auf und die anderen zu. Ist es schon offen, geht es zu.
func _toggle(index: int) -> void:
	for other in _chapters.size():
		_chapters[other].is_open = other == index and not _chapters[other].is_open
		_lists[other].visible = _chapters[other].is_open
	_link_rows()
	if _chapters[index].is_open:
		_show_chapter.call_deferred(index)


## Rollt so, dass möglichst viele Level des Kapitels zu sehen sind.
func _show_chapter(index: int) -> void:
	await get_tree().process_frame
	_scroll.scroll_vertical = int(_chapters[index].position.y)


## Hoch und runter führen durch alle sichtbaren Zeilen und am Ende zu "Zurück".
func _link_rows() -> void:
	var order: Array[Control] = []
	for index in _chapters.size():
		order.append(_chapters[index])
		if _chapters[index].is_open:
			for row: Control in _lists[index].get_children():
				order.append(row)
	order.append(_back)
	for k in order.size():
		order[k].focus_neighbor_top = order[maxi(k - 1, 0)].get_path()
		order[k].focus_neighbor_bottom = order[mini(k + 1, order.size() - 1)].get_path()
		for side: Side in [SIDE_LEFT, SIDE_RIGHT]:
			order[k].set_focus_neighbor(side, order[k].get_path())


func _create_space(height: float) -> Control:
	var space := Control.new()
	space.custom_minimum_size.y = height
	return space

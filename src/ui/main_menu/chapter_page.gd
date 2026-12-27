class_name ChapterPage
extends Control
## Kapitelwahl: oben die fünf Kapitel, links ihre zehn Level untereinander, rechts die
## Einsatzvorschau zum gewählten Level. Links, rechts und die Schultertasten blättern.

const LIST_WIDTH := 640.0
const TOP := 156.0
const ROW_HEIGHT := 60.0
const ROW_GAP := 4

var _chapter := 0
## Zuletzt gewählte Zeile, bleibt beim Blättern erhalten.
var _row := 0
var _tabs := TabStrip.new()
var _entries: Array[MenuEntry] = []
var _region := Label.new()
var _briefing := LevelBriefing.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_add_tabs()
	_region.theme_type_variation = &"SectionLabel"
	_region.position = Vector2(4.0, 92.0)
	add_child(_region)
	_add_list()
	add_child(_briefing)
	_briefing.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_briefing.anchor_bottom = 0.0
	_briefing.offset_left = LIST_WIDTH + 50.0
	_briefing.offset_top = TOP
	_briefing.offset_bottom = TOP + ROW_HEIGHT * 10.0 + ROW_GAP * 9.0


## Beginnt beim zuletzt gespielten Level.
func open() -> void:
	var campaign := GameSession.CAMPAIGN
	var number := GameSession.progress.last_played_level if GameSession.progress else 1
	var chapter := maxi(campaign.get_chapter_index(number), 0)
	_row = maxi(campaign.chapters[chapter].levels.find(campaign.get_level(number)), 0)
	if chapter == _tabs.current:
		_show_chapter(chapter)
	else:
		_tabs.select(chapter, true)


func _add_tabs() -> void:
	var titles := PackedStringArray()
	for chapter in GameSession.CAMPAIGN.chapters:
		titles.append("%s   %s" % [chapter.numeral, chapter.title])
	add_child(_tabs)
	_tabs.uses_arrows = true
	_tabs.setup(titles)
	_tabs.selected.connect(_show_chapter)


func _add_list() -> void:
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", ROW_GAP)
	list.position = Vector2(0.0, TOP)
	list.size.x = LIST_WIDTH
	add_child(list)
	for index in 10:
		var entry := MenuEntry.new()
		entry.theme_type_variation = &"MenuEntrySlim"
		entry.custom_minimum_size = Vector2(LIST_WIDTH, ROW_HEIGHT)
		entry.clip_text = true
		entry.focus_entered.connect(_select_row.bind(index))
		entry.pressed.connect(_play)
		list.add_child(entry)
		_entries.append(entry)
	# Oben und unten geht es im Kreis.
	_entries[0].focus_neighbor_top = _entries[-1].get_path()
	_entries[-1].focus_neighbor_bottom = _entries[0].get_path()


func _show_chapter(index: int) -> void:
	_chapter = index
	var chapter := GameSession.CAMPAIGN.chapters[index]
	_region.text = "KAPITEL %s   /   %s" % [chapter.numeral, chapter.region.to_upper()]
	for k in _entries.size():
		_fill_entry(_entries[k], chapter.levels[k])
	_entries[_row].grab_focus()
	_select_row(_row)


func _fill_entry(entry: MenuEntry, level: LevelData) -> void:
	var is_open := GameSession.is_level_unlocked(level.number) and level.is_built()
	entry.text = "%02d   %s" % [level.number, level.title.to_upper()]
	# Gesperrte Level bleiben anwählbar, damit man ihre Vorschau sieht.
	entry.disabled = not is_open
	entry.focus_mode = FOCUS_ALL
	entry.detail = LevelBriefing.get_state_text(level)
	entry.refresh()


func _select_row(index: int) -> void:
	_row = index
	_briefing.show_level(GameSession.CAMPAIGN.chapters[_chapter].levels[index])


func _play() -> void:
	GameSession.play_level(GameSession.CAMPAIGN.chapters[_chapter].levels[_row].number)

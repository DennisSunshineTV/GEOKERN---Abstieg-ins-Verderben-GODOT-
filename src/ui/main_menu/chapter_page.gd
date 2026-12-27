class_name ChapterPage
extends Control
## Kapitelwahl: oben die fünf Kapitel, links ihre zehn Level untereinander, rechts die
## Einsatzvorschau zum gewählten Level. Links, rechts und die Schultertasten blättern.
## Gesperrte Level und Kapitel ohne offenes Level fehlen, im Admin-Modus ist alles da.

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
	if not GameSession.is_level_unlocked(number):
		number = GameSession.progress.highest_unlocked_level
	for index in campaign.chapters.size():
		_tabs.set_tab_visible(index, campaign.chapters[index].levels.any(
				func(level: LevelData) -> bool: return GameSession.is_level_unlocked(level.number)))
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


func _show_chapter(index: int) -> void:
	_chapter = index
	var chapter := GameSession.CAMPAIGN.chapters[index]
	_region.text = "KAPITEL %s   /   %s" % [chapter.numeral, chapter.region.to_upper()]
	for k in _entries.size():
		_fill_entry(_entries[k], chapter.levels[k])
	var shown := _entries.filter(func(entry: MenuEntry) -> bool: return entry.visible)
	# Oben und unten geht es im Kreis.
	for entry: MenuEntry in shown:
		entry.focus_neighbor_top = NodePath()
		entry.focus_neighbor_bottom = NodePath()
	shown[0].focus_neighbor_top = shown[-1].get_path()
	shown[-1].focus_neighbor_bottom = shown[0].get_path()
	if not _entries[_row].visible:
		_row = _entries.find(shown[-1])
	_entries[_row].grab_focus()
	_select_row(_row)


func _fill_entry(entry: MenuEntry, level: LevelData) -> void:
	entry.visible = GameSession.is_level_unlocked(level.number)
	entry.text = "%02d   %s" % [level.number, level.title.to_upper()]
	# Noch nicht gebaute Level bleiben anwählbar, damit man ihre Vorschau sieht.
	entry.disabled = not level.is_built()
	entry.focus_mode = FOCUS_ALL
	entry.detail = LevelBriefing.get_state_text(level)
	entry.refresh()


func _select_row(index: int) -> void:
	_row = index
	_briefing.show_level(GameSession.CAMPAIGN.chapters[_chapter].levels[index])


func _play() -> void:
	GameSession.play_level(GameSession.CAMPAIGN.chapters[_chapter].levels[_row].number)

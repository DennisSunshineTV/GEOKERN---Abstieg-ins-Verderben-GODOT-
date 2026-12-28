class_name BossPage
extends Control
## Bossauswahl: oben die fünf Kapitel, links ihre zehn Bosse, rechts Bild und Name mit den
## drei Schwierigkeitsgraden und ihren Bestzeiten. Einen Boss auswählen führt nach rechts
## zum Schwierigkeitsgrad, „Zurück“ wieder zur Liste. Gesperrte Bosse bleiben sichtbar.

const TITLES: Dictionary[SaveData.Difficulty, String] = {
	SaveData.Difficulty.EASY: "Leicht", SaveData.Difficulty.NORMAL: "Mittel", SaveData.Difficulty.HARD: "Schwer",
}
const UNKNOWN := "???"
const LOCKED := "Gesperrt: Level %d auf %s schaffen"
## Unter dem Bild geht die Fläche dunkel weiter, damit der Text den Boss nicht verdeckt.
const EXTRA_HEIGHT := 82.0
const GRADE_HEIGHT := 50.0
const TIME_WIDTH := 150.0
const TEXT_SIZE := 22
## Steht unten rechts unter der Fläche.
const INFO := "Einen Boss kannst du hier nur auf dem jeweiligen Schwierigkeitsgrad herausfordern, auf dem du sein Level in der Kampagne geschafft hast. Für alle drei Schwierigkeitsgrade brauchst du also drei Spielstände: eine Kampagne auf Leicht, eine auf Mittel und eine auf Schwer."
const INFO_SIZE := 20

var _chapter := 0
## Zuletzt gewählte Zeile, bleibt beim Blättern erhalten.
var _row := 0
var _tabs := TabStrip.new()
var _region := Label.new()
var _entries: Array[MenuEntry] = []
var _picture := PreviewImage.new()
var _over := Label.new()
var _title := Label.new()
var _epithet := Label.new()
var _description := Label.new()
var _weakness := RichTextLabel.new()
var _time_heading := Label.new()
var _info := RichTextLabel.new()
var _grades: Dictionary[SaveData.Difficulty, MenuEntry] = {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var titles := PackedStringArray()
	for chapter in GameSession.CAMPAIGN.chapters:
		titles.append("%s   %s" % [chapter.numeral, chapter.title])
	add_child(_tabs)
	_tabs.setup(titles)
	_tabs.selected.connect(_show_chapter)
	_region.theme_type_variation = &"SectionLabel"
	_region.position = Vector2(4.0, 92.0)
	add_child(_region)
	_add_list()
	_add_panel()


## Beginnt beim zuletzt bekämpften Boss, sonst beim weitesten freien.
func open() -> void:
	var number := GameSession.returning_boss
	GameSession.returning_boss = 0
	if number == 0:
		number = 1
		for level in range(1, SaveData.LEVEL_COUNT + 1):
			if _is_available(level) and not GameSession.is_admin():
				number = level
	var campaign := GameSession.CAMPAIGN
	var chapter := maxi(campaign.get_chapter_index(number), 0)
	_row = maxi(campaign.chapters[chapter].levels.find(campaign.get_level(number)), 0)
	if chapter == _tabs.current:
		_show_chapter(chapter)
	else:
		_tabs.select(chapter, true)


func _unhandled_input(event: InputEvent) -> void:
	# Vom Schwierigkeitsgrad führt "Zurück" erst wieder zur Liste.
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel") \
			and _grades.values().has(get_viewport().gui_get_focus_owner()):
		get_viewport().set_input_as_handled()
		_entries[_row].grab_focus()


func _add_list() -> void:
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", ChapterPage.ROW_GAP)
	list.position = Vector2(0.0, ChapterPage.TOP)
	list.size.x = ChapterPage.LIST_WIDTH
	add_child(list)
	for index in 10:
		var entry := _create_entry(ChapterPage.LIST_WIDTH)
		entry.focus_entered.connect(_select_row.bind(index))
		entry.pressed.connect(_choose_grade)
		list.add_child(entry)
		_entries.append(entry)
	# Oben und unten geht es im Kreis.
	_link(_entries[0], SIDE_TOP, _entries[-1])
	_link(_entries[-1], SIDE_BOTTOM, _entries[0])
	for entry in _entries:
		_link(entry, SIDE_LEFT, entry)


func _add_panel() -> void:
	add_child(_picture)
	_picture.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_picture.offset_left = ChapterPage.LIST_WIDTH + 50.0
	_picture.offset_top = ChapterPage.TOP
	_picture.offset_bottom = ChapterPage.TOP + ChapterPage.ROW_HEIGHT * 10.0 + ChapterPage.ROW_GAP * 9.0
	# Zweimal: Hinter den drei Zeilen fast schwarz, oben bleibt der Boss frei.
	_picture.add_shade(Vector2(0.0, 1.0), Vector2(0.0, 0.1), 0.97)
	_picture.add_shade(Vector2(0.0, 0.85), Vector2(0.0, 0.25), 0.8)
	var ground := ColorRect.new()
	ground.color = UiPalette.INK
	ground.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(ground)
	ground.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	ground.offset_left = _picture.offset_left
	ground.offset_top = _picture.offset_bottom
	ground.offset_bottom = _picture.offset_bottom + EXTRA_HEIGHT
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override(&"separation", 4)
	box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(box)
	box.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	box.offset_left = _picture.offset_left + 36.0
	box.offset_right = -36.0
	box.offset_top = _picture.offset_top
	box.offset_bottom = ground.offset_bottom - 22.0
	_over.theme_type_variation = &"SectionLabel"
	box.add_child(_over)
	_title.theme_type_variation = &"HeadingLabel"
	_title.add_theme_font_size_override(&"font_size", 58)
	box.add_child(_title)
	_epithet.add_theme_color_override(&"font_color", UiPalette.AMBER)
	box.add_child(_epithet)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.add_theme_font_size_override(&"font_size", TEXT_SIZE)
	box.add_child(_description)
	_weakness.bbcode_enabled = true
	_weakness.fit_content = true
	_weakness.scroll_active = false
	_weakness.mouse_filter = MOUSE_FILTER_IGNORE
	_weakness.add_theme_font_size_override(&"normal_font_size", TEXT_SIZE)
	_weakness.add_theme_color_override(&"default_color", UiPalette.PAPER)
	_add_gap(box, 4.0)
	box.add_child(_weakness)
	_add_gap(box, 4.0)
	# Einmal als Überschrift, darunter stehen die Zeiten in einer Spalte.
	_time_heading.theme_type_variation = &"StatTitle"
	_time_heading.text = "BESTZEIT"
	_time_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time_heading.custom_minimum_size.x = TIME_WIDTH
	var line := MarginContainer.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.size_flags_horizontal = SIZE_SHRINK_END
	line.add_theme_constant_override(&"margin_right", int(get_theme_stylebox(&"normal", &"MenuEntrySlim").content_margin_right))
	line.add_child(_time_heading)
	box.add_child(line)
	for difficulty in TITLES:
		var entry := _create_entry(0.0)
		entry.custom_minimum_size.y = GRADE_HEIGHT
		entry.name = TITLES[difficulty]
		entry.text = TITLES[difficulty].to_upper()
		entry.tint = UiPalette.DIFFICULTY[difficulty]
		entry.pressed.connect(_start.bind(difficulty))
		box.add_child(entry)
		_grades[difficulty] = entry
	_link(_grades[SaveData.Difficulty.EASY], SIDE_TOP, _grades[SaveData.Difficulty.HARD])
	_link(_grades[SaveData.Difficulty.HARD], SIDE_BOTTOM, _grades[SaveData.Difficulty.EASY])
	for entry: MenuEntry in _grades.values():
		_link(entry, SIDE_RIGHT, entry)
	_info.bbcode_enabled = true
	_info.fit_content = true
	_info.scroll_active = false
	_info.mouse_filter = MOUSE_FILTER_IGNORE
	_info.add_theme_font_size_override(&"normal_font_size", INFO_SIZE)
	_info.add_theme_color_override(&"default_color", UiPalette.MUTED)
	_info.text = "[color=#%s]Info:[/color]  %s" % [UiPalette.AMBER.to_html(false), INFO]
	add_child(_info)
	_info.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_info.offset_left = box.offset_left
	_info.offset_right = _picture.offset_right
	_info.offset_top = ground.offset_bottom + 14.0
	_info.offset_bottom = _info.offset_top


static func _add_gap(box: Control, height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(gap)


func _create_entry(width: float) -> MenuEntry:
	var entry := MenuEntry.new()
	entry.theme_type_variation = &"MenuEntrySlim"
	entry.custom_minimum_size = Vector2(width, ChapterPage.ROW_HEIGHT)
	entry.clip_text = true
	return entry


static func _link(from: Control, side: Side, to: Control) -> void:
	from.set_focus_neighbor(side, from.get_path_to(to))


func _show_chapter(index: int) -> void:
	_chapter = index
	var chapter := GameSession.CAMPAIGN.chapters[index]
	_region.text = "KAPITEL %s   /   %s" % [chapter.numeral, chapter.region.to_upper()]
	for k in _entries.size():
		var number := chapter.levels[k].number
		var entry := _entries[k]
		entry.disabled = not _is_available(number)
		entry.text = "%02d   %s" % [number, UNKNOWN if entry.disabled else BossNames.get_title(number)]
		entry.detail = "GESPERRT" if entry.disabled else ""
		# Auch gesperrte Bosse sind anwählbar, damit man sieht, was fehlt.
		entry.focus_mode = FOCUS_ALL
		entry.refresh()
	_entries[_row].grab_focus()
	_select_row(_row)


func _select_row(index: int) -> void:
	_row = index
	var level := GameSession.CAMPAIGN.chapters[_chapter].levels[index]
	var is_known := _is_available(level.number)
	_picture.show_picture(BossNames.get_picture(level.number) if is_known else level.get_preview())
	_over.text = "%s   /   LEVEL %02d   %s" % ["HAUPTBOSS" if CampaignData.is_main_boss(level.number) else "MINIBOSS",
			level.number, level.title.to_upper()]
	_title.text = BossNames.get_title(level.number) if is_known else UNKNOWN
	_epithet.text = BossNames.get_epithet(level.number) if is_known else "Besiege ihn zuerst in der Kampagne."
	_description.visible = is_known
	_weakness.visible = is_known
	_time_heading.visible = is_known
	if is_known:
		_description.text = BossNames.get_description(level.number)
		_weakness.text = "[color=#%s]Schwachstelle:[/color]  %s" % [UiPalette.AMBER.to_html(false), BossNames.get_weakness(level.number)]
	for difficulty in _grades:
		var entry := _grades[difficulty]
		entry.disabled = not GameSession.is_boss_unlocked(level.number, difficulty)
		entry.focus_mode = FOCUS_ALL
		entry.detail_width = _get_lock_width(level.number) if entry.disabled else TIME_WIDTH
		entry.detail_alignment = HORIZONTAL_ALIGNMENT_LEFT if entry.disabled else HORIZONTAL_ALIGNMENT_CENTER
		if entry.disabled:
			entry.detail = LOCKED % [level.number, TITLES[difficulty]]
		else:
			entry.detail = BestTimes.format(GameSession.boss_times.get_time(difficulty, level.number))
		entry.refresh()
		_link(entry, SIDE_LEFT, _entries[index])
	_link(_entries[index], SIDE_RIGHT, _grades[_get_first_grade(level.number)])


## So breit wie der längste der drei Texte, damit alle untereinander an derselben Stelle beginnen.
func _get_lock_width(number: int) -> float:
	var font := get_theme_font(&"font", &"HintLabel")
	var font_size := get_theme_font_size(&"font_size", &"HintLabel")
	var width := 0.0
	for title: String in TITLES.values():
		width = maxf(width, font.get_string_size(LOCKED % [number, title], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return ceilf(width)


func _choose_grade() -> void:
	_grades[_get_first_grade(_get_number())].grab_focus()


## Der Schwierigkeitsgrad der Kampagne, sonst der höchste freie.
func _get_first_grade(number: int) -> SaveData.Difficulty:
	var wanted := GameSession.progress.difficulty if GameSession.progress else SaveData.Difficulty.NORMAL
	if GameSession.is_boss_unlocked(number, wanted):
		return wanted
	var best := SaveData.Difficulty.EASY
	for difficulty in TITLES:
		if GameSession.is_boss_unlocked(number, difficulty):
			best = difficulty
	return best


func _start(difficulty: SaveData.Difficulty) -> void:
	GameSession.start_boss_fight(_get_number(), difficulty)


func _get_number() -> int:
	return GameSession.CAMPAIGN.chapters[_chapter].levels[_row].number


static func _is_available(number: int) -> bool:
	return TITLES.keys().any(func(difficulty: SaveData.Difficulty) -> bool:
		return GameSession.is_boss_unlocked(number, difficulty))

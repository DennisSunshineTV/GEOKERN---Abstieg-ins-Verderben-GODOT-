class_name CreditsPage
extends TextPage
## „Lizenzen“ im Hauptmenü: wer das Spiel gemacht hat, womit es entstanden ist, die Lizenzen
## der Engine und der Abspann zum Ansehen. Texte in [Credits].

const TITLES: PackedStringArray = ["Mitwirkende", "KI und Godot", "Lizenzen", "Abspann"]
const LICENSES := 2
const ROLL := 3
const ROLE_WIDTH := 440.0
const NAME_SIZE := 27
const NOTE_SIZE := 21
const LICENSE_SIZE := 18

var _play := MenuEntry.new()


func _init() -> void:
	super("LIZENZEN", TITLES)


func _fill() -> void:
	_add_part(_pages[0], "Spieleentwickler", Credits.DEVELOPER)
	var developer := _pages[0].get_child(-1) as Label
	developer.theme_type_variation = &"HeadingLabel"
	developer.remove_theme_font_size_override(&"font_size")
	for role in Credits.ROLES:
		_add_role(role[0], role[1])
	_add_part(_pages[0], "Urheberrecht", Credits.COPYRIGHT, UiPalette.AMBER, UiPalette.PAPER, 20.0)
	for part in Credits.get_making():
		_add_part(_pages[1], part[0], part[1], UiPalette.AMBER, UiPalette.PAPER, 20.0)
	_add_part(_pages[ROLL], "Nach Level 50", "Wenn der letzte Boss besiegt und die Erde gerettet ist, läuft dieser Abspann. Hier kannst du ihn dir jederzeit ansehen.")
	var gap := Control.new()
	gap.custom_minimum_size.y = 16.0
	_pages[ROLL].add_child(gap)
	_play.theme_type_variation = &"MenuEntrySlim"
	_play.name = "PlayRoll"
	_play.text = "ABSPANN ANSEHEN"
	_play.custom_minimum_size.x = 420.0
	_play.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_play.pressed.connect(_play_roll)
	# Linksbündig mit „Zurück“, sonst springen links und rechts dorthin, statt zu blättern.
	_pages[ROLL].add_child(_play)


## Die Lizenzen sind sehr lang und entstehen erst, wenn sie jemand lesen will.
func _show_page(index: int) -> void:
	if index == LICENSES and _pages[index].get_child_count() == 0:
		_add_part(_pages[index], "Verwendete Software", Credits.LICENSE_NOTE)
		_add_license("Godot Engine", Engine.get_license_text())
		_add_license("Bausteine der Engine", Credits.get_components())
		var licenses := Engine.get_license_info()
		for id: String in licenses:
			_add_license(id, licenses[id])
	super(index)
	# Die kurze Seite rollt nicht, und der Schein um die Auswahl soll ganz zu sehen sein.
	_scroll.clip_contents = index != ROLL
	# Nur hier gibt es über „Zurück“ noch etwas auszuwählen.
	_back.focus_neighbor_top = _back.get_path_to(_play) if index == ROLL else ^"."
	_play.focus_neighbor_top = ^"."
	_play.focus_neighbor_bottom = _play.get_path_to(_back)
	if index == ROLL:
		_play.grab_focus()
	elif not _back.has_focus():
		_back.grab_focus()


## Solange der Abspann läuft, ist die Seite versteckt und nimmt keine Eingaben an.
func _play_roll() -> void:
	var roll := CreditsRoll.new()
	add_sibling(roll)
	hide()
	await roll.play()
	roll.queue_free()
	show()
	_play.grab_focus()


func _add_role(role: String, note: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 20)
	var title := Label.new()
	title.text = role
	title.custom_minimum_size.x = ROLE_WIDTH
	title.size_flags_vertical = SIZE_SHRINK_BEGIN
	title.add_theme_font_size_override(&"font_size", NAME_SIZE)
	title.add_theme_color_override(&"font_color", UiPalette.MUTED)
	row.add_child(title)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", -4)
	var name_label := Label.new()
	name_label.text = Credits.DEVELOPER
	name_label.add_theme_font_size_override(&"font_size", NAME_SIZE)
	name_label.add_theme_color_override(&"font_color", UiPalette.PAPER)
	column.add_child(name_label)
	var note_label := Label.new()
	note_label.text = note
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label.add_theme_font_size_override(&"font_size", NOTE_SIZE)
	note_label.add_theme_color_override(&"font_color", UiPalette.MUTED)
	column.add_child(note_label)
	row.add_child(column)
	_pages[0].add_child(row)


func _add_license(title: String, text: String) -> void:
	_add_part(_pages[LICENSES], title, text.strip_edges(), UiPalette.AMBER, UiPalette.MUTED, 24.0)
	(_pages[LICENSES].get_child(-1) as Label).add_theme_font_size_override(&"font_size", LICENSE_SIZE)

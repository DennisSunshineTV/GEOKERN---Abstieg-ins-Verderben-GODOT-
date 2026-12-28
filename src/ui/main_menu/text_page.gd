class_name TextPage
extends PanelContainer
## Fenster mit Reitern und langen Texten im Hauptmenü, Grundlage für [StoryPage] und
## [CreditsPage]. Man rollt mit hoch und runter oder dem Mausrad.

signal closed

const WIDTH := 1360.0
## Fest, damit das Fenster beim Blättern nicht springt.
const PAGE_HEIGHT := 652.0
const TEXT_SIZE := 24
## Platz rechts für den Rollbalken.
const SCROLL_SPACE := 30
## Rollen mit hoch und runter, in Pixeln je Sekunde.
const SCROLL_SPEED := 700.0
## So viel schneller rollt es, wenn man länger gedrückt hält.
const SCROLL_BOOST := 3.0

var _title: String
var _titles: PackedStringArray
var _tabs := TabStrip.new()
var _pages: Array[VBoxContainer] = []
var _back := MenuEntry.new()
var _scroll := ScrollContainer.new()
var _hint := Label.new()
## Genaue Stelle, der Rollbalken kennt nur ganze Pixel.
var _place := 0.0
## Wie lange schon gerollt wird, in Sekunden.
var _held := 0.0


func _init(title: String, titles: PackedStringArray) -> void:
	_title = title
	_titles = titles


func _ready() -> void:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = WIDTH
	box.add_theme_constant_override(&"separation", 10)
	add_child(box)
	var title := Label.new()
	title.text = _title
	title.theme_type_variation = &"HeadingLabel"
	box.add_child(title)
	_tabs.uses_arrows = true
	_tabs.setup(_titles)
	box.add_child(_tabs)
	_scroll.custom_minimum_size.y = PAGE_HEIGHT
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	var content := MarginContainer.new()
	content.size_flags_horizontal = SIZE_EXPAND_FILL
	content.add_theme_constant_override(&"margin_right", SCROLL_SPACE)
	content.add_theme_constant_override(&"margin_bottom", 6)
	_scroll.add_child(content)
	for index in _titles.size():
		var page := VBoxContainer.new()
		page.add_theme_constant_override(&"separation", 4)
		content.add_child(page)
		_pages.append(page)
	_fill()
	_back.theme_type_variation = &"MenuEntrySlim"
	_back.name = "Back"
	_back.text = "ZURÜCK"
	# Hoch und runter rollen den Text, die Auswahl bleibt hier.
	for side: Side in [SIDE_TOP, SIDE_BOTTOM]:
		_back.set_focus_neighbor(side, ^".")
	_back.custom_minimum_size.x = 300.0
	_back.pressed.connect(closed.emit)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 30)
	footer.add_child(_back)
	_hint.theme_type_variation = &"HintLabel"
	_hint.text = "Hoch / Runter: weiterlesen"
	footer.add_child(_hint)
	box.add_child(footer)
	_tabs.selected.connect(_show_page)
	_tabs.select(0, true)


func focus_first() -> void:
	_back.grab_focus()


## Füllt die Seiten mit Text.
func _fill() -> void:
	pass


func _process(delta: float) -> void:
	var reach := _scroll.get_v_scroll_bar().max_value - _scroll.size.y
	_hint.visible = reach > 1.0
	if not is_equal_approx(roundf(_place), _scroll.scroll_vertical):
		# Das Mausrad hat gerollt.
		_place = _scroll.scroll_vertical
	var direction := Input.get_axis(&"ui_up", &"ui_down")
	_held = _held + delta if direction else 0.0
	var speed := SCROLL_SPEED * remap(clampf(_held, 1.5, 3.0), 1.5, 3.0, 1.0, SCROLL_BOOST)
	_place = clampf(_place + direction * speed * delta, 0.0, maxf(reach, 0.0))
	_scroll.scroll_vertical = roundi(_place)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _show_page(index: int) -> void:
	for other in _pages.size():
		_pages[other].visible = other == index
	_place = 0.0
	_scroll.scroll_vertical = 0


## Überschrift mit Text darunter. [param gap] ist der Abstand zum Teil davor.
func _add_part(page: Control, title: String, text: String, title_color := UiPalette.AMBER, text_color := UiPalette.PAPER, gap := 8.0) -> void:
	if page.get_child_count() > 0:
		var space := Control.new()
		space.custom_minimum_size.y = gap
		page.add_child(space)
	var heading := Label.new()
	heading.theme_type_variation = &"SectionLabel"
	# In Großbuchstaben wird aus ß ein SS.
	heading.text = title.replace("ß", "ss").to_upper()
	heading.add_theme_color_override(&"font_color", title_color)
	page.add_child(heading)
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = WIDTH - SCROLL_SPACE
	body.add_theme_font_size_override(&"font_size", TEXT_SIZE)
	body.add_theme_color_override(&"font_color", text_color)
	page.add_child(body)

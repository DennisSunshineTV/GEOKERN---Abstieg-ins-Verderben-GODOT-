class_name WorkshopMenu
extends PanelContainer
## Werkstatt: Verbesserungen gegen Energiekerne, nach Reitern geordnet. Wird im Menü, in
## der Pause und nach jedem Level gezeigt. Die Schultertasten blättern zwischen den Reitern.

signal closed

const COLUMNS := 2
## Der größte Reiter gibt die Höhe vor, damit das Fenster beim Blättern ruhig bleibt.
const ROWS := 6
const GAP := 8
## Steht ganz unten im Fenster.
const INFO := "Jeder Kernsplitter, den du einsammelst, wird zu Energiekernen. Damit bezahlst du hier. Die Energie der Druckwelle ist etwas anderes: Sie lädt sich mit der Zeit von selbst auf."
const INFO_SIZE := 20

var _cores := Label.new()
var _tabs := TabStrip.new()
var _grids: Dictionary[StringName, GridContainer] = {}
var _cards: Dictionary[StringName, UpgradeCard] = {}
var _group: StringName


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	add_child(box)
	_add_head(box)
	box.add_child(_tabs)
	_tabs.setup(Upgrades.GROUPS.values())
	_tabs.selected.connect(_show_group)
	var pages := Control.new()
	pages.custom_minimum_size = Vector2(COLUMNS * UpgradeCard.SIZE.x + (COLUMNS - 1) * GAP,
			ROWS * UpgradeCard.SIZE.y + (ROWS - 1) * GAP)
	box.add_child(pages)
	for group in Upgrades.GROUPS:
		_add_page(pages, group)
	var back := MenuEntry.new()
	back.theme_type_variation = &"MenuEntrySlim"
	back.name = "Back"
	back.text = "ZURÜCK"
	back.pressed.connect(closed.emit)
	box.add_child(back)
	_add_info(box)
	_refresh()
	_tabs.select(0, true)
	set_anchors_and_offsets_preset(PRESET_CENTER)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH


func focus_first() -> void:
	(_grids[_group].get_child(0) as Control).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _add_head(parent: Node) -> void:
	var head := HBoxContainer.new()
	parent.add_child(head)
	var title := Label.new()
	title.text = "WERKSTATT"
	title.theme_type_variation = &"HeadingLabel"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	head.add_child(title)
	_cores.theme_type_variation = &"SubtitleLabel"
	head.add_child(_cores)


func _add_info(parent: Node) -> void:
	var info := RichTextLabel.new()
	info.name = "Info"
	info.bbcode_enabled = true
	info.fit_content = true
	info.scroll_active = false
	info.mouse_filter = MOUSE_FILTER_IGNORE
	info.add_theme_font_size_override(&"normal_font_size", INFO_SIZE)
	info.add_theme_color_override(&"default_color", UiPalette.MUTED)
	info.text = "[color=#%s]Info:[/color]  %s" % [UiPalette.AMBER.to_html(false), INFO]
	parent.add_child(info)


func _add_page(parent: Node, group: StringName) -> void:
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", GAP)
	grid.add_theme_constant_override(&"v_separation", GAP)
	parent.add_child(grid)
	_grids[group] = grid
	for id in Upgrades.get_available(GameSession.get_weapon_level(), group):
		var card := UpgradeCard.new()
		card.name = String(id)
		card.pressed.connect(_buy.bind(id))
		grid.add_child(card)
		_cards[id] = card


func _show_group(index: int) -> void:
	_group = Upgrades.GROUPS.keys()[index]
	for other in _grids:
		_grids[other].visible = other == _group
	focus_first()


func _buy(id: StringName) -> void:
	if not Upgrades.buy(GameSession.progress, id):
		Sound.play_ui(&"ui_denied", -6.0)
		return
	Sound.play_ui(&"upgrade", -4.0)
	GameSession.save()
	if Battle.current:
		Upgrades.apply(Battle.current.player, GameSession.progress)
	GameSession.upgrade_bought.emit()
	_refresh()


func _refresh() -> void:
	var progress := GameSession.progress
	_cores.text = "%d  ENERGIEKERNE" % (progress.cores if progress else 0)
	for id in _cards:
		_cards[id].show_state(Upgrades.ENTRIES[id], Upgrades.get_level(progress, id), Upgrades.get_cost(progress, id),
				progress != null and Upgrades.can_buy(progress, id))
	# Ein Punkt am Reiter: Hier ist etwas bezahlbar.
	var groups := Upgrades.GROUPS.keys()
	for index in groups.size():
		var can_buy := Upgrades.get_available(GameSession.get_weapon_level(), groups[index]).any(
				func(id: StringName) -> bool: return progress != null and Upgrades.can_buy(progress, id))
		_tabs.set_title(index, Upgrades.GROUPS[groups[index]] + ("  •" if can_buy else ""))

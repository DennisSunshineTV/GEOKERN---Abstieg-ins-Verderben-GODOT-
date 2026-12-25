class_name WorkshopMenu
extends PanelContainer
## Werkstatt: Verbesserungen gegen Energiekerne, nach Reitern geordnet. Wird im Menü, in
## der Pause und nach jedem Level gezeigt. Die Schultertasten blättern zwischen den Reitern.

signal closed

const TAB_ACTIONS: Array[StringName] = [InputActions.ABILITY_PRIMARY, InputActions.ABILITY_SECONDARY]
const TEAL := Color(0.25, 0.84, 0.82)
const COLUMNS := 2
## Der größte Reiter gibt die Höhe vor, damit das Fenster beim Blättern ruhig bleibt.
const ROWS := 5
const GAP := 8

var _cores := Label.new()
var _tabs: Dictionary[StringName, Button] = {}
var _grids: Dictionary[StringName, GridContainer] = {}
var _cards: Dictionary[StringName, UpgradeCard] = {}
var _group: StringName


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	add_child(box)
	_add_head(box)
	_add_tabs(box)
	var pages := Control.new()
	pages.custom_minimum_size = Vector2(COLUMNS * UpgradeCard.SIZE.x + (COLUMNS - 1) * GAP,
			ROWS * UpgradeCard.SIZE.y + (ROWS - 1) * GAP)
	box.add_child(pages)
	for group in Upgrades.GROUPS:
		_add_page(pages, group)
	var back := Button.new()
	back.name = "Back"
	back.text = "Zurück"
	back.pressed.connect(closed.emit)
	box.add_child(back)
	_refresh()
	_show_group(Upgrades.GROUPS.keys()[0])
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
	for k in TAB_ACTIONS.size():
		if event.is_action_pressed(TAB_ACTIONS[k]):
			get_viewport().set_input_as_handled()
			_turn_page(-1 if k == 0 else 1)


func _add_head(parent: Node) -> void:
	var head := HBoxContainer.new()
	parent.add_child(head)
	var title := Label.new()
	title.text = "Werkstatt"
	title.theme_type_variation = &"HeadingLabel"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	head.add_child(title)
	_cores.theme_type_variation = &"SubtitleLabel"
	head.add_child(_cores)


func _add_tabs(parent: Node) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	parent.add_child(row)
	row.add_child(_create_hint(TAB_ACTIONS[0]))
	for group in Upgrades.GROUPS:
		var tab := Button.new()
		tab.name = "Tab_" + String(group)
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		tab.add_theme_font_size_override(&"font_size", 24)
		tab.pressed.connect(_show_group.bind(group))
		row.add_child(tab)
		_tabs[group] = tab
	row.add_child(_create_hint(TAB_ACTIONS[1]))


func _create_hint(action: StringName) -> ButtonHint:
	var hint := ButtonHint.new()
	hint.action = action
	hint.size_flags_vertical = SIZE_SHRINK_CENTER
	return hint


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


func _turn_page(step: int) -> void:
	var groups := Upgrades.GROUPS.keys()
	_show_group(groups[wrapi(groups.find(_group) + step, 0, groups.size())])
	focus_first()


func _show_group(group: StringName) -> void:
	_group = group
	for other in _grids:
		_grids[other].visible = other == group
		var color := TEAL if other == group else Color(0.62, 0.68, 0.73)
		for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
			_tabs[other].add_theme_color_override(state, color)


func _buy(id: StringName) -> void:
	if not Upgrades.buy(GameSession.progress, id):
		Sound.play_ui(&"ui_denied", -6.0)
		return
	Sound.play_ui(&"upgrade", -4.0)
	GameSession.save()
	if Battle.current:
		Upgrades.apply(Battle.current.player, GameSession.progress)
	_refresh()


func _refresh() -> void:
	var progress := GameSession.progress
	_cores.text = "%d Energiekerne" % (progress.cores if progress else 0)
	for id in _cards:
		_cards[id].show_state(Upgrades.ENTRIES[id], Upgrades.get_level(progress, id), Upgrades.get_cost(progress, id),
				progress != null and Upgrades.can_buy(progress, id))
	# Ein Punkt am Reiter: Hier ist etwas bezahlbar.
	for group in _tabs:
		var can_buy := Upgrades.get_available(GameSession.get_weapon_level(), group).any(
				func(id: StringName) -> bool: return progress != null and Upgrades.can_buy(progress, id))
		_tabs[group].text = Upgrades.GROUPS[group] + ("  •" if can_buy else "")

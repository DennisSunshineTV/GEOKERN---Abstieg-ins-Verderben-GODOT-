class_name WorkshopMenu
extends PanelContainer
## Werkstatt: Verbesserungen gegen Energiekerne. Wird im Menü, in der Pause und nach
## jedem Level gezeigt.

signal closed

var _cores := Label.new()
var _cards: Dictionary[StringName, UpgradeCard] = {}


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var title := Label.new()
	title.text = "Werkstatt"
	title.theme_type_variation = &"HeadingLabel"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	head.add_child(title)
	_cores.theme_type_variation = &"SubtitleLabel"
	head.add_child(_cores)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 12)
	grid.add_theme_constant_override(&"v_separation", 10)
	box.add_child(grid)
	for id in Upgrades.get_available(GameSession.get_weapon_level()):
		var card := UpgradeCard.new()
		card.name = String(id)
		card.pressed.connect(_buy.bind(id))
		grid.add_child(card)
		_cards[id] = card
	var back := Button.new()
	back.name = "Back"
	back.text = "Zurück"
	back.pressed.connect(closed.emit)
	box.add_child(back)
	_refresh()
	set_anchors_and_offsets_preset(PRESET_CENTER)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH


func focus_first() -> void:
	_cards.values()[0].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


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

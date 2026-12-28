class_name TabStrip
extends HBoxContainer
## Reiterleiste mit wandernder Unterstreichung. Geblättert wird mit den Schultertasten,
## per Mausklick und auf Wunsch auch mit links und rechts. Unterreiter ([member is_nested])
## lassen die Schultertasten frei und sind stattdessen selbst anwählbar.

signal selected(index: int)

const BACK := InputActions.ABILITY_PRIMARY
const FORWARD := InputActions.ABILITY_SECONDARY
const HEIGHT := 60.0
const INSET := 16.0
const MOVE_TIME := 0.2
## So weit muss der Stick zurück zur Mitte, bevor er wieder zählt.
const STICK_REST := 0.3

## Links und rechts blättern ebenfalls. Nur sinnvoll neben senkrechten Listen.
var uses_arrows := false
## Vor [method setup] setzen.
var is_nested := false
var current := -1
var _tabs: Array[Button] = []
var _line := Rect2()
var _motion: Tween
var _is_stick_held := false


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 4)


func _process(_delta: float) -> void:
	if _is_stick_held and maxf(Input.get_action_raw_strength(&"ui_left"), Input.get_action_raw_strength(&"ui_right")) < STICK_REST:
		_is_stick_held = false


func setup(titles: PackedStringArray, font_size := 23) -> void:
	custom_minimum_size.y = HEIGHT + 6.0
	if is_nested:
		focus_mode = FOCUS_ALL
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
	else:
		add_child(_create_hint(BACK))
	for index in titles.size():
		var tab := Button.new()
		tab.theme_type_variation = &"MenuEntrySlim"
		tab.add_theme_font_size_override(&"font_size", font_size)
		# Die Auswahl bleibt in der Liste darunter.
		tab.focus_mode = FOCUS_NONE
		tab.pressed.connect(select.bind(index))
		if is_nested:
			tab.pressed.connect(grab_focus)
		add_child(tab)
		_tabs.append(tab)
		set_title(index, titles[index])
	if not is_nested:
		add_child(_create_hint(FORWARD))
	sort_children.connect(_move_line)


func set_title(index: int, title: String) -> void:
	_tabs[index].text = title.to_upper()


## Versteckte Reiter werden beim Blättern übersprungen.
func set_tab_visible(index: int, is_shown: bool) -> void:
	_tabs[index].visible = is_shown


func select(index: int, is_silent := false) -> void:
	index = wrapi(index, 0, _tabs.size())
	if index == current:
		return
	current = index
	for other in _tabs.size():
		var color := UiPalette.PAPER if other == index else UiPalette.FAINT
		for state: StringName in [&"font_color", &"font_pressed_color"]:
			_tabs[other].add_theme_color_override(state, color)
	if not is_silent:
		Sound.play_ui(&"ui_move", -8.0)
	_move_line()
	selected.emit(index)


func _gui_input(event: InputEvent) -> void:
	if not is_nested:
		return
	if event.is_action(&"ui_left") or event.is_action(&"ui_right"):
		accept_event()
		select(clampi(current + _get_arrow_step(event), 0, _tabs.size() - 1))


func _unhandled_input(event: InputEvent) -> void:
	if is_nested or not is_visible_in_tree() or _tabs.is_empty():
		return
	var step := _get_arrow_step(event) if uses_arrows else 0
	if event.is_action_pressed(BACK):
		step = -1
	elif event.is_action_pressed(FORWARD):
		step = 1
	if step != 0:
		get_viewport().set_input_as_handled()
		var next := wrapi(current + step, 0, _tabs.size())
		while not _tabs[next].visible and next != current:
			next = wrapi(next + step, 0, _tabs.size())
		select(next)


## -1 für links, 1 für rechts. Ein Stick meldet sich bei einem Ausschlag viele Male, davon
## zählt nur der erste, bis er wieder in der Mitte war.
func _get_arrow_step(event: InputEvent) -> int:
	var step := int(event.is_action_pressed(&"ui_right")) - int(event.is_action_pressed(&"ui_left"))
	if step == 0 or event is not InputEventJoypadMotion:
		return step
	if _is_stick_held or not Input.is_action_just_pressed_by_event(&"ui_right" if step > 0 else &"ui_left", event):
		return 0
	_is_stick_held = true
	return step


func _draw() -> void:
	if is_nested and has_focus():
		draw_rect(Rect2(0.0, 0.0, size.x, HEIGHT), Color(UiPalette.AMBER, 0.16))
		draw_rect(Rect2(0.0, 0.0, 5.0, HEIGHT), UiPalette.AMBER)
	draw_rect(_line, UiPalette.AMBER)


func _create_hint(action: StringName) -> ButtonHint:
	var hint := ButtonHint.new()
	hint.action = action
	hint.size_flags_vertical = SIZE_SHRINK_CENTER
	return hint


func _move_line() -> void:
	if current < 0:
		return
	var tab := _tabs[current]
	var goal := Rect2(tab.position.x + INSET, HEIGHT, tab.size.x - INSET * 2.0, 4.0)
	if _motion:
		_motion.kill()
	if not is_visible_in_tree() or _line.size.x < 1.0:
		_set_line(goal)
		return
	_motion = create_tween()
	_motion.tween_method(_set_line, _line, goal, MOVE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _set_line(value: Rect2) -> void:
	_line = value
	queue_redraw()

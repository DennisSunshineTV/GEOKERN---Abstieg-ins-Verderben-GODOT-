class_name ArchiveMenu
extends PanelContainer
## Gefundene Datenkerne zum Nachlesen, nach Leveln geordnet.

signal closed

var _list := VBoxContainer.new()
var _title := Label.new()
var _texts := VBoxContainer.new()


func _ready() -> void:
	custom_minimum_size = Vector2(1500, 760)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 14)
	add_child(box)
	var progress := GameSession.progress
	var heading := Label.new()
	heading.text = "ARCHIV   %d / %d" % [progress.count_data_cores() if progress else 0, SaveData.LEVEL_COUNT * 3]
	heading.theme_type_variation = &"HeadingLabel"
	box.add_child(heading)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 30)
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_child(columns)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 540
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", 8)
	# Platz für die schräge Auswahlplatte und ihren Schein
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_left", 14)
	margin.add_theme_constant_override(&"margin_right", 20)
	margin.add_theme_constant_override(&"margin_top", 6)
	margin.add_child(_list)
	scroll.add_child(margin)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.add_theme_constant_override(&"separation", 14)
	columns.add_child(details)
	_title.theme_type_variation = &"SectionLabel"
	details.add_child(_title)
	_texts.add_theme_constant_override(&"separation", 14)
	details.add_child(_texts)
	for number: int in Story.LEVELS:
		var button := MenuEntry.new()
		button.theme_type_variation = &"MenuEntrySlim"
		button.add_theme_font_size_override(&"font_size", 25)
		var found := progress.count_data_cores(number) if progress else 0
		button.text = "%02d   %s" % [number, GameSession.CAMPAIGN.get_level(number).title.to_upper()]
		button.detail = "%d / 3" % found
		button.focus_entered.connect(_select.bind(number))
		_list.add_child(button)
	set_anchors_and_offsets_preset(PRESET_TOP_LEFT)


func focus_first() -> void:
	(_list.get_child(0) as Button).grab_focus()


func _select(number: int) -> void:
	_title.text = GameSession.CAMPAIGN.get_level(number).get_display_name().to_upper()
	for child in _texts.get_children():
		child.queue_free()
	var entries: Array = Story.get_level(number).data
	for index in entries.size():
		var is_found := GameSession.progress != null and GameSession.progress.has_data_core(number, index)
		var name_label := Label.new()
		name_label.theme_type_variation = &"HintLabel"
		name_label.text = entries[index][0] if is_found else "Datenkern %d" % (index + 1)
		_texts.add_child(name_label)
		var text := Label.new()
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_font_size_override(&"font_size", 25)
		text.text = entries[index][1] if is_found else "Noch nicht gefunden."
		text.modulate.a = 1.0 if is_found else 0.4
		_texts.add_child(text)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()

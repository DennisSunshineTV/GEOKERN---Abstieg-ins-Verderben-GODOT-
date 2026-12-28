class_name ResultsScreen
extends CanvasLayer
## Auswertung nach einem Level mit Zugang zur Werkstatt und zu den Speicherplätzen.

var _director: LevelDirector
var _menu := PanelContainer.new()
## Hält Unterseiten in der Mitte, auch wenn sich ihre Größe erst nach einem Bild ergibt.
var _center := CenterContainer.new()
## Offene Unterseite und der Menüpunkt, der sie geöffnet hat.
var _page: Control
var _source: MenuEntry
## Die beiden Hauptpunkte. Nach einem Bosskampf führen sie woandershin.
var _next := MenuEntry.new()
var _shop := MenuEntry.new()


func _init(director: LevelDirector) -> void:
	_director = director
	layer = 8


func _ready() -> void:
	GameInput.gameplay_active = false
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.015, 0.02, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	add_child(_menu)
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	_menu.custom_minimum_size.x = 720
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 14)
	_menu.add_child(box)
	var first := _fill(box)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_menu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	_menu.create_tween().tween_property(_menu, ^"modulate:a", 1.0, 0.4).from(0.0)
	first.grab_focus()


## Füllt das Fenster und liefert den Punkt, der zuerst ausgewählt ist.
func _fill(box: VBoxContainer) -> Control:
	_add(box, "LEVEL GESCHAFFT", &"SectionLabel")
	_add(box, GameSession.CAMPAIGN.get_level(_director.number).get_display_name().to_upper(), &"HeadingLabel")
	var progress := GameSession.progress
	var seconds := int(GameSession.level_time)
	_add_row(box, "Zeit", "%d:%02d" % [seconds / 60, seconds % 60])
	if progress:
		var best := int(GameSession.best_times.get_time(progress.difficulty, _director.number))
		if best < 0:
			best = seconds
		_add_row(box, "Bestzeit " + progress.get_difficulty_name().capitalize(), "%d:%02d" % [best / 60, best % 60])
	_add_row(box, "Energiekerne gefunden", str(_director.cores_found))
	_add_row(box, "Datenkerne", "%d von 3" % (progress.count_data_cores(_director.number) if progress else 0))
	var next := GameSession.CAMPAIGN.get_next_built(_director.number)
	for weapon in PlayerCombat.WEAPONS:
		if weapon.unlock_level > _director.number and weapon.unlock_level <= next:
			_add(box, "Neue Waffe freigeschaltet: %s" % weapon.display_name, &"WarningLabel")
	_next.name = "Next"
	_next.text = "NÄCHSTES LEVEL"
	_next.visible = next > 0
	_next.pressed.connect(GameSession.play_level.bind(next))
	box.add_child(_next)
	_shop.name = "Workshop"
	_shop.text = "WERKSTATT"
	_shop.pressed.connect(func() -> void: _open_page(WorkshopMenu.new(), _shop))
	box.add_child(_shop)
	var save := MenuEntry.new()
	save.name = "Save"
	save.text = "SPIELSTAND SPEICHERN"
	save.visible = progress != null
	save.pressed.connect(func() -> void: _open_page(SaveMenu.new(SaveMenu.Mode.SAVE), save))
	box.add_child(save)
	var quit := MenuEntry.new()
	quit.name = "Quit"
	quit.text = "HAUPTMENÜ"
	quit.pressed.connect(func() -> void:
		if LeaveMenu.is_needed():
			_open_page(LeaveMenu.new(), quit)
		else:
			GameSession.return_to_menu())
	box.add_child(quit)
	return _next if next > 0 else _shop


## [param page] braucht das Signal closed und die Methode focus_first().
func _open_page(page: Control, source: MenuEntry) -> void:
	_menu.hide()
	_page = page
	_source = source
	_center.add_child(page)
	page.connect(&"closed", _close_page)
	page.call(&"focus_first")


func _close_page() -> void:
	_page.hide()
	_page.queue_free()
	_menu.show()
	_source.grab_focus()


func _add(parent: Node, text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	parent.add_child(label)
	return label


func _add_row(parent: Node, title: String, value: String) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	_add(row, title, &"HintLabel").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var label := Label.new()
	label.text = value
	row.add_child(label)
	return label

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
## Offene Rückfrage vor dem Neustart.
var _dialog: ConfirmDialog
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
	box.add_theme_constant_override(&"separation", 22)
	_menu.add_child(box)
	var first := _fill(box)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_menu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	_menu.create_tween().tween_property(_menu, ^"modulate:a", 1.0, 0.4).from(0.0)
	first.grab_focus()


## Füllt das Fenster und liefert den Punkt, der zuerst ausgewählt ist.
func _fill(box: VBoxContainer) -> Control:
	_add_header(box, "LEVEL GESCHAFFT", GameSession.CAMPAIGN.get_level(_director.number).get_display_name().to_upper())
	var progress := GameSession.progress
	var rows: Array[ResultRow] = [ResultRow.create(ResultRow.Mark.TIME, "Zeit", BestTimes.format_short(GameSession.level_time))]
	if progress:
		var best := GameSession.best_times.get_time(progress.difficulty, _director.number)
		rows.append(_create_best(BestTimes.format_short(best if best >= 0.0 else GameSession.level_time)))
	var deaths := ResultRow.create(ResultRow.Mark.DEATH, "Tode", str(GameSession.level_deaths))
	if GameSession.level_deaths == 0:
		deaths.add_note("OHNE TOD GESCHAFFT", UiPalette.BETTER)
		deaths.color_value(UiPalette.BETTER)
	rows.append(deaths)
	var cores := ResultRow.create(ResultRow.Mark.CORE, "Energiekerne gefunden", str(_director.cores_found))
	cores.color_value(UiPalette.AMBER)
	rows.append(cores)
	rows.append(ResultRow.create_count(ResultRow.Mark.SHARD, "Kernsplitter",
			progress.count_shards(_director.number) if progress else 0, _director.layout.cores.size()))
	rows.append(ResultRow.create_count(ResultRow.Mark.DATA, "Datenkerne",
			progress.count_data_cores(_director.number) if progress else 0, LevelData.DATA_CORES))
	var next := GameSession.CAMPAIGN.get_next_built(_director.number)
	for weapon in PlayerCombat.WEAPONS:
		if weapon.unlock_level > _director.number and weapon.unlock_level <= next:
			var row := ResultRow.create(ResultRow.Mark.NEW, "Neue Waffe", weapon.display_name)
			row.color_value(UiPalette.AMBER)
			rows.append(row)
	_add_rows(box, rows)
	box = _add_entries(box)
	_next.name = "Next"
	_next.text = "NÄCHSTES LEVEL"
	_next.visible = next > 0
	_next.pressed.connect(GameSession.play_level.bind(next))
	box.add_child(_next)
	var restart := MenuEntry.new()
	restart.name = "Restart"
	restart.text = "LEVEL NEUSTARTEN"
	restart.pressed.connect(_ask_restart.bind(restart))
	box.add_child(restart)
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
	return _next if next > 0 else restart


func _unhandled_input(event: InputEvent) -> void:
	if _dialog and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_dialog.answered.emit(ConfirmDialog.Answer.NO)


func _ask_restart(source: MenuEntry) -> void:
	_dialog = ConfirmDialog.new(source.text, "Möchtest du das Level wirklich neustarten?")
	_dialog.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialog.answered.connect(func(answer: ConfirmDialog.Answer) -> void:
		_dialog.hide()
		_dialog.queue_free()
		_dialog = null
		source.grab_focus()
		if answer == ConfirmDialog.Answer.YES:
			GameSession.restart_level())
	add_child(_dialog)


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


## Kopf: links was geschafft ist, rechts der Schwierigkeitsgrad in seiner Farbe, darunter der Name.
func _add_header(parent: Node, text: String, title: String) -> void:
	var head := VBoxContainer.new()
	head.add_theme_constant_override(&"separation", 2)
	parent.add_child(head)
	var line := HBoxContainer.new()
	head.add_child(line)
	_add(line, text, &"SectionLabel").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if GameSession.progress:
		_add(line, GameSession.progress.get_difficulty_name(), &"SectionLabel") \
				.add_theme_color_override(&"font_color", UiPalette.DIFFICULTY[GameSession.progress.difficulty])
	_add(head, title, &"HeadingLabel")


func _create_best(time: String) -> ResultRow:
	var row := ResultRow.create(ResultRow.Mark.BEST, "Bestzeit", time)
	if _director.is_record:
		row.add_note("NEU", UiPalette.BETTER)
		row.color_value(UiPalette.BETTER)
	return row


## Die Zeilen erscheinen kurz nacheinander.
func _add_rows(parent: Node, rows: Array[ResultRow]) -> void:
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 5)
	parent.add_child(list)
	for k in rows.size():
		list.add_child(rows[k])
		rows[k].modulate.a = 0.0
		rows[k].create_tween().tween_property(rows[k], ^"modulate:a", 1.0, 0.25).set_delay(0.15 + k * 0.07)


## Eigene Liste für die Menüpunkte, enger als der Abstand zu den Werten.
func _add_entries(parent: Node) -> VBoxContainer:
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 6)
	parent.add_child(list)
	return list

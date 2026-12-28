class_name Hud
extends CanvasLayer
## Anzeige im Level. Messwerte zeichnet [HudCanvas], hier liegen Texte und Einblendungen.

const BAND := 0.11

var director: LevelDirector

var _canvas := HudCanvas.new()
var _compass := HudCompass.new()
var _root := Control.new()
var _bands: Array[ColorRect] = []
var _band_goal := 0.0
var _band := 0.0
var _veil := ColorRect.new()
var _radio_box := VBoxContainer.new()
var _speaker := Label.new()
var _line := Label.new()
var _queue: Array = []
var _line_time := 0.0
var _toast := VBoxContainer.new()
var _toast_title := Label.new()
var _toast_text := Label.new()
var _toast_time := 0.0
var _prompt := HBoxContainer.new()
var _prompt_key := Label.new()
var _prompt_text := Label.new()
var _prompt_bar := ProgressBar.new()
var _hint := HBoxContainer.new()
var _hint_time := 0.0
var _hints: Array = []
var _title_box: Control
var _card: Control
var _data_box: Control
var _data_time := 0.0
var _skip_hint := ButtonHint.new()
var _countdown: HudCountdown
## Tiefenanzeige der Schlusssequenz.
var _depth := Label.new()


func _init(p_director: LevelDirector) -> void:
	director = p_director
	layer = 5


func _ready() -> void:
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_canvas.director = director
	_root.add_child(_canvas)
	_compass.director = director
	_root.add_child(_compass)
	Settings.changed.connect(_on_setting_changed)
	_veil.color = Color(0, 0, 0, 0)
	for k in 2:
		var band := ColorRect.new()
		band.color = Color.BLACK
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(band)
		_bands.append(band)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_veil)
	_build_radio()
	_build_toast()
	_build_prompt()
	_build_hint()
	_skip_hint.action = InputActions.JUMP
	_skip_hint.text = "Überspringen"
	_root.add_child(_skip_hint)
	_skip_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 40)
	_skip_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_skip_hint.visible = false
	_build_depth()
	if director.number == 1 and director.level.start_index < 0:
		_queue_tutorial()


# --- Von der Regie aufgerufen -------------------------------------------------

## Zeigt Funksprüche nacheinander. Jeder Eintrag: [Sprecher, Text]. [param urgent]
## verdrängt, was noch wartet.
func radio(lines: Array, urgent := false) -> void:
	if urgent:
		_queue.clear()
		_line_time = 0.0
	_queue.append_array(lines)


func toast(title: String, text := "") -> void:
	_toast_title.text = title
	_toast_text.text = text
	_toast_text.visible = not text.is_empty()
	_toast_time = 3.0


func set_letterbox(active: bool) -> void:
	_band_goal = 1.0 if active else 0.0
	_skip_hint.visible = active


func hide_vitals(hidden: bool) -> void:
	_canvas.show_vitals = not hidden


func show_boss(boss: Boss) -> void:
	_canvas.boss = boss
	_canvas._boss_trail = 1.0


func hide_boss() -> void:
	_canvas.boss = null


func flash_boss() -> void:
	_canvas.flash_boss()


func show_title(top: String, bottom: String) -> void:
	_title_box = _create_banner(top.to_upper(), bottom, Vector2(0.0, 0.36), 84)
	_play_banner(_title_box, 4.6)


func show_boss_card(title: String, epithet: String) -> void:
	var banner := _create_banner(epithet.to_upper(), title.to_upper(), Vector2(0.0, 0.52), 88)
	_play_banner(banner, 2.3)


## Text auf schwarzem Grund vor einem neuen Kapitel.
func show_card(top: String, title: String, text: String) -> void:
	hide_card()
	_card = ColorRect.new()
	(_card as ColorRect).color = Color.BLACK
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_card)
	_root.move_child(_skip_hint, -1)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 1000
	box.add_theme_constant_override(&"separation", 18)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_card.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_add_label(box, top, &"SubtitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(box, title.to_upper(), &"HeadingLabel", HORIZONTAL_ALIGNMENT_CENTER).add_theme_font_size_override(&"font_size", 72)
	var body := _add_label(box, text, &"Label", HORIZONTAL_ALIGNMENT_CENTER)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.modulate.a = 0.0
	var tween := _card.create_tween()
	tween.tween_property(box, ^"modulate:a", 1.0, 0.8).from(0.0)
	tween.tween_property(body, ^"modulate:a", 1.0, 1.0).set_delay(0.5)


func hide_card() -> void:
	if _card:
		var card := _card
		_card = null
		var tween := card.create_tween()
		tween.tween_property(card, ^"modulate:a", 0.0, 0.8)
		tween.tween_callback(card.queue_free)


func show_data(title: String, text: String) -> void:
	if _data_box:
		_data_box.queue_free()
	var panel := PanelContainer.new()
	_data_box = panel
	panel.custom_minimum_size.x = 620
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	panel.add_child(box)
	var heading := _add_label(box, "DATENKERN  %d / %d" % [GameSession.progress.count_data_cores() if GameSession.progress else 1, SaveData.LEVEL_COUNT * 3], &"SectionLabel")
	heading.add_theme_color_override(&"font_color", HudCanvas.DATA)
	_add_label(box, title, &"Label").add_theme_color_override(&"font_color", UiPalette.MUTED)
	var body := _add_label(box, text, &"Label")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override(&"font_size", 25)
	# Ohne feste Breite rechnet ein umbrechender Text zuerst mit einer Zeile je Wort.
	body.custom_minimum_size.x = 560
	body.size.x = 560
	_root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.offset_left = 56
	panel.offset_right = 56
	panel.reset_size.call_deferred()
	_data_time = 5.0 + text.length() * 0.05
	panel.create_tween().tween_property(panel, ^"modulate:a", 1.0, 0.3).from(0.0)


func show_defeat() -> void:
	_queue.clear()
	_line_time = 0.0
	var tween := create_tween()
	tween.tween_property(_veil, ^"color:a", 0.92, 1.9).set_delay(0.4)
	_play_banner(_create_banner("Energieversorgung wird neu gestartet", "GEFALLEN", Vector2(0.0, 0.42), 96), 2.2)


func hide_defeat() -> void:
	create_tween().tween_property(_veil, ^"color:a", 0.0, 0.5)


## Kurze Schwärze nach einem Sturz.
func flash_fade() -> void:
	_veil.color.a = 1.0
	create_tween().tween_property(_veil, ^"color:a", 0.0, 0.45)


## Blendet das ganze Bild in [param color]. Alpha 0 gibt es wieder frei.
func fade(color: Color, seconds: float) -> void:
	if color.a <= 0.0:
		color = Color(_veil.color, 0.0)
	elif _veil.color.a <= 0.0:
		_veil.color = Color(color, 0.0)
	if seconds <= 0.0:
		_veil.color = color
		return
	var tween := create_tween()
	tween.tween_property(_veil, ^"color", color, seconds)
	await tween.finished


func show_countdown(finale: FinalRepair) -> void:
	_countdown = HudCountdown.new()
	_countdown.finale = finale
	_root.add_child(_countdown)
	_root.move_child(_countdown, _compass.get_index() + 1)


## In der Schlusssequenz zählt nur noch die Uhr.
func hide_tasks() -> void:
	_countdown.shows_tasks = false


## Lässt die stehen gebliebene Uhr verschwinden.
func hide_countdown() -> void:
	_countdown.queue_free()


## Der Countdown ist abgelaufen: weißer Blitz.
func show_meltdown() -> void:
	_queue.clear()
	_line_time = 0.0
	fade(Color.WHITE, 0.35)
	var banner := _create_banner("Der Countdown ist abgelaufen", "KERNSCHMELZE", Vector2(0.0, 0.42), 96)
	for label: Label in banner.get_children():
		label.add_theme_color_override(&"font_color", Color(0.12, 0.08, 0.06))
		label.add_theme_color_override(&"font_outline_color", Color(1, 1, 1, 0.5))
	_play_banner(banner, 1.8)


## Name der Erdschicht, durch die die Kamera gerade fährt.
func show_layer(title: String) -> void:
	_play_banner(_create_banner("", title.to_upper(), Vector2(0.0, 0.60), 64), 2.6)


## Tiefe in Kilometern unter der Oberfläche. Negativ = ausblenden.
func show_depth(kilometers: float) -> void:
	_depth.visible = kilometers >= 0.0
	_depth.text = "TIEFE  %s km" % _group_digits(roundi(kilometers))


static func _group_digits(value: int) -> String:
	return "%d.%03d" % [value / 1000, value % 1000] if value >= 1000 else str(value)


## Schriftzug am Ende der Geschichte.
func show_final_title() -> void:
	_queue.clear()
	_line_time = 0.0
	_skip_hint.visible = false
	var box := Control.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_child(shade)
	var logo := ColorRect.new()
	var material := ShaderMaterial.new()
	material.shader = load("res://src/ui/main_menu/logo.gdshader")
	material.set_shader_parameter(&"noise_map", load("res://src/levels/environment/textures/noise.png"))
	material.set_shader_parameter(&"reveal", 0.0)
	logo.material = material
	logo.custom_minimum_size = Vector2(1104, 256)
	box.add_child(logo)
	logo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	logo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	logo.offset_top = _root.size.y * 0.24
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 26)
	box.add_child(rows)
	rows.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	rows.offset_top = _root.size.y * 0.24 + 250.0
	var subtitle := _add_label(rows, "ABSTIEG INS VERDERBEN", &"SubtitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.add_theme_font_size_override(&"font_size", 44)
	var done := _add_label(rows, "MISSION ABGESCHLOSSEN – DIE ERDE WURDE GERETTET", &"HeadingLabel", HORIZONTAL_ALIGNMENT_CENTER)
	done.add_theme_font_size_override(&"font_size", 46)
	done.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(box, ^"modulate:a", 1.0, 0.8).from(0.0)
	tween.parallel().tween_method(func(value: float) -> void: material.set_shader_parameter(&"reveal", value), 0.0, 1.0, 1.6)
	tween.parallel().tween_property(subtitle, ^"modulate:a", 1.0, 0.8).from(0.0).set_delay(1.0)
	tween.tween_property(done, ^"modulate:a", 1.0, 1.0)
	tween.tween_interval(6.0)
	tween.tween_property(box, ^"modulate:a", 0.0, 1.2)
	tween.parallel().tween_property(_veil, ^"color", Color.BLACK, 1.2)
	await tween.finished
	box.queue_free()


func show_results(p_director: LevelDirector) -> void:
	var screen := BossResultsScreen.new(p_director) if p_director.is_boss_only else ResultsScreen.new(p_director)
	get_parent().add_child(screen)


func play_credits() -> void:
	_queue.clear()
	_line_time = 0.0
	Sound.play_music(&"menu")
	var veil := create_tween()
	veil.tween_property(_veil, ^"color:a", 1.0, 1.5)
	await veil.finished
	var label := _add_label(_root, Story.CREDITS, &"Label", HORIZONTAL_ALIGNMENT_CENTER)
	label.add_theme_font_size_override(&"font_size", 36)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var height := _root.size.y
	var seconds := 24.0
	var time := 0.0
	await get_tree().process_frame
	while time < seconds:
		time += get_process_delta_time() * (5.0 if Input.is_action_pressed(InputActions.JUMP) else 1.0)
		label.position.y = lerpf(height, -label.size.y, time / seconds)
		await get_tree().process_frame


# --- Laufend ------------------------------------------------------------------

func _process(delta: float) -> void:
	_band = move_toward(_band, _band_goal, delta * 2.5)
	var height := _root.size.y * BAND * smoothstep(0.0, 1.0, _band)
	_bands[0].position = Vector2.ZERO
	_bands[0].size = Vector2(_root.size.x, height)
	_bands[1].position = Vector2(0, _root.size.y - height)
	_bands[1].size = Vector2(_root.size.x, height + 1.0)
	_compass.visibility = move_toward(_compass.visibility, _get_compass_goal(), delta * 4.0)
	_update_radio(delta)
	_toast_time -= delta
	_toast.modulate.a = clampf(minf(_toast_time * 2.5, (3.0 - _toast_time) * 5.0), 0.0, 1.0)
	_update_prompt()
	_update_hint(delta)
	if _data_box:
		_data_time -= delta
		if _data_time < 0.5:
			_data_box.modulate.a = maxf(_data_time * 2.0, 0.0)
		if _data_time <= 0.0:
			_data_box.queue_free()
			_data_box = null


func _get_compass_goal() -> float:
	return 1.0 if _canvas.show_vitals and not _canvas.has_boss() and Settings.get_bool(Settings.SHOW_COMPASS) else 0.0


## Im Pausenmenü steht die Zeit still, die Umstellung soll man trotzdem sofort sehen.
func _on_setting_changed(key: StringName) -> void:
	if key == Settings.SHOW_COMPASS:
		_compass.visibility = _get_compass_goal()


func _update_radio(delta: float) -> void:
	_line_time -= delta
	if _line_time <= 0.0:
		if _queue.is_empty():
			_radio_box.modulate.a = move_toward(_radio_box.modulate.a, 0.0, delta * 4.0)
			return
		var entry: Array = _queue.pop_front()
		_speaker.text = entry[0]
		_speaker.add_theme_color_override(&"font_color", Story.SPEAKERS.get(entry[0], Color.WHITE))
		_line.text = entry[1]
		_line.visible_ratio = 0.0
		_line_time = 1.7 + entry[1].length() * 0.058
		Sound.play_ui(&"radio_deep" if entry[0] == "ASTRAVORN" else &"radio", -10.0)
	_radio_box.modulate.a = move_toward(_radio_box.modulate.a, 1.0, delta * 6.0)
	_line.visible_ratio = minf(_line.visible_ratio + delta * 45.0 / maxf(_line.text.length(), 1.0), 1.0)


func _update_prompt() -> void:
	var item := Interactable.focused
	var player := director.level.player
	_prompt.visible = item != null and player.is_controllable
	if not _prompt.visible:
		return
	_prompt_key.text = GameInput.get_action_label(InputActions.INTERACT)
	_prompt_text.text = item.prompt + (" (halten)" if item.hold_time > 0.0 else "")
	_prompt_bar.visible = item.progress > 0.0
	_prompt_bar.value = item.progress


func _update_hint(delta: float) -> void:
	if not _canvas.show_vitals:
		return
	_hint_time -= delta
	_hint.modulate.a = clampf(_hint_time * 3.0, 0.0, 1.0)
	if _hint_time <= -0.6 and not _hints.is_empty() and director.stage == LevelDirector.Stage.EXPLORE:
		var entry: Array = _hints[0]
		if not (entry[2] as Callable).call():
			return
		_hints.pop_front()
		for child in _hint.get_children():
			child.queue_free()
		for pair: Array in entry[0]:
			var hint := ButtonHint.new()
			hint.action = pair[0]
			hint.text = pair[1]
			_hint.add_child(hint)
			_brighten(hint)
		_hint_time = entry[1]


## Einführung im ersten Level: Hinweise erscheinen, wenn sie gebraucht werden.
func _queue_tutorial() -> void:
	var always := func() -> bool: return true
	var in_fight := func() -> bool: return director.active != null
	var after := func(step: int) -> Callable: return func() -> bool: return director._progress > step
	_hints = [
		[[[InputActions.MOVE_FORWARD, "Bewegen"], [InputActions.LOOK_RIGHT, "Umsehen"], [InputActions.SPRINT, "Rennen"]], 6.0, always],
		[[[InputActions.JUMP, "Springen"], [InputActions.DODGE, "Ausweichrolle"]], 6.0, after.call(12)],
		[[[InputActions.AIM, "Zielen"], [InputActions.FIRE, "Schießen"], [InputActions.RELOAD, "Nachladen"]], 8.0, in_fight],
		[[[InputActions.DODGE, "Rollen: Treffer gehen ins Leere"]], 5.0, in_fight],
		[[[InputActions.ABILITY_PRIMARY, "Druckwelle"], [InputActions.ABILITY_SECONDARY, "Schild auffüllen"]], 7.0, after.call(70)],
		[[[InputActions.OBJECTIVES, "Ziel hervorheben"]], 5.0, after.call(130)],
	]


# --- Aufbau -------------------------------------------------------------------

func _build_radio() -> void:
	_radio_box.custom_minimum_size.x = 900
	_radio_box.alignment = BoxContainer.ALIGNMENT_END
	_root.add_child(_radio_box)
	_radio_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_radio_box.offset_bottom = -132
	_radio_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_radio_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_radio_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radio_box.modulate.a = 0.0
	_speaker.theme_type_variation = &"SectionLabel"
	_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_radio_box.add_child(_speaker)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Umbruch nach dem ganzen Text, sonst springen Wörter beim Ausschreiben in die nächste Zeile.
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_radio_box.add_child(_line)
	for label: Label in [_speaker, _line]:
		label.add_theme_constant_override(&"outline_size", 10)
		label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.65))


func _build_toast() -> void:
	_root.add_child(_toast)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_top = 190
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.modulate.a = 0.0
	_toast_title.theme_type_variation = &"SectionLabel"
	_toast_title.add_theme_font_size_override(&"font_size", 34)
	_toast_text.theme_type_variation = &"HintLabel"
	for label: Label in [_toast_title, _toast_text]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_constant_override(&"outline_size", 8)
		label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.6))
		_toast.add_child(label)


func _build_prompt() -> void:
	_prompt.add_theme_constant_override(&"separation", 14)
	_root.add_child(_prompt)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_prompt.offset_top = 150
	_prompt.offset_bottom = 150
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt_key.theme_type_variation = &"KeyBadge"
	_prompt.add_child(_prompt_key)
	_prompt_text.add_theme_constant_override(&"outline_size", 8)
	_prompt_text.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.6))
	_prompt.add_child(_prompt_text)
	_prompt_bar.custom_minimum_size = Vector2(160, 10)
	_prompt_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prompt_bar.max_value = 1.0
	_prompt_bar.show_percentage = false
	_prompt.add_child(_prompt_bar)
	_prompt.visible = false


func _build_hint() -> void:
	_hint.add_theme_constant_override(&"separation", 44)
	_root.add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_hint.offset_top = 130
	_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint.modulate.a = 0.0


func _build_depth() -> void:
	_depth.theme_type_variation = &"SectionLabel"
	_depth.add_theme_font_size_override(&"font_size", 38)
	_depth.add_theme_constant_override(&"outline_size", 14)
	_depth.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.6))
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_depth)
	_depth.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_depth.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_depth.offset_top = 168
	_depth.visible = false


## Hinweise stehen direkt auf dem Bild und brauchen mehr Kontrast als im Menü.
func _brighten(node: Node) -> void:
	for child in node.get_children():
		if child is Label and child.theme_type_variation != &"KeyBadge":
			child.add_theme_color_override(&"font_color", UiPalette.PAPER)
			child.add_theme_constant_override(&"outline_size", 9)
			child.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.7))


## Große Schrift über dem Bild. [param anchor] ist die Lage als Anteil der Bildfläche.
func _create_banner(top: String, title: String, anchor: Vector2, font_size: int) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	box.anchor_top = anchor.y
	box.anchor_bottom = anchor.y
	box.offset_top = 0.0
	box.offset_bottom = 0.0
	_add_label(box, top, &"SubtitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	var label := _add_label(box, title, &"TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	label.add_theme_font_size_override(&"font_size", font_size)
	for child: Label in box.get_children():
		child.add_theme_constant_override(&"outline_size", 12)
		child.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.5))
	return box


func _play_banner(box: Control, seconds: float) -> void:
	var tween := box.create_tween()
	tween.tween_property(box, ^"modulate:a", 1.0, 0.45).from(0.0)
	tween.tween_interval(seconds)
	tween.tween_property(box, ^"modulate:a", 0.0, 0.5)
	tween.tween_callback(box.queue_free)


func _add_label(parent: Node, text: String, variation: StringName,
		alignment := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	if variation != &"Label":
		label.theme_type_variation = variation
	label.horizontal_alignment = alignment
	parent.add_child(label)
	return label

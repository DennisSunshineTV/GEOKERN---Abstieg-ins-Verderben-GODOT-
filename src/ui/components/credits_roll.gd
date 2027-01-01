class_name CreditsRoll
extends CanvasLayer
## Der Abspann: Mitwirkende, Entstehung und Lizenzen laufen von unten nach oben durch das
## Bild, danach steht groß der Dank an den Spieler. Läuft nach dem Finale in Level 50 und
## auf Wunsch im Hauptmenü ([CreditsPage]). Überspringen kann man ihn nicht, nur mit der
## Sprungtaste beschleunigen. Texte in [Credits].

## Über dem HUD, unter dem Pausenmenü.
const LAYER := 6
## Lässt rechts Platz für den Tastenhinweis.
const WIDTH := 1340.0
const COLUMN_GAP := 40
## Pixel je Sekunde.
const SPEED := 85.0
## So viel schneller läuft er, solange die Sprungtaste gehalten wird.
const BOOST := 5.0
const FADE_TIME := 1.0
const THANKS_FADE := 1.6
const THANKS_TIME := 11.0
const NAME_SIZE := 32
const NOTE_SIZE := 23
const TEXT_SIZE := 28
const COMPONENT_SIZE := 22

var _root := Control.new()
var _rows := VBoxContainer.new()
var _thanks := VBoxContainer.new()
var _glass := ShaderMaterial.new()


func _init() -> void:
	layer = LAYER


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color.BLACK
	_root.modulate.a = 0.0
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_rows()
	_build_thanks()
	_build_hint()


## Spielt den ganzen Abspann ab. Danach kann der Knoten weg.
func play() -> void:
	await _fade(_root, 1.0, FADE_TIME)
	await _roll()
	await _fade(_thanks, 1.0, THANKS_FADE)
	await _wait(THANKS_TIME)
	await _fade(_root, 0.0, FADE_TIME)


# Die Buchstaben kommen schon ausgeblendet im Glas an. Es rechnet das damit wieder heraus.
func _process(_delta: float) -> void:
	_glass.set_shader_parameter(&"opacity", maxf(_root.modulate.a * _thanks.modulate.a, 0.004))


func is_thanking() -> bool:
	return _thanks.modulate.a > 0.0


# Esc und B bewirken hier nichts.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()


# --- Ablauf -----------------------------------------------------------------------

func _roll() -> void:
	_rows.position.y = _root.size.y
	_rows.show()
	while _rows.position.y > -_rows.size.y:
		await get_tree().process_frame
		_rows.position = Vector2((_root.size.x - _rows.size.x) * 0.5, _rows.position.y - SPEED * _get_step())
	_rows.hide()


func _wait(seconds: float) -> void:
	while seconds > 0.0:
		await get_tree().process_frame
		seconds -= _get_step()


func _fade(target: Control, alpha: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(target, ^"modulate:a", alpha, seconds)
	await tween.finished


func _get_step() -> float:
	return get_process_delta_time() * (BOOST if Input.is_action_pressed(InputActions.JUMP) else 1.0)


# --- Aufbau -----------------------------------------------------------------------

func _build_rows() -> void:
	_rows.custom_minimum_size.x = WIDTH
	_rows.add_theme_constant_override(&"separation", 10)
	_rows.hide()
	_root.add_child(_rows)
	_rows.add_child(_create_logo(Vector2(1104, 256)))
	_add_text(_rows, "ABSTIEG INS VERDERBEN", 44, UiPalette.AMBER, &"SubtitleLabel")
	_add_gap(90.0)
	_add_text(_rows, Credits.OPENING, 36)
	_add_heading("Spieleentwickler")
	_add_text(_rows, Credits.DEVELOPER, 64, UiPalette.PAPER, &"HeadingLabel")
	_add_gap(50.0)
	for role in Credits.ROLES:
		_add_role(role[0], role[1])
	_add_heading("Figuren")
	_add_text(_rows, Credits.CHARACTERS, NAME_SIZE)
	for part in Credits.get_making():
		_add_heading(part[0])
		_add_text(_rows, part[1], TEXT_SIZE)
	_add_heading("Verwendete Software")
	_add_text(_rows, Credits.ROLL_NOTE, TEXT_SIZE)
	_add_heading("Godot Engine")
	_add_text(_rows, Engine.get_license_text().strip_edges(), COMPONENT_SIZE, UiPalette.MUTED)
	_add_heading("Bausteine der Engine")
	for component in Credits.get_component_licenses():
		_add_pair(component[0], component[1], COMPONENT_SIZE)
	_add_heading("Urheberrecht")
	_add_text(_rows, Credits.COPYRIGHT, NAME_SIZE)


func _build_thanks() -> void:
	_thanks.modulate.a = 0.0
	_thanks.alignment = BoxContainer.ALIGNMENT_CENTER
	_thanks.add_theme_constant_override(&"separation", 34)
	_root.add_child(_thanks)
	_thanks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_thanks.add_child(_create_logo(Vector2(690, 160)))
	_add_glass_text(_thanks, Credits.THANKS, 84)
	_add_text(_thanks, Credits.THANKS_NOTE, 34, UiPalette.MUTED)
	_add_text(_thanks, Credits.DEVELOPER, 40, UiPalette.AMBER, &"SubtitleLabel")


func _build_hint() -> void:
	var hint := ButtonHint.new()
	hint.action = InputActions.JUMP
	hint.text = "Schneller (halten)"
	hint.modulate.a = 0.55
	_root.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 40)
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _create_logo(extent: Vector2) -> ColorRect:
	var logo := ColorRect.new()
	var material := ShaderMaterial.new()
	material.shader = load("res://src/ui/main_menu/logo.gdshader")
	material.set_shader_parameter(&"noise_map", load("res://src/levels/environment/textures/noise.png"))
	# Rückt die Schrift in die Mitte der Fläche, sonst sitzt sie links.
	material.set_shader_parameter(&"origin", Vector2(0.24, 0.3))
	logo.material = material
	logo.custom_minimum_size = extent
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return logo


func _add_gap(height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	_rows.add_child(gap)


func _add_heading(title: String) -> void:
	_add_gap(90.0)
	_add_text(_rows, title.to_upper(), 30, UiPalette.AMBER, &"SectionLabel")


func _add_text(parent: Node, text: String, font_size: int, color := UiPalette.PAPER, variation := &"") -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	parent.add_child(label)
	return label


## Große Schrift aus orangefarbenem Glas. Zeilen brechen nur an den Umbrüchen im Text um.
func _add_glass_text(parent: Control, text: String, font_size: int) -> void:
	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(frame)
	var group := CanvasGroup.new()
	group.fit_margin = 30.0
	group.clear_margin = 30.0
	_glass.shader = preload("res://src/ui/components/glass_text.gdshader")
	group.material = _glass
	frame.add_child(group)
	var label := _add_text(group, text, font_size, Color.WHITE, &"HeadingLabel")
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	# Die Höhe steht erst fest, wenn der Text ohne Umbruch neu gesetzt ist.
	var fit := func() -> void:
		frame.custom_minimum_size = label.get_combined_minimum_size()
		_glass.set_shader_parameter(&"height", frame.custom_minimum_size.y)
	label.minimum_size_changed.connect(fit)
	fit.call()
	frame.resized.connect(func() -> void: label.size = frame.size)


func _add_role(role: String, note: String) -> void:
	var column := _add_pair(role, Credits.DEVELOPER, NAME_SIZE)
	var text := _add_text(column, note, NOTE_SIZE, UiPalette.MUTED)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_add_gap(8.0)


## Zwei Spalten, die sich in der Bildmitte treffen. Liefert die rechte.
func _add_pair(left: String, right: String, font_size: int) -> VBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", COLUMN_GAP)
	_rows.add_child(row)
	var column: VBoxContainer
	for side in 2:
		column = VBoxContainer.new()
		column.add_theme_constant_override(&"separation", -2)
		# Gleiche Grundbreite, damit die Mitte in jeder Zeile an derselben Stelle liegt.
		column.custom_minimum_size.x = (WIDTH - COLUMN_GAP) * 0.5
		row.add_child(column)
		var label := _add_text(column, right if side else left, font_size, UiPalette.PAPER if side else UiPalette.MUTED)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if side else HORIZONTAL_ALIGNMENT_RIGHT
	return column

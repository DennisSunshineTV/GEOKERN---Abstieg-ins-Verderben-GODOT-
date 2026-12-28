class_name MissionCard
extends Button
## „Fortsetzen“ als Einsatzkarte: Bild, Name und Kapitel des nächsten Levels.

const SIZE := Vector2(580, 176)
const BORDER := 4
## Linker Rand von Text und Fortschritt.
const INSET := 26.0

var _picture := PreviewImage.new()
var _frame := Panel.new()
var _over := Label.new()
var _title := Label.new()
var _chapter := Label.new()
var _bar := ProgressBar.new()
var _motion: Tween


func _init() -> void:
	custom_minimum_size = SIZE
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	add_child(_picture)
	_picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_picture.add_shade(Vector2(0.12, 0.0), Vector2(0.95, 0.0), 0.94)
	_add_label(_over, &"SectionLabel", Vector2(INSET, 20))
	_add_label(_title, &"HeadingLabel", Vector2(INSET, 48))
	_add_label(_chapter, &"HintLabel", Vector2(INSET, 110))
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_bar)
	_bar.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	# Innerhalb des Rahmens, sonst verschwindet der Balken, wenn die Karte gewählt ist.
	_bar.offset_left = INSET
	_bar.offset_right = -INSET
	_bar.offset_top = -22.0
	_bar.offset_bottom = -16.0
	_bar.max_value = SaveData.LEVEL_COUNT
	var outline := StyleBoxFlat.new()
	outline.draw_center = false
	outline.set_border_width_all(BORDER)
	outline.border_color = UiPalette.AMBER
	outline.shadow_color = Color(UiPalette.AMBER, 0.2)
	outline.shadow_size = 16
	_frame.add_theme_stylebox_override(&"panel", outline)
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_frame)
	_frame.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _ready() -> void:
	focus_entered.connect(_animate.bind(1.0))
	focus_exited.connect(_animate.bind(0.0))
	MenuEntry.follow_mouse(self)
	_set_highlight(1.0 if has_focus() else 0.0)


func show_level(level: LevelData, chapter: ChapterData, completed: int, is_resumed: bool) -> void:
	accessibility_name = "Fortsetzen: %s" % level.get_display_name()
	_picture.show_picture(level.get_preview(), false)
	_over.text = "FORTSETZEN  /  RÜCKSETZPUNKT" if is_resumed else "FORTSETZEN"
	_title.text = level.title.to_upper()
	_chapter.text = "Level %d   ·   Kapitel %s: %s" % [level.number, chapter.numeral, chapter.title]
	_bar.value = completed


func _add_label(label: Label, variation: StringName, at: Vector2) -> void:
	label.theme_type_variation = variation
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.position = at
	add_child(label)


func _animate(target: float) -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween()
	_motion.tween_method(_set_highlight, _frame.modulate.a, target, MenuEntry.PLATE_TIME)


func _set_highlight(value: float) -> void:
	_frame.modulate.a = value
	_picture.self_modulate = Color.WHITE * lerpf(0.62, 1.08, value)
	_picture.self_modulate.a = 1.0

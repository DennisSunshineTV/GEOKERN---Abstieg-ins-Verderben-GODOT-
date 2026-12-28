class_name HudCompass
extends Control
## Kompassband am oberen Bildrand mit Himmelsrichtungen, Ziel und Gegnern im Kampf.

const WIDTH := 640.0
const HEIGHT := 34.0
const TOP := 26.0
## Sichtbarer Winkel zu jeder Seite.
const REACH := 80.0
const NAMES: Dictionary[int, String] = {0: "N", 45: "NO", 90: "O", 135: "SO", 180: "S", 225: "SW", 270: "W", 315: "NW"}
const ENEMY_REACH := 45.0

var director: LevelDirector
var visibility := 1.0:
	set(value):
		visibility = value
		visible = value > 0.01
		modulate.a = value

var _font: Font
var _bold: Font
var _state := Vector4.INF


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_font = get_theme_default_font()
	_bold = get_theme_font(&"font", &"KeyBadge")


func _process(_delta: float) -> void:
	if visible:
		# Nur neu zeichnen, wenn sich etwas sichtbar verschiebt. Im Kampf laufen die Gegner.
		var player := director.level.player.global_position
		var state := Vector4(roundf(director.level.camera.global_rotation.y * 500.0), roundf(player.x * 4.0), roundf(player.z * 4.0), director.encounters.find(director.active))
		if state != _state or director.active:
			_state = state
			queue_redraw()


func _draw() -> void:
	var heading := rad_to_deg(-director.level.camera.global_rotation.y)
	var half := WIDTH * 0.5
	var dark := Color(UiPalette.INK, 0.62)
	var clear := Color(UiPalette.INK, 0.0)
	for side: float in [-1.0, 1.0]:
		draw_polygon(PackedVector2Array([Vector2(0, TOP), Vector2(side * half, TOP), Vector2(side * half, TOP + HEIGHT), Vector2(0, TOP + HEIGHT)]),
				PackedColorArray([dark, clear, clear, dark]))
	for step in range(ceili((heading - REACH) / 15.0), floori((heading + REACH) / 15.0) + 1):
		var angle := step * 15
		var x := _get_place(angle - heading)
		var alpha := _get_alpha(x)
		var bearing := posmod(angle, 360)
		draw_line(Vector2(x, TOP), Vector2(x, TOP + (7.0 if NAMES.has(bearing) else 4.0)), Color(UiPalette.PAPER, alpha * 0.7), 1.5)
		if NAMES.has(bearing):
			_write(NAMES[bearing], x, 23, _bold, Color(UiPalette.PAPER, alpha))
		else:
			_write(str(bearing), x, 14, _font, Color(UiPalette.MUTED, alpha * 0.85))
	var at := director.level.player.global_position
	if director.active:
		for target in director.level.battle.targets:
			if target is Enemy and not target.health.is_dead and target.global_position.distance_to(at) < ENEMY_REACH:
				_mark(target.global_position - at, heading, Color(1.0, 0.33, 0.2), 4.5)
	var goal := director.get_marker()
	if not goal.is_equal_approx(Vector3.INF):
		_mark(goal - at, heading, UiPalette.AMBER, 8.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-7, TOP - 11), Vector2(7, TOP - 11), Vector2(0, TOP - 1)]), UiPalette.PAPER)


## Raute auf der Unterkante des Bands. Was dahinter liegt, bleibt am Rand stehen.
func _mark(offset: Vector3, heading: float, color: Color, radius: float) -> void:
	var angle := clampf(wrapf(rad_to_deg(atan2(offset.x, -offset.z)) - heading, -180.0, 180.0), -REACH, REACH)
	var spot := Vector2(_get_place(angle), TOP + HEIGHT + 3.0)
	draw_colored_polygon(PackedVector2Array([spot + Vector2(0, -radius), spot + Vector2(radius * 0.8, 0), spot + Vector2(0, radius), spot + Vector2(-radius * 0.8, 0)]), color)


func _get_place(angle: float) -> float:
	return angle / REACH * WIDTH * 0.5


func _get_alpha(x: float) -> float:
	return smoothstep(WIDTH * 0.5, WIDTH * 0.32, absf(x))


func _write(text: String, x: float, font_size: int, font: Font, color: Color) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2(x - width * 0.5, TOP + HEIGHT - 7.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

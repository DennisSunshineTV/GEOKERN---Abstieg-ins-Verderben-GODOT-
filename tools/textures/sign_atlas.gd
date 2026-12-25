extends Node2D
## Zeichnet die Schildertafel: 4 x 4 Felder mit Aufschriften, Warnzeichen und Bannern.
## Reihenfolge siehe LevelKit.Sign.
##
## Mit [member mask] entsteht dieselbe Zeichnung in Weiß, daraus wird die Deckkraft.

const CELLS := 4
const PAPER := Color(0.80, 0.78, 0.72)
const INK := Color(0.055, 0.055, 0.06)
const YELLOW := Color(0.80, 0.56, 0.07)
const RED := Color(0.50, 0.065, 0.045)
const TEAL := Color(0.10, 0.34, 0.38)

var mask := false
var _size := 0.0
var _origin := Vector2.ZERO
var _font: Font = ThemeDB.fallback_font


func _draw() -> void:
	_size = get_viewport_rect().size.x / CELLS
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.9
	_font = bold
	if not mask:
		draw_rect(get_viewport_rect(), Color(0.45, 0.43, 0.40))
	var cells: Array[Callable] = [_restricted, _core_banner, _radiation, _hazard,
			_stencil.bind("GEOKERN", "TIEFENFORSCHUNG", PAPER), _stencil.bind("01", "SEKTOR", PAPER), _arrow.bind("TIEFENTOR", "2 km"), _emergency,
			_graffiti.bind(["KEHRT", "UM"], Color(0.62, 0.10, 0.06)), _graffiti.bind(["ES LEBT", "DA UNTEN"], PAPER), _notice, _stencil.bind("02", "SEKTOR", YELLOW),
			_arrow.bind("SCHACHT 3", "ABSTIEG"), _stencil.bind("03", "SEKTOR", PAPER), _long_banner, _stripes]
	for k in cells.size():
		_origin = Vector2(k % CELLS, k / CELLS) * _size
		cells[k].call()


func _restricted() -> void:
	_plate(Rect2(0.04, 0.20, 0.92, 0.60), YELLOW)
	_plate(Rect2(0.07, 0.235, 0.86, 0.53), INK)
	_plate(Rect2(0.08, 0.25, 0.84, 0.50), YELLOW)
	_trefoil(Vector2(0.21, 0.42), 0.095, INK)
	_text("SPERRZONE", Vector2(0.62, 0.46), 0.60, 0.13, INK)
	_text("BETRETEN VERBOTEN", Vector2(0.5, 0.66), 0.76, 0.09, INK)


func _core_banner() -> void:
	_plate(Rect2(0.03, 0.02, 0.94, 0.96), RED)
	_emblem(Vector2(0.5, 0.40), 0.25, PAPER)
	_text("GEOKERN", Vector2(0.5, 0.82), 0.82, 0.17, PAPER)


func _radiation() -> void:
	_poly([Vector2(0.5, 0.08), Vector2(0.96, 0.88), Vector2(0.04, 0.88)], INK)
	_poly([Vector2(0.5, 0.14), Vector2(0.91, 0.85), Vector2(0.09, 0.85)], YELLOW)
	_trefoil(Vector2(0.5, 0.60), 0.19, INK)


func _hazard() -> void:
	_poly([Vector2(0.5, 0.08), Vector2(0.96, 0.88), Vector2(0.04, 0.88)], INK)
	_poly([Vector2(0.5, 0.14), Vector2(0.91, 0.85), Vector2(0.09, 0.85)], YELLOW)
	_poly([Vector2(0.455, 0.36), Vector2(0.545, 0.36), Vector2(0.525, 0.65), Vector2(0.475, 0.65)], INK)
	_circle(Vector2(0.5, 0.74), 0.042, INK)


func _stencil(big: String, small: String, color: Color) -> void:
	var is_number := big.length() < 3
	_text(big, Vector2(0.5, 0.52), 0.90, 0.62 if is_number else 0.21, color)
	_text(small, Vector2(0.5, 0.14 if is_number else 0.70), 0.72, 0.10, color)
	# Stege der Schablone
	for k in 5:
		_plate(Rect2(0.13 + k * 0.18, 0.2, 0.010, 0.62), Color.BLACK, true)
	if not is_number:
		_plate(Rect2(0.05, 0.345, 0.90, 0.018), color)


func _arrow(big: String, small: String) -> void:
	_plate(Rect2(0.03, 0.24, 0.94, 0.52), TEAL)
	_poly([Vector2(0.08, 0.50), Vector2(0.20, 0.36), Vector2(0.20, 0.45), Vector2(0.30, 0.45), Vector2(0.30, 0.55), Vector2(0.20, 0.55), Vector2(0.20, 0.64)], PAPER)
	_text(big, Vector2(0.64, 0.43), 0.60, 0.14, PAPER)
	_text(small, Vector2(0.64, 0.62), 0.55, 0.11, PAPER)


func _emergency() -> void:
	_plate(Rect2(0.04, 0.22, 0.92, 0.56), Color(0.62, 0.60, 0.55))
	_plate(Rect2(0.04, 0.22, 0.92, 0.17), RED)
	_text("EVAKUIERUNG", Vector2(0.5, 0.305), 0.80, 0.12, PAPER)
	_text("SAMMELPUNKT A", Vector2(0.5, 0.52), 0.78, 0.11, INK)
	_text("RUHE BEWAHREN", Vector2(0.5, 0.67), 0.70, 0.08, INK)


func _graffiti(lines: Array, color: Color) -> void:
	for k in lines.size():
		draw_set_transform(_at(Vector2(0.5, 0.34 + k * 0.33)), -0.06 + k * 0.03, Vector2(1.0, 1.0))
		_centered(lines[k], 0.90, 0.30, color)
		# Farbe läuft herunter
		for m in 6:
			var x := (-0.36 + m * 0.145 + sin(m * 9.1 + k) * 0.03) * _size
			draw_line(Vector2(x, 0.02 * _size), Vector2(x, (0.13 + 0.09 * absf(sin(m * 5.3 + k * 2.0))) * _size), _tone(color), _size * 0.008)
		draw_set_transform(Vector2.ZERO)


func _notice() -> void:
	_plate(Rect2(0.20, 0.10, 0.60, 0.80), Color(0.66, 0.63, 0.55))
	_plate(Rect2(0.20, 0.10, 0.60, 0.13), INK)
	_text("BEKANNTMACHUNG", Vector2(0.5, 0.165), 0.52, 0.065, PAPER)
	for k in 11:
		_plate(Rect2(0.26, 0.29 + k * 0.045, 0.48 - 0.16 * absf(sin(k * 2.7)), 0.012), Color(0.20, 0.19, 0.18))
	_emblem(Vector2(0.66, 0.83), 0.045, RED)


func _long_banner() -> void:
	_plate(Rect2(0.0, 0.0, 1.0, 1.0), RED)
	# Das Feld wird später dreimal so lang wie breit gezogen, deshalb hier in die Breite
	const STRETCH := Vector2(3.2, 1.0)
	var middle := _origin + Vector2(0.5, 0.0) * _size
	draw_set_transform(middle * (Vector2.ONE - STRETCH), 0.0, STRETCH)
	_emblem(Vector2(0.5, 0.17), 0.105, PAPER)
	for k in 7:
		draw_set_transform(_at(Vector2(0.5, 0.40 + k * 0.080)), 0.0, STRETCH)
		_centered("GEOKERN"[k], 0.2, 0.088, PAPER)
	draw_set_transform(Vector2.ZERO)


func _stripes() -> void:
	_plate(Rect2(0.0, 0.3, 1.0, 0.4), YELLOW)
	for k in 6:
		var x := -0.05 + k * 0.2
		_poly([Vector2(x, 0.7), Vector2(x + 0.1, 0.7), Vector2(x + 0.2, 0.3), Vector2(x + 0.1, 0.3)], INK)


# --- Formen --------------------------------------------------------------------

func _tone(color: Color) -> Color:
	return Color.WHITE if mask else color


func _at(p: Vector2) -> Vector2:
	return _origin + p.clamp(Vector2.ZERO, Vector2.ONE) * _size


func _plate(rect: Rect2, color: Color, erase := false) -> void:
	if erase and not mask:
		return
	draw_rect(Rect2(_at(rect.position), rect.size * _size), color if erase else _tone(color))


func _poly(points: Array[Vector2], color: Color) -> void:
	var p := PackedVector2Array()
	for point in points:
		p.append(_at(point))
	draw_colored_polygon(p, _tone(color))


func _circle(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(_at(center), radius * _size, _tone(color))


func _trefoil(center: Vector2, radius: float, color: Color) -> void:
	for k in 3:
		var points: Array[Vector2] = []
		var from := -PI * 0.5 + PI / 6.0 + k * TAU / 3.0
		for m in 13:
			points.append(center + Vector2.from_angle(from + PI / 3.0 * m / 12.0) * radius)
		for m in 13:
			points.append(center + Vector2.from_angle(from + PI / 3.0 * (12 - m) / 12.0) * radius * 0.30)
		_poly(points, color)
	_circle(center, radius * 0.20, color)


## Zeichen der Anlage: Erdkern mit Ringen und Bohrspitze.
func _emblem(center: Vector2, radius: float, color: Color) -> void:
	draw_arc(_at(center), radius * _size, 0.0, TAU, 64, _tone(color), radius * _size * 0.13)
	draw_arc(_at(center), radius * 0.68 * _size, PI * 0.62, PI * 2.38, 48, _tone(color), radius * _size * 0.09)
	_circle(center, radius * 0.34, color)
	_poly([center + Vector2(-0.20, 0.52) * radius, center + Vector2(0.20, 0.52) * radius, center + Vector2(0, 1.32) * radius], color)


func _text(text: String, center: Vector2, width: float, height: float, color: Color) -> void:
	draw_set_transform(_at(center))
	_centered(text, width, height, color)
	draw_set_transform(Vector2.ZERO)


func _centered(text: String, width: float, height: float, color: Color) -> void:
	var font_size := roundi(height * _size * 1.3)
	var extent := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	if extent.x > width * _size:
		font_size = roundi(font_size * width * _size / extent.x)
		extent = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(_font, Vector2(-extent.x * 0.5, font_size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _tone(color))

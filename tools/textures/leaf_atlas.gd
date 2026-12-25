extends Node2D
## Zeichnet die Pflanzentafel: 4 x 4 Felder, jedes Blatt einzeln. Hinten liegende Blätter
## sind dunkler, dadurch wirkt jedes Büschel räumlich.
##
## Mit [member mask] entsteht dieselbe Zeichnung in Weiß, daraus wird die Deckkraft.

const CELLS := 4
## Untergrund unter der Farbe, damit Blattränder keinen dunklen Saum bekommen.
const UNDERLAY := Color(0.16, 0.19, 0.07)
const GREEN: Array[Color] = [Color(0.20, 0.27, 0.08), Color(0.28, 0.35, 0.11), Color(0.36, 0.41, 0.15)]
const IVY: Array[Color] = [Color(0.13, 0.20, 0.07), Color(0.20, 0.28, 0.09), Color(0.31, 0.35, 0.12)]
const DRY: Array[Color] = [Color(0.45, 0.36, 0.17), Color(0.58, 0.48, 0.25), Color(0.39, 0.30, 0.15)]
const AUTUMN: Array[Color] = [Color(0.45, 0.28, 0.08), Color(0.52, 0.38, 0.12), Color(0.36, 0.33, 0.11)]

var mask := false
var random := RandomNumberGenerator.new()
var _size := 0.0
var _origin := Vector2.ZERO


func _draw() -> void:
	_size = get_viewport_rect().size.x / CELLS
	if not mask:
		draw_rect(get_viewport_rect(), UNDERLAY)
	var cells: Array[Callable] = [_tuft.bind(GREEN, 120, 0.86), _tall_grass, _flowers, _fern,
			_ivy_patch.bind(1.0), _ivy_patch.bind(0.6), _strands.bind(5), _strands.bind(3),
			_bush.bind(GREEN, 620), _bush.bind(AUTUMN, 520), _twigs, _branch,
			_tuft.bind(DRY, 95, 0.62), _litter, _nettles, _creeper]
	for k in cells.size():
		random.seed = 100 + k
		_origin = Vector2(k % CELLS, k / CELLS) * _size
		cells[k].call()


# --- Felder --------------------------------------------------------------------

func _tuft(colors: Array[Color], count: int, height: float) -> void:
	for k in count:
		var depth := float(k) / count
		var x := 0.5 + random.randfn(0.0, 0.11)
		var lean := random.randfn(0.0, 0.16) + (x - 0.5) * 0.9
		_blade(Vector2(x, 0.995), lean, height * random.randf_range(0.45, 1.08) * (1.0 - absf(lean) * 0.35),
				random.randf_range(0.006, 0.0125), _pick(colors, depth))


func _tall_grass() -> void:
	for k in 60:
		var x := 0.5 + random.randfn(0.0, 0.12)
		_blade(Vector2(x, 0.995), random.randfn(0.0, 0.14) + (x - 0.5) * 0.7, random.randf_range(0.35, 0.75), 0.008, _pick(GREEN, k / 60.0))
	for k in 26:
		var x := 0.5 + random.randfn(0.0, 0.13)
		var lean := random.randfn(0.0, 0.10) + (x - 0.5) * 0.6
		var height := random.randf_range(0.70, 0.96)
		var color := _pick(DRY, k / 26.0)
		_blade(Vector2(x, 0.995), lean, height, 0.0045, color)
		# Ähre
		for m in 16:
			var t := 1.0 - m * 0.013
			var at := _curve(Vector2(x, 0.995), lean, height, t)
			_leaf(at, -PI * 0.5 + lean + (0.45 if m % 2 == 0 else -0.45), 0.030, 0.009, color.lightened(0.12))


func _flowers() -> void:
	for k in 50:
		var x := 0.5 + random.randfn(0.0, 0.15)
		_blade(Vector2(x, 0.995), random.randfn(0.0, 0.2) + (x - 0.5) * 0.6, random.randf_range(0.2, 0.5), 0.008, _pick(GREEN, k / 50.0))
	for k in 13:
		var x := 0.5 + random.randfn(0.0, 0.17)
		var lean := random.randfn(0.0, 0.10) + (x - 0.5) * 0.7
		var height := random.randf_range(0.55, 0.96)
		var foot := Vector2(x, 0.995)
		_blade(foot, lean, height, 0.0055, _pick(GREEN, 0.5))
		for m in 9:
			var at := _curve(foot, lean, height, 0.12 + m * 0.06)
			_leaf(at, -PI * 0.5 + (1.0 if m % 2 == 0 else -1.0) * random.randf_range(0.7, 1.2), 0.075 - m * 0.004, 0.020, _pick(GREEN, m / 9.0))
		var tone := Color(0.40, 0.20, 0.50).lerp(Color(0.62, 0.42, 0.70), random.randf())
		for m in 46:
			var t := random.randf()
			var at := _curve(foot, lean, height, lerpf(0.66, 1.0, t)) + Vector2(random.randfn(0.0, 0.013) * (1.4 - t), 0.0)
			_dot(at, random.randf_range(0.005, 0.010) * (1.3 - t * 0.6), tone.darkened(0.35 * (1.0 - m / 46.0)).lightened(random.randf() * 0.15))


func _fern() -> void:
	for k in 13:
		var lean := lerpf(-0.95, 0.95, ((k * 5) % 13) / 12.0) + random.randfn(0.0, 0.06)
		var height := random.randf_range(0.62, 0.92) * (1.0 - absf(lean) * 0.22)
		var foot := Vector2(0.5 + lean * 0.04, 0.99)
		var color := _pick(GREEN, k / 13.0)
		_blade(foot, lean, height, 0.004, color.darkened(0.2))
		for m in 26:
			var t := 0.14 + m * 0.033
			var at := _curve(foot, lean, height, t)
			var ahead := (_curve(foot, lean, height, t + 0.02) - at).angle()
			var reach := 0.115 * sin(clampf(t * 1.05, 0.0, 1.0) * PI) + 0.012
			for side: float in [-1.0, 1.0]:
				_leaf(at, ahead + side * 1.12, reach, 0.013, color.lightened(random.randf() * 0.1))


func _ivy_patch(density: float) -> void:
	for k in 9:
		_vine(Vector2(0.5, 0.5) + Vector2.from_angle(random.randf() * TAU) * 0.05, random.randf() * TAU, 0.42)
	var count := roundi(620 * density)
	for k in count:
		var depth := float(k) / count
		var at := Vector2(0.5, 0.5) + Vector2.from_angle(random.randf() * TAU) * 0.44 * pow(random.randf(), 0.62 / density)
		_ivy_leaf(at, PI * 0.5 + random.randfn(0.0, 0.5), random.randf_range(0.030, 0.054), _pick(IVY, depth))


func _strands(count: int) -> void:
	for s in count:
		var x := (s + 0.5) / count + random.randfn(0.0, 0.02)
		var length := random.randf_range(0.55, 0.98)
		var sway := random.randf_range(-0.03, 0.03)
		var points := PackedVector2Array()
		for k in 24:
			var t := k / 23.0
			points.append(_at(Vector2(clampf(x + sin(t * 5.0 + s) * 0.018 + sway * t, 0.04, 0.96), length * t)))
		draw_polyline(points, _tone(Color(0.17, 0.13, 0.07)), _size * 0.005)
		var leaves := roundi(length * 62)
		for k in leaves:
			var t := random.randf()
			var spread := lerpf(0.075, 0.025, t)
			var at := Vector2(clampf(x + sin(t * 5.0 + s) * 0.018 + sway * t + random.randfn(0.0, spread * 0.55), 0.045, 0.955), length * t + 0.01)
			_ivy_leaf(at, PI * 0.5 + random.randfn(0.0, 0.45), random.randf_range(0.024, 0.043) * (1.1 - t * 0.4), _pick(IVY, float(k) / leaves))


func _bush(colors: Array[Color], count: int) -> void:
	for k in 24:
		var angle := -PI * 0.5 + random.randfn(0.0, 0.75)
		_vine(Vector2(0.5, 0.97), angle, random.randf_range(0.4, 0.8), Color(0.16, 0.12, 0.07))
	for k in count:
		var depth := float(k) / count
		var angle := random.randf() * TAU
		var at := Vector2(0.5, 0.52) + Vector2(cos(angle) * 0.44, sin(angle) * 0.42) * pow(random.randf(), 0.6)
		var outward := (at - Vector2(0.5, 0.75)).angle() + random.randfn(0.0, 0.6)
		_leaf(at, outward, random.randf_range(0.045, 0.078), random.randf_range(0.017, 0.027), _pick(colors, depth))


func _twigs() -> void:
	for k in 9:
		_twig(Vector2(0.5 + random.randfn(0.0, 0.05), 0.995), -PI * 0.5 + random.randfn(0.0, 0.32), random.randf_range(0.30, 0.42), 0.0085, 4)


func _twig(from: Vector2, angle: float, length: float, width: float, level: int) -> void:
	var to := from + Vector2.from_angle(angle) * length
	if to.x < 0.03 or to.x > 0.97 or to.y < 0.03:
		return
	draw_line(_at(from), _at(to), _tone(Color(0.21, 0.165, 0.12).lightened(random.randf() * 0.12)), _size * width)
	if level == 0:
		return
	for k in 3:
		_twig(from.lerp(to, random.randf_range(0.45, 1.0)), angle + random.randfn(0.0, 0.55), length * random.randf_range(0.45, 0.72), width * 0.62, level - 1)


func _branch() -> void:
	# Ast von links nach rechts, Laub zu beiden Seiten
	for pass_index in 2:
		for k in 11:
			var x := 0.06 + k * 0.075
			var from := Vector2(x, 0.5 + sin(x * 5.0) * 0.03)
			for side: float in [-1.0, 1.0]:
				var angle := side * random.randf_range(0.55, 1.0)
				var reach := random.randf_range(0.22, 0.40) * sin(clampf(x + 0.18, 0.0, 1.0) * PI)
				var to := from + Vector2.from_angle(angle) * reach
				draw_line(_at(from), _at(to), _tone(Color(0.18, 0.13, 0.08)), _size * 0.005)
				for m in 15:
					var spot := from.lerp(to, random.randf_range(0.15, 1.05))
					_leaf(spot, angle + random.randfn(0.0, 0.8), random.randf_range(0.045, 0.072), random.randf_range(0.018, 0.026), _pick(GREEN, 0.2 + pass_index * 0.6 * random.randf()))
		if pass_index == 0:
			draw_line(_at(Vector2(0.0, 0.5)), _at(Vector2(0.9, 0.47)), _tone(Color(0.17, 0.125, 0.08)), _size * 0.012)


func _litter() -> void:
	for k in 90:
		var at := Vector2(0.5, 0.5) + Vector2.from_angle(random.randf() * TAU) * 0.44 * sqrt(random.randf())
		_leaf(at, random.randf() * TAU, random.randf_range(0.045, 0.085), random.randf_range(0.018, 0.034), _pick(AUTUMN if random.randf() < 0.7 else DRY, k / 90.0))


func _nettles() -> void:
	for k in 17:
		var x := 0.5 + clampf(random.randfn(0.0, 0.14), -0.24, 0.24)
		var lean := random.randfn(0.0, 0.08) + (x - 0.5) * 0.4
		var height := random.randf_range(0.5, 0.95)
		var foot := Vector2(x, 0.995)
		var color := _pick(GREEN, k / 17.0)
		_blade(foot, lean, height, 0.005, color.darkened(0.25))
		for m in 11:
			var t := 0.16 + m * 0.08
			for side: float in [-1.0, 1.0]:
				_leaf(_curve(foot, lean, height, t), -PI * 0.5 + side * random.randf_range(1.2, 1.75), 0.105 * (1.15 - t * 0.8), 0.027 * (1.2 - t * 0.7), color.lightened(random.randf() * 0.12))


func _creeper() -> void:
	# Bodendecker: kleine Blätter, zur Mitte dicht
	for k in 420:
		var at := Vector2(0.5, 0.5) + Vector2.from_angle(random.randf() * TAU) * 0.45 * pow(random.randf(), 0.75)
		_leaf(at, random.randf() * TAU, random.randf_range(0.022, 0.038), random.randf_range(0.012, 0.018), _pick(IVY, k / 420.0))


# --- Formen --------------------------------------------------------------------

func _pick(colors: Array[Color], depth: float) -> Color:
	var color := colors[random.randi() % colors.size()]
	return Color(color * (lerpf(0.42, 1.12, depth) * random.randf_range(0.85, 1.15)), 1.0)


func _tone(color: Color) -> Color:
	return Color.WHITE if mask else Color(color, 1.0)


func _at(p: Vector2) -> Vector2:
	return _origin + p * _size


func _curve(foot: Vector2, lean: float, height: float, t: float) -> Vector2:
	return foot + Vector2(lean * height * t * t * 0.75, -height * t * (1.0 - 0.18 * absf(lean) * t))


func _blade(foot: Vector2, lean: float, height: float, width: float, color: Color) -> void:
	var steps := 7
	for k in steps:
		var a := float(k) / steps
		var b := float(k + 1) / steps
		var p := _curve(foot, lean, height, a)
		var q := _curve(foot, lean, height, b)
		var side := (q - p).orthogonal().normalized() * width
		var shade := color.darkened(0.55 * (1.0 - a))
		var wa := side * (1.0 - a * a)
		var wb := side * (1.0 - b * b) + side * 0.02
		draw_colored_polygon([_at(p - wa), _at(q - wb), _at(q), _at(p)], _tone(shade.darkened(0.12)))
		draw_colored_polygon([_at(p), _at(q), _at(q + wb), _at(p + wa)], _tone(shade.lightened(0.08)))


## Blatt mit Mittelrippe, eine Hälfte heller als die andere.
func _leaf(at: Vector2, angle: float, length: float, width: float, color: Color) -> void:
	var along := Vector2.from_angle(angle)
	var side := along.orthogonal()
	var tip := at + along * length
	for half: float in [-1.0, 1.0]:
		var p := PackedVector2Array([_at(at)])
		for t: float in [0.2, 0.42, 0.68]:
			p.append(_at(at + along * length * t + side * half * width * sin(pow(t, 0.8) * PI)))
		p.append(_at(tip))
		draw_colored_polygon(p, _tone(color.lightened(0.10) if half > 0.0 else color.darkened(0.16)))
	if not mask:
		draw_line(_at(at), _at(tip), color.darkened(0.3), _size * 0.0016)


## Efeu: fünf Lappen, Adern vom Stiel aus.
func _ivy_leaf(at: Vector2, angle: float, size: float, color: Color) -> void:
	var along := Vector2.from_angle(angle)
	var side := along.orthogonal()
	var shape: Array[Vector2] = [Vector2(0, 0), Vector2(0.55, -0.12), Vector2(0.72, 0.30), Vector2(0.42, 0.42), Vector2(0.62, 0.82), Vector2(0.26, 0.80), Vector2(0, 1.35)]
	for half: float in [-1.0, 1.0]:
		var p := PackedVector2Array()
		for s in shape:
			p.append(_at(at + (side * s.x * half + along * s.y) * size))
		draw_colored_polygon(p, _tone(color.lightened(0.12) if half > 0.0 else color.darkened(0.14)))
	if not mask:
		for v: Vector2 in [Vector2(0, 1.2), Vector2(0.5, 0.7), Vector2(-0.5, 0.7), Vector2(0.55, 0.22), Vector2(-0.55, 0.22)]:
			draw_line(_at(at), _at(at + (side * v.x + along * v.y) * size), color.lightened(0.22), _size * 0.0013)


func _vine(from: Vector2, angle: float, length: float, color := Color(0.17, 0.13, 0.07)) -> void:
	var points := PackedVector2Array([_at(from)])
	var at := from
	for k in 12:
		angle += random.randfn(0.0, 0.16)
		at += Vector2.from_angle(angle) * length / 12.0
		if not Rect2(0.04, 0.04, 0.92, 0.94).has_point(at):
			break
		points.append(_at(at))
	if points.size() > 1:
		draw_polyline(points, _tone(color), _size * 0.005)


func _dot(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(_at(at), radius * _size, _tone(color))

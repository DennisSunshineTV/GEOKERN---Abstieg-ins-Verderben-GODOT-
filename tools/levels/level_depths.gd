class_name LevelDepths
extends RefCounted
## Natur unter der Erde: Kristalle, Felssäulen, Felsbrücken, Wasser.

const Surface := LevelGeometry.Surface
const TEAL := Color(0.10, 0.88, 0.80)
const VIOLET := Color(0.62, 0.24, 1.0)

var g: LevelGeometry


func _init(geometry: LevelGeometry) -> void:
	g = geometry


# --- Kristalle ---------------------------------------------------------------

## Sechseckiger Kristall, der von [param foot] in [param direction] wächst.
func crystal(foot: Vector3, direction: Vector3, length: float, radius: float, color: Color,
		solid := false) -> void:
	var up := direction.normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.BACK).normalized()
	side = side.rotated(up, g.random.randf() * TAU)
	var tip := foot + up * length + side * radius * g.random.randf_range(-0.3, 0.3)
	var rings: Array[PackedVector3Array] = []
	for level: Array in [[0.0, 0.72], [0.66 + g.random.randf() * 0.1, 1.0]]:
		var points := PackedVector3Array()
		for k in 6:
			var reach: float = radius * level[1] * (0.82 + 0.36 * absf(sin(k * 2.1 + foot.x)))
			points.append(foot + up * length * level[0] + side.rotated(up, -TAU * k / 6.0) * reach)
		rings.append(points)
	var low := Color(color, 0.0)
	var middle := Color(color, 0.6)
	var high := Color(color.lerp(Color.WHITE, 0.12), 1.0)
	for k in 6:
		var m := (k + 1) % 6
		g.sheet(Surface.CRYSTAL, [rings[0][k], rings[0][m], rings[1][m], rings[1][k]],
				[low, low, middle, middle], 1, 2)
		g.sheet(Surface.CRYSTAL, [rings[1][k], rings[1][m], tip, tip], [middle, middle, high, high], 1, 1)
	if solid:
		var hull := PackedVector3Array([tip])
		for points in rings:
			hull.append_array(points)
		g.add_convex_solid(hull)


## Gruppe aus einem großen und mehreren kleinen Kristallen mit eigenem Licht.
func cluster(foot: Vector3, direction: Vector3, size: float, color: Color, count := 6,
		solid := false) -> void:
	var up := direction.normalized()
	for k in count:
		var lean := Vector3(g.random.randf_range(-1, 1), g.random.randf_range(-1, 1), g.random.randf_range(-1, 1))
		lean -= up * lean.dot(up)
		var is_main := k == 0
		var length := size * (1.0 if is_main else g.random.randf_range(0.3, 0.72))
		var tone := color.lerp(VIOLET if color == TEAL else TEAL, 0.12 * g.random.randf())
		crystal(foot + lean * size * (0.0 if is_main else 0.26) - up * size * 0.06,
				up + lean * (0.12 if is_main else 0.5), length, length * g.random.randf_range(0.13, 0.19),
				tone, solid and is_main)
	g.add_lamp(foot + up * size * 0.75 + Vector3.UP * 0.5, color, 16.0 * size, 7.0 + size * 2.4)


# --- Fels --------------------------------------------------------------------

## Felssäule mit ebener, begehbarer Oberseite. [param top] ist deren Mitte.
func mesa(top: Vector3, radius: float, height: float, seed_value: int, color := Color.WHITE,
		flare := 1.35, surface := Surface.ROCK) -> void:
	var noise := LevelIndustry.rock_noise(seed_value)
	var around := maxi(10, roundi(TAU * radius / 2.4))
	var wall := maxi(2, roundi(height / 2.8))
	var cap := maxi(1, roundi(radius / 2.6))
	var at := func(i: int, j: int) -> Vector3:
		var angle := -TAU * (i % around) / around
		if j <= wall:
			var t := float(j) / wall
			var p := top + LevelGeometry.polar(radius * lerpf(flare, 1.0, sqrt(t)), angle, (t - 1.0) * height)
			var amount := maxf(radius * 0.2, 1.2) * lerpf(1.0, 0.12, t)
			return p + LevelIndustry.rock_shift(noise, p, amount) * Vector3(1, 0.0 if j == wall else 0.6, 1)
		var inward := 1.0 - float(j - wall) / cap
		var p := top + LevelGeometry.polar(radius * inward, angle)
		return p + Vector3.UP * noise.get_noise_2d(p.x * 3.0, p.z * 3.0) * 0.22
	g.rock_sheet(around, wall + cap, at, Callable(), color, surface)


## Natürliche Felsbrücke mit ebener Oberseite. Endpunkte liegen auf Laufhöhe.
func arch_bridge(from: Vector3, to: Vector3, width: float, rise: float, thickness: float,
		seed_value: int, color := Color.WHITE) -> void:
	var noise := LevelIndustry.rock_noise(seed_value)
	var along := ((to - from) * Vector3(1, 0, 1)).normalized()
	var side := along.cross(Vector3.UP)
	var rows := roundi(from.distance_to(to) / 2.2)
	var at := func(i: int, j: int) -> Vector3:
		var t := float(j) / rows
		var angle := -TAU * (i % 12) / 12.0
		var p := from.lerp(to, t) + Vector3.UP * rise * 4.0 * t * (1.0 - t)
		p += side * cos(angle) * width * 0.5
		var below := minf(sin(angle), 0.0)
		if below < -0.01:
			# An den Enden dicker, in der Mitte schlank
			p += Vector3.UP * below * thickness * (1.0 + pow(2.0 * t - 1.0, 2.0) * 1.8)
			p += LevelIndustry.rock_shift(noise, p, 1.1)
		return p
	g.rock_sheet(12, rows, at, Callable(), color)


# --- Wasser ------------------------------------------------------------------

## Wasserfläche in einem Rechteck (x, z).
func water(area: Rect2, height: float, color: Color) -> void:
	g.quad(Surface.WATER, Vector3(area.position.x, height, area.end.y), Vector3(area.end.x, height, area.end.y),
			Vector3(area.end.x, height, area.position.y), Vector3(area.position.x, height, area.position.y), color, 9.0)


## Leuchtende Pfütze mit unregelmäßigem Rand.
func puddle(center: Vector3, radius: float, stretch: float, yaw: float, color: Color) -> void:
	g.push(center, yaw)
	var previous := Vector3.ZERO
	var phase := center.x + center.z
	for k in 25:
		var angle := TAU * k / 24.0
		var reach := radius * (0.72 + 0.20 * sin(angle * 2.0 + phase) + 0.14 * sin(angle * 5.0 + phase * 1.7))
		var next := Vector3(cos(angle) * reach * stretch, 0.0, sin(angle) * reach)
		if k > 0:
			g.triangle(Surface.WATER, Vector3.ZERO, next, previous, Color(color.lerp(Color.WHITE, 0.12), 0.0))
		previous = next
	g.pop()
	g.add_lamp(center + Vector3.UP * 1.4, color, 7.0 * radius, 5.0 + radius * 2.0)


## Wasserfall zwischen zwei Punkten am Fuß, dazu Gischt.
func waterfall(a: Vector3, b: Vector3, height: float, color := Color(0.30, 0.52, 0.50),
		thickness := 0.7, lamp := Color(0.5, 0.95, 0.9)) -> void:
	var along := (b - a).normalized()
	var out := along.cross(Vector3.UP) * -1.0
	var dark := Color(0, 0, 0, 0)
	var columns: Array[float] = [0.0, 0.16, 0.84, 1.0]
	for k in 2:
		var tone := Color(color * (1.0 - 0.3 * k), 0.0)
		var at := func(x: float, y: float) -> Vector3:
			# Oben schießt das Wasser über die Kante, unten fällt es senkrecht
			return a.lerp(b, x) + Vector3.UP * height * y + out * thickness * (k + 1.0) * (1.0 - y * y)
		for m in 3:
			var left := dark if m == 0 else tone
			var right := dark if m == 2 else tone
			g.sheet(Surface.FALL, [at.call(columns[m], 0.0), at.call(columns[m + 1], 0.0), at.call(columns[m + 1], 0.9), at.call(columns[m], 0.9)],
					[left, right, right, left], 1, 8)
			g.sheet(Surface.FALL, [at.call(columns[m], 0.9), at.call(columns[m + 1], 0.9), at.call(columns[m + 1], 1.0), at.call(columns[m], 1.0)],
					[left, right, dark, dark], 1, 1)
	var mist := Color(color * 0.42, 0.62)
	var clear := Color(0, 0, 0, 0.62)
	for k in 3:
		var shift := out * (thickness + 0.6 + k * 1.3)
		var middle := (a + b) * 0.5 + shift
		var side := along * (a.distance_to(b) * 0.5 + 1.8)
		var up := Vector3.UP * (4.6 - k)
		g.sheet(Surface.BEAM, [middle - side, middle, middle + up, middle - side + up], [clear, mist, clear, clear], 3, 4)
		g.sheet(Surface.BEAM, [middle, middle + side, middle + side + up, middle + up], [mist, clear, clear, clear], 3, 4)
	g.add_lamp((a + b) * 0.5 + out * 3.0 + Vector3.UP * 2.0, lamp, 55.0, 18.0)

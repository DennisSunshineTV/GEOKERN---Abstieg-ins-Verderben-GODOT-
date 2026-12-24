class_name LevelKit
extends RefCounted
## Baukasten für alle Level: Geländer, Lampen, Kisten, Treppen, Fassaden, Trümmer.
##
## Jeder Baustein steht auf seiner Position (y = Unterkante). „Vorn“ ist +Z im eigenen
## Koordinatensystem, gedreht wird mit yaw.

const Surface := LevelGeometry.Surface

const AMBER := Color(1.0, 0.6, 0.18)
const TEAL := Color(0.2, 0.95, 0.9)
const RED := Color(1.0, 0.2, 0.1)
const WHITE := Color(1.0, 0.93, 0.8)

const YELLOW := Color(0.80, 0.55, 0.09)
const DARK := Color(0.66, 0.67, 0.70)
const LIGHT := Color(1.25, 1.22, 1.16)
const HAZARD := Color(0.86, 0.60, 0.06, 0.0)

var g: LevelGeometry
var _rock_seed := 100


func _init(geometry: LevelGeometry) -> void:
	g = geometry


# --- Licht -------------------------------------------------------------------

## Leuchtleiste zwischen zwei Punkten. [param outward] zeigt von der Wand weg.
func light_strip(from: Vector3, to: Vector3, outward: Vector3, color := AMBER, energy := 7.0,
		width := 0.1, reach := 10.0, flicker := false) -> void:
	var along := (to - from).normalized()
	var side := along.cross(outward).normalized() * width * 0.5
	var lift := outward.normalized() * 0.05
	var glow := Color(color, 0.5 + g.random.randf() * 0.4 if flicker else 1.0)
	var p: Array[Vector3] = [from - side, to - side, to + side, from + side]
	if (p[1] - p[0]).cross(p[3] - p[0]).dot(outward) < 0.0:
		p.reverse()
	g.quad(Surface.GLOW, p[0] + lift, p[1] + lift, p[2] + lift, p[3] + lift, glow, 4.0)
	for k in 4:
		var m := (k + 1) % 4
		g.quad(Surface.STEEL, p[k], p[m], p[m] + lift, p[k] + lift, DARK, 4.0)
	var length := from.distance_to(to)
	var count := maxi(1, roundi(length / 1.4))
	for k in count:
		var point := from.lerp(to, (k + 0.5) / count) + outward.normalized() * 0.18
		g.add_lamp(point, color, energy * clampf(length / count, 0.4, 1.6), reach, outward)


## Hüfthoher Lichtpoller wie in der Bossarena.
func bollard(position: Vector3, height := 2.2, color := AMBER) -> void:
	g.push(position)
	g.box(Surface.STEEL, Vector3(0, 0.25, 0), Vector3(0.8, 0.5, 0.8), 0.06, true, DARK)
	g.box(Surface.STEEL, Vector3(0, height * 0.5 + 0.2, 0), Vector3(0.34, height - 0.4, 0.34), 0.05, true, DARK)
	g.box(Surface.STEEL, Vector3(0, height, 0), Vector3(0.62, 0.24, 0.62), 0.07, false, DARK)
	for k in 4:
		var outward := Vector3.BACK.rotated(Vector3.UP, k * PI * 0.5)
		var base := outward * 0.18
		g.push(base, k * PI * 0.5)
		g.quad(Surface.GLOW, Vector3(-0.1, 0.75, 0.01), Vector3(0.1, 0.75, 0.01),
				Vector3(0.1, height - 0.25, 0.01), Vector3(-0.1, height - 0.25, 0.01), color, 4.0)
		g.box(Surface.STEEL, Vector3(0.2, height * 0.5 + 0.2, 0.02), Vector3(0.07, height - 0.5, 0.12), 0.02, false, DARK)
		g.pop()
	g.add_lamp(Vector3(0, height * 0.75, 0.0), color, 13.0, 12.0)
	g.pop()


# --- Bauteile ----------------------------------------------------------------

## Geländer entlang von Punkten. Sperrt den Weg bis Hüfthöhe.
func railing(points: PackedVector3Array, color := YELLOW, lit := false) -> void:
	for k in points.size() - 1:
		var a := points[k]
		var b := points[k + 1]
		var length := a.distance_to(b)
		var posts := maxi(1, roundi(length / 2.2))
		for m in posts + 1:
			if m == posts and k < points.size() - 2:
				continue
			var foot := a.lerp(b, float(m) / posts)
			g.box(Surface.STEEL, foot + Vector3.UP * 0.53, Vector3(0.09, 1.06, 0.09), 0.015, false, color)
			g.box(Surface.STEEL, foot + Vector3.UP * 0.03, Vector3(0.2, 0.06, 0.2), 0.01, false, DARK)
		g.tube(Surface.STEEL, [a + Vector3.UP * 1.08, b + Vector3.UP * 1.08], 0.05, 8, color)
		g.tube(Surface.STEEL, [a + Vector3.UP * 0.62, b + Vector3.UP * 0.62], 0.03, 6, color)
		var flat := Vector3(b.x - a.x, 0, b.z - a.z)
		var side := flat.normalized().cross(Vector3.UP) * 0.06
		var solid := PackedVector3Array()
		for y: float in [0.0, 1.1]:
			var up := Vector3.UP * y
			solid.append_array([a - side + up, a + side + up, b + side + up, b - side + up])
		g.add_convex_solid(solid)
		if lit:
			var middle := (a + b) * 0.5 + Vector3.UP * 0.62
			var half := (b - a).normalized() * minf(0.45, length * 0.3)
			for outward: Vector3 in [side.normalized(), -side.normalized()]:
				light_strip(middle - half + outward * 0.03, middle + half + outward * 0.03, outward, AMBER, 3.0, 0.08, 6.0)


## Treppe, die nach -Z ansteigt. Position ist die Mitte der untersten Stufe vorn.
func stairs(position: Vector3, yaw: float, width: float, height: float, run := 0.32,
		surface := Surface.CONCRETE, with_rails := true) -> float:
	var steps := roundi(height / 0.19)
	var rise := height / steps
	var length := steps * run
	g.push(position, yaw)
	for k in steps:
		var top := rise * (k + 1)
		var low := maxf(top - 0.62, 0.0)
		g.box(surface, Vector3(0, (top + low) * 0.5, -run * (k + 0.5)),
				Vector3(width, top - low, run + 0.02), 0.02, true)
		g.box(Surface.STEEL, Vector3(0, top + 0.004, -run * k - 0.05), Vector3(width - 0.1, 0.02, 0.07), 0.0, false, YELLOW if k % 4 == 0 else DARK)
	for side: float in [-1.0, 1.0]:
		var x := side * (width * 0.5 + 0.12)
		var p := PackedVector3Array([Vector3(x - 0.13, 0, 0.1), Vector3(x + 0.13, 0, 0.1),
				Vector3(x + 0.13, 0, -length), Vector3(x - 0.13, 0, -length),
				Vector3(x - 0.13, 0.35, 0.1), Vector3(x + 0.13, 0.35, 0.1),
				Vector3(x + 0.13, height + 0.3, -length), Vector3(x - 0.13, height + 0.3, -length)])
		g.hexahedron(Surface.STEEL, p, true, DARK)
		if with_rails:
			railing([Vector3(x, 0.3, 0.0), Vector3(x, height + 0.3, -length)])
	g.pop()
	return length


## Transportkiste mit Rahmen und Leuchtstreifen.
func crate(position: Vector3, yaw := 0.0, size := Vector3(1.5, 1.0, 1.0), lit := true,
		color := DARK) -> void:
	g.push(position, yaw)
	var h := size * 0.5
	g.box(Surface.STEEL, Vector3(0, h.y, 0), size - Vector3(0.08, 0.04, 0.08), 0.05, false, color)
	g.add_box_solid(Vector3(0, h.y, 0), size)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(x * (h.x - 0.09), h.y, 0), Vector3(0.18, size.y, size.z), 0.04, false, color * 1.25)
	g.box(Surface.STEEL, Vector3(0, size.y - 0.14, 0), Vector3(size.x, 0.1, size.z + 0.02), 0.03, false, color * 0.7)
	for z: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(0, size.y - 0.2, z * h.z), Vector3(0.22, 0.2, 0.08), 0.02, false, color * 1.5)
	if lit:
		light_strip(Vector3(h.x - 0.62, h.y * 0.8, h.z - 0.03), Vector3(h.x - 0.28, h.y * 0.8, h.z - 0.03),
				Vector3.BACK, AMBER, 2.2, 0.07, 4.0)
	g.pop()


## Stapel aus Kisten, auf den man hinaufspringen kann.
func crate_stack(position: Vector3, yaw := 0.0, big := true) -> void:
	g.push(position, yaw)
	crate(Vector3.ZERO, 0.0, Vector3(2.4, 1.2, 1.4))
	if big:
		crate(Vector3(0.2, 1.2, -0.1), 0.12, Vector3(1.7, 1.0, 1.1))
	crate(Vector3(2.2, 0, 0.25), -0.25, Vector3(1.3, 0.8, 1.1), false)
	g.pop()


## Betonleitwand mit Warnstreifen.
func barrier(position: Vector3, yaw := 0.0, length := 3.0, height := 1.1) -> void:
	g.push(position, yaw)
	var h := length * 0.5
	var steps: Array[Vector2] = [Vector2(0.42, 0.0), Vector2(0.42, 0.18), Vector2(0.24, 0.42), Vector2(0.17, height)]
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var a := steps[k]
			var b := steps[k + 1]
			g.quad(Surface.CONCRETE, Vector3(-h * side, a.y, a.x * side), Vector3(h * side, a.y, a.x * side),
					Vector3(h * side, b.y, b.x * side), Vector3(-h * side, b.y, b.x * side), LIGHT)
		g.quad(Surface.PAINT, Vector3(-h * 0.92 * side, 0.52, 0.225 * side), Vector3(h * 0.92 * side, 0.52, 0.225 * side),
				Vector3(h * 0.92 * side, height * 0.93, 0.18 * side), Vector3(-h * 0.92 * side, height * 0.93, 0.18 * side), HAZARD)
		var cap: Array[Vector3] = []
		for s in steps:
			cap.append(Vector3(h * side, s.y, s.x))
			cap.append(Vector3(h * side, s.y, -s.x))
		for k in 3:
			var c := k * 2
			if side > 0.0:
				g.quad(Surface.CONCRETE, cap[c], cap[c + 1], cap[c + 3], cap[c + 2], LIGHT)
			else:
				g.quad(Surface.CONCRETE, cap[c + 1], cap[c], cap[c + 2], cap[c + 3], LIGHT)
	g.quad(Surface.CONCRETE, Vector3(-h, height, 0.17), Vector3(h, height, 0.17), Vector3(h, height, -0.17), Vector3(-h, height, -0.17), LIGHT)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(length, height, 0.5))
	g.pop()


## Schräger Brückenpfeiler: unten schmal, oben breit.
func pier(position: Vector3, yaw: float, height: float, bottom := Vector2(2.2, 1.6),
		top := Vector2(4.2, 2.0), hazard := true, color := Color.WHITE) -> void:
	g.push(position, yaw)
	var b := bottom * 0.5
	var t := top * 0.5
	g.hexahedron(Surface.CONCRETE, [Vector3(-b.x, 0, b.y), Vector3(b.x, 0, b.y), Vector3(b.x, 0, -b.y), Vector3(-b.x, 0, -b.y),
			Vector3(-t.x, height, t.y), Vector3(t.x, height, t.y), Vector3(t.x, height, -t.y), Vector3(-t.x, height, -t.y)], true, color, false)
	g.box(Surface.CONCRETE, Vector3(0, 0.22, 0), Vector3(bottom.x + 0.7, 0.44, bottom.y + 0.7), 0.1, true, color * 0.85)
	if hazard:
		for side: float in [-1.0, 1.0]:
			g.push(Vector3.ZERO, 0.0 if side > 0.0 else PI)
			var at := func(x: float, y: float) -> Vector3:
				var k := y / height
				return Vector3(x * lerpf(b.x, t.x, k), y, lerpf(b.y, t.y, k) + 0.012)
			g.quad(Surface.PAINT, at.call(-0.98, 1.3), at.call(0.98, 1.3), at.call(0.98, 2.2), at.call(-0.98, 2.2), HAZARD)
			g.pop()
	g.pop()


## Fassadenfeld mit Rahmen, Glas und einzelnen beleuchteten Fenstern. Vorn ist +Z.
func facade(position: Vector3, yaw: float, width: float, height: float, columns: int,
		rows: int, lit := 0.2, depth := 0.7) -> void:
	g.push(position, yaw)
	var cell := Vector2(width / columns, height / rows)
	g.box(Surface.CONCRETE, Vector3(0, height * 0.5, -depth - 0.2), Vector3(width, height, 0.4), 0.0, true)
	for r in rows + 1:
		var y := clampf(r * cell.y, 0.28, height - 0.28)
		g.box(Surface.CONCRETE, Vector3(0, y, -depth * 0.5), Vector3(width, 0.56, depth), 0.05, false)
	for c in columns + 1:
		var x := clampf(c * cell.x, 0.25, width - 0.25) - width * 0.5
		g.box(Surface.CONCRETE, Vector3(x, height * 0.5, -depth * 0.5 + 0.04), Vector3(0.5, height, depth + 0.08), 0.05, false, LIGHT)
	for r in rows:
		for c in columns:
			var low := Vector2(c * cell.x - width * 0.5 + 0.25, r * cell.y + 0.28)
			var high := Vector2((c + 1) * cell.x - width * 0.5 - 0.25, (r + 1) * cell.y - 0.28)
			_window(low, high, -depth + 0.12, g.random.randf() < lit)
	g.pop()


func _window(low: Vector2, high: Vector2, z: float, lit: bool) -> void:
	var panes := maxi(1, roundi((high.x - low.x) / 1.1))
	for k in panes + 1:
		var x := lerpf(low.x, high.x, float(k) / panes)
		g.box(Surface.STEEL, Vector3(x, (low.y + high.y) * 0.5, z + 0.04), Vector3(0.07, high.y - low.y, 0.1), 0.0, false, DARK)
	for k in panes:
		var a := lerpf(low.x, high.x, float(k) / panes)
		var b := lerpf(low.x, high.x, float(k + 1) / panes)
		if lit:
			_lit_pane(Vector2(a, low.y), Vector2(b, high.y), z, 0.45 + g.random.randf() * 0.35)
		elif g.random.randf() < 0.3:
			# Zersplitterte Scheibe: Reste in den Ecken, dahinter Dunkelheit
			g.quad(Surface.CONCRETE, Vector3(a, low.y, z - 0.08), Vector3(b, low.y, z - 0.08), Vector3(b, high.y, z - 0.08), Vector3(a, high.y, z - 0.08), Color(0.05, 0.05, 0.06), 9.0)
			var cut := Vector2(b - a, high.y - low.y) * Vector2(g.random.randf_range(0.4, 0.9), g.random.randf_range(0.3, 0.7))
			g.triangle(Surface.GLASS, Vector3(a, low.y, z), Vector3(a + cut.x, low.y, z), Vector3(a, low.y + cut.y, z))
			g.triangle(Surface.GLASS, Vector3(b, high.y, z), Vector3(b - cut.x * 0.7, high.y, z), Vector3(b, high.y - cut.y * 0.8, z))
		else:
			var tone := g.random.randf_range(0.75, 1.3)
			g.quad(Surface.GLASS, Vector3(a, low.y, z), Vector3(b, low.y, z), Vector3(b, high.y, z), Vector3(a, high.y, z), Color(tone, tone, tone), 9.0)
	if lit:
		g.add_lamp(Vector3((low.x + high.x) * 0.5, (low.y + high.y) * 0.5, z + 0.9), AMBER.lerp(WHITE, 0.25),
				6.0 * minf((high.x - low.x) * (high.y - low.y) / 5.0, 2.0), 13.0, Vector3.BACK)


## Beleuchtetes Fenster: Decke hell, darunter Einrichtung als dunkle Silhouetten.
func _lit_pane(low: Vector2, high: Vector2, z: float, brightness: float) -> void:
	var tone := AMBER.lerp(WHITE, 0.15)
	var h := high.y - low.y
	var bands: Array[float] = [0.0, 0.28, 0.62, 0.86, 1.0]
	var levels: Array[float] = [0.18, 0.34, 0.62, 1.0, 0.7]
	for k in 4:
		var level := (levels[k] + levels[k + 1]) * 0.5 * brightness
		g.quad(Surface.GLOW, Vector3(low.x, low.y + h * bands[k], z), Vector3(high.x, low.y + h * bands[k], z),
				Vector3(high.x, low.y + h * bands[k + 1], z), Vector3(low.x, low.y + h * bands[k + 1], z), Color(tone * level, 1.0), 9.0)
	g.quad(Surface.GLOW, Vector3(low.x + 0.1, high.y - h * 0.1, z + 0.01), Vector3(high.x - 0.1, high.y - h * 0.1, z + 0.01),
			Vector3(high.x - 0.1, high.y - h * 0.06, z + 0.01), Vector3(low.x + 0.1, high.y - h * 0.06, z + 0.01), Color(tone, 1.0), 9.0)
	for k in 2:
		var x := g.random.randf_range(low.x, high.x - 0.4)
		var top := low.y + h * g.random.randf_range(0.15, 0.5)
		g.quad(Surface.GLASS, Vector3(x, low.y, z + 0.02), Vector3(minf(x + g.random.randf_range(0.3, 0.8), high.x), low.y, z + 0.02),
				Vector3(minf(x + 0.4, high.x), top, z + 0.02), Vector3(x, top, z + 0.02), Color(0.25, 0.22, 0.2), 9.0)


## Bedienpult mit schrägem Bildschirm. Vorn ist +Z.
func console(position: Vector3, yaw := 0.0, width := 2.0, screen := AMBER, is_on := true) -> void:
	g.push(position, yaw)
	var w := width * 0.5
	g.box(Surface.STEEL, Vector3(0, 0.42, 0), Vector3(width, 0.84, 0.8), 0.06, false, DARK)
	g.hexahedron(Surface.STEEL, [Vector3(-w, 0.84, 0.62), Vector3(w, 0.84, 0.62), Vector3(w, 0.84, -0.4), Vector3(-w, 0.84, -0.4),
			Vector3(-w, 0.94, 0.62), Vector3(w, 0.94, 0.62), Vector3(w, 1.16, -0.4), Vector3(-w, 1.16, -0.4)], false, DARK * 1.3)
	g.push(Vector3(0, 1.12, -0.32), 0.0, -0.22)
	g.box(Surface.STEEL, Vector3(0, 0.48, 0), Vector3(width, 0.96, 0.14), 0.04, false, DARK)
	var count := maxi(1, roundi(width / 1.0))
	for k in count:
		var a := -w + width * k / count + 0.07
		var b := -w + width * (k + 1) / count - 0.07
		var on := is_on and g.random.randf() < 0.75
		g.quad(Surface.GLOW if on else Surface.GLASS, Vector3(a, 0.12, 0.084), Vector3(b, 0.12, 0.084), Vector3(b, 0.86, 0.084), Vector3(a, 0.86, 0.084),
				Color(screen * 0.42, 1.0) if on else Color(0.5, 0.5, 0.5), 4.0)
		if on:
			# Anzeigen: helle Zeilen auf dem Bildschirm
			for line in 4:
				var y := 0.24 + line * 0.15
				var end := lerpf(a + 0.1, b - 0.06, g.random.randf_range(0.3, 1.0))
				g.quad(Surface.GLOW, Vector3(a + 0.06, y, 0.096), Vector3(end, y, 0.096), Vector3(end, y + 0.045, 0.096), Vector3(a + 0.06, y + 0.045, 0.096), Color(screen, 1.0), 4.0)
			g.add_lamp(Vector3((a + b) * 0.5, 0.5, 0.35), screen, 3.0, 6.0, Vector3.BACK)
	g.pop()
	for k in 9:
		g.box(Surface.STEEL, Vector3(g.random.randf_range(-w + 0.15, w - 0.15), 1.02, g.random.randf_range(0.0, 0.45)), Vector3(0.12, 0.05, 0.07), 0.01, false, DARK * 1.8)
	light_strip(Vector3(-w + 0.12, 0.2, 0.4), Vector3(-w + 0.12, 0.7, 0.4), Vector3.BACK, AMBER, 2.0, 0.06, 4.0)
	g.add_box_solid(Vector3(0, 0.55, 0.05), Vector3(width, 1.1, 1.05))
	g.pop()


func pipe(points: PackedVector3Array, radius := 0.25, color := DARK, rings := true) -> void:
	g.tube(Surface.STEEL, points, radius, 12, color)
	for k in points.size() - 1:
		var a := points[k]
		var b := points[k + 1]
		if rings:
			var count := maxi(1, roundi(a.distance_to(b) / 3.0))
			var along := (b - a).normalized() * 0.09
			for m in count:
				var p := a.lerp(b, (m + 0.5) / count)
				g.tube(Surface.STEEL, [p - along, p + along], radius * 1.22, 12, color * 1.3)


## Durchhängendes Kabel.
func cable(from: Vector3, to: Vector3, sag := 1.0, radius := 0.035) -> void:
	var points := PackedVector3Array()
	for k in 9:
		var t := k / 8.0
		points.append(from.lerp(to, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
	g.tube(Surface.STEEL, points, radius, 5, Color(0.12, 0.12, 0.13))


## Kabel, das lose über den Boden läuft.
func floor_cable(points: PackedVector3Array, radius := 0.05) -> void:
	var curve := Curve3D.new()
	for k in points.size():
		var tangent := (points[mini(k + 1, points.size() - 1)] - points[maxi(k - 1, 0)]) / 5.0
		curve.add_point(points[k] + Vector3.UP * radius * 0.6, -tangent, tangent)
	g.tube(Surface.STEEL, curve.tessellate(4, 8.0), radius, 6, Color(0.12, 0.12, 0.13))


func banner(position: Vector3, yaw: float, width := 1.8, length := 6.0, color := Color(0.42, 0.07, 0.06)) -> void:
	g.push(position, yaw)
	g.tube(Surface.STEEL, [Vector3(-width * 0.6, 0, 0.1), Vector3(width * 0.6, 0, 0.1)], 0.05, 6, DARK)
	var strips := 5
	for k in strips:
		var a := -width * 0.5 + width * k / strips
		var b := a + width / strips
		var end := length * g.random.randf_range(0.8, 1.0)
		var bulge := 0.1 + 0.07 * sin(k * 1.9)
		var next := 0.1 + 0.07 * sin((k + 1) * 1.9)
		g.quad(Surface.FOLIAGE, Vector3(a, -end, bulge), Vector3(b, -end * g.random.randf_range(0.94, 1.03), next), Vector3(b, 0, 0.1), Vector3(a, 0, 0.1), Color(color, 0.25))
	# Helles Feld mit stilisiertem Kern als Zeichen der Anlage
	g.quad(Surface.FOLIAGE, Vector3(-width * 0.24, -length * 0.42, 0.2), Vector3(0, -length * 0.54, 0.2), Vector3(width * 0.24, -length * 0.42, 0.2), Vector3(0, -length * 0.3, 0.2), Color(0.5, 0.46, 0.4, 0.25))
	g.pop()


# --- Natur und Trümmer -------------------------------------------------------

func boulder(position: Vector3, size: Vector3, color := Color.WHITE, refine := 2) -> void:
	_rock_seed += 1
	g.push(position, g.random.randf() * TAU)
	g.rock(Vector3(0, size.y * 0.32, 0), size, _rock_seed, true, color, Surface.ROCK, refine)
	g.pop()


## Haufen aus Betonplatten, Brocken und verbogenem Stahl.
func rubble(center: Vector3, radius: float, count: int, height := 1.0) -> void:
	for k in count:
		var angle := g.random.randf() * TAU
		var distance := radius * sqrt(g.random.randf())
		var scale := (1.2 - distance / radius) * height
		var position := center + LevelGeometry.polar(distance, angle)
		var kind := g.random.randf()
		if kind < 0.45:
			var size := Vector3(g.random.randf_range(0.6, 2.2), g.random.randf_range(0.18, 0.4), g.random.randf_range(0.5, 1.6)) * lerpf(0.7, 1.2, scale)
			g.push(position + Vector3.UP * (0.1 + scale * 0.35 * g.random.randf()), g.random.randf() * TAU, g.random.randf_range(-0.45, 0.45), g.random.randf_range(-0.35, 0.35))
			g.box(Surface.CONCRETE, Vector3.ZERO, size, 0.05, true)
			g.pop()
		elif kind < 0.9:
			var size := Vector3(g.random.randf_range(0.4, 1.5), g.random.randf_range(0.3, 0.9), g.random.randf_range(0.4, 1.4)) * lerpf(0.6, 1.3, scale)
			boulder(position, size, LIGHT if g.random.randf() < 0.5 else Color.WHITE, 1)
		else:
			var direction := Vector3(g.random.randf_range(-1, 1), g.random.randf_range(0.2, 0.9), g.random.randf_range(-1, 1)).normalized()
			g.tube(Surface.STEEL, [position, position + direction * 0.9, position + direction * 1.5 + Vector3(0.25, 0.1, 0.1)], 0.03, 5, Color(0.5, 0.32, 0.2))


func grass(position: Vector3, radius := 0.6, count := 22, color := Color(0.62, 0.54, 0.22)) -> void:
	g.is_detail = true
	for k in count:
		var foot := position + LevelGeometry.polar(radius * sqrt(g.random.randf()), g.random.randf() * TAU)
		var lean := LevelGeometry.polar(g.random.randf_range(0.08, 0.3), g.random.randf() * TAU)
		var height := g.random.randf_range(0.25, 0.65)
		var side := lean.cross(Vector3.UP).normalized() * 0.022
		var tone := color.lerp(Color(0.36, 0.44, 0.17), g.random.randf())
		_blade(foot, foot + lean * 0.4 + Vector3.UP * height * 0.6, foot + lean + Vector3.UP * height, side, tone)
	g.is_detail = false


## Ranken, die von einer Kante herabhängen. [param outward] zeigt von der Wand weg.
func vines(from: Vector3, to: Vector3, outward: Vector3, length := 3.0, density := 4.0) -> void:
	var count := roundi(from.distance_to(to) * density)
	for k in count:
		var top := from.lerp(to, g.random.randf()) + outward * g.random.randf_range(0.02, 0.18)
		var reach := length * g.random.randf_range(0.25, 1.0)
		var leaves := roundi(reach * 7.0)
		for m in leaves:
			var t := (m + 1.0) / leaves
			var spot := top + Vector3.DOWN * reach * t + Vector3(g.random.randf_range(-0.12, 0.12), 0, g.random.randf_range(-0.12, 0.12))
			var tone := Color(0.27, 0.36, 0.13).lerp(Color(0.62, 0.48, 0.14), g.random.randf() * g.random.randf())
			tone.a = t * 0.8
			var side := LevelGeometry.polar(g.random.randf_range(0.05, 0.1), g.random.randf() * TAU)
			var tip := spot + Vector3.DOWN * g.random.randf_range(0.12, 0.22) + outward * 0.07
			var chunk_color := Color(tone.r, tone.g, tone.b, tone.a)
			var facing := (outward + Vector3.UP).normalized()
			g.quad_smooth(Surface.FOLIAGE, [tip, spot + side - Vector3.UP * 0.06, spot, spot - side - Vector3.UP * 0.06], [facing, facing, facing, facing], 1, 1, chunk_color)


func _blade(foot: Vector3, middle: Vector3, tip: Vector3, side: Vector3, color: Color) -> void:
	var low := Color(color * 0.55, 0.0)
	# Normalen nach oben: Gras fängt das Licht des Himmels, nicht das der Seite.
	var up: Array[Vector3] = [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]
	g.quad_smooth(Surface.FOLIAGE, [foot - side, foot + side, middle + side * 0.8, middle - side * 0.8], up, 1, 1, low)
	g.quad_smooth(Surface.FOLIAGE, [middle - side * 0.8, middle + side * 0.8, tip, tip], up, 1, 1, Color(color, 0.7))


# --- Markierungen ------------------------------------------------------------

## Farbstreifen auf dem Boden entlang von Punkten.
func paint_line(points: PackedVector3Array, width := 0.14, color := Color(YELLOW, 1.0)) -> void:
	for k in points.size() - 1:
		var a := points[k]
		var b := points[k + 1]
		var before := (a - points[maxi(k - 1, 0)]).normalized() + (b - a).normalized()
		var after := (points[mini(k + 2, points.size() - 1)] - b).normalized() + (b - a).normalized()
		var sa := before.cross(Vector3.UP).normalized() * width * 0.5
		var sb := after.cross(Vector3.UP).normalized() * width * 0.5
		var up := Vector3.UP * 0.012
		g.quad(Surface.PAINT, a + sa + up, b + sb + up, b - sb + up, a - sa + up, color)


func paint_ring(center: Vector3, radius: float, width := 0.16, from := 0.0, to := TAU,
		color := Color(YELLOW, 1.0)) -> void:
	var steps := maxi(4, roundi(radius * (to - from) / 1.2))
	for k in steps:
		var a := lerpf(from, to, float(k) / steps)
		var b := lerpf(from, to, float(k + 1) / steps)
		var up := Vector3.UP * 0.012 + center
		g.quad(Surface.PAINT, up + LevelGeometry.polar(radius, b), up + LevelGeometry.polar(radius + width, b),
				up + LevelGeometry.polar(radius + width, a), up + LevelGeometry.polar(radius, a), color)

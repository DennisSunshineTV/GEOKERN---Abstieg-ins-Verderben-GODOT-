class_name LevelStation
extends RefCounted
## Innenräume: Forschungsstation, Labor, Glasbauten und Roboterfabrik.
##
## Wie im LevelKit steht jeder Baustein auf seiner Position und zeigt mit +Z nach vorn.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const YELLOW := LevelKit.YELLOW
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const PANEL := Color(1.55, 1.57, 1.6)
const COLD := Color(0.80, 0.95, 1.0)
const GLASS := Color(0.30, 0.52, 0.55, 0.20)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry) -> void:
	g = geometry
	kit = level_kit
	works = industry


# --- Wände, Decken, Fenster --------------------------------------------------

## Wand von [param a] nach [param b]. Jede Öffnung ist (Abstand von a, Breite, unten, oben).
func wall(a: Vector3, b: Vector3, height: float, openings: Array[Vector4] = [],
		color := LIGHT, surface := Surface.CONCRETE, thickness := 0.8) -> void:
	var d := b - a
	var length := d.length()
	g.push(a, atan2(-d.z, d.x))
	var x := 0.0
	for opening in openings + [Vector4(length, 0, 0, 0)] as Array[Vector4]:
		if opening.x - x > 0.05:
			g.box(surface, Vector3((x + opening.x) * 0.5, height * 0.5, 0), Vector3(opening.x - x, height, thickness), 0.05, true, color)
		if opening.y > 0.0:
			var middle := opening.x + opening.y * 0.5
			if opening.z > 0.05:
				g.box(surface, Vector3(middle, opening.z * 0.5, 0), Vector3(opening.y, opening.z, thickness), 0.05, true, color)
			if opening.w < height - 0.05:
				g.box(surface, Vector3(middle, (opening.w + height) * 0.5, 0), Vector3(opening.y, height - opening.w, thickness), 0.05, true, color)
		x = opening.x + opening.y
	g.pop()


## Decke mit Trägern und Leuchtfeldern. [param center] ist die Mitte der Unterseite.
func ceiling(center: Vector3, size: Vector2, step := 8.0, lamp := COLD, energy := 80.0,
		columns := 1, color := DARK) -> void:
	g.push(center)
	g.box(Surface.CONCRETE, Vector3(0, 0.4, 0), Vector3(size.x, 0.8, size.y), 0.0, true, color)
	var rows := maxi(1, roundi(size.y / step))
	for r in rows + 1:
		var z := size.y * (float(r) / rows - 0.5) * 0.985
		g.box(Surface.STEEL, Vector3(0, -0.45, z), Vector3(size.x, 0.9, 0.7), 0.06, false, DARK)
		if r == rows:
			continue
		for c in columns:
			var x := size.x * ((c + 0.5) / columns - 0.5)
			var middle := z + size.y / rows * 0.5
			g.box(Surface.STEEL, Vector3(x, -0.12, middle), Vector3(1.5, 0.24, 4.4), 0.04, false, LIGHT)
			kit.light_strip(Vector3(x, -0.25, middle - 1.9), Vector3(x, -0.25, middle + 1.9), Vector3.DOWN, lamp, energy / 3.0, 0.9, 24.0, (r + c) % 5 == 3)
	g.pop()


## Fensterband von [param a] nach [param b] mit Pfosten. Sperrt den Weg.
func glazing(a: Vector3, b: Vector3, height: float, step := 3.0, cracked := 0.3,
		color := GLASS) -> void:
	var d := b - a
	var length := d.length()
	var count := maxi(1, roundi(length / step))
	g.push(a, atan2(-d.z, d.x))
	for y: float in [0.08, height - 0.08]:
		g.box(Surface.STEEL, Vector3(length * 0.5, y, 0), Vector3(length, 0.16, 0.26), 0.02, false, DARK)
	for k in count + 1:
		g.box(Surface.STEEL, Vector3(length * k / count, height * 0.5, 0), Vector3(0.16, height, 0.26), 0.02, false, DARK)
	for k in count:
		var x := length * k / count
		var w := length / count
		g.quad(Surface.PANE, Vector3(x, 0, 0), Vector3(x + w, 0, 0), Vector3(x + w, height, 0), Vector3(x, height, 0), color, 9.0)
		if g.random.randf() < cracked:
			_cracks(Vector2(x, 0), Vector2(x + w, height))
	g.add_box_solid(Vector3(length * 0.5, height * 0.5, 0), Vector3(length, height, 0.2))
	g.pop()


## Sprünge im Glas: Strahlen um einen Einschlag, dazwischen Querlinien.
func _cracks(low: Vector2, high: Vector2) -> void:
	var middle := Vector2(g.random.randf_range(low.x, high.x), g.random.randf_range(lerpf(low.y, high.y, 0.35), high.y))
	var tone := Color(0.72, 0.86, 0.88, 1.0)
	var spokes := 11
	var previous := PackedVector2Array()
	for k in spokes + 1:
		var angle := TAU * k / spokes + 0.25 * sin(k * 3.7) * (1.0 if k < spokes else 0.0)
		var direction := Vector2(cos(angle), sin(angle))
		var points := PackedVector2Array([middle])
		for m in 3:
			var reach := (m + 1) * (0.55 + 0.3 * absf(sin(k % spokes * 2.3 + m)))
			points.append((middle + direction * reach + direction.orthogonal() * sin(m * 5.0 + k) * 0.05).clamp(low, high))
		for m in 3:
			_line(points[m], points[m + 1], 0.012, tone)
			if not previous.is_empty() and (k + m) % 4 != 0:
				_line(previous[m + 1], points[m + 1], 0.008, tone)
		previous = points


func _line(a: Vector2, b: Vector2, width: float, color: Color) -> void:
	if a.distance_to(b) < 0.03:
		return
	var side := (b - a).normalized().orthogonal() * width
	var p := func(v: Vector2) -> Vector3: return Vector3(v.x, v.y, 0.012)
	g.quad(Surface.PANE, p.call(a - side), p.call(b - side), p.call(b + side), p.call(a + side), color, 9.0)


## Schwere Glastür in hellem Rahmen, darüber eine Leuchtleiste.
func glass_door(position: Vector3, yaw: float, width := 7.0, height := 5.0, lamp := TEAL) -> void:
	g.push(position, yaw)
	works.frame(LevelIndustry.chamfer(width, height, 1.5), 0.5, 0.5, 1.4, DARK, Surface.STEEL)
	works.frame(LevelIndustry.chamfer(width + 1.0, height + 0.5, 1.7), 1.3, 0.9, 2.0, PANEL, Surface.ARMOR)
	for side: float in [-1.0, 1.0]:
		var x := side * width * 0.25
		g.quad(Surface.PANE, Vector3(x - width * 0.24, 0, 0), Vector3(x + width * 0.24, 0, 0), Vector3(x + width * 0.24, height, 0), Vector3(x - width * 0.24, height, 0), Color(0.2, 0.62, 0.66, 0.24), 9.0)
		g.box(Surface.STEEL, Vector3(side * 0.12, height * 0.5, 0), Vector3(0.2, height, 0.24), 0.03, false, DARK)
		kit.light_strip(Vector3(side * (width * 0.5 + 1.1), 1.4, 0.92), Vector3(side * (width * 0.5 + 1.1), 2.6, 0.92), Vector3.BACK, AMBER, 7.0, 0.16, 9.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(width, height, 0.3))
	kit.light_strip(Vector3(-1.5, height + 1.0, 0.92), Vector3(1.5, height + 1.0, 0.92), Vector3.BACK, lamp, 14.0, 0.3, 13.0)
	g.pop()


## Ring aus Leuchtfeldern an der Decke.
func ring_light(center: Vector3, radius: float, width := 0.5, color := COLD, energy := 14.0,
		segments := 24, gaps := 6) -> void:
	g.push(center)
	g.ring(Surface.STEEL, radius - width * 0.9, radius + width * 0.9, 0.02, 0.45, 0, TAU, segments, false, DARK)
	for k in segments:
		if gaps > 0 and k % gaps == gaps - 1:
			continue
		kit.light_strip(LevelGeometry.polar(radius, TAU * (k + 0.06) / segments), LevelGeometry.polar(radius, TAU * (k + 0.94) / segments), Vector3.DOWN, color, energy, width, 22.0)
	g.pop()


## Runde Halle um den Ursprung: Wand, Pfeiler, Balkon, Lichtringe, offene Mitte im Dach.
## Der Eingang liegt bei +Z.
func round_hall(radius: float, height: float, gate: Vector2, balcony: float, color := PANEL,
		accent := TEAL, surface := Surface.CONCRETE) -> void:
	var count := 40
	var width := 2.0 * (radius + 0.5) * tan(PI / count) + 0.05
	for k in count:
		var a := PI * 0.5 + TAU * k / count
		g.push(LevelGeometry.polar(radius + 0.5, a), atan2(-cos(a), -sin(a)))
		var x := absf(wrapf(a - PI * 0.5, -PI, PI)) * radius
		var bottom := gate.y if x < gate.x * 0.5 else 0.0
		g.box(surface, Vector3(0, (height + bottom) * 0.5, 0), Vector3(width, height - bottom, 1.0), 0.05, true, color)
		# Rippe auf jeder Fuge, dazwischen ein dunkles Feld unter und über dem Balkon
		g.box(surface, Vector3(width * 0.5, (height + bottom) * 0.5, 0.6), Vector3(0.5, height - bottom, 0.5), 0.1, false, DARK)
		if bottom == 0.0 and k % 5 != 3:
			g.box(Surface.STEEL, Vector3(0, balcony * 0.45, 0.55), Vector3(width * 0.62, balcony * 0.55, 0.2), 0.08, false, DARK * 0.8)
			g.box(surface, Vector3(0, balcony + 7.5, 0.7), Vector3(width, 1.6, 0.8), 0.2, false, DARK)
			if k % 5 in [2, 4]:
				kit.light_strip(Vector3(-width * 0.3, balcony + 7.5, 1.12), Vector3(width * 0.3, balcony + 7.5, 1.12), Vector3.BACK, AMBER, 9.0, 0.22, 14.0)
		if k % 5 == 3 and bottom == 0.0:
			g.box(surface, Vector3(0, height * 0.5, 1.0), Vector3(2.6, height, 1.6), 0.2, true, DARK)
			g.box(surface, Vector3(0, 3.0, 1.4), Vector3(3.4, 6.0, 1.8), 0.3, true, color)
			kit.light_strip(Vector3(0, 1.6, 2.33), Vector3(0, 4.6, 2.33), Vector3.BACK, AMBER, 11.0, 0.28, 16.0)
			kit.light_strip(Vector3(0, balcony + 3.0, 1.83), Vector3(0, balcony + 7.0, 1.83), Vector3.BACK, accent, 12.0, 0.3, 18.0)
		elif k % 5 in [0, 1] and bottom == 0.0:
			# Leitstand hinter Glas über dem Balkon
			var low := balcony + 1.0
			g.quad(Surface.GLOW, Vector3(-width * 0.46, low, 0.52), Vector3(width * 0.46, low, 0.52), Vector3(width * 0.46, low + 3.0, 0.52), Vector3(-width * 0.46, low + 3.0, 0.52), Color(accent * 0.13, 1.0), 9.0)
			kit.light_strip(Vector3(-width * 0.4, low + 2.8, 0.54), Vector3(width * 0.4, low + 2.8, 0.54), Vector3.BACK, accent, 7.0, 0.14, 12.0)
			for post: float in [-0.48, 0.0, 0.48]:
				g.box(Surface.STEEL, Vector3(width * post, low + 1.5, 0.6), Vector3(0.18, 3.2, 0.2), 0.0, false, DARK)
		g.pop()
	g.ring(Surface.STEEL, radius - 3.6, radius + 0.1, balcony - 0.5, balcony, 0, TAU, count, true, DARK)
	var rail := PackedVector3Array()
	for k in count + 1:
		rail.append(LevelGeometry.polar(radius - 3.5, TAU * k / count, balcony))
	kit.railing(rail, YELLOW)
	for k in count / 2:
		var a := TAU * (k + 0.5) * 2.0 / count
		var spot := LevelGeometry.polar(radius - 3.62, a, balcony - 0.25)
		var side := LevelGeometry.polar(0.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, -LevelGeometry.polar(1.0, a), AMBER, 7.0, 0.16, 11.0)
	var hole := radius * 0.34
	g.ring(Surface.CONCRETE, hole, radius + 1.0, height, height + 0.8, 0, TAU, count, true, DARK)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		works.beam(LevelGeometry.polar(hole, a, height - 0.5), LevelGeometry.polar(radius, a, height - 1.2), 0.9)
	ring_light(Vector3(0, height - 1.6, 0), radius * 0.42, 0.7, accent.lerp(COLD, 0.6), 60.0, 28, 7)
	ring_light(Vector3(0, height - 1.9, 0), radius * 0.72, 0.5, accent.lerp(COLD, 0.6), 42.0, 40, 5)


# --- Einrichtung -------------------------------------------------------------

## Schreibtisch mit Bildschirm und Stuhl davor (+Z).
func desk(position: Vector3, yaw := 0.0, width := 2.6, screen := TEAL) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.86, 0), Vector3(width, 0.08, 1.0), 0.02, false, PANEL)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(side * (width * 0.5 - 0.35), 0.42, 0), Vector3(0.6, 0.82, 0.9), 0.02, false, PANEL * 0.85)
	g.add_box_solid(Vector3(0, 0.45, 0), Vector3(width, 0.9, 1.0))
	monitor(Vector3(g.random.randf_range(-0.3, 0.3), 0.9, -0.2), g.random.randf_range(-0.3, 0.3), screen)
	if g.random.randf() < 0.75:
		_chair(Vector3(g.random.randf_range(-0.5, 0.5), 0, 1.1), g.random.randf() * TAU)
	g.pop()


func monitor(position: Vector3, yaw := 0.0, screen := TEAL, size := Vector2(1.1, 0.62)) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, 0.1, -0.05), Vector3(0.12, 0.24, 0.1), 0.01, false, DARK)
	g.box(Surface.STEEL, Vector3(0, 0.2 + size.y * 0.5, 0), Vector3(size.x, size.y, 0.06), 0.01, false, DARK * 0.6)
	var h := size * 0.46
	var y := 0.2 + size.y * 0.5
	g.quad(Surface.GLOW, Vector3(-h.x, y - h.y, 0.042), Vector3(h.x, y - h.y, 0.042), Vector3(h.x, y + h.y, 0.042), Vector3(-h.x, y + h.y, 0.042), Color(screen * 0.22, 1.0), 9.0)
	for k in 4:
		var from := g.random.randf_range(-0.9, 0.1) * h.x
		var line := y - h.y * 0.75 + k * h.y * 0.48
		g.quad(Surface.GLOW, Vector3(from, line, 0.054), Vector3(from + h.x * 0.8, line, 0.054), Vector3(from + h.x * 0.8, line + h.y * 0.14, 0.054), Vector3(from, line + h.y * 0.14, 0.054), Color(screen, 1.0), 9.0)
	g.add_lamp(Vector3(0, y, 0.4), screen, 3.5, 6.0, Vector3.BACK)
	g.pop()


func _chair(position: Vector3, yaw: float) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, 0.48, 0), Vector3(0.52, 0.1, 0.5), 0.03, false, DARK * 0.5)
	g.box(Surface.STEEL, Vector3(0, 0.92, 0.24), Vector3(0.48, 0.66, 0.08), 0.03, false, DARK * 0.5)
	g.box(Surface.STEEL, Vector3(0, 0.24, 0), Vector3(0.08, 0.44, 0.08), 0.0, false, DARK)
	for turn: float in [0.0, PI * 0.5]:
		g.push(Vector3(0, 0.05, 0), turn)
		g.box(Surface.STEEL, Vector3.ZERO, Vector3(0.6, 0.05, 0.07), 0.0, false, DARK * 0.5)
		g.pop()
	g.pop()


## Lose Blätter auf dem Boden.
func papers(center: Vector3, radius: float, count: int) -> void:
	for k in count:
		g.push(center + LevelGeometry.polar(radius * sqrt(g.random.randf()), g.random.randf() * TAU, 0.02 + k * 0.001), g.random.randf() * TAU)
		g.quad(Surface.CONCRETE, Vector3(-0.15, 0, 0.21), Vector3(0.15, 0, 0.21), Vector3(0.15, 0.01, -0.21), Vector3(-0.15, 0.01, -0.21), Color(1.9, 1.85, 1.7), 9.0)
		g.pop()


## Pflanzkübel, längst verwildert.
func planter(position: Vector3, size := 1.6) -> void:
	g.box(Surface.ARMOR, position + Vector3(0, 0.55, 0), Vector3(size, 1.1, size), 0.08, true, PANEL)
	for k in 3:
		kit.grass(position + Vector3(0, 1.08, 0), size * 0.45, 30, Color(0.36, 0.5, 0.16))
	kit.vines(position + Vector3(-size * 0.5, 1.15, size * 0.5), position + Vector3(size * 0.5, 1.15, size * 0.5), Vector3.BACK, 0.9, 5.0)


## Stasekapsel mit Android in leuchtender Flüssigkeit. Etwa 6 m hoch.
func pod(position: Vector3, yaw: float, lamp := TEAL) -> void:
	g.push(position, yaw)
	g.cylinder(Surface.STEEL, Vector3.ZERO, 2.1, 1.9, 0.5, 20, true, DARK)
	g.cylinder(Surface.ARMOR, Vector3(0, 0.5, 0), 1.75, 1.45, 0.8, 20, true, PANEL)
	for side: float in [-1.0, 1.0]:
		g.hexahedron(Surface.CONCRETE, [Vector3(side * 1.55 - 0.5, 0, 1.6), Vector3(side * 1.55 + 0.5, 0, 1.6), Vector3(side * 1.55 + 0.5, 0, 0.2), Vector3(side * 1.55 - 0.5, 0, 0.2),
				Vector3(side * 1.35 - 0.35, 1.5, 1.2), Vector3(side * 1.35 + 0.35, 1.5, 1.2), Vector3(side * 1.35 + 0.35, 1.5, 0.2), Vector3(side * 1.35 - 0.35, 1.5, 0.2)], false, PANEL)
		g.box(Surface.STEEL, Vector3(side * 1.5, 3.3, -0.7), Vector3(0.45, 5.6, 0.9), 0.08, false, DARK)
		kit.light_strip(Vector3(side * 1.5, 2.2, -0.24), Vector3(side * 1.5, 2.9, -0.24), Vector3.BACK, AMBER, 5.0, 0.16, 7.0)
	g.box(Surface.STEEL, Vector3(0, 3.2, -1.3), Vector3(2.4, 6.0, 0.5), 0.08, false, DARK)
	# Rückwand leuchtet, davor die Figur, außen das Glas
	g.quad(Surface.GLOW, Vector3(-1.05, 1.35, -0.75), Vector3(1.05, 1.35, -0.75), Vector3(1.05, 5.0, -0.75), Vector3(-1.05, 5.0, -0.75), Color(lamp * 0.13, 1.0), 9.0)
	var bright := Color(lamp * 0.85, 0.75)
	var dim := Color(lamp * 0.12, 0.75)
	g.sheet(Surface.BEAM, [Vector3(-1.05, 1.35, -0.7), Vector3(1.05, 1.35, -0.7), Vector3(1.05, 3.0, -0.7), Vector3(-1.05, 3.0, -0.7)], [bright, bright, dim, dim], 2, 4)
	g.sheet(Surface.BEAM, [Vector3(-1.05, 3.4, -0.7), Vector3(1.05, 3.4, -0.7), Vector3(1.05, 5.0, -0.7), Vector3(-1.05, 5.0, -0.7)], [dim, dim, bright, bright], 2, 4)
	for y: float in [1.42, 4.92]:
		g.cylinder(Surface.GLOW, Vector3(0, y, 0), 1.18, 1.18, 0.05, 20, false, Color(lamp, 1.0))
	android(Vector3(0, 1.45, -0.1), 0.0, 1.55)
	g.cylinder(Surface.PANE, Vector3(0, 1.3, 0), 1.25, 1.25, 3.7, 20, false, Color(lamp, 0.20))
	g.add_box_solid(Vector3(0, 3.2, -0.2), Vector3(2.7, 4.0, 2.6))
	g.cylinder(Surface.ARMOR, Vector3(0, 5.0, 0), 1.5, 1.7, 0.7, 20, false, PANEL)
	g.cylinder(Surface.STEEL, Vector3(0, 5.7, 0), 1.5, 0.9, 0.7, 20, false, DARK)
	kit.light_strip(Vector3(-0.5, 5.35, 1.6), Vector3(0.5, 5.35, 1.6), Vector3.BACK, AMBER, 5.0, 0.2, 7.0)
	g.add_lamp(Vector3(0, 3.4, 1.7), lamp, 34.0, 13.0, Vector3.BACK)
	g.add_lamp(Vector3(0, 4.5, 1.7), lamp, 14.0, 9.0)
	g.pop()


## Schlanker Android, [param scale] = Größe im Verhältnis zu 2 m.
func android(position: Vector3, yaw := 0.0, scale := 1.0) -> void:
	g.push(position, yaw)
	var s := scale
	var tone := Color(1.5, 1.6, 1.65)
	# Brustkorb läuft zur Taille hin zusammen
	var chest := PackedVector3Array()
	for level: Array in [[1.14, 0.12, 0.09], [1.56, 0.23, 0.14]]:
		for corner: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			chest.append(Vector3(corner.x * level[1], level[0], corner.y * level[2]) * s)
	g.hexahedron(Surface.ARMOR, chest, false, tone)
	g.box(Surface.STEEL, Vector3(0, 1.04, 0) * s, Vector3(0.18, 0.26, 0.14) * s, 0.04, false, DARK)
	g.box(Surface.ARMOR, Vector3(0, 0.88, 0) * s, Vector3(0.30, 0.15, 0.19) * s, 0.05, false, tone)
	g.tube(Surface.STEEL, [Vector3(0, 1.54, 0) * s, Vector3(0, 1.66, 0) * s], 0.05 * s, 8, DARK)
	g.cylinder(Surface.ARMOR, Vector3(0, 1.64, 0.01) * s, 0.065 * s, 0.10 * s, 0.13 * s, 12, false, tone)
	g.cylinder(Surface.ARMOR, Vector3(0, 1.77, 0.01) * s, 0.10 * s, 0.045 * s, 0.09 * s, 12, false, tone)
	g.box(Surface.STEEL, Vector3(0, 1.755, 0.085) * s, Vector3(0.13, 0.03, 0.05) * s, 0.01, false, DARK * 0.5)
	for side: float in [-1.0, 1.0]:
		var arm: Array[Vector3] = [Vector3(side * 0.28, 1.50, 0), Vector3(side * 0.33, 1.20, -0.03), Vector3(side * 0.32, 0.90, 0.07), Vector3(side * 0.31, 0.78, 0.10)]
		var leg: Array[Vector3] = [Vector3(side * 0.10, 0.86, 0), Vector3(side * 0.13, 0.47, 0.04), Vector3(side * 0.14, 0.07, -0.02)]
		g.tube(Surface.STEEL, [arm[0] * s, arm[1] * s], 0.042 * s, 8, DARK)
		g.tube(Surface.ARMOR, [arm[1] * s, arm[2] * s], 0.050 * s, 8, tone)
		g.tube(Surface.STEEL, [arm[2] * s, arm[3] * s], 0.030 * s, 8, DARK)
		g.tube(Surface.ARMOR, [leg[0] * s, leg[1].lerp(leg[0], 0.12) * s], 0.078 * s, 10, tone)
		g.tube(Surface.STEEL, [leg[0] * s, leg[2] * s], 0.036 * s, 8, DARK)
		g.tube(Surface.ARMOR, [leg[1].lerp(leg[2], 0.12) * s, leg[2].lerp(leg[1], 0.2) * s], 0.060 * s, 10, tone)
		g.cylinder(Surface.ARMOR, (arm[0] - Vector3(0, 0.07, 0)) * s, 0.085 * s, 0.050 * s, 0.13 * s, 12, false, tone)
		g.box(Surface.STEEL, Vector3(side * 0.14, 0.04, 0.04) * s, Vector3(0.10, 0.07, 0.24) * s, 0.02, false, DARK)
	g.pop()


## Energiekern in einer Glasröhre, rundum begehbar. Steht auf [param base].
func core_column(base: Vector3, radius: float, height: float, color := TEAL) -> void:
	g.push(base)
	g.cylinder(Surface.GLOW, Vector3.ZERO, radius * 0.12, radius * 0.12, height, 12, false, Color(color.lerp(Color.WHITE, 0.4), 1.0))
	g.cylinder(Surface.BEAM, Vector3.ZERO, radius * 0.36, radius * 0.36, height, 16, false, Color(color * 0.75, 1.0))
	g.cylinder(Surface.BEAM, Vector3.ZERO, radius * 0.62, radius * 0.62, height, 20, false, Color(color * 0.4, 0.8))
	g.cylinder(Surface.PANE, Vector3.ZERO, radius * 0.8, radius * 0.8, height, 24, false, Color(color * 0.7, 0.14))
	var sections := maxi(2, roundi(height / 9.0))
	for k in sections + 1:
		var y := height * k / sections
		g.cylinder(Surface.STEEL, Vector3(0, y - 0.9, 0), radius * 0.98, radius * 0.98, 1.8, 24, false, DARK)
		g.ring(Surface.STEEL, radius * 0.9, radius * 1.14, y - 0.35, y + 0.35, 0, TAU, 24, false, LIGHT)
		if k < sections:
			for m in 4:
				var a := TAU * (m + 0.5) / 4.0
				g.add_lamp(LevelGeometry.polar(radius * 1.6, a, y + height / sections * 0.5), color, 95.0, 30.0)
	for k in 8:
		var a := TAU * k / 8.0
		works.beam(LevelGeometry.polar(radius * 0.92, a, 0.0), LevelGeometry.polar(radius * 0.92, a, height), 0.42)
		if k % 2 == 0:
			for m in sections:
				var spot := LevelGeometry.polar(radius * 0.92 + 0.22, a, height * (m + 0.5) / sections)
				kit.light_strip(spot - Vector3.UP * 1.2, spot + Vector3.UP * 1.2, LevelGeometry.polar(1.0, a), AMBER, 9.0, 0.16, 12.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.5, height, radius * 1.5))
	g.pop()


## Runder Glasbau mit Dach, wie die Labore in der Flutkammer. Der Rand ist massiv.
func pavilion(center: Vector3, radius: float, height: float, depth: float, color := TEAL) -> void:
	g.push(center)
	g.cylinder(Surface.CONCRETE, Vector3(0, -depth, 0), radius * 0.62, radius * 0.7, depth, 24, true, DARK)
	g.cylinder(Surface.CONCRETE, Vector3.ZERO, radius, radius, 0.9, 32, false, LIGHT)
	g.cylinder(Surface.PANE, Vector3(0, 0.9, 0), radius * 0.96, radius * 0.96, height - 0.9, 32, false, Color(color, 0.17))
	# Wassertank mit Pflanzen in der Mitte
	g.cylinder(Surface.ARMOR, Vector3(0, 0.9, 0), radius * 0.40, radius * 0.38, 0.7, 20, false, PANEL)
	g.cylinder(Surface.BEAM, Vector3(0, 1.6, 0), radius * 0.34, radius * 0.34, height - 2.2, 20, false, Color(color * 0.42, 0.8))
	g.cylinder(Surface.PANE, Vector3(0, 1.6, 0), radius * 0.36, radius * 0.36, height - 2.2, 20, false, Color(color * 0.6, 0.34))
	g.cylinder(Surface.ARMOR, Vector3(0, height - 0.6, 0), radius * 0.38, radius * 0.38, 0.6, 20, false, PANEL)
	kit.grass(Vector3(0, 1.6, 0), radius * 0.22, 60, Color(0.2, 0.6, 0.3))
	for k in 4:
		var hang := LevelGeometry.polar(radius * 0.2, TAU * k / 4.0, height - 0.7)
		kit.vines(hang, hang + Vector3(0.6, 0, 0.3), Vector3.BACK, height - 2.6, 5.0)
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		var spot := LevelGeometry.polar(radius * 0.66, a, 0.9)
		desk(spot, atan2(cos(a), sin(a)), 2.6)
		kit.light_strip(LevelGeometry.polar(radius * 0.6, a - 0.2, height - 0.1), LevelGeometry.polar(radius * 0.6, a + 0.2, height - 0.1), Vector3.DOWN, COLD, 22.0, 0.5, 13.0)
		g.add_lamp(LevelGeometry.polar(radius * 1.2, a, height * 0.6), color, 30.0, 16.0)
	for k in 16:
		var a := TAU * k / 16.0
		works.beam(LevelGeometry.polar(radius, a, 0.5), LevelGeometry.polar(radius, a, height + 0.2), 0.24)
	g.cylinder(Surface.CONCRETE, Vector3(0, height, 0), radius * 1.08, radius * 1.02, 0.8, 32, false, LIGHT)
	g.cylinder(Surface.STEEL, Vector3(0, height + 0.8, 0), radius * 0.96, radius * 0.4, 1.9, 32, false, DARK)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var spot := LevelGeometry.polar(radius * 1.08, a, height + 0.42)
		var side := LevelGeometry.polar(0.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1.0, a), AMBER, 8.0, 0.18, 12.0)
	var hull := PackedVector3Array()
	for k in 16:
		for y: float in [0.0, height + 2.0]:
			hull.append(LevelGeometry.polar(radius, TAU * k / 16.0, y))
	g.add_convex_solid(hull)
	g.pop()


## Wohn- oder Technikcontainer mit beleuchteten Fenstern.
func habitat(position: Vector3, yaw: float, size := Vector3(8, 4, 5), windows := 3) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, size.y * 0.5, 0), size, 0.4, true, DARK * 1.2)
	g.box(Surface.STEEL, Vector3(0, size.y + 0.15, 0), Vector3(size.x * 0.86, 0.5, size.z * 0.8), 0.1, false, DARK)
	g.box(Surface.STEEL, Vector3(-size.x * 0.25, size.y + 0.8, 0), Vector3(1.6, 1.0, 1.4), 0.1, false, LIGHT)
	for k in windows:
		var w := size.x * 0.74 / windows
		var x := (k - (windows - 1) * 0.5) * size.x * 0.84 / windows
		var z := size.z * 0.5 + 0.06
		var h := size.y
		g.quad(Surface.GLOW, Vector3(x - w * 0.45, h * 0.4, z), Vector3(x + w * 0.45, h * 0.4, z), Vector3(x + w * 0.45, h * 0.76, z), Vector3(x - w * 0.45, h * 0.76, z), Color(AMBER.lerp(LevelKit.WHITE, 0.3) * 0.55, 1.0), 9.0)
		g.box(Surface.STEEL, Vector3(x, h * 0.4, z), Vector3(w, 0.16, 0.2), 0.02, false, LIGHT)
		g.box(Surface.STEEL, Vector3(x, h * 0.78, z), Vector3(w, 0.16, 0.2), 0.02, false, LIGHT)
		g.add_lamp(Vector3(x, h * 0.58, z + 0.9), AMBER.lerp(LevelKit.WHITE, 0.3), 13.0, 13.0, Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(side * size.x * 0.48, size.y * 0.5, 0), Vector3(0.5, size.y + 0.3, size.z + 0.3), 0.08, false, DARK)
		kit.light_strip(Vector3(side * size.x * 0.48, 0.8, size.z * 0.5 + 0.16), Vector3(side * size.x * 0.48, 1.8, size.z * 0.5 + 0.16), Vector3.BACK, AMBER, 6.0, 0.14, 8.0)
	g.pop()


## Antennenmast mit Abspannung.
func antenna(position: Vector3, height := 12.0) -> void:
	works.trestle(position + Vector3.UP * height * 0.6, height * 0.6, Vector2(0.8, 0.8))
	g.tube(Surface.STEEL, [position + Vector3.UP * height * 0.6, position + Vector3.UP * height], 0.09, 6, DARK)
	for k in 3:
		g.box(Surface.STEEL, position + Vector3.UP * height * (0.7 + k * 0.1), Vector3(1.5 - k * 0.4, 0.07, 0.07), 0.0, false, DARK)
	kit.light_strip(position + Vector3(-0.1, height, 0), position + Vector3(0.1, height, 0), Vector3.BACK, LevelKit.RED, 6.0, 0.2, 9.0)


## Parabolantenne, die schräg nach oben zeigt.
func dish(position: Vector3, yaw: float, radius := 3.0) -> void:
	g.push(position, yaw)
	g.cylinder(Surface.STEEL, Vector3.ZERO, 0.9, 0.5, radius * 0.9, 12, true, DARK)
	g.push(Vector3(0, radius * 1.1, 0), 0.0, 0.9)
	for r in 3:
		for k in 20:
			var p: Array[Vector3] = []
			for corner: Vector2i in [Vector2i(k, r), Vector2i(k + 1, r), Vector2i(k + 1, r + 1), Vector2i(k, r + 1)]:
				var t := maxf(corner.y / 3.0, 0.02)
				p.append(LevelGeometry.polar(radius * t, TAU * corner.x / 20.0, radius * 0.35 * t * t))
			g.quad(Surface.STEEL, p[3], p[2], p[1], p[0], PANEL)
			g.quad(Surface.STEEL, p[0], p[1], p[2], p[3], DARK)
	g.tube(Surface.STEEL, [Vector3.ZERO, Vector3(0, radius * 0.8, 0)], 0.08, 6, DARK)
	g.box(Surface.STEEL, Vector3(0, radius * 0.8, 0), Vector3(0.4, 0.4, 0.4), 0.05, false, YELLOW)
	g.pop()
	g.pop()


# --- Roboterfabrik -----------------------------------------------------------

## Fertigungsstraße von z = 0 bis -length mit leuchtenden Seitenfeldern.
func assembly_line(position: Vector3, yaw: float, length: float, width := 3.4) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, 0.55, -length * 0.5), Vector3(width, 1.1, length), 0.08, true, DARK)
	g.box(Surface.PLATES, Vector3(0, 1.16, -length * 0.5), Vector3(width * 0.72, 0.12, length), 0.02, false, DARK * 0.8)
	for side: float in [-1.0, 1.0]:
		var x := side * width * 0.5
		g.box(Surface.ARMOR, Vector3(x, 1.2, -length * 0.5), Vector3(0.3, 0.26, length), 0.04, false, LIGHT * 0.8)
		for k in roundi(length / 4.0):
			var z := -4.0 * (k + 0.5)
			g.hexahedron(Surface.ARMOR, _block(Vector3(x + side * 0.3, 0, z), Vector3(0.9, 1.35, 1.7), 0.8), false, DARK * 1.25)
			var face := x + side * 0.77
			kit.light_strip(Vector3(face, 0.35, z), Vector3(face, 0.95, z), Vector3(side, 0, 0), AMBER, 5.0, 0.22, 8.0)
	g.pop()


## Ecken eines Blocks, der sich nach oben verjüngt.
static func _block(foot: Vector3, size: Vector3, taper: float) -> PackedVector3Array:
	var points := PackedVector3Array()
	for level: Vector2 in [Vector2(0.0, 1.0), Vector2(size.y, taper)]:
		for corner: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			points.append(foot + Vector3(corner.x * size.x * 0.5 * level.y, level.x, corner.y * size.z * 0.5 * level.y))
	return points


## Hängender Roboterarm. [param tip] ist die Werkzeugspitze relativ zur Aufhängung.
func robot_arm(mount: Vector3, tip: Vector3, sparks := true) -> void:
	g.push(mount)
	g.box(Surface.ARMOR, Vector3(0, -0.1, 0), Vector3(2.4, 1.8, 2.4), 0.3, false, LIGHT * 0.75)
	g.cylinder(Surface.STEEL, Vector3(0, -1.6, 0), 0.7, 0.85, 0.8, 16, false, DARK)
	var shoulder := Vector3(0, -1.9, 0)
	var wrist := tip + Vector3.UP * 1.1
	var out := ((wrist - shoulder) * Vector3(1, 0, 1)).normalized()
	if out == Vector3.ZERO:
		out = Vector3.RIGHT
	var elbow := shoulder.lerp(wrist, 0.45) + out * shoulder.distance_to(wrist) * 0.32
	var axis := out.cross(Vector3.UP)
	for part: Array in [[shoulder, elbow, 0.85], [elbow, wrist, 0.62]]:
		var a: Vector3 = part[0]
		var b: Vector3 = part[1]
		works.beam(a, b, part[2] * 0.62, DARK)
		works.beam(a.lerp(b, 0.16), a.lerp(b, 0.84), part[2], LIGHT * 0.85, false, Surface.ARMOR)
	for joint: Array in [[shoulder, 0.75], [elbow, 0.66], [wrist, 0.42]]:
		var r: float = joint[1]
		var middle: Vector3 = joint[0]
		g.tube(Surface.STEEL, [middle - axis * r, middle + axis * r], r, 14, DARK)
		for side: float in [-1.0, 1.0]:
			g.push(middle + axis * side * (r + 0.02), atan2(axis.x * side, axis.z * side), 0.0)
			g.push(Vector3.ZERO, 0.0, PI * 0.5)
			g.cylinder(Surface.GLOW, Vector3.ZERO, r * 0.72, r * 0.72, 0.03, 14, false, Color(AMBER, 1.0))
			g.cylinder(Surface.STEEL, Vector3(0, 0.03, 0), r * 0.52, r * 0.48, 0.08, 14, false, DARK)
			g.pop()
			g.pop()
	works.beam(wrist, tip + Vector3.UP * 0.25, 0.26, DARK)
	for side: float in [-1.0, 1.0]:
		works.beam(tip + Vector3(side * 0.28, 0.55, 0), tip + Vector3(side * 0.1, 0.05, 0), 0.12, LIGHT)
	g.add_lamp(elbow + axis * 1.2, AMBER, 12.0, 11.0)
	if sparks:
		for k in 14:
			var a := g.random.randf() * TAU
			var far := LevelGeometry.polar(g.random.randf_range(0.4, 1.3), a, g.random.randf_range(-0.3, 0.9))
			g.tube(Surface.GLOW, [tip + far * 0.2, tip + far], 0.012, 3, Color(1.0, 0.8, 0.4, 0.7))
		g.add_lamp(tip + Vector3.UP * 0.4, Color(1.0, 0.75, 0.4), 34.0, 14.0)
	g.pop()


## Gelber Kranträger mit Laufkatzen, von z = 0 bis -length.
func gantry(position: Vector3, yaw: float, length: float) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0, -length * 0.5), Vector3(1.4, 1.5, length), 0.1, false, YELLOW * 1.7)
	for y: float in [-0.8, 0.8]:
		g.box(Surface.STEEL, Vector3(0, y, -length * 0.5), Vector3(2.0, 0.2, length), 0.03, false, DARK)
	for side: float in [-1.0, 1.0]:
		for k in roundi(length / 7.0):
			var z := -7.0 * (k + 0.5)
			kit.light_strip(Vector3(side * 0.72, 0.3, z - 0.9), Vector3(side * 0.72, 0.3, z + 0.9), Vector3(side, 0, 0), AMBER, 9.0, 0.22, 13.0)
	g.pop()


## Halbfertige Spinnendrohne vom Fließband.
func drone(position: Vector3, yaw := 0.0, scale := 1.0) -> void:
	g.push(position, yaw)
	var s := scale
	g.hexahedron(Surface.ARMOR, _block(Vector3(0, 0.85, 0) * s, Vector3(1.7, 0.55, 2.2) * s, 0.55), false, PANEL * 0.8)
	g.box(Surface.STEEL, Vector3(0, 0.78, 0) * s, Vector3(1.2, 0.3, 1.7) * s, 0.06, false, DARK)
	kit.light_strip(Vector3(-0.3, 0.98, 1.06) * s, Vector3(0.3, 0.98, 1.06) * s, Vector3.BACK, AMBER, 3.0, 0.1 * s, 5.0)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.8, 0.0, 0.8]:
			var hip := Vector3(side * 0.6, 0.85, z) * s
			var knee := Vector3(side * 1.35, 1.25, z * 1.4) * s
			var foot := Vector3(side * 1.6, 0.0, z * 1.7) * s
			works.beam(hip, knee, 0.17 * s, LIGHT * 0.8)
			works.beam(knee, foot, 0.13 * s, DARK)
	g.add_box_solid(Vector3(0, 0.7, 0) * s, Vector3(2.2, 1.4, 2.4) * s)
	g.pop()


## Hochregal voller Behälter.
func shelf(position: Vector3, yaw: float, width := 8.0, levels := 4) -> void:
	g.push(position, yaw)
	var height := levels * 2.0 + 0.4
	for x: float in [-0.5, 0.0, 0.5]:
		for z: float in [-0.6, 0.6]:
			g.box(Surface.STEEL, Vector3(x * width, height * 0.5, z), Vector3(0.14, height, 0.14), 0.0, false, DARK)
	for level in levels:
		var y := 0.25 + level * 2.0
		for z: float in [-0.6, 0.6]:
			g.box(Surface.ARMOR, Vector3(0, y, z), Vector3(width, 0.18, 0.1), 0.0, false, YELLOW)
		g.box(Surface.STEEL, Vector3(0, y + 0.08, 0), Vector3(width, 0.05, 1.2), 0.0, false, DARK)
		for k in int(width / 1.5):
			if g.random.randf() < 0.8:
				kit.crate(Vector3(-width * 0.5 + 0.8 + k * 1.5, y + 0.1, 0), 0.0, Vector3(1.2, g.random.randf_range(0.8, 1.3), 0.95), k % 3 == 0, DARK * g.random.randf_range(0.9, 1.4))
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(width, height, 1.3))
	g.pop()


## Kleiner Transportwagen.
func cart(position: Vector3, yaw := 0.0) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.75, 0), Vector3(1.7, 0.9, 2.8), 0.14, false, LIGHT * 0.75)
	g.box(Surface.STEEL, Vector3(0, 1.35, -0.3), Vector3(1.5, 0.5, 1.9), 0.12, false, DARK)
	for x: float in [-0.8, 0.8]:
		for z: float in [-0.9, 0.9]:
			works._wheel(Vector3(x, 0.32, z), 0.32, 0.22)
	kit.light_strip(Vector3(-0.6, 0.75, 1.42), Vector3(0.6, 0.75, 1.42), Vector3.BACK, AMBER, 6.0, 0.18, 8.0)
	g.add_box_solid(Vector3(0, 0.8, 0), Vector3(1.8, 1.6, 2.9))
	g.pop()

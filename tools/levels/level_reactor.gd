class_name LevelReactor
extends RefCounted
## Baukasten für die Reaktoranlagen von GEOKERN (Kapitel V): zerbrochene Ringe,
## Segmentarena, glühende Reaktorwände, Kühltanks, Energieröhren, Datensäulen, Reaktortor.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const YELLOW := LevelKit.YELLOW
const HAZARD := LevelKit.HAZARD
const EMBER := Color(1.0, 0.50, 0.16)
const IRON := Color(0.62, 0.60, 0.58)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var mantle: LevelMantle


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry, builder: LevelMantle) -> void:
	g = geometry
	kit = level_kit
	works = industry
	mantle = builder


## Ringstege als Ruine: Bögen von [param parts] (Winkel von, bis) auf einer Höhe.
func broken_ring(center: Vector3, inner: float, outer: float, parts: Array[Vector2], lamp := EMBER, color := IRON) -> void:
	g.push(center)
	for part in parts:
		var steps := maxi(4, roundi((part.y - part.x) * outer / 4.5))
		g.ring(Surface.PLATES, inner, outer, -1.0, 0.0, part.x, part.y, steps, false, color * 0.7)
		for edge: float in [inner, outer]:
			g.ring(Surface.ARMOR, edge - 0.5, edge + 0.5, -2.2, 0.3, part.x, part.y, steps, false, color * 0.9)
			var rail := PackedVector3Array()
			for k in steps + 1:
				rail.append(LevelGeometry.polar(edge + (0.7 if edge == inner else -0.7), lerpf(part.x, part.y, float(k) / steps), 0.0))
			_far_rail(rail)
		for k in roundi(steps * 0.5):
			var a := lerpf(part.x, part.y, (k + 0.5) / roundi(steps * 0.5))
			g.push(LevelGeometry.polar((inner + outer) * 0.5, a, -1.4), PI * 0.5 - a)
			g.box(Surface.ARMOR, Vector3.ZERO, Vector3(1.6, 1.6, outer - inner + 1.6), 0.2, false, DARK if k % 2 else color * 0.8)
			kit.light_strip(Vector3(-0.5, -0.84, 0), Vector3(0.5, -0.84, 0), Vector3.DOWN, lamp, 30.0, 0.5, 26.0)
			g.pop()
		# Abgerissene Enden: Träger und Kabel hängen in die Tiefe
		for end: float in [part.x, part.y]:
			for k in 4:
				var r := lerpf(inner, outer, (k + 0.5) / 4.0)
				var from := LevelGeometry.polar(r, end, -0.8)
				var way := LevelGeometry.polar(1.0, end + (PI * 0.5 if end == part.y else -PI * 0.5))
				works.beam(from, from + way * g.random.randf_range(1.0, 3.6) + Vector3.DOWN * g.random.randf_range(0.4, 2.6), 0.4, DARK)
				kit.cable(from, from + way * 1.2 + Vector3.DOWN * g.random.randf_range(7.0, 18.0), 0.0, 0.09)
	g.pop()


## Geländer für Kulissen, ohne Kollision.
func _far_rail(points: PackedVector3Array) -> void:
	var high := PackedVector3Array()
	for point in points:
		g.box(Surface.STEEL, point + Vector3.UP * 0.55, Vector3(0.14, 1.1, 0.14), 0.0, false, YELLOW)
		high.append(point + Vector3.UP * 1.1)
	g.tube(Surface.STEEL, high, 0.08, 5, YELLOW)


## Bruchkante eines Stegs am Anschlusspunkt: verbogene Träger und Kabel.
func torn_edge(at: Vector3, yaw: float, width := 6.0) -> void:
	g.push(at, yaw)
	for k in 5:
		var x := (k / 4.0 - 0.5) * (width - 0.8)
		works.beam(Vector3(x, -0.6, 0.6), Vector3(x + g.random.randf_range(-0.4, 0.4), -1.0 - g.random.randf() * 1.0, -1.5), 0.2, DARK * 0.8)
		if k % 2 == 0:
			kit.cable(Vector3(x, -0.6, 0.0), Vector3(x + 0.3, -5.0 - g.random.randf() * 4.0, -0.7), 0.0, 0.06)
	g.pop()


## Arena mit herausnehmbarem Boden (siehe [SegmentFloor]): feste Mitte auf einem Schaft,
## Speichen an den Fugen und ein begehbarer Rand. Im lokalen Raum, Eingang bei +Z.
func segment_arena(base: float, lamp := EMBER, color := IRON) -> void:
	var inner := SegmentFloor.INNER
	var outer := SegmentFloor.OUTER
	g.ring(Surface.PLATES, 0.0, inner - 0.06, -1.6, 0.0, 0, TAU, 40, true)
	kit.paint_ring(Vector3.ZERO, inner - 0.8, 0.5, 0, TAU, HAZARD)
	kit.paint_ring(Vector3.ZERO, inner * 0.45, 0.24)
	for k in 8:
		var a := TAU * k / 8.0
		var spot := LevelGeometry.polar(inner - 2.0, a, 0.03)
		var side := LevelGeometry.polar(0.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, Vector3.UP, lamp, 7.0, 0.24, 10.0)
	works.grate(Vector3.ZERO, Vector2(4.0, 4.0))
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(3.4, base), Vector2(3.8, -26), Vector2(6.0, -14), Vector2(6.0, -10), Vector2(10.6, -3.4), Vector2(inner - 0.3, -1.5)], 32, color * 0.6)
	mantle.torus(Surface.GLOW, Vector3(0, -12, 0), 6.2, 0.3, Color(lamp, 1.0), 32)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		works.beam(LevelGeometry.polar(inner - 0.4, a, -1.5), LevelGeometry.polar(outer + 0.4, a, -1.5), 0.55, color * 0.6, false, Surface.ARMOR)
		works.beam(LevelGeometry.polar(5.6, a, -13.0), LevelGeometry.polar(outer - 5.0, a, -1.7), 0.7, DARK, false, Surface.ARMOR)
		g.add_lamp(LevelGeometry.polar(22.0, a, -6.0), lamp, 150.0, 24.0)
	# Rand: 4 m breit, bleibt immer stehen
	g.ring(Surface.PLATES, outer + 0.06, outer + 4.2, -1.4, 0.0, 0, TAU, 64, true)
	g.ring(Surface.ARMOR, outer - 0.1, outer + 0.06, -1.6, -0.9, 0, TAU, 64, false, YELLOW * 0.8)
	kit.paint_ring(Vector3.ZERO, outer + 0.8, 0.5, 0, TAU, HAZARD)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(outer - 2.0, -9.0), Vector2(outer + 4.6, -4.4), Vector2(outer + 5.4, -1.4), Vector2(outer + 5.4, 0.3)], 48, DARK * 1.2)


## Reaktorwand: schwere Rippen, dazwischen glühen Schlitze. Blick nach +Z.
func hot_wall(position: Vector3, yaw: float, width: float, height: float, color := EMBER, armor := IRON) -> void:
	g.push(position, yaw)
	var bays := maxi(2, roundi(width / 5.0))
	var step := width / bays
	g.box(Surface.ARMOR, Vector3(0, height * 0.5, -1.4), Vector3(width, height, 1.4), 0.1, false, DARK * 0.8)
	for k in bays:
		var x := (k + 0.5) * step - width * 0.5
		var rows := maxi(2, roundi(height / 6.5))
		for row in rows:
			var y := (row + 0.5) * height / rows
			var h := height / rows
			if (k * 7 + row * 5) % 6 == 0:
				g.box(Surface.ARMOR, Vector3(x, y, -0.2), Vector3(step * 0.8, h * 0.84, 1.0), 0.2, false, armor * 0.8)
				continue
			var half := Vector2(step * 0.34, h * 0.38)
			g.quad(Surface.GLOW, Vector3(x - half.x, y - half.y, -0.66), Vector3(x + half.x, y - half.y, -0.66), Vector3(x + half.x, y + half.y, -0.66), Vector3(x - half.x, y + half.y, -0.66), Color(color * (0.55 + 0.35 * ((k + row) % 3) * 0.5), 1.0), 9.0)
			for j in 3:
				g.box(Surface.STEEL, Vector3(x, y + (j - 1) * half.y * 0.62, -0.5), Vector3(half.x * 2.1, 0.34, 0.3), 0.0, false, DARK * 0.6)
		if k % 2 == 0:
			g.add_lamp(Vector3(x, height * 0.4, 5.0), color, 170.0, 30.0)
	for k in bays + 1:
		var x := k * step - width * 0.5
		mantle.buttress(Vector3(x, 0, 0.6), Vector3(x, height, -0.4), Vector2(1.5, 3.2), Vector2(1.0, 1.8), 0.0, armor, false)
	for y: float in [0.16, 0.62, 0.98]:
		g.box(Surface.ARMOR, Vector3(0, height * y, 0.1), Vector3(width + 1.0, 1.1, 1.6), 0.2, false, armor * 0.7)
	g.pop()


## Riesiger Kühlmittelbehälter aus Glas mit leuchtender Flüssigkeit.
func tank(base: Vector3, radius: float, height: float, color := Color(0.16, 0.52, 1.0)) -> void:
	g.push(base)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.24, 0), Vector2(radius * 1.24, 1.6), Vector2(radius * 1.10, 2.4), Vector2(radius * 1.10, 3.8), Vector2(radius * 0.98, 4.2)], 30, IRON * 0.8)
	var glass := height - 9.0
	g.cylinder(Surface.BEAM, Vector3(0, 4.0, 0), radius * 0.88, radius * 0.88, glass * 0.88, 28, false, Color(color * 0.55, 0.85))
	g.cylinder(Surface.PANE, Vector3(0, 4.0, 0), radius * 0.97, radius * 0.97, glass, 28, false, Color(color * 0.6, 0.22))
	mantle.torus(Surface.GLOW, Vector3(0, 4.0 + glass * 0.88, 0), radius * 0.86, 0.12, Color(color.lerp(Color.WHITE, 0.4), 1.0), 30)
	for k in 10:
		var a := TAU * k / 10.0
		works.beam(LevelGeometry.polar(radius * 1.02, a, 3.6), LevelGeometry.polar(radius * 1.02, a, 4.4 + glass), 0.42, DARK, false, Surface.ARMOR)
	for k in 3:
		mantle.torus(Surface.ARMOR, Vector3(0, 4.0 + glass * (k + 0.8) / 3.6, 0), radius * 1.03, 0.36, IRON * 0.7, 30)
	mantle.lathe(Surface.ARMOR, Vector3(0, 4.0 + glass, 0), [Vector2(radius * 0.98, 0), Vector2(radius * 1.12, 0.6), Vector2(radius * 1.12, 2.4), Vector2(radius * 0.7, 4.2), Vector2(radius * 0.3, 5.0), Vector2(radius * 0.3, 9.0)], 30, IRON * 0.8)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		g.add_lamp(LevelGeometry.polar(radius * 1.7, a, 4.0 + glass * 0.35), color, 230.0, 34.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.7, height, radius * 1.7))
	g.pop()


## Datensäule: leuchtender Zylinder zwischen dunklen Ringen.
func data_column(base: Vector3, radius: float, height: float, color := Color(0.30, 0.72, 1.0), solid := true) -> void:
	g.push(base)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius * 1.3, radius * 1.2, 2.2, 24, solid, DARK * 1.3)
	g.cylinder(Surface.BEAM, Vector3(0, 2.2, 0), radius, radius, height - 4.4, 24, false, Color(color * 0.5, 0.8))
	var bands := maxi(2, roundi(height / 5.5))
	for k in bands + 1:
		var y := lerpf(2.2, height - 2.2, float(k) / bands)
		mantle.torus(Surface.ARMOR, Vector3(0, y, 0), radius * 1.06, 0.34, IRON * 0.7, 26)
	for k in 8:
		var a := TAU * k / 8.0
		works.beam(LevelGeometry.polar(radius * 1.06, a, 1.6), LevelGeometry.polar(radius * 1.06, a, height - 1.6), 0.22, DARK)
		# Kurze Zeilen wie laufende Daten
		for row in roundi(height / 3.2):
			if (row * 5 + k * 3) % 4 == 0:
				continue
			var y := 3.0 + row * 3.0
			var b := a + TAU / 16.0
			var spot := LevelGeometry.polar(radius * 1.015, b, y)
			var side := LevelGeometry.polar(radius * 0.22, b + PI * 0.5)
			g.quad(Surface.GLOW, spot + side, spot - side, spot - side + Vector3.UP * 0.22, spot + side + Vector3.UP * 0.22, Color(color, 1.0), 9.0)
	g.cylinder(Surface.ARMOR, Vector3(0, height - 2.2, 0), radius * 1.2, radius * 1.36, 2.2, 24, false, DARK * 1.3)
	for k in 3:
		g.add_lamp(LevelGeometry.polar(radius * 2.0, TAU * k / 3.0, height * 0.4), color, 120.0, 24.0)
	if solid:
		g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.8, height, radius * 1.8))
	g.pop()


## Achteckiges Reaktortor im Panzerrahmen. Fußpunkt in der Mitte, Blick nach +Z.
func reactor_gate(position: Vector3, yaw: float, radius: float, lamp := LevelKit.RED) -> void:
	g.push(position, yaw)
	var middle := Vector3(0, radius * 0.86, 0)
	for ring in 4:
		var r := radius * (1.0 + ring * 0.13)
		var z := -0.4 + ring * 1.1
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			var width := 2.0 * r * tan(PI / 8.0)
			g.push(middle + Vector3(cos(a), sin(a), 0) * (r + radius * 0.05) + Vector3(0, 0, z), 0.0, 0.0, a - PI * 0.5)
			g.box(Surface.ARMOR, Vector3.ZERO, Vector3(width * 1.04, radius * 0.12, 2.2), 0.25, false, IRON * (0.95 if ring % 2 == 0 else 0.62))
			if ring == 1 and k % 2 == 0:
				kit.light_strip(Vector3(-width * 0.2, -radius * 0.062, 0.6), Vector3(width * 0.2, -radius * 0.062, 0.6), Vector3.DOWN, lamp, 40.0, 0.5, 34.0)
			g.pop()
	# Torflügel mit Riegeln und Mittelspalt
	for side: float in [-1.0, 1.0]:
		var wide := radius * 0.98
		g.box(Surface.ARMOR, middle + Vector3(side * wide * 0.5, 0, -1.2), Vector3(wide - 0.3, radius * 1.96, 1.6), 0.2, true, IRON * 0.75)
		for k in 5:
			var y := (k / 4.0 - 0.5) * radius * 1.5
			g.box(Surface.ARMOR, middle + Vector3(side * wide * 0.52, y, -0.3), Vector3(wide * 0.78, radius * 0.2, 0.7), 0.16, false, IRON * (0.6 if k % 2 else 0.95))
		g.box(Surface.ARMOR, middle + Vector3(side * wide * 0.82, 0, 0.1), Vector3(radius * 0.12, radius * 1.3, 0.9), 0.16, false, YELLOW * 0.8)
	g.quad(Surface.GLOW, middle + Vector3(-0.16, -radius * 0.9, -0.42), middle + Vector3(0.16, -radius * 0.9, -0.42), middle + Vector3(0.16, radius * 0.9, -0.42), middle + Vector3(-0.16, radius * 0.9, -0.42), Color(EMBER, 1.0), 9.0)
	for side: float in [-1.0, 1.0]:
		mantle.buttress(Vector3(side * radius * 1.75, -8.0, 3.0), Vector3(side * radius * 1.35, radius * 2.5, -1.0), Vector2(radius * 0.42, 8.0), Vector2(radius * 0.26, 5.0), 0.0, IRON * 0.8)
		g.add_lamp(middle + Vector3(side * radius * 0.6, radius * 0.3, 9.0), lamp, 330.0, 46.0)
	g.add_lamp(middle + Vector3(0, -radius * 0.4, 8.0), EMBER, 300.0, 40.0)
	g.pop()


## Spule an Ketten, wie sie über der Energiekammer hängt.
func hanging_coil(top: Vector3, drop: float, color: Color, size := 1.0) -> void:
	g.push(top + Vector3.DOWN * drop)
	for side: float in [-1.0, 1.0]:
		g.tube(Surface.STEEL, [Vector3(side * 1.1 * size, 4.6 * size, 0), Vector3(side * 0.5, drop, 0)], 0.10, 5, DARK)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -3.0 * size), Vector2(1.1 * size, -2.4 * size), Vector2(0.7 * size, -1.4 * size), Vector2(0.7 * size, 3.4 * size), Vector2(1.7 * size, 4.0 * size), Vector2(1.7 * size, 4.8 * size), Vector2(0.01, 5.2 * size)], 16, IRON * 0.8)
	for k in 5:
		mantle.torus(Surface.GLOW, Vector3(0, (-0.8 + k * 0.9) * size, 0), (1.0 + 0.08 * (k % 2)) * size, 0.16 * size, Color(color, 1.0), 18)
	g.add_lamp(Vector3(0, 0, 0) + Vector3(2.4, 0.4, 1.0) * size, color, 130.0, 24.0)
	g.pop()


## Brüstung wie [method LevelCrust.parapet], aber mit einem zweiten Durchgang bei -Z.
func rim(radius: float, front: float, back: float, lamp := EMBER, color := DARK, height := 1.5) -> void:
	var near := asin(clampf(front * 0.5 / radius, 0.0, 1.0))
	var far := asin(clampf(back * 0.5 / radius, 0.0, 1.0))
	for part: Vector2 in [Vector2(PI * 0.5 + near, PI * 1.5 - far), Vector2(PI * 1.5 + far, PI * 2.5 - near)]:
		g.ring(Surface.ARMOR, radius, radius + 1.2, -1.0, height, part.x, part.y, 24, true, color)
		g.ring(Surface.STEEL, radius - 0.15, radius + 1.35, height, height + 0.16, part.x, part.y, 24, false, DARK)
		var rail := PackedVector3Array()
		for k in 25:
			rail.append(LevelGeometry.polar(radius + 0.6, lerpf(part.x, part.y, k / 24.0), height + 0.16))
		kit.railing(rail)
		for k in 12:
			var a := lerpf(part.x, part.y, (k + 0.5) / 12.0)
			var spot := LevelGeometry.polar(radius - 0.03, a, height * 0.55)
			var side := LevelGeometry.polar(0.8, a + PI * 0.5)
			kit.light_strip(spot - side, spot + side, -LevelGeometry.polar(1.0, a), lamp, 10.0, 0.22, 15.0)


## Panzerträger mit roten Leuchtpfosten zu beiden Seiten eines Stegs.
## Ursprung am Anfang, der Steg läuft nach -Z.
func bridge_sides(length: float, width: float, lamp := LevelKit.RED, color := IRON) -> void:
	for side: float in [-1.0, 1.0]:
		var x := side * (width * 0.5 + 0.7)
		g.box(Surface.ARMOR, Vector3(x, -1.1, -length * 0.5), Vector3(1.1, 2.2, length), 0.2, false, color * 0.7)
		g.box(Surface.ARMOR, Vector3(x * 0.9, -2.9, -length * 0.5), Vector3(1.6, 1.4, length * 0.94), 0.3, false, DARK)
		var count := maxi(2, roundi(length / 7.0))
		for k in count:
			var z := -(k + 0.5) * length / count
			g.box(Surface.ARMOR, Vector3(x, 0.55, z), Vector3(1.0, 2.4, 1.1), 0.14, true, color * 0.6)
			g.box(Surface.GLOW, Vector3(x, 1.86, z), Vector3(0.8, 0.22, 0.86), 0.0, false, Color(lamp, 1.0))
			works.beam(Vector3(x, -0.2, z), Vector3(x * 0.72, -4.2, z), 0.8, color * 0.6, false, Surface.ARMOR)
			if k % 2 == 0:
				g.add_lamp(Vector3(x * 0.92, 2.8, z), lamp, 34.0, 13.0)


## Gespreizter Panzerpfeiler unter einer Brücke bis zur Glut.
func spread_pier(top: Vector3, yaw: float, height: float, width: float, color := IRON) -> void:
	g.push(top, yaw)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			mantle.buttress(Vector3(x * (width * 0.5 + 9.0), -height, z * 7.0), Vector3(x * width * 0.34, -1.6, z * 2.2), Vector2(5.0, 5.6), Vector2(2.2, 2.6), 0.0, color * 0.7, false)
	g.box(Surface.ARMOR, Vector3(0, -2.6, 0), Vector3(width * 0.9, 2.6, 7.0), 0.4, false, color * 0.55)
	works.beam(Vector3(-width * 0.5 - 4.5, -height * 0.5, 0), Vector3(width * 0.5 + 4.5, -height * 0.5, 0), 1.6, DARK, false, Surface.ARMOR)
	g.pop()

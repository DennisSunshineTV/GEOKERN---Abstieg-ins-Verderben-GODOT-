class_name LevelLabs
extends RefCounted
## Baukasten der Labortiefen (Level 15 bis 20): Archivtürme, Relaisturm, Energieröhren,
## Gesteinslabor, Kühlanlage und das runde Tor zum Erdmantel.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const RED := LevelKit.RED
const YELLOW := LevelKit.YELLOW
## Warmes Licht hinter den Regalen des Archivs.
const SHELF := Color(1.0, 0.58, 0.22)
const STORY := 5.6
const SNOW := Color(1.75, 1.95, 2.2)
const ICE := Color(0.45, 0.78, 1.0)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var mantle: LevelMantle


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry, level_mantle: LevelMantle) -> void:
	g = geometry
	kit = level_kit
	works = industry
	mantle = level_mantle


# --- Archiv ------------------------------------------------------------------

## Runder Speicherturm mit beleuchteten Regalen hinter den Fenstern jeder Etage. Nur die
## Seite bis [param spread] links und rechts von +Z bekommt Fenster. [param fine] stellt
## einzelne Speicherkassetten in die Fächer.
func archive_tower(base: Vector3, yaw: float, radius: float, height: float, spread := 1.9, fine := true, color := SHELF) -> void:
	var stories := maxi(1, roundi(height / STORY))
	var story := height / stories
	var columns := maxi(8, roundi(TAU * radius / 2.9))
	g.push(base, yaw)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius, radius, height, 28, false, DARK * 0.42)
	for level in stories + 1:
		var y := level * story
		mantle.lathe(Surface.ARMOR, Vector3(0, y, 0), [Vector2(radius, -0.7), Vector2(radius + 0.75, -0.45), Vector2(radius + 0.75, 0.25), Vector2(radius, 0.45)], 28, DARK * 0.62)
	for k in columns:
		var a := TAU * (k + 0.5) / columns
		var turn := wrapf(PI * 0.5 - a, -PI, PI)
		if absf(turn) > spread + 0.3:
			continue
		var width := TAU * radius / columns
		g.push(LevelGeometry.polar(radius, a), turn)
		_rib(Vector3(-width * 0.5, 0, 0), Vector3(0.36, height, 0.42), DARK * 0.55)
		if absf(turn) < spread:
			for level in stories:
				if g.random.randf() < 0.1:
					continue
				_shelves(Vector3(0, level * story + 0.95, 0.16), Vector2(width - 0.66, story - 2.1), color * g.random.randf_range(0.22, 0.62), 4 if fine else 2)
				if (k + level * 2) % 5 == 0:
					g.add_lamp(Vector3(0, (level + 0.5) * story, 1.2), color, 74.0, 17.0, Vector3.BACK)
		g.pop()
	# Umgang auf halber Höhe
	if stories >= 3:
		var y := (stories / 2) * story + 0.25
		g.ring(Surface.PLATES, radius, radius + 1.9, y - 0.3, y, 0, TAU, 28, false, DARK)
		var points := PackedVector3Array()
		for k in 15:
			points.append(LevelGeometry.polar(radius + 1.8, PI * k / 14.0, y))
		kit.railing(points, DARK * 0.5)
	g.pop()


## Senkrechte Leiste auf einer Wand, grob unterteilt. Vorn ist +Z.
func _rib(foot: Vector3, size: Vector3, color: Color) -> void:
	var w := Vector3(size.x * 0.5, 0, 0)
	var front := Vector3(0, 0, size.z)
	var up := Vector3(0, size.y, 0)
	g.quad(Surface.ARMOR, foot - w + front, foot + w + front, foot + w + front + up, foot - w + front + up, color, 7.0)
	g.quad(Surface.ARMOR, foot + w + front, foot + w, foot + w + up, foot + w + front + up, color, 7.0)
	g.quad(Surface.ARMOR, foot - w, foot - w + front, foot - w + front + up, foot - w + up, color, 7.0)


## Freistehender Pfeiler ohne Fasen, grob unterteilt. [param foot] ist die Mitte unten.
func _post(foot: Vector3, size: Vector3, color: Color) -> void:
	var up := Vector3(0, size.y, 0)
	var corners: Array[Vector3] = []
	for c: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		corners.append(foot + Vector3(c.x * size.x, 0, c.y * size.z) * 0.5)
	for k in 4:
		var a := corners[k]
		var b := corners[(k + 1) % 4]
		g.quad(Surface.ARMOR, a, b, b + up, a + up, color, 4.0)


## Fenster mit Fächern: jedes Fach leuchtet etwas anders, die Lücken sind die Regalböden.
func _shelves(foot: Vector3, size: Vector2, color: Color, columns: int) -> void:
	const ROWS := 3
	var cell := Vector2(size.x / columns, size.y / ROWS)
	for row in ROWS:
		for column in columns:
			if columns > 2 and g.random.randf() < 0.12:
				continue
			var low := foot + Vector3(-size.x * 0.5 + column * cell.x + 0.05, row * cell.y + 0.06, 0)
			var w := cell.x - 0.1
			var fill := g.random.randf_range(0.5, 0.88)
			g.quad(Surface.GLOW, low, low + Vector3(w, 0, 0), low + Vector3(w, cell.y * fill, 0), low + Vector3(0, cell.y * fill, 0), Color(color * g.random.randf_range(0.45, 1.4), 1.0), 9.0)


## Achteckiger Projektionstisch. Die Projektion selbst setzt der Bauplan darüber.
func holo_table(position: Vector3, radius := 3.4, color := TEAL) -> void:
	g.push(position)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.1, 0), Vector2(radius * 1.1, 0.4), Vector2(radius * 0.94, 0.5), Vector2(radius, 1.0), Vector2(radius * 0.86, 1.3), Vector2(0.01, 1.3)], 8, DARK * 0.8)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		g.push(LevelGeometry.polar(radius * 0.93 * cos(PI / 8.0), a, 1.16), PI * 0.5 - a, 1.05)
		if k % 2 == 0:
			g.box(Surface.GLOW, Vector3(0, 0, 0.02), Vector3(radius * 0.42, 0.2, 0.03), 0.0, false, Color(color * 0.75, 1.0))
		else:
			g.box(Surface.GLOW, Vector3(0, 0, 0.02), Vector3(radius * 0.2, 0.12, 0.03), 0.0, false, Color(SHELF, 1.0))
		g.pop()
	mantle.torus(Surface.GLOW, Vector3(0, 1.32, 0), radius * 0.62, 0.05, Color(color, 1.0), 24)
	g.add_lamp(Vector3(0, 3.0, 0), color, 70.0, 16.0)
	g.add_convex_solid(_drum(radius * 1.05, 1.3))
	g.pop()


func _drum(radius: float, height: float) -> PackedVector3Array:
	var hull := PackedVector3Array()
	for k in 10:
		hull.append(LevelGeometry.polar(radius, TAU * k / 10.0))
		hull.append(LevelGeometry.polar(radius, TAU * k / 10.0, height))
	return hull


## Großer hängender Lichtring mit Stoffbahnen, wie über dem Kern des Archivs.
func halo_lamp(center: Vector3, radius: float, veils := 6, color := SHELF, drop := 11.0) -> void:
	g.push(center)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius - 1.2, 0.0), Vector2(radius + 1.2, 0.0), Vector2(radius + 1.5, 0.7), Vector2(radius + 0.7, 1.5), Vector2(radius - 0.7, 1.5), Vector2(radius - 1.5, 0.7), Vector2(radius - 1.2, 0.0)], 36, DARK * 0.8)
	for k in 28:
		if k % 7 == 6:
			continue
		kit.light_strip(LevelGeometry.polar(radius, TAU * (k + 0.1) / 28.0), LevelGeometry.polar(radius, TAU * (k + 0.9) / 28.0), Vector3.DOWN, color, 22.0, 0.75, 30.0)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		g.tube(Surface.STEEL, [LevelGeometry.polar(radius, a, 1.4), LevelGeometry.polar(radius * 0.7, a, 26.0)], 0.12, 5, DARK * 0.5)
	for k in veils:
		var a := TAU * (k + 0.3) / veils
		var across := LevelGeometry.polar(1.5, a + PI * 0.5)
		var spot := LevelGeometry.polar(radius * 0.9, a)
		for m in 2:
			var shift := LevelGeometry.polar(m * 0.6, a) + across * (m * 0.7)
			var fall := drop * g.random.randf_range(0.65, 1.0)
			works.curtain(spot + shift - across + Vector3.DOWN * fall, spot + shift + across + Vector3.DOWN * fall, fall, Color(0.10, 0.09, 0.10), Color(0.26, 0.20, 0.15), 0.5)
	g.pop()


# --- Funk --------------------------------------------------------------------

## Sendeturm mit leuchtendem Schacht und breiter Ringplattform, von der Kabel hängen.
func relay_tower(base: Vector3, radius: float, height: float, ring_height: float, ring_radius: float, color := TEAL, solid := true) -> void:
	g.push(base)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius * 0.7, radius * 0.7, height, 16, solid, DARK * 0.35)
	for k in 8:
		var a := TAU * k / 8.0
		g.push(LevelGeometry.polar(radius * 0.92, a), PI * 0.5 - a)
		g.box(Surface.ARMOR, Vector3(0, height * 0.5, 0), Vector3(radius * 0.26, height, radius * 0.34), 0.08, false, DARK * 0.5)
		g.pop()
		a += TAU / 16.0
		g.push(LevelGeometry.polar(radius * 0.72, a), PI * 0.5 - a)
		for row in roundi(height / 0.9):
			for column in 3:
				var bright := g.random.randf()
				if bright < 0.4:
					continue
				var x := (column - 1) * radius * 0.15
				var w := radius * 0.062
				g.quad(Surface.GLOW, Vector3(x - w, row * 0.9 + 0.1, 0.05), Vector3(x + w, row * 0.9 + 0.1, 0.05), Vector3(x + w, row * 0.9 + 0.76, 0.05), Vector3(x - w, row * 0.9 + 0.76, 0.05), Color(color * pow(bright, 2.0) * 0.8, 1.0), 9.0)
		g.pop()
	for k in roundi(height / 9.0):
		var y := 4.0 + k * 9.0
		mantle.lathe(Surface.ARMOR, Vector3(0, y, 0), [Vector2(radius * 0.7, -0.6), Vector2(radius * 1.12, -0.4), Vector2(radius * 1.12, 0.4), Vector2(radius * 0.7, 0.6)], 16, DARK * 0.6)
		for m in 3:
			g.add_lamp(LevelGeometry.polar(radius * 2.0, TAU * m / 3.0 + k, y + 4.0), color, 120.0, 26.0)
	if ring_radius > 0.0:
		mantle.lathe(Surface.ARMOR, Vector3(0, ring_height, 0), [Vector2(ring_radius * 0.72, 0), Vector2(ring_radius, 0.2), Vector2(ring_radius * 1.03, 1.0), Vector2(ring_radius * 1.03, 2.0), Vector2(ring_radius * 0.72, 2.2), Vector2(ring_radius * 0.70, 1.0), Vector2(ring_radius * 0.72, 0)], 36, DARK * 0.6)
		var points := PackedVector3Array()
		for k in 33:
			points.append(LevelGeometry.polar(ring_radius, TAU * k / 32.0, ring_height + 2.1))
		kit.railing(points, DARK * 0.4)
		for k in 6:
			var a := TAU * k / 6.0
			works.beam(LevelGeometry.polar(radius * 0.8, a, ring_height + 1.0), LevelGeometry.polar(ring_radius * 0.74, a, ring_height + 1.0), 1.0, DARK * 0.6, false, Surface.ARMOR)
			var edge := LevelGeometry.polar(ring_radius * 1.05, a + 0.3, ring_height + 1.0)
			var along := LevelGeometry.polar(0.8, a + 0.3 + PI * 0.5)
			kit.light_strip(edge - along, edge + along, LevelGeometry.polar(1.0, a + 0.3), RED, 18.0, 0.3, 16.0)
			for m in 3:
				kit.cable(LevelGeometry.polar(ring_radius * 0.8, a + m * 0.12, ring_height), LevelGeometry.polar(radius * 1.05, a + 0.5 - m * 0.2, ring_height - 6.0 - m * 4.0), 3.0 + m, 0.12)
	g.pop()


## Blanke, leicht gekippte Spiegelwand mit Leuchtrahmen.
func mirror(position: Vector3, yaw: float, width := 3.0, height := 4.4, color := TEAL) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.16, 0), Vector3(width + 0.5, 0.32, 1.0), 0.06, true, DARK * 0.6)
	g.push(Vector3(0, height * 0.5 + 0.3, 0), 0.0, -0.08)
	g.box(Surface.ARMOR, Vector3.ZERO, Vector3(width, height, 0.2), 0.04, true, Color(0.7, 0.8, 0.86))
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * width * 0.5, 0, 0), Vector3(0.2, height + 0.2, 0.34), 0.04, false, DARK * 0.5)
	kit.light_strip(Vector3(-width * 0.45, height * 0.5 + 0.06, 0.12), Vector3(width * 0.45, height * 0.5 + 0.06, 0.12), Vector3.BACK, color, 5.0, 0.08, 9.0)
	g.pop()
	g.pop()


# --- Kernbus -----------------------------------------------------------------

## Durchsichtige Energieröhre mit Entladungen, schweren Manschetten und Pfeilern bis [param floor_y].
func power_tube(from: Vector3, to: Vector3, radius := 2.2, floor_y := -INF, color := AMBER) -> void:
	var along := (to - from).normalized()
	var length := from.distance_to(to)
	var parts := maxi(1, roundi(length / 17.0))
	g.tube(Surface.PANE, [from, to], radius, 20, Color(color * 0.75, 0.30))
	g.tube(Surface.BEAM, [from, to], radius * 0.62, 12, Color(color * 0.42, 0.5))
	for m in 3:
		mantle.lightning(from, to, color, radius * 0.8, radius * 0.10)
	for k in parts + 1:
		var p := from.lerp(to, float(k) / parts)
		for item: Array in [[-1.7, -0.9, 1.22, DARK * 0.8], [-0.9, 0.9, 1.4, DARK * 0.55], [0.9, 1.7, 1.22, DARK * 0.8]]:
			g.tube(Surface.ARMOR, [p + along * item[0], p + along * item[1]], radius * item[2], 16, item[3])
		var side := along.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var face := p + side * s * radius * 1.42
			kit.light_strip(face - Vector3.UP * radius * 0.35, face + Vector3.UP * radius * 0.35, side * s, color, 16.0, 0.3, 18.0)
		if floor_y > -INF and p.y - floor_y > radius * 2.0:
			var height := p.y - radius - floor_y
			g.push(Vector3(p.x, floor_y, p.z), atan2(-along.x, -along.z))
			_post(Vector3.ZERO, Vector3(radius * 1.5, height, radius * 1.3), DARK * 0.55)
			g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.5, height, radius * 1.3))
			for s: float in [-1.0, 1.0]:
				_post(Vector3(s * radius * 0.8, 0, 0), Vector3(0.5, height, radius * 1.6), DARK * 0.8)
				for row in mini(4, floori(height / 5.0)):
					var y := height - 2.6 - row * 4.6
					kit.light_strip(Vector3(s * radius * 1.0, y - 1.0, 0), Vector3(s * radius * 1.0, y + 1.0, 0), Vector3(s, 0, 0), color, 16.0, 0.34, 16.0)
			g.pop()
	for k in maxi(1, roundi(length / 9.0)):
		g.add_lamp(from.lerp(to, (k + 0.5) / maxi(1, roundi(length / 9.0))), color, 170.0, 26.0)


## Runder Verteilerturm mit leuchtenden Kammern.
func power_hub(base: Vector3, radius: float, height: float, color := AMBER, solid := true) -> void:
	g.push(base)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius * 0.8, radius * 0.8, height, 24, solid, DARK * 0.4)
	var stories := maxi(2, roundi(height / 9.0))
	var story := height / stories
	for level in stories:
		var y := level * story
		var wide := level % 2 == 1
		var r := radius * (1.12 if wide else 0.84)
		mantle.lathe(Surface.ARMOR, Vector3(0, y, 0), [Vector2(radius * 0.8, -0.2), Vector2(radius * 1.25, 0.2), Vector2(radius * 1.25, 1.2), Vector2(r, 1.6)], 24, DARK * 0.7)
		mantle.lathe(Surface.ARMOR, Vector3(0, y + story, 0), [Vector2(r, -1.6), Vector2(radius * 1.2, -1.1), Vector2(radius * 1.2, -0.3), Vector2(radius * 0.8, 0.0)], 24, DARK * 0.55)
		var count := 16
		for k in count:
			var a := TAU * k / count
			g.push(LevelGeometry.polar(r, a), PI * 0.5 - a)
			_rib(Vector3(0, y + 1.3, 0), Vector3(radius * 0.1, story - 2.6, 0.5), DARK * 0.6)
			g.pop()
			a += TAU * 0.5 / count
			g.push(LevelGeometry.polar(r * 0.95, a), PI * 0.5 - a)
			var w := PI * r / count * 0.62
			g.quad(Surface.GLOW, Vector3(-w, y + 1.8, 0), Vector3(w, y + 1.8, 0), Vector3(w, y + story - 1.8, 0), Vector3(-w, y + story - 1.8, 0), Color(color * (0.75 if wide else 0.4) * g.random.randf_range(0.7, 1.1), 1.0), 9.0)
			g.pop()
		for m in 4:
			g.add_lamp(LevelGeometry.polar(r + 3.0, TAU * m / 4.0 + level, y + story * 0.5), color, 200.0, 30.0)
	g.pop()


## Freistehender Transformator: gerippter Kasten mit drei Isolatoren.
func transformer(position: Vector3, yaw := 0.0, color := AMBER) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 1.3, 0), Vector3(3.6, 2.4, 2.2), 0.12, true, DARK * 0.7)
	for k in 7:
		for z: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(-1.5 + k * 0.5, 1.25, z * 1.24), Vector3(0.12, 1.9, 0.4), 0.02, false, DARK * 0.9)
	for k in 3:
		var x := (k - 1) * 1.1
		mantle.lathe(Surface.STEEL, Vector3(x, 2.5, 0), [Vector2(0.3, 0), Vector2(0.18, 0.2), Vector2(0.32, 0.35), Vector2(0.18, 0.5), Vector2(0.32, 0.65), Vector2(0.18, 0.8), Vector2(0.14, 1.1)], 10, Color(1.3, 0.75, 0.45))
		g.cylinder(Surface.GLOW, Vector3(x, 3.6, 0), 0.16, 0.1, 0.22, 8, false, Color(color, 1.0))
	mantle.lightning(Vector3(-1.1, 3.75, 0), Vector3(1.1, 3.75, 0), color, 0.35, 0.05)
	g.box(Surface.PAINT, Vector3(0, 0.36, 1.12), Vector3(3.0, 0.3, 0.02), 0.0, false, LevelKit.HAZARD)
	g.add_lamp(Vector3(0, 4.2, 0), color, 40.0, 12.0)
	g.pop()


# --- Gesteinslabor -----------------------------------------------------------

## Hängender Glaszylinder mit einer Kristallprobe. [param top] ist die Aufhängung.
func specimen(top: Vector3, drop: float, color: Color, depths: LevelDepths) -> void:
	g.push(top)
	g.tube(Surface.STEEL, [Vector3.ZERO, Vector3.DOWN * drop], 0.09, 6, DARK * 0.5)
	kit.cable(Vector3(0.5, 0, 0), Vector3(0.7, -drop, 0), 1.0, 0.05)
	g.push(Vector3.DOWN * drop)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(1.5, -0.7), Vector2(1.7, -0.5), Vector2(1.7, 0.0), Vector2(1.0, 0.35), Vector2(0.01, 0.4)], 16, DARK * 0.6)
	mantle.lathe(Surface.STEEL, Vector3.ZERO, [Vector2(1.72, -0.4), Vector2(1.76, -0.35), Vector2(1.76, -0.15), Vector2(1.72, -0.1)], 16, YELLOW)
	g.cylinder(Surface.GLOW, Vector3(0, -0.76, 0), 1.0, 1.0, 0.05, 14, false, Color(0.9, 0.95, 1.0, 1.0))
	g.cylinder(Surface.PANE, Vector3(0, -4.4, 0), 1.45, 1.45, 3.7, 20, false, Color(0.4, 0.5, 0.55, 0.16))
	mantle.lathe(Surface.ARMOR, Vector3(0, -5.1, 0), [Vector2(0.01, 0), Vector2(1.2, 0.0), Vector2(1.7, 0.3), Vector2(1.7, 0.7), Vector2(1.4, 0.8), Vector2(0.01, 0.8)], 16, DARK * 0.6)
	mantle.lathe(Surface.STEEL, Vector3(0, -5.1, 0), [Vector2(1.72, 0.35), Vector2(1.76, 0.4), Vector2(1.76, 0.6), Vector2(1.72, 0.65)], 16, YELLOW)
	for k in 8:
		var way := Vector3(g.random.randf_range(-1, 1), g.random.randf_range(-1, 1), g.random.randf_range(-1, 1)).normalized()
		depths.crystal(Vector3(0, -2.6, 0) - way * 0.2, way, g.random.randf_range(0.7, 1.25), 0.3, color)
	g.add_lamp(Vector3(0, -2.6, 0), color, 60.0, 14.0)
	g.add_lamp(Vector3(0, -1.0, 0), Color(0.85, 0.95, 1.0), 34.0, 12.0)
	g.pop()
	g.pop()


## Riesige Gesteinspresse: verchromte Säulen, gelbe Bänder, dazwischen ein glühender Brocken.
func rock_press(position: Vector3, yaw: float, height := 20.0) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.5, 0), Vector3(11.5, 1.0, 7.0), 0.2, true, DARK * 0.6)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.cylinder(Surface.ARMOR, Vector3(x * 4.3, 1.0, z * 1.9), 0.85, 0.85, height - 1.0, 16, true, Color(1.05, 1.1, 1.2))
			for y: float in [1.0, height * 0.42, height * 0.72]:
				g.cylinder(Surface.ARMOR, Vector3(x * 4.3, y, z * 1.9), 1.15, 1.15, 1.3, 16, false, YELLOW * 0.9)
		kit.light_strip(Vector3(x * 4.3, 2.6, 3.1), Vector3(x * 4.3, 3.8, 3.1), Vector3.BACK, AMBER, 12.0, 0.3, 14.0)
	g.box(Surface.ARMOR, Vector3(0, height * 0.78, 0), Vector3(11.0, 2.2, 6.0), 0.3, false, DARK * 0.7)
	g.box(Surface.PAINT, Vector3(0, height * 0.78, 3.02), Vector3(6.0, 0.7, 0.02), 0.0, false, LevelKit.HAZARD)
	g.cylinder(Surface.ARMOR, Vector3(0, height * 0.42 + 1.6, 0), 2.0, 2.0, height * 0.36, 22, true, Color(1.2, 1.2, 1.25))
	mantle.lathe(Surface.ARMOR, Vector3(0, height * 0.42 - 0.6, 0), [Vector2(0.01, 0), Vector2(2.4, 0.0), Vector2(2.8, 0.5), Vector2(2.8, 2.0), Vector2(2.0, 2.4)], 24, DARK * 0.9)
	mantle.lathe(Surface.STEEL, Vector3(0, height * 0.42 + 0.6, 0), [Vector2(2.82, 0), Vector2(2.9, 0.1), Vector2(2.9, 0.6), Vector2(2.82, 0.7)], 24, YELLOW)
	g.cylinder(Surface.ARMOR, Vector3(0, 1.0, 0), 2.9, 2.6, 1.8, 24, true, DARK * 0.8)
	var rock_height := height * 0.42 - 3.4
	g.rock(Vector3(0, 2.8 + rock_height * 0.5, 0), Vector3(4.4, rock_height * 1.35, 4.2), 18 + roundi(position.x), true, Color(1.0, 0.8, 0.62), Surface.MAGMA, 2)
	mantle.torus(Surface.GLOW, Vector3(0, 2.86, 0), 1.9, 0.12, Color(LevelMantle.LAVA, 1.0), 20)
	g.add_lamp(Vector3(0, 4.0, 3.2), LevelMantle.LAVA, 120.0, 20.0)
	g.add_lamp(Vector3(0, 4.0, -3.2), LevelMantle.LAVA, 120.0, 20.0)
	g.pop()


## Verglaste Untersuchungskammer über [param floors] Etagen, vorn ist +Z.
func glass_lab(position: Vector3, yaw: float, size := Vector3(10, 4.4, 6), floors := 2, lamp := Color(0.75, 0.9, 1.0)) -> void:
	g.push(position, yaw)
	for level in floors:
		g.push(Vector3(0, level * (size.y + 0.8), -level * 0.8))
		var h := size * 0.5
		g.box(Surface.ARMOR, Vector3(0, -0.3, 0), Vector3(size.x + 0.8, 0.6, size.z + 0.8), 0.1, true, DARK * 0.6)
		g.box(Surface.ARMOR, Vector3(0, size.y + 0.2, 0), Vector3(size.x + 0.8, 0.5, size.z + 0.8), 0.1, true, DARK * 0.6)
		g.box(Surface.ARMOR, Vector3(0, h.y, -h.z), Vector3(size.x, size.y, 0.3), 0.04, true, DARK * 0.9)
		for x: float in [-1.0, 0.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x * h.x, h.y, h.z), Vector3(0.24, size.y, 0.24), 0.03, true, DARK * 0.5)
			if x != 0.0:
				g.box(Surface.STEEL, Vector3(x * h.x, h.y, -h.z), Vector3(0.24, size.y, 0.24), 0.03, true, DARK * 0.5)
		var glass := Color(0.35, 0.5, 0.58, 0.14)
		g.quad(Surface.PANE, Vector3(-h.x, 0, h.z), Vector3(h.x, 0, h.z), Vector3(h.x, size.y, h.z), Vector3(-h.x, size.y, h.z), glass, 9.0)
		g.quad(Surface.PANE, Vector3(h.x, 0, h.z), Vector3(h.x, 0, -h.z), Vector3(h.x, size.y, -h.z), Vector3(h.x, size.y, h.z), glass, 9.0)
		g.quad(Surface.PANE, Vector3(-h.x, 0, -h.z), Vector3(-h.x, 0, h.z), Vector3(-h.x, size.y, h.z), Vector3(-h.x, size.y, -h.z), glass, 9.0)
		g.add_box_solid(Vector3(0, h.y, 0), size)
		for k in 3:
			var x := (k - 1) * size.x * 0.3
			kit.light_strip(Vector3(x - 1.0, size.y - 0.1, 0), Vector3(x + 1.0, size.y - 0.1, 0), Vector3.DOWN, lamp, 60.0, 0.4, 18.0)
			g.box(Surface.STEEL, Vector3(x, 0.45, -h.z + 1.0), Vector3(size.x * 0.26, 0.9, 1.0), 0.04, false, LIGHT * 0.8)
			g.cylinder(Surface.PANE, Vector3(x - 0.5, 0.9, -h.z + 1.0), 0.28, 0.28, 0.9, 10, false, Color(0.3, 0.5, 0.5, 0.25))
			g.box(Surface.GLOW, Vector3(x + 0.5, 1.3, -h.z + 0.9), Vector3(0.9, 0.55, 0.05), 0.0, false, Color(TEAL * 0.6, 1.0))
		g.pop()
	g.pop()


# --- Kühlanlage --------------------------------------------------------------

## Eiszapfen an der Unterkante von [param a] nach [param b].
func icicles(a: Vector3, b: Vector3, count: int, length := 1.4) -> void:
	for k in count:
		var p := a.lerp(b, (k + g.random.randf()) / count)
		var size := length * g.random.randf_range(0.3, 1.0)
		var r := size * 0.09 + 0.03
		g.push(p, g.random.randf() * TAU, PI)
		g.cylinder(Surface.CRYSTAL, Vector3(0, -0.05, 0), r, 0.005, size, 5, false, Color(ICE.lerp(Color.WHITE, 0.4) * 0.8, 1.0))
		g.pop()


## Dickes Kühlrohr mit Reif, Schneehaube und Eiszapfen.
func frozen_pipe(points: PackedVector3Array, radius := 1.6, snow := true) -> void:
	var curve := Curve3D.new()
	for k in points.size():
		var before := points[k] - points[maxi(k - 1, 0)]
		var after := points[mini(k + 1, points.size() - 1)] - points[k]
		var tangent := (before.normalized() + after.normalized()).normalized() * minf(maxf(before.length(), after.length()) * 0.3, radius * 2.2)
		curve.add_point(points[k], -tangent, tangent)
	var length := curve.get_baked_length()
	var count := maxi(2, roundi(length / 1.8))
	var line := PackedVector3Array()
	for k in count + 1:
		line.append(curve.sample_baked(length * k / count))
	g.tube(Surface.ARMOR, line, radius, 16, Color(0.72, 0.84, 1.0))
	for k in count:
		var a := line[k]
		var b := line[k + 1]
		var along := (b - a).normalized()
		if k % 4 == 1:
			for shift: float in [-0.5, 0.5]:
				var p := a.lerp(b, 0.5) + along * shift
				g.tube(Surface.STEEL, [p - along * 0.16, p + along * 0.16], radius * 1.13, 16, DARK * 0.8)
		if snow and absf(along.y) < 0.4:
			var side := along.cross(Vector3.UP).normalized()
			_drift(a, b, side, radius)
			if k % 2 == 0:
				icicles(a - Vector3.UP * radius * 0.94, b - Vector3.UP * radius * 0.94, 3, radius * 1.1)


## Schneehaube auf einem Rohrabschnitt.
func _drift(a: Vector3, b: Vector3, side: Vector3, radius: float) -> void:
	const STEPS := 5
	for k in STEPS:
		var p: Array[Vector3] = []
		var n: Array[Vector3] = []
		for corner: Vector2 in [Vector2(k, 0), Vector2(k, 1), Vector2(k + 1, 1), Vector2(k + 1, 0)]:
			var angle := lerpf(0.42, PI - 0.42, corner.x / STEPS)
			var way := side * cos(angle) + Vector3.UP * sin(angle)
			var spot := a.lerp(b, corner.y)
			var thick := 0.02 + 0.16 * radius * pow(sin(angle), 2.0) * (1.0 + 0.4 * sin(spot.x * 1.7 + spot.z * 1.3))
			p.append(spot + way * (radius + thick))
			n.append(way)
		if (p[1] - p[0]).cross(p[3] - p[0]).dot(n[0]) < 0.0:
			p = [p[3], p[2], p[1], p[0]]
			n = [n[3], n[2], n[1], n[0]]
		g.quad_smooth(Surface.CONCRETE, p, n, 1, 1, SNOW)


## Flacher Schneehaufen.
func snow_heap(center: Vector3, size: Vector3) -> void:
	g.push(center, g.random.randf() * TAU)
	g.rock(Vector3(0, -size.y * 0.12, 0), size, roundi(center.x * 7.0 + center.z), false, SNOW, Surface.CONCRETE, 2)
	g.pop()


## Kalte Mastleuchte mit Schneekappe.
func ice_lantern(position: Vector3) -> void:
	g.push(position)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 0.2, 0.17, 1.25, 10, true, DARK * 0.5)
	g.cylinder(Surface.GLOW, Vector3(0, 1.25, 0), 0.17, 0.17, 0.42, 10, false, Color(0.75, 0.9, 1.0, 1.0))
	g.cylinder(Surface.ARMOR, Vector3(0, 1.67, 0), 0.24, 0.2, 0.1, 10, false, DARK * 0.5)
	mantle.cap(Surface.CONCRETE, Vector3(0, 1.77, 0), 0.23, 0.12, SNOW, 10)
	g.add_lamp(Vector3(0, 1.8, 0), Color(0.62, 0.82, 1.0), 26.0, 12.0)
	g.pop()


## Wandlüfter mit großen Schaufeln, blickt nach +Z.
func fan(position: Vector3, yaw: float, radius := 3.0) -> void:
	g.push(position, yaw, PI * 0.5)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius, -0.4), Vector2(radius * 1.16, -0.2), Vector2(radius * 1.16, 0.7), Vector2(radius, 0.8), Vector2(radius * 0.96, -0.3), Vector2(0.01, -0.35)], 24, DARK * 0.6)
	for k in 8:
		g.push(Vector3(0, 0.2, 0), TAU * k / 8.0, 0.0, 0.0)
		g.push(Vector3(radius * 0.55, 0, 0), 0.0, 0.5)
		g.box(Surface.STEEL, Vector3.ZERO, Vector3(radius * 0.76, 0.06, radius * 0.36), 0.02, false, Color(0.85, 0.95, 1.1))
		g.pop()
		g.pop()
	g.cylinder(Surface.ARMOR, Vector3(0, 0.0, 0), radius * 0.22, radius * 0.18, 0.7, 14, false, DARK)
	g.add_lamp(Vector3(0, 3.0, 0), ICE, 70.0, 16.0)
	g.pop()


## Stehender Kühlmitteltank mit leuchtendem Schauglas.
func coolant_tank(base: Vector3, yaw: float, radius: float, height: float, solid := true) -> void:
	g.push(base, yaw)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.12, 0), Vector2(radius * 1.12, 1.0), Vector2(radius, 1.4), Vector2(radius, height - radius * 0.5), Vector2(radius * 0.8, height - radius * 0.16), Vector2(radius * 0.4, height), Vector2(0.01, height)], 28, Color(0.75, 0.85, 1.0))
	mantle.lathe(Surface.CONCRETE, Vector3.ZERO, [Vector2(radius * 0.86, height - radius * 0.2), Vector2(radius * 0.8, height), Vector2(radius * 0.4, height + 0.34), Vector2(0.01, height + 0.4)], 24, SNOW)
	for y: float in [0.25, 0.5, 0.78]:
		mantle.lathe(Surface.STEEL, Vector3(0, height * y, 0), [Vector2(radius, -0.4), Vector2(radius * 1.06, -0.3), Vector2(radius * 1.06, 0.3), Vector2(radius, 0.4)], 28, DARK * 0.7)
		for k in 6:
			var a := PI * (k + 0.5) / 6.0
			icicles(LevelGeometry.polar(radius * 1.05, a - 0.2, height * y - 0.3), LevelGeometry.polar(radius * 1.05, a + 0.2, height * y - 0.3), 3, 1.0)
	for k in 5:
		var a := PI * 0.5 + (k - 2) * 0.34
		g.push(LevelGeometry.polar(radius * 0.99, a), PI * 0.5 - a)
		g.quad(Surface.GLOW, Vector3(-radius * 0.11, height * 0.29, 0.1), Vector3(radius * 0.11, height * 0.29, 0.1), Vector3(radius * 0.11, height * 0.46, 0.1), Vector3(-radius * 0.11, height * 0.46, 0.1), Color(ICE * 0.55, 1.0), 9.0)
		g.box(Surface.STEEL, Vector3(radius * 0.17, height * 0.375, 0.14), Vector3(0.2, height * 0.2, 0.3), 0.03, false, DARK * 0.6)
		g.pop()
	if solid:
		g.add_convex_solid(_drum(radius, height))
	g.add_lamp(Vector3(0, height * 0.38, radius + 1.6), ICE, 130.0, 20.0)
	g.pop()


# --- Mantelpforte ------------------------------------------------------------

## Rundes, senkrecht gespaltenes Panzertor. Blickt nach +Z, hinter dem Spalt [param gap] liegt der Erdmantel.
func split_gate(position: Vector3, yaw: float, radius: float, gap := 9.0, lamp := LevelMantle.LAVA) -> void:
	g.push(position, yaw)
	var hub := radius * 0.80
	for item: Array in [[1.02, 0.09, 2.0, 5.0, DARK * 0.8], [1.13, 0.13, 3.0, 7.0, LIGHT * 0.62], [1.28, 0.09, 1.4, 5.0, DARK * 0.6]]:
		works.frame(LevelIndustry.arch(radius * item[0], hub, 30), radius * item[1], item[2], item[3], item[4], Surface.ARMOR)
	for k in 11:
		var angle := lerpf(-0.5, PI + 0.5, k / 10.0)
		var way := Vector3(cos(angle), sin(angle), 0)
		var along := Vector3(-sin(angle), cos(angle), 0)
		var middle := way * radius * 1.2 + Vector3(0, hub, 3.04)
		kit.light_strip(middle - along * radius * 0.07, middle + along * radius * 0.07, Vector3.BACK, lamp, 46.0, radius * 0.035, 30.0)
	# Torhälften aus gestaffelten Ringen, die Kante greift ineinander
	for side: float in [-1.0, 1.0]:
		g.push(Vector3(side * gap * 0.5, hub, 0), 0.0, PI * 0.5)
		var low := -PI * 0.5 if side > 0.0 else PI * 0.5
		for item: Array in [[0.0, 0.42, -1.6, 0.9, LIGHT * 0.5], [0.42, 0.72, -1.6, 0.4, LIGHT * 0.6], [0.72, 1.0, -1.6, 1.2, LIGHT * 0.45]]:
			g.ring(Surface.ARMOR, radius * item[0], radius * item[1], item[2], item[3], low, low + PI, 14, false, item[4])
		for k in 7:
			var a := low + PI * (k + 0.5) / 7.0
			g.push(LevelGeometry.polar(radius * 0.72, a, 1.2), -a)
			g.box(Surface.ARMOR, Vector3.ZERO, Vector3(radius * 0.5, 0.7, radius * 0.035), 0.08, false, DARK * 0.6)
			g.pop()
		g.pop()
		g.add_box_solid(Vector3(side * (gap + radius) * 0.5, hub, 0), Vector3(radius, radius * 2.0, 2.6))
		# Führungssäule neben dem Spalt und Zähne
		g.box(Surface.ARMOR, Vector3(side * (gap * 0.5 + 0.9), hub, 0.6), Vector3(1.8, radius * 2.04, 3.6), 0.2, false, DARK * 0.6)
		for k in 5:
			var y := hub + radius * (-0.8 + 0.4 * k + 0.1 * side)
			g.box(Surface.ARMOR, Vector3(side * (gap * 0.5 - 0.7), y, 0.3), Vector3(1.8, radius * 0.18, 2.6), 0.2, false, LIGHT * 0.5)
		for k in 3:
			var y := hub + radius * (0.42 - 0.42 * k)
			var reach := sqrt(1.0 - pow(0.42 - 0.42 * k, 2.0)) * radius
			g.box(Surface.ARMOR, Vector3(side * reach * 1.02, y, 2.6), Vector3(radius * 0.42, radius * 0.12, 2.6), 0.3, false, LIGHT * 0.75)
			kit.light_strip(Vector3(side * reach * 0.9, y - radius * 0.066, 3.7), Vector3(side * reach * 1.14, y - radius * 0.066, 3.7), Vector3(0, -1, 0.4), lamp, 30.0, 0.5, 24.0)
		for y: float in [-0.5, 0.3]:
			g.add_lamp(Vector3(side * radius * 0.6, hub + radius * y, 9.0), Color(1.0, 0.66, 0.45), 460.0, 40.0)
		_gate_pillar(Vector3(side * radius * 1.52, 0, 1.0), radius, lamp)
	g.box(Surface.ARMOR, Vector3(0, hub + radius * 1.12, 2.4), Vector3(radius * 0.26, radius * 0.5, 4.6), 0.4, false, LIGHT * 0.6)
	g.box(Surface.GLOW, Vector3(0, hub + radius * 0.84, 2.4), Vector3(radius * 0.2, 0.4, 3.2), 0.0, false, Color(lamp, 1.0))
	g.pop()


func _gate_pillar(foot: Vector3, radius: float, lamp: Color) -> void:
	g.push(foot)
	var height := radius * 2.3
	g.cylinder(Surface.ARMOR, Vector3(0, -radius * 0.6, 0), radius * 0.26, radius * 0.21, height + radius * 0.6, 12, true, DARK * 0.7)
	for y: float in [0.0, 0.45, 0.86]:
		g.cylinder(Surface.ARMOR, Vector3(0, height * y, 0), radius * 0.29, radius * 0.29, height * 0.08, 12, false, LIGHT * 0.55)
	for k in 3:
		var a := PI * 0.5 + (k - 1) * 0.8
		g.push(LevelGeometry.polar(radius * 0.25, a, height * 0.66), PI * 0.5 - a)
		kit.light_strip(Vector3(0, -height * 0.07, 0), Vector3(0, height * 0.07, 0), Vector3.BACK, lamp, 60.0, radius * 0.08, 34.0)
		g.pop()
	g.pop()

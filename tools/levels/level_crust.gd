class_name LevelCrust
extends RefCounted
## Baukasten für die Anlagen in der Erdkruste (Level 5 bis 10): Güterwagen, Betonbrücken,
## Container, Serverschränke, Sendemasten, Panzerzug und Schleusentore.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const YELLOW := LevelKit.YELLOW
const AMBER := LevelKit.AMBER
const RED := LevelKit.RED
const HAZARD := LevelKit.HAZARD
const BLUE := Color(0.22, 0.55, 1.0)
const RED_PAINT := Color(0.78, 0.27, 0.19)
const BLUE_PAINT := Color(0.38, 0.52, 0.64)
const GREY_PAINT := Color(0.66, 0.67, 0.68)
const BRONZE := Color(0.95, 0.72, 0.42)
## Höhe eines Güterwagens samt Fahrgestell.
const FREIGHT_HEIGHT := 3.5

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry) -> void:
	g = geometry
	kit = level_kit
	works = industry


# --- Bahn --------------------------------------------------------------------

## Geschlossener Güterwagen, Länge in Fahrtrichtung Z. Steht auf [param position].
func freight(position: Vector3, yaw := 0.0, length := 9.0, color := RED_PAINT, roll := 0.0, pitch := 0.0) -> void:
	g.push(position, yaw, pitch, roll)
	var top := FREIGHT_HEIGHT
	g.box(Surface.STEEL, Vector3(0, 0.95, 0), Vector3(2.7, 0.34, length), 0.05, false, DARK * 0.8)
	g.box(Surface.STEEL, Vector3(0, 2.25, 0), Vector3(2.9, 2.3, length - 0.16), 0.08, false, color)
	g.box(Surface.STEEL, Vector3(0, top - 0.09, 0), Vector3(3.1, 0.18, length), 0.04, false, color * 0.75)
	g.add_box_solid(Vector3(0, top * 0.5, 0), Vector3(3.1, top, length))
	var ribs := roundi(length / 1.25)
	for k in ribs + 1:
		var z := (float(k) / ribs - 0.5) * (length - 0.3)
		for side: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(side * 1.5, 2.25, z), Vector3(0.14, 2.36, 0.16), 0.02, false, color * 1.15)
	for side: float in [-1.0, 1.0]:
		for y: float in [1.16, 3.3]:
			g.box(Surface.STEEL, Vector3(side * 1.5, y, 0), Vector3(0.18, 0.16, length), 0.03, false, color * 0.8)
		g.box(Surface.STEEL, Vector3(side * 1.49, 2.2, 0), Vector3(0.12, 1.9, 1.5), 0.03, false, color * 0.68)
		for end: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(side * 0.85, 1.0, end * (length * 0.5 + 0.22)), Vector3(0.34, 0.34, 0.44), 0.08, false, DARK)
	for end: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(0, 0.66, end * length * 0.32), Vector3(1.9, 0.34, 2.2), 0.05, false, DARK * 0.7)
		for z: float in [-0.7, 0.7]:
			for x: float in [-0.82, 0.82]:
				works._wheel(Vector3(x, 0.44, end * length * 0.32 + z), 0.44, 0.16)
	g.pop()


## Doppelgleis samt Schotterbett zwischen zwei Punkten.
func railbed(from: Vector3, to: Vector3, width := 4.6) -> void:
	var middle := (from + to) * 0.5
	g.push(middle, LevelIndustry.yaw_to(from, to))
	g.box(Surface.ASPHALT, Vector3(0, 0.03, 0), Vector3(width, 0.06, from.distance_to(to)), 0.0, false, Color(0.62, 0.6, 0.58))
	g.pop()
	var points := PackedVector3Array()
	var count := maxi(2, roundi(from.distance_to(to) / 6.0))
	for k in count + 1:
		points.append(from.lerp(to, float(k) / count) + Vector3.UP * 0.1)
	works.track(points, 1.7)


## Fahrbahn aus Beton auf Pfeilern. [param torn_start] und [param torn_end]: abgerissenes
## Ende mit Bewehrung.
func concrete_deck(from: Vector3, to: Vector3, width := 5.0, bottom := -20.0, torn_start := false,
		torn_end := false, solid := true) -> void:
	var length := from.distance_to(to)
	g.push(from, LevelIndustry.yaw_to(from, to))
	g.box(Surface.CONCRETE, Vector3(0, -0.45, -length * 0.5), Vector3(width, 0.9, length), 0.08, solid)
	g.box(Surface.CONCRETE, Vector3(0, -1.35, -length * 0.5), Vector3(width * 0.5, 0.9, length - 0.8), 0.08, false, DARK * 1.3)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(side * (width * 0.5 - 0.18), 0.2, -length * 0.5), Vector3(0.36, 0.4, length), 0.06, solid)
		if length > 3.0:
			kit.railing([Vector3(side * (width * 0.5 - 0.18), 0.4, -0.4), Vector3(side * (width * 0.5 - 0.18), 0.4, 0.4 - length)])
	kit.paint_line([Vector3(-width * 0.5 + 0.7, 0, -0.3), Vector3(-width * 0.5 + 0.7, 0, 0.3 - length)], 0.16)
	for part: Array in [[torn_start, 0.0, 1.0], [torn_end, -length, -1.0]]:
		if part[0]:
			_torn_edge(part[1], part[2], width)
	var piers := maxi(1, roundi(length / 16.0))
	for k in piers:
		var z := -length * (k + 0.5) / piers
		var height: float = from.y - 1.8 - bottom
		if height > 1.5:
			kit.pier(Vector3(0, -1.8 - height, z), 0.0, height, Vector2(2.6, 2.0), Vector2(width * 0.95, 2.2), false)
	g.pop()


## Abgerissene Kante quer zu Z: Brocken und verbogene Eisen.
func _torn_edge(z: float, way: float, width: float) -> void:
	for k in 7:
		var x := (k / 6.0 - 0.5) * (width - 0.5)
		var bend := g.random.randf_range(-0.5, 0.2)
		g.tube(Surface.STEEL, [Vector3(x, -0.3, z - way * 0.3), Vector3(x, -0.35, z + way * 0.35), Vector3(x + g.random.randf_range(-0.2, 0.2), -0.4 + bend, z + way * g.random.randf_range(0.6, 0.95))], 0.035, 5, LevelIndustry.RUST * 0.7)
	for k in 5:
		var x := g.random.randf_range(-0.45, 0.45) * width
		g.rock(Vector3(x, -0.65, z + way * 0.12), Vector3(1.1, 0.7, 0.6), 60 + k, false, Color.WHITE, Surface.CONCRETE)


## Hoher Brückenrest als Kulisse: Fahrbahn auf schlanken Pfeilern mit Bögen dazwischen.
func ruin_bridge(from: Vector3, to: Vector3, height: float, spans := 3, torn := true) -> void:
	var length := from.distance_to(to)
	g.push(from, LevelIndustry.yaw_to(from, to))
	g.box(Surface.CONCRETE, Vector3(0, height, -length * 0.5), Vector3(4.6, 1.2, length), 0.1, false)
	for side: float in [-1.0, 1.0]:
		kit.railing([Vector3(side * 2.1, height + 0.6, -0.5), Vector3(side * 2.1, height + 0.6, 0.5 - length)], DARK)
	var step := length / spans
	for k in spans + 1:
		var z := clampf(-step * k, -length + 1.4, -1.4)
		g.box(Surface.CONCRETE, Vector3(0, height * 0.5 - 0.3, z), Vector3(3.2, height - 0.4, 2.4), 0.12, true)
		g.box(Surface.CONCRETE, Vector3(0, height - 1.3, z), Vector3(4.2, 1.4, 4.0), 0.15, false)
		if k < spans:
			for end: float in [0.0, 1.0]:
				var foot := Vector3(0, height * 0.72, -step * (k + end) + (-1.2 if end == 0.0 else 1.2))
				var tip := Vector3(0, height - 0.9, -step * (k + 0.5) + (step * 0.16 if end == 0.0 else -step * 0.16))
				works.beam(foot, tip, 0.9, Color.WHITE, false, Surface.CONCRETE)
	if torn:
		g.push(Vector3(0, height, 0))
		_torn_edge(-length, -1.0, 4.4)
		_torn_edge(0.0, 1.0, 4.4)
		g.pop()
		for k in 5:
			var x := g.random.randf_range(-2.0, 2.0)
			g.tube(Surface.STEEL, [Vector3(x, height - 0.4, -length), Vector3(x + 0.3, height - 2.5, -length - 0.9), Vector3(x + 0.1, height - g.random.randf_range(4.0, 7.5), -length - 0.7)], 0.07, 5, DARK * 0.6)
	g.pop()


# --- Depot und Station -------------------------------------------------------

## Frachtcontainer, steht auf [param position].
func container(position: Vector3, yaw := 0.0, color := RED_PAINT, size := Vector3(2.6, 2.6, 6.2), solid := true, is_near := true) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, size.y * 0.5, 0), size - Vector3(0.36, 0.1, 0.12), 0.0, false, color)
	var ribs := roundi(size.z / (0.62 if is_near else 1.1))
	for side: float in [-1.0, 1.0]:
		_corrugate(side * (size.x * 0.5 - 0.03), size, ribs, color)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x * (size.x * 0.5 - 0.08), size.y * 0.5, z * (size.z * 0.5 - 0.08)), Vector3(0.2, size.y, 0.2), 0.0, false, color * 0.7)
		for y: float in [0.09, size.y - 0.09]:
			g.box(Surface.STEEL, Vector3(x * (size.x * 0.5 - 0.06), y, 0), Vector3(0.18, 0.18, size.z), 0.0, false, color * 0.7)
	if is_near:
		for end: float in [-1.0, 1.0]:
			for x: float in [-0.5, -0.2, 0.2, 0.5]:
				g.tube(Surface.STEEL, [Vector3(x * size.x * 0.6, 0.3, end * size.z * 0.5), Vector3(x * size.x * 0.6, size.y - 0.3, end * size.z * 0.5)], 0.035, 5, LIGHT * 0.6)
	if solid:
		g.add_box_solid(Vector3(0, size.y * 0.5, 0), size)
	g.pop()


## Gefaltetes Wellblech einer Seitenwand: ein durchgehendes Profil statt einzelner Rippen.
func _corrugate(x: float, size: Vector3, ribs: int, color: Color) -> void:
	var side := signf(x)
	var low := 0.15
	var high := size.y - 0.15
	var from := size.z * 0.5 - 0.15
	var step := (size.z - 0.3) / ribs
	for k in ribs:
		var last := Vector2(x, from - k * step)
		for part: Vector2 in [Vector2(0.0, 0.42), Vector2(-0.09, 0.54), Vector2(-0.09, 0.88), Vector2(0.0, 1.0)]:
			var next := Vector2(x + side * part.x, from - (k + part.y) * step)
			var a := last if side > 0.0 else next
			var b := next if side > 0.0 else last
			g.quad(Surface.STEEL, Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, high, b.y), Vector3(a.x, high, a.y),
					color * (1.1 if part.x == 0.0 and part.y < 0.5 else 0.94))
			last = next


## Gestapelte Container in zufälligen Farben.
func container_stack(position: Vector3, yaw := 0.0, levels := 2, is_near := true) -> void:
	var colors: Array[Color] = [RED_PAINT, BLUE_PAINT, GREY_PAINT, Color(0.55, 0.42, 0.16)]
	for k in levels:
		container(position + Vector3.UP * 2.62 * k, yaw + g.random.randf_range(-0.05, 0.05), colors[g.random.randi() % colors.size()], Vector3(2.6, 2.6, 6.2), true, is_near)


## Rollenbahn zwischen zwei Punkten, begehbar. Oberkante liegt auf den Punkten.
func roller_belt(from: Vector3, to: Vector3, width := 3.0, bottom := 0.0) -> void:
	var length := from.distance_to(to)
	g.push(from, LevelIndustry.yaw_to(from, to))
	g.box(Surface.STEEL, Vector3(0, -0.34, -length * 0.5), Vector3(width, 0.28, length), 0.04, false, DARK * 0.55)
	g.add_box_solid(Vector3(0, -0.25, -length * 0.5), Vector3(width + 0.4, 0.5, length))
	for k in roundi(length / 0.42):
		var z := -0.21 - k * 0.42
		g.push(Vector3(-width * 0.5 + 0.1, -0.12, z), 0.0, 0.0, -PI * 0.5)
		g.cylinder(Surface.STEEL, Vector3.ZERO, 0.115, 0.115, width - 0.2, 8, false, LIGHT * 0.55)
		g.pop()
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(side * (width * 0.5 + 0.1), -0.16, -length * 0.5), Vector3(0.24, 0.5, length), 0.04, false, YELLOW * 0.8)
		for k in roundi(length / 5.0):
			var z := -2.5 - k * 5.0
			kit.light_strip(Vector3(side * (width * 0.5 + 0.24), -0.16, z - 0.5), Vector3(side * (width * 0.5 + 0.24), -0.16, z + 0.5), Vector3(side, 0, 0), AMBER, 7.0, 0.16, 9.0)
	for k in roundi(length / 4.0) + 1:
		var z := -length * float(k) / roundi(length / 4.0)
		var height: float = lerpf(from.y, to.y, float(k) / roundi(length / 4.0)) - bottom
		if height > 0.7:
			for side: float in [-1.0, 1.0]:
				g.box(Surface.STEEL, Vector3(side * width * 0.42, -0.3 - height * 0.5, clampf(z, 0.2 - length, -0.2)), Vector3(0.24, height, 0.3), 0.04, false, DARK)
	g.pop()


## Reihe von Serverschränken, vorn ist +Z.
func servers(position: Vector3, yaw: float, count := 3, color := BLUE, broken := false) -> void:
	g.push(position, yaw)
	for k in count:
		var x := (k - (count - 1) * 0.5) * 1.5
		g.box(Surface.ARMOR, Vector3(x, 1.5, 0), Vector3(1.42, 3.0, 1.2), 0.06, true, DARK * 0.55)
		g.box(Surface.STEEL, Vector3(x, 1.5, 0.58), Vector3(1.16, 2.7, 0.06), 0.02, false, DARK * 0.3)
		if broken and k % 2 == 1:
			continue
		for row in 9:
			for column in 4:
				if g.random.randf() < 0.3:
					continue
				var p := Vector3(x - 0.42 + column * 0.28, 0.42 + row * 0.28, 0.625)
				var w := g.random.randf_range(0.05, 0.11)
				g.quad(Surface.GLOW, p + Vector3(-w, -0.045, 0), p + Vector3(w, -0.045, 0), p + Vector3(w, 0.045, 0), p + Vector3(-w, 0.045, 0), Color(color, g.random.randf_range(0.5, 1.0)), 4.0)
		g.add_lamp(Vector3(x, 1.6, 1.3), color, 13.0, 8.0, Vector3.BACK)
	g.pop()


## Bündel dicker Kabel, das über den Boden läuft.
func cable_bundle(points: PackedVector3Array, colors: Array[Color] = [DARK * 0.4, Color(0.55, 0.1, 0.08), Color(0.12, 0.25, 0.5)]) -> void:
	for k in 5:
		var shifted := PackedVector3Array()
		for p in points:
			shifted.append(p + Vector3((k - 2) * 0.17 + g.random.randf_range(-0.08, 0.08), 0.08, (k - 2) * 0.1))
		g.tube(Surface.STEEL, shifted, 0.075, 6, colors[k % colors.size()])


## Schlanker Sendemast mit gestapelten Leuchtringen.
func signal_mast(position: Vector3, height: float, color := BLUE, solid := false) -> void:
	g.push(position)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, height * 0.13, height * 0.1, height * 0.12, 12, solid, DARK * 0.8)
	g.cylinder(Surface.ARMOR, Vector3(0, height * 0.12, 0), height * 0.06, height * 0.045, height * 0.42, 10, solid, DARK * 0.7)
	for k in 4:
		var a := TAU * k / 4.0
		works.beam(LevelGeometry.polar(height * 0.12, a), LevelGeometry.polar(height * 0.045, a, height * 0.55), 0.2, DARK * 0.8)
		g.tube(Surface.STEEL, [LevelGeometry.polar(height * 0.09, a, height * 0.4), LevelGeometry.polar(height * 0.09, a, height * 0.62)], 0.05, 5, DARK)
	for k in 7:
		var y := height * (0.54 + k * 0.055)
		g.cylinder(Surface.GLOW, Vector3(0, y, 0), height * 0.02, height * 0.02, height * 0.034, 10, false, Color(color, 1.0))
		g.cylinder(Surface.STEEL, Vector3(0, y + height * 0.034, 0), height * 0.03, height * 0.03, height * 0.018, 10, false, DARK)
	g.tube(Surface.STEEL, [Vector3(0, height * 0.92, 0), Vector3(0, height, 0)], 0.05, 5, DARK)
	g.add_lamp(Vector3(0, height * 0.75, 0), color, 110.0, 26.0)
	g.pop()


## Große Parabolantenne auf einem Drehgestell, blickt nach +Z und schräg nach oben.
func great_dish(position: Vector3, yaw: float, radius: float, color := BLUE, pitch := -0.75) -> void:
	g.push(position, yaw)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius * 0.42, radius * 0.36, radius * 0.25, 20, true, DARK)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(side * radius * 0.3, radius * 0.55, 0), Vector3(radius * 0.14, radius * 0.8, radius * 0.4), 0.1, false, DARK * 1.2)
	g.push(Vector3(0, radius * 0.95, 0), 0.0, PI * 0.5 + pitch)
	var rows := 5
	var sides := 28
	for row in rows:
		for k in sides:
			var p: Array[Vector3] = []
			for corner: Vector2 in [Vector2(row, k), Vector2(row, k + 1), Vector2(row + 1, k + 1), Vector2(row + 1, k)]:
				var r := radius * corner.x / rows
				p.append(LevelGeometry.polar(r, TAU * corner.y / sides, 0.3 * r * r / radius + 0.2))
			g.quad(Surface.PLATES, p[0], p[1], p[2], p[3], Color(0.75, 0.85, 1.05), 4.0)
			g.quad(Surface.STEEL, p[3] - Vector3.UP * 0.12, p[2] - Vector3.UP * 0.12, p[1] - Vector3.UP * 0.12, p[0] - Vector3.UP * 0.12, DARK, 4.0)
	for k in 12:
		var a := TAU * k / 12.0
		g.tube(Surface.STEEL, [LevelGeometry.polar(radius * 0.1, a, 0.3), LevelGeometry.polar(radius * 0.55, a, 0.3 * 0.3025 * radius + 0.3), LevelGeometry.polar(radius, a, 0.3 * radius + 0.24)], 0.09, 5, DARK)
	for k in 3:
		g.tube(Surface.STEEL, [LevelGeometry.polar(radius * 0.8, TAU * k / 3.0, radius * 0.25), Vector3(0, radius * 0.82, 0)], 0.1, 6, LIGHT * 0.7)
	g.cylinder(Surface.ARMOR, Vector3(0, radius * 0.72, 0), 0.4, 0.55, 0.9, 10, false, DARK)
	g.cylinder(Surface.GLOW, Vector3(0, 0.24, 0), radius * 0.12, radius * 0.08, 0.3, 14, false, Color(color, 1.0))
	g.add_lamp(Vector3(0, radius * 0.4, 0), color, 26.0 * radius, radius * 3.0)
	g.pop()
	g.pop()


# --- Sicherheitsring ---------------------------------------------------------

## Rotes Warnlicht auf einem Wandarm, vorn ist +Z.
func alarm(position: Vector3, yaw := 0.0, color := RED) -> void:
	g.push(position, yaw)
	g.box(Surface.STEEL, Vector3(0, 0, 0.12), Vector3(0.34, 0.5, 0.24), 0.05, false, DARK * 0.6)
	g.box(Surface.GLOW, Vector3(0, 0.36, 0.2), Vector3(0.26, 0.24, 0.26), 0.05, false, Color(color, 1.0))
	g.add_lamp(Vector3(0, 0.4, 0.8), color, 30.0, 13.0)
	g.pop()


## Riesiges Rundtor mit Speichen und Nabe, vorn ist +Z. [param open] rollt die Scheibe
## zur Seite, 0 = verschlossen. Reine Kulisse, der Durchgang bleibt frei von Kollision.
func vault(position: Vector3, yaw: float, radius: float, open := 0.0, color := RED) -> void:
	g.push(position, yaw)
	var hub := radius * 0.86
	works.frame(LevelIndustry.arch(radius * 1.02, hub, 26), radius * 0.2, 1.6, 4.0, LIGHT * 0.8, Surface.ARMOR)
	works.frame(LevelIndustry.arch(radius * 1.24, hub, 26), radius * 0.12, 0.7, 2.6, DARK, Surface.ARMOR)
	for k in 10:
		var a := lerpf(-0.3, PI + 0.3, k / 9.0)
		var middle := Vector3(cos(a), sin(a), 0) * radius * 1.12 + Vector3(0, hub, 1.62)
		var along := Vector3(-sin(a), cos(a), 0) * radius * 0.09
		kit.light_strip(middle - along, middle + along, Vector3.BACK, color, 14.0, radius * 0.045, 18.0)
	g.push(Vector3(open * radius * 2.1, hub, -0.6), 0.0, 0.0, -open * 1.6)
	g.push(Vector3.ZERO, 0.0, PI * 0.5)
	g.ring(Surface.ARMOR, radius * 0.72, radius, -0.5, 0.5, 0, TAU, 40, false, LIGHT * 0.75)
	g.ring(Surface.ARMOR, radius * 0.42, radius * 0.74, -0.4, 0.2, 0, TAU, 36, false, DARK * 0.8)
	g.cylinder(Surface.ARMOR, Vector3(0, -0.4, 0), radius * 0.44, radius * 0.44, 0.9, 32, false, LIGHT * 0.7)
	g.cylinder(Surface.ARMOR, Vector3(0, 0.5, 0), radius * 0.26, radius * 0.2, 0.7, 24, false, LIGHT)
	g.cylinder(Surface.ARMOR, Vector3(0, 1.2, 0), radius * 0.11, radius * 0.09, 0.4, 16, false, DARK)
	for k in 6:
		var a := TAU * k / 6.0
		g.push(Vector3.ZERO, a)
		g.box(Surface.ARMOR, Vector3(radius * 0.58, 0.45, 0), Vector3(radius * 0.78, 0.5, radius * 0.13), 0.1, false, LIGHT)
		g.pop()
	g.pop()
	g.pop()
	g.add_lamp(Vector3(0, hub, 5.0), color, 90.0, 26.0)
	g.pop()


# --- Zug ---------------------------------------------------------------------

## Wagen des Tiefenexpress. Länge in Z, das Dach liegt auf [param position] und ist
## begehbar. [param engine]: Lokomotive mit schräger Front nach -Z.
func express_car(position: Vector3, length := 18.0, engine := false) -> void:
	var width := 5.4
	var depth := 4.4
	g.push(position)
	g.box(Surface.PLATES, Vector3(0, -0.15, 0), Vector3(width - 0.9, 0.3, length), 0.04, true)
	for side: float in [-1.0, 1.0]:
		# Schräge Dachkante, senkrechte Wand, Schürze
		g.hexahedron(Surface.ARMOR, [Vector3(side * (width * 0.5 - 0.5), -1.2, length * 0.5), Vector3(side * width * 0.5, -1.2, length * 0.5), Vector3(side * width * 0.5, -1.2, -length * 0.5), Vector3(side * (width * 0.5 - 0.5), -1.2, -length * 0.5),
				Vector3(side * (width * 0.5 - 0.9), 0.02, length * 0.5), Vector3(side * (width * 0.5 - 0.35), 0.02, length * 0.5), Vector3(side * (width * 0.5 - 0.35), 0.02, -length * 0.5), Vector3(side * (width * 0.5 - 0.9), 0.02, -length * 0.5)] if side > 0 else
				[Vector3(-width * 0.5, -1.2, length * 0.5), Vector3(-width * 0.5 + 0.5, -1.2, length * 0.5), Vector3(-width * 0.5 + 0.5, -1.2, -length * 0.5), Vector3(-width * 0.5, -1.2, -length * 0.5),
				Vector3(-width * 0.5 + 0.35, 0.02, length * 0.5), Vector3(-width * 0.5 + 0.9, 0.02, length * 0.5), Vector3(-width * 0.5 + 0.9, 0.02, -length * 0.5), Vector3(-width * 0.5 + 0.35, 0.02, -length * 0.5)], true, DARK * 0.8)
		g.box(Surface.ARMOR, Vector3(side * (width * 0.5 - 0.2), -2.6, 0), Vector3(0.4, 2.8, length), 0.06, true, DARK * 0.75)
		g.box(Surface.ARMOR, Vector3(side * (width * 0.5 + 0.03), -3.35, 0), Vector3(0.1, 0.55, length - 0.6), 0.03, false, YELLOW)
		var windows := maxi(2, roundi(length / 4.5))
		for k in windows:
			var z := ((k + 0.5) / windows - 0.5) * (length - 1.4)
			var x := side * (width * 0.5 + 0.02)
			g.box(Surface.STEEL, Vector3(x, -2.1, z), Vector3(0.12, 1.35, 2.7), 0.05, false, DARK * 0.45)
			g.box(Surface.GLOW, Vector3(x + side * 0.05, -2.1, z), Vector3(0.06, 1.0, 2.3), 0.0, false, Color(1.0, 0.62, 0.22, 0.55))
			g.add_lamp(Vector3(x + side * 0.9, -2.0, z), AMBER, 20.0, 9.0)
			g.box(Surface.ARMOR, Vector3(x, -2.6, z + (length - 1.4) / windows * 0.5), Vector3(0.24, 2.7, 0.3), 0.05, false, DARK)
		kit.light_strip(Vector3(side * (width * 0.5 - 0.62), 0.03, -length * 0.4), Vector3(side * (width * 0.5 - 0.62), 0.03, length * 0.4), Vector3.UP, AMBER, 5.0, 0.1, 7.0)
	for end: float in [-1.0, 1.0]:
		if engine and end < 0.0:
			continue
		g.box(Surface.ARMOR, Vector3(0, -2.4, end * (length * 0.5 - 0.2)), Vector3(width - 0.3, 4.0, 0.4), 0.08, true, DARK * 0.8)
		g.box(Surface.STEEL, Vector3(0, -2.6, end * (length * 0.5 + 0.03)), Vector3(1.6, 2.6, 0.1), 0.04, false, DARK * 0.5)
		g.box(Surface.STEEL, Vector3(0, -4.0, end * (length * 0.5 + 0.5)), Vector3(1.0, 0.5, 1.2), 0.08, false, DARK * 0.6)
		kit.light_strip(Vector3(-0.8, -1.0, end * (length * 0.5 + 0.02)), Vector3(0.8, -1.0, end * (length * 0.5 + 0.02)), Vector3(0, 0, end), AMBER, 8.0, 0.16, 8.0)
	g.box(Surface.STEEL, Vector3(0, -depth - 0.1, 0), Vector3(width - 0.6, 0.6, length), 0.05, false, DARK * 0.5)
	for end: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(0, -depth - 0.55, end * length * 0.33), Vector3(3.2, 0.5, 3.4), 0.08, false, DARK * 0.45)
		for z: float in [-1.0, 1.0]:
			for x: float in [-1.35, 1.35]:
				works._wheel(Vector3(x, -depth - 0.75, end * length * 0.33 + z), 0.55, 0.24)
	if engine:
		var z := -length * 0.5
		g.hexahedron(Surface.ARMOR, [Vector3(-width * 0.5, -4.6, z), Vector3(width * 0.5, -4.6, z), Vector3(width * 0.34, -4.6, z - 5.0), Vector3(-width * 0.34, -4.6, z - 5.0),
				Vector3(-width * 0.5 + 0.35, 0.0, z), Vector3(width * 0.5 - 0.35, 0.0, z), Vector3(width * 0.3, -2.4, z - 3.6), Vector3(-width * 0.3, -2.4, z - 3.6)], true, DARK)
		kit.light_strip(Vector3(-1.3, -3.4, z - 4.42), Vector3(1.3, -3.4, z - 4.42), Vector3(0, 0.4, -1), LevelKit.WHITE, 60.0, 0.5, 34.0)
	g.pop()


## Aufbauten auf einem Wagendach: Lüfter, Klimakästen, Dachluken.
func roof_gear(position: Vector3, kind: int) -> void:
	g.push(position)
	match kind % 3:
		0:
			g.box(Surface.ARMOR, Vector3(0, 0.35, 0), Vector3(1.6, 0.7, 2.2), 0.08, true, DARK)
			for x in 4:
				g.box(Surface.STEEL, Vector3(-0.6 + x * 0.4, 0.72, 0), Vector3(0.12, 0.06, 1.9), 0.01, false, DARK * 0.5)
		1:
			g.cylinder(Surface.ARMOR, Vector3.ZERO, 0.75, 0.7, 0.42, 18, true, DARK * 1.1)
			g.cylinder(Surface.STEEL, Vector3(0, 0.42, 0), 0.55, 0.5, 0.08, 12, false, DARK * 0.4)
		2:
			g.box(Surface.STEEL, Vector3(0, 0.42, 0), Vector3(1.5, 0.84, 1.0), 0.05, true, YELLOW * 0.8)
			kit.light_strip(Vector3(-0.4, 0.5, 0.52), Vector3(0.4, 0.5, 0.52), Vector3.BACK, AMBER, 6.0, 0.12, 7.0)
	g.pop()


# --- Schleuse ----------------------------------------------------------------

## Zwei gewaltige Torflügel mit Diagonalstreben und Hydraulikkolben. [param gap] ist der
## offene Spalt, vorn ist +Z.
func sluice_gate(position: Vector3, yaw: float, width: float, height: float, gap := 1.5) -> void:
	g.push(position, yaw)
	for side: float in [-1.0, 1.0]:
		var wing := (width - gap) * 0.5
		var x := side * (gap * 0.5 + wing * 0.5)
		g.box(Surface.ARMOR, Vector3(x, height * 0.5, 0), Vector3(wing, height, 2.4), 0.3, true, DARK)
		for k in 6:
			g.box(Surface.STEEL, Vector3(x + (k / 5.0 - 0.5) * wing * 0.86, height * 0.5, 1.28), Vector3(0.36, height * 0.96, 0.3), 0.05, false, DARK * 0.7)
		for y: float in [0.03, 0.34, 0.66, 0.97]:
			g.box(Surface.ARMOR, Vector3(x, height * y, 1.6), Vector3(wing * 0.98, height * 0.05, 0.7), 0.1, false, LIGHT * 0.75)
		for edge: float in [-1.0, 1.0]:
			g.box(Surface.ARMOR, Vector3(x + edge * wing * 0.46, height * 0.5, 1.6), Vector3(wing * 0.09, height, 0.8), 0.12, false, LIGHT * 0.75)
		for k in 3:
			var low := height * (0.03 + k * 0.315)
			var way := side if k % 2 == 0 else -side
			works.beam(Vector3(x - way * wing * 0.42, low + 0.4, 1.7), Vector3(x + way * wing * 0.42, low + height * 0.3, 1.7), wing * 0.075, LIGHT * 0.65, false, Surface.ARMOR)
			g.box(Surface.PAINT, Vector3(x, low + height * 0.04, 2.02), Vector3(wing * 0.5, height * 0.03, 0.02), 0.0, false, HAZARD)
		# Kolben und Pfeiler daneben
		var outer := side * (width * 0.5 + 4.2)
		g.box(Surface.CONCRETE, Vector3(side * (width * 0.5 + 9.0), height * 0.5, 0), Vector3(5.0, height * 1.12, 9.0), 0.4, true, DARK * 1.4)
		g.box(Surface.CONCRETE, Vector3(outer, height * 0.5, -3.0), Vector3(6.0, height * 1.12, 3.0), 0.3, true, DARK * 1.2)
		g.box(Surface.CONCRETE, Vector3(outer, 1.6, 1.4), Vector3(5.6, 3.2, 5.6), 0.3, true, LIGHT * 0.9)
		g.cylinder(Surface.ARMOR, Vector3(outer, 3.2, 1.4), 2.0, 1.8, height * 0.1, 20, false, YELLOW * 0.8)
		g.cylinder(Surface.STEEL, Vector3(outer, 3.2 + height * 0.1, 1.4), 1.1, 1.1, height * 0.62, 20, false, Color(1.9, 1.95, 2.0))
		g.cylinder(Surface.ARMOR, Vector3(outer, height * 0.62, 1.4), 1.9, 1.9, height * 0.2, 20, false, YELLOW * 0.8)
		g.cylinder(Surface.ARMOR, Vector3(outer, height * 0.82, 1.4), 1.6, 2.3, height * 0.14, 20, false, DARK)
		for y: float in [0.16, 0.42, 0.7]:
			alarm(Vector3(side * (width * 0.5 + 0.9), height * y, 1.9), 0.0)
	g.box(Surface.CONCRETE, Vector3(0, height * 1.06, -0.6), Vector3(width + 26.0, height * 0.13, 7.0), 0.4, true, DARK * 1.3)
	g.pop()
	if gap > 0.4:
		g.push(position, yaw)
		works.light_shaft(Vector3(0, 0, -1.6), height, gap * 2.6, Color(0.32, 0.36, 0.42, 0.8), Color(0.18, 0.2, 0.24, 0.5))
		g.add_lamp(Vector3(0, height * 0.4, 4.0), Color(0.8, 0.9, 1.0), 260.0, 34.0)
		g.pop()


## Laterne auf einem kantigen Sockel wie an der Schleusenbrücke.
func post_lantern(position: Vector3) -> void:
	g.push(position)
	g.box(Surface.STEEL, Vector3(0, 0.55, 0), Vector3(0.44, 1.1, 0.44), 0.06, true, BRONZE * 0.6)
	g.box(Surface.STEEL, Vector3(0, 1.16, 0), Vector3(0.6, 0.12, 0.6), 0.04, false, DARK)
	g.cylinder(Surface.GLOW, Vector3(0, 1.22, 0), 0.17, 0.17, 0.5, 10, false, Color(1.0, 0.72, 0.34, 1.0))
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		g.box(Surface.STEEL, LevelGeometry.polar(0.24, a, 1.47), Vector3(0.05, 0.54, 0.05), 0.01, false, DARK)
	g.cylinder(Surface.STEEL, Vector3(0, 1.72, 0), 0.36, 0.1, 0.22, 10, false, DARK)
	g.add_lamp(Vector3(0, 1.5, 0), AMBER, 26.0, 13.0)
	g.pop()


# --- Große Bauten ------------------------------------------------------------

## Mehrstöckiges Hochregal voller Container mit Laufgängen, vorn ist +Z. Reine Kulisse.
func rack(position: Vector3, yaw: float, bays := 4, levels := 3, story := 5.4) -> void:
	g.push(position, yaw)
	var bay := 7.4
	var width := bays * bay
	var colors: Array[Color] = [RED_PAINT, BLUE_PAINT, GREY_PAINT, GREY_PAINT * 0.7]
	for k in bays + 1:
		var x := k * bay - width * 0.5
		for z: float in [-3.4, 0.6]:
			g.box(Surface.STEEL, Vector3(x, levels * story * 0.5 + 0.6, z), Vector3(0.5, levels * story + 1.2, 0.5), 0.05, false, DARK)
		works.beam(Vector3(x, 0, -3.4), Vector3(x, story, 0.6), 0.2, DARK * 0.8)
	for level in range(1, levels + 1):
		var y := level * story
		g.box(Surface.STEEL, Vector3(0, y - 0.2, -0.4), Vector3(width + 0.6, 0.4, 7.4), 0.04, false, DARK * 0.7)
		g.box(Surface.STEEL, Vector3(0, y - 0.25, 3.3), Vector3(width + 0.6, 0.5, 0.2), 0.03, false, YELLOW * 0.8)
		kit.railing([Vector3(-width * 0.5, y, 3.1), Vector3(width * 0.5, y, 3.1)])
		for k in bays:
			var x := (k + 0.5) * bay - width * 0.5
			kit.light_strip(Vector3(x - 0.8, y - 0.5, 1.6), Vector3(x + 0.8, y - 0.5, 1.6), Vector3.DOWN, AMBER, 26.0, 0.3, 15.0)
	for level in levels + 1:
		for k in bays:
			var x := (k + 0.5) * bay - width * 0.5
			for row in 2:
				if g.random.randf() < 0.78 - row * 0.3:
					container(Vector3(x, level * story + row * 2.05, -1.5), PI * 0.5, colors[g.random.randi() % 4], Vector3(2.8, 2.0, 6.4), false, false)
	g.add_box_solid(Vector3(0, levels * story * 0.5 + 1.0, -0.2), Vector3(width, levels * story + 2.0, 6.6))
	g.pop()


## Runder Kontrollbau mit beleuchteten Räumen und umlaufendem Dachsteg.
func rotunda(center: Vector3, radius: float, height: float, bottom: float, lamp := BLUE, second := RED) -> void:
	var foot := center.y - bottom
	g.push(center)
	g.cylinder(Surface.ARMOR, Vector3(0, -foot, 0), radius, radius, foot + height, 30, true, DARK * 0.9)
	var sides := 12
	for k in sides:
		var a := TAU * k / sides
		g.push(LevelGeometry.polar(radius, a), atan2(cos(a), sin(a)))
		g.box(Surface.CONCRETE, Vector3(0, (height - foot * 0.5) * 0.5, 0.2), Vector3(1.0, height + foot * 0.5, 1.2), 0.12, false, LIGHT * 0.6)
		g.pop()
		a += TAU * 0.5 / sides
		var color := second if k % 4 == 1 else lamp
		g.push(LevelGeometry.polar(radius * cos(PI / 30.0), a), atan2(cos(a), sin(a)))
		var w := radius * 0.17
		if k % 4 == 3:
			g.box(Surface.STEEL, Vector3(0, height * 0.45, 0.1), Vector3(w * 1.7, height * 0.6, 0.3), 0.06, false, DARK * 0.6)
		else:
			g.quad(Surface.GLOW, Vector3(-w, height * 0.12, 0.16), Vector3(w, height * 0.12, 0.16), Vector3(w, height * 0.74, 0.16), Vector3(-w, height * 0.74, 0.16), Color(color * 0.22, 1.0), 9.0)
			kit.light_strip(Vector3(-w * 0.8, height * 0.66, 0.24), Vector3(w * 0.8, height * 0.66, 0.24), Vector3.BACK, color, 22.0, 0.2, 18.0, k % 3 == 0)
			for x: float in [-1.0, 0.0, 1.0]:
				g.box(Surface.STEEL, Vector3(x * w, height * 0.43, 0.24), Vector3(0.14, height * 0.64, 0.16), 0.02, false, DARK * 0.5)
			g.box(Surface.STEEL, Vector3(0, height * 0.3, 0.24), Vector3(w * 2.0, 0.12, 0.16), 0.02, false, DARK * 0.5)
		g.pop()
	g.ring(Surface.CONCRETE, radius * 0.4, radius + 1.8, height, height + 0.7, 0, TAU, 36, true, DARK * 1.3)
	var rail := PackedVector3Array()
	for k in 25:
		rail.append(LevelGeometry.polar(radius + 1.6, TAU * k / 24.0, height + 0.7))
	kit.railing(rail)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var spot := LevelGeometry.polar(radius + 1.86, a, height + 0.35)
		var side := LevelGeometry.polar(0.7, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1.0, a), AMBER, 10.0, 0.18, 13.0)
	g.cylinder(Surface.ARMOR, Vector3(0, height + 0.7, 0), radius * 0.62, radius * 0.56, height * 0.42, 24, true, DARK * 1.1)
	mantle_band(radius * 0.6, height * 0.9 + 0.7, lamp)
	g.pop()


## Fensterband um einen runden Aufbau.
func mantle_band(radius: float, y: float, color: Color) -> void:
	for k in 24:
		if k % 6 == 5:
			continue
		var a := TAU * (k + 0.12) / 24.0
		var b := TAU * (k + 0.88) / 24.0
		g.quad(Surface.GLOW, LevelGeometry.polar(radius, b, y), LevelGeometry.polar(radius, a, y), LevelGeometry.polar(radius, a, y + 0.9), LevelGeometry.polar(radius, b, y + 0.9), Color(color * 0.6, 1.0), 9.0)


## Brüstung um eine runde Arena im Freien. Der Eingang liegt bei +Z.
func parapet(radius: float, gate_width: float, color := DARK, lamp := AMBER, height := 1.5) -> void:
	var half := asin(clampf(gate_width * 0.5 / radius, 0.0, 1.0))
	var from := PI * 0.5 + half
	var to := PI * 2.5 - half
	g.ring(Surface.ARMOR, radius, radius + 1.2, -1.0, height, from, to, 48, true, color)
	g.ring(Surface.STEEL, radius - 0.15, radius + 1.35, height, height + 0.16, from, to, 48, false, DARK)
	var rail := PackedVector3Array()
	for k in 49:
		rail.append(LevelGeometry.polar(radius + 0.6, lerpf(from, to, k / 48.0), height + 0.16))
	kit.railing(rail)
	for k in 24:
		var a := lerpf(from, to, (k + 0.5) / 24.0)
		var spot := LevelGeometry.polar(radius - 0.03, a, height * 0.55)
		var side := LevelGeometry.polar(0.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, -LevelGeometry.polar(1.0, a), lamp, 10.0, 0.22, 15.0)


## Fahrgestell unter einem Flachwagen. Oberkante liegt auf [param position], Länge in Z.
func undercarriage(position: Vector3, size: Vector2, depth := 4.4) -> void:
	g.push(position)
	g.box(Surface.ARMOR, Vector3(0, -depth * 0.5, 0), Vector3(size.x - 1.6, depth, size.y - 1.2), 0.1, false, DARK * 0.6)
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x * 0.5 - 0.75)
		g.box(Surface.ARMOR, Vector3(x, -1.1, 0), Vector3(0.3, 0.5, size.y - 1.6), 0.04, false, YELLOW)
		for k in roundi(size.y / 5.0):
			var z := ((k + 0.5) / roundi(size.y / 5.0) - 0.5) * (size.y - 2.0)
			g.box(Surface.STEEL, Vector3(x, -2.5, z), Vector3(0.2, 1.7, 2.6), 0.05, false, DARK * 0.4)
			kit.light_strip(Vector3(x + side * 0.12, -2.1, z - 0.9), Vector3(x + side * 0.12, -2.1, z + 0.9), Vector3(side, 0, 0), AMBER, 12.0, 0.4, 12.0)
	for end: float in [-1.0, 1.0]:
		for x: float in [-0.28, 0.28]:
			g.box(Surface.STEEL, Vector3(x * size.x, -depth - 0.4, end * size.y * 0.32), Vector3(3.0, 0.7, 3.6), 0.08, false, DARK * 0.45)
			for z: float in [-1.0, 1.0]:
				for wheel: float in [-1.3, 1.3]:
					works._wheel(Vector3(x * size.x + wheel, -depth - 0.75, end * size.y * 0.32 + z), 0.55, 0.24)
	g.pop()

class_name LevelLandmarks
extends RefCounted
## Große Bauwerke und Kulissen: Kuppel, Türme, Radarkugel, Viadukt.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER

var g: LevelGeometry
var kit: LevelKit


func _init(geometry: LevelGeometry, level_kit: LevelKit) -> void:
	g = geometry
	kit = level_kit


## Zerbrochene Glaskuppel aus Stahlrippen. [param broken] ist der Anteil fehlender Felder.
func dome(center: Vector3, radius: float, height: float, ribs := 20, rows := 5, broken := 0.55,
		thickness := 0.16) -> void:
	g.push(center)
	var at := func(rib: int, row: int) -> Vector3:
		var t := float(row) / (rows + 0.6)
		return LevelGeometry.polar(radius * cos(t * PI * 0.5), TAU * rib / ribs, height * sin(t * PI * 0.5))
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.05
	for rib in ribs:
		# Einzelne Rippen sind abgebrochen und enden früher
		var reach := rows
		if noise.get_noise_2d(rib * 9.0, 0.0) > 0.05:
			reach = g.random.randi_range(2, rows - 1)
		var points := PackedVector3Array()
		for row in reach + 1:
			points.append(at.call(rib, row))
		if reach < rows:
			points.append(points[-1] + Vector3(g.random.randf_range(-0.5, 0.5), 0.5, g.random.randf_range(-0.5, 0.5)))
		g.tube(Surface.STEEL, points, thickness, 6, DARK)
		for row in range(1, rows + 1):
			if row > reach or g.random.randf() < broken * 0.35:
				continue
			g.tube(Surface.STEEL, [at.call(rib, row), at.call(rib + 1, row)], thickness * 0.55, 5, DARK)
		for row in rows:
			if row >= reach or g.random.randf() < broken:
				continue
			var a: Vector3 = at.call(rib, row)
			var b: Vector3 = at.call(rib + 1, row)
			var c: Vector3 = at.call(rib + 1, row + 1)
			var d: Vector3 = at.call(rib, row + 1)
			var tone := Color(0.55, 0.6, 0.62)
			if g.random.randf() < 0.4:
				var e := a.lerp(d, g.random.randf_range(0.3, 0.8))
				_both_sides(a, b, e, tone)
			else:
				_both_sides(a, b, c, tone)
				_both_sides(a, c, d, tone)
	g.pop()


func _both_sides(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	g.triangle(Surface.GLASS, a, b, c, color)
	g.triangle(Surface.GLASS, a, c, b, color)


## Runder Turm mit Fensterbändern.
func round_tower(center: Vector3, radius: float, height: float, floors := 3, lit := true) -> void:
	g.push(center)
	g.cylinder(Surface.CONCRETE, Vector3.ZERO, radius * 0.94, radius * 0.94, height, 28, true)
	for k in floors:
		var y := height * (0.42 + 0.5 * k / floors)
		var band := height * 0.32 / floors
		g.cylinder(Surface.GLASS, Vector3(0, y, 0), radius * 0.965, radius * 0.965, band, 28, false, Color(0.8, 0.85, 0.9))
		g.ring(Surface.CONCRETE, radius * 0.9, radius * 1.03, y + band, y + band + 0.6, 0, TAU, 28, false, LIGHT)
		if lit:
			for s in 28:
				if g.random.randf() < 0.55:
					var a := TAU * s / 28.0
					var b := TAU * (s + 1) / 28.0
					var r := radius * 1.035
					g.quad(Surface.GLOW, LevelGeometry.polar(r, b, y + band + 0.15), LevelGeometry.polar(r, a, y + band + 0.15),
							LevelGeometry.polar(r, a, y + band + 0.38), LevelGeometry.polar(r, b, y + band + 0.38), AMBER, 9.0)
		for s in 28:
			var p := LevelGeometry.polar(radius * 0.98, TAU * s / 28.0, y)
			g.box(Surface.STEEL, p + Vector3.UP * band * 0.5, Vector3(0.16, band, 0.16), 0.0, false, DARK)
	g.ring(Surface.CONCRETE, radius * 0.6, radius * 1.06, height, height + 1.4, 0, TAU, 28, false)
	g.pop()


## Schlanker Betonturm mit Leuchtstreifen. Mehrere davon ergeben die Silhouette der Anlage.
func spire(position: Vector3, size: Vector3, yaw := 0.0, lit := true) -> void:
	g.push(position, yaw)
	g.box(Surface.CONCRETE, Vector3(0, size.y * 0.5, 0), size, 0.25, true, Color(0.85, 0.87, 0.9))
	g.box(Surface.CONCRETE, Vector3(size.x * 0.62, size.y * 0.4, 0), Vector3(size.x * 0.5, size.y * 0.8, size.z * 0.7), 0.2, false)
	g.box(Surface.CONCRETE, Vector3(0, size.y + 0.6, 0), Vector3(size.x * 0.6, 1.4, size.z * 0.6), 0.1, false, DARK)
	g.tube(Surface.STEEL, [Vector3(0, size.y, 0), Vector3(0, size.y * 1.18, 0)], 0.12, 5, DARK)
	for k in 5:
		g.box(Surface.STEEL, Vector3(-size.x * 0.25 + k * size.x * 0.12, size.y * 0.5, size.z * 0.5), Vector3(0.12, size.y * 0.94, 0.25), 0.0, false, DARK)
	if lit:
		g.quad(Surface.GLOW, Vector3(size.x * 0.36, size.y * 0.5, size.z * 0.505), Vector3(size.x * 0.42, size.y * 0.5, size.z * 0.505),
				Vector3(size.x * 0.42, size.y * 0.85, size.z * 0.505), Vector3(size.x * 0.36, size.y * 0.85, size.z * 0.505), AMBER, 9.0)
	g.pop()


## Radarkugel aus sechs- und fünfeckigen Feldern auf einem runden Unterbau.
func radome(center: Vector3, radius: float) -> void:
	g.push(center)
	g.cylinder(Surface.CONCRETE, Vector3(0, -radius * 1.9, 0), radius * 1.25, radius * 1.1, radius * 1.1, 24, false)
	g.ring(Surface.CONCRETE, radius * 0.7, radius * 1.4, -radius * 0.82, -radius * 0.62, 0, TAU, 24, false, LIGHT)
	for face in LevelGeometry.get_icosphere(2):
		g.triangle(Surface.CONCRETE, face[0] * radius, face[1] * radius, face[2] * radius, Color(1.3, 1.32, 1.36))
	for face in LevelGeometry.get_icosphere(1):
		for k in 3:
			var a := face[k]
			var b := face[(k + 1) % 3]
			if a.x + a.y * 0.31 < b.x + b.y * 0.31:
				var middle := (a + b).normalized()
				g.tube(Surface.STEEL, [a * radius * 1.01, middle * radius * 1.01, b * radius * 1.01], radius * 0.018, 4, DARK)
	g.pop()


## Fahrbahn auf Pfeilern, gebogen um den Ursprung.
func viaduct(center: Vector3, inner: float, outer: float, height: float, from: float, to: float,
		piers: int, with_banners := true) -> void:
	g.push(center)
	var segments := roundi((to - from) * inner / 4.0)
	g.ring(Surface.CONCRETE, inner, outer, height - 1.1, height, from, to, segments, true)
	g.ring(Surface.CONCRETE, inner - 0.35, inner + 0.35, height - 1.5, height + 0.9, from, to, segments, true, LIGHT)
	for k in piers:
		var angle := lerpf(from, to, (k + 0.5) / piers)
		var spot := LevelGeometry.polar((inner + outer) * 0.5, angle)
		# Vorn (+Z) zeigt zur Mitte
		var yaw := atan2(-spot.x, -spot.z)
		kit.pier(spot, yaw, height - 1.1, Vector2(2.4, 2.0), Vector2(3.6, outer - inner - 0.6), k % 2 == 0)
		g.push(LevelGeometry.polar(inner - 0.36, angle), yaw)
		if with_banners and k % 2 == 1:
			kit.banner(Vector3(0, height + 0.7, 0.05), 0.0, 2.2, 6.5)
		kit.light_strip(Vector3(-3.2, height - 0.3, 0.02), Vector3(-1.6, height - 0.3, 0.02), Vector3.BACK, AMBER, 8.0, 0.16, 13.0)
		kit.light_strip(Vector3(1.8, height - 0.3, 0.02), Vector3(3.0, height - 0.3, 0.02), Vector3.BACK, AMBER, 8.0, 0.16, 13.0)
		g.pop()
	g.pop()

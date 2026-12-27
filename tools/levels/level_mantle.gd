class_name LevelMantle
extends RefCounted
## Bausteine für Erdmantel und Kern (Kapitel III bis V): Lava, Panzertore, Öfen, Spulen,
## Druckanlagen, Schwebefelder, Festungswerke und Energiesäulen.
##
## Wie im LevelKit steht jeder Baustein auf seiner Position und zeigt mit +Z nach vorn.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const YELLOW := LevelKit.YELLOW
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const RED := LevelKit.RED
const HAZARD := LevelKit.HAZARD
const LAVA := Color(1.0, 0.40, 0.07)
const FOIL := Color(1.75, 1.72, 1.66)
const BRASS := Color(1.35, 0.92, 0.42)
const PLASMA := Color(0.30, 0.55, 1.0)
const GOLD := Color(1.0, 0.66, 0.20)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var depths: LevelDepths


func _init(geometry: LevelGeometry, level_kit: LevelKit, industry: LevelIndustry) -> void:
	g = geometry
	kit = level_kit
	works = industry
	depths = LevelDepths.new(g)


# --- Grundformen -------------------------------------------------------------

## Drehkörper um die senkrechte Achse. Das Profil besteht aus (Radius, Höhe) und läuft
## außen von unten nach oben.
func lathe(surface: Surface, center: Vector3, profile: PackedVector2Array, sides := 20,
		color := Color.WHITE) -> void:
	var flat: Array[Vector2] = []
	for i in profile.size() - 1:
		var d := profile[i + 1] - profile[i]
		flat.append(Vector2(d.y, -d.x).normalized())
	for i in profile.size() - 1:
		var low := _soft(flat, i, i - 1)
		var high := _soft(flat, i, i + 1)
		for k in sides:
			var a := TAU * k / sides
			var b := TAU * (k + 1) / sides
			g.quad_smooth(surface,
					[center + LevelGeometry.polar(profile[i].x, b, profile[i].y), center + LevelGeometry.polar(profile[i].x, a, profile[i].y),
					center + LevelGeometry.polar(profile[i + 1].x, a, profile[i + 1].y), center + LevelGeometry.polar(profile[i + 1].x, b, profile[i + 1].y)],
					[LevelGeometry.polar(low.x, b, low.y), LevelGeometry.polar(low.x, a, low.y), LevelGeometry.polar(high.x, a, high.y), LevelGeometry.polar(high.x, b, high.y)],
					1, maxi(1, roundi(profile[i].distance_to(profile[i + 1]) / 2.4)), color)


## Gemeinsame Normale benachbarter Abschnitte, solange der Knick flach ist.
static func _soft(flat: Array[Vector2], i: int, other: int) -> Vector2:
	if other < 0 or other >= flat.size() or flat[i].dot(flat[other]) < 0.6:
		return flat[i]
	return (flat[i] + flat[other]).normalized()


func torus(surface: Surface, center: Vector3, radius: float, thickness: float, color := Color.WHITE, sides := 28) -> void:
	var profile := PackedVector2Array()
	for k in 9:
		profile.append(Vector2(radius + cos(TAU * k / 8.0) * thickness, sin(TAU * k / 8.0) * thickness))
	lathe(surface, center, profile, sides, color)


## Halbkugel oder Linse.
func cap(surface: Surface, center: Vector3, radius: float, height: float, color := Color.WHITE, sides := 24) -> void:
	var profile := PackedVector2Array()
	for k in 7:
		profile.append(Vector2(maxf(radius * cos(PI * 0.5 * k / 6.0), 0.01), height * sin(PI * 0.5 * k / 6.0)))
	lathe(surface, center, profile, sides, color)


## Strebe mit rechteckigem Querschnitt von unten nach oben, auch schräg.
func buttress(foot: Vector3, top: Vector3, low: Vector2, high: Vector2, yaw := 0.0, color := LIGHT, solid := true) -> void:
	var x := Vector3(cos(yaw), 0, -sin(yaw)) * 0.5
	var z := Vector3(sin(yaw), 0, cos(yaw)) * 0.5
	g.hexahedron(Surface.ARMOR, [foot - x * low.x + z * low.y, foot + x * low.x + z * low.y, foot + x * low.x - z * low.y, foot - x * low.x - z * low.y,
			top - x * high.x + z * high.y, top + x * high.x + z * high.y, top + x * high.x - z * high.y, top - x * high.x - z * high.y], solid, color)


# --- Lava --------------------------------------------------------------------

## Lavafläche mit Lichtschein nach oben.
func lava(area: Rect2, height: float, color := LAVA, energy := 210.0, step := 30.0) -> void:
	g.quad(Surface.ENERGY, Vector3(area.position.x, height, area.end.y), Vector3(area.end.x, height, area.end.y),
			Vector3(area.end.x, height, area.position.y), Vector3(area.position.x, height, area.position.y), Color(color, 1.0), 9.0)
	var count := Vector2i((area.size / step).round()).max(Vector2i.ONE)
	for x in count.x:
		for z in count.y:
			var spot := area.position + area.size * Vector2((x + 0.5) / count.x, (z + 0.5) / count.y)
			g.add_lamp(Vector3(spot.x, height + 6.0, spot.y), color, energy, step * 1.5)


## Zerklüftetes Land, in dessen Senken die Lava steht. [param cover] 0 = nur See, 1 = nur Fels.
func lava_land(area: Rect2, height: float, cover := 0.45, relief := 7.0, surface := Surface.MAGMA, seed_value := 5) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.021
	noise.fractal_octaves = 3
	var rise := func(x: float, z: float) -> float:
		return height + clampf((noise.get_noise_2d(x, z) + cover - 0.5) * relief * 2.6, -2.5, relief)
	works.ground(area, rise, 5.0, Color(0.75, 0.72, 0.72), surface)


## Lavafall. Fällt vor der Wand herab, vorn ist +Z.
func lava_fall(foot: Vector3, yaw: float, width: float, height: float, color := LAVA) -> void:
	var side := Vector3.RIGHT.rotated(Vector3.UP, yaw) * width * 0.5
	var front := Vector3.BACK.rotated(Vector3.UP, yaw)
	depths.waterfall(foot + side, foot - side, height, Color(color * 1.35, 1.0), 0.9, color)
	depths.waterfall(foot + side * 0.55 + front * 0.5, foot - side * 0.35 + front * 0.5, height * 0.98, Color(color * 1.1, 1.0), 0.7, color)
	for k in 2:
		g.add_lamp(foot + front * 4.0 + Vector3.UP * height * (0.35 + 0.45 * k), color, 130.0, 26.0)


## Große Höhle um die Strecke, mit Durchbrüchen für Tunnel und Arena.
func enclose(route: LevelRoute, margin: float, height: float, surface := Surface.MAGMA, skylight := 0.0,
		roughness := 7.0, color := Color(0.8, 0.77, 0.77), last := -1, with_arena := false) -> AABB:
	var box := AABB(route.path.points[0], Vector3.ZERO)
	for point in route.path.points.slice(0, last if last > 0 else route.path.points.size()):
		if point.distance_to(route.path.arena) > route.path.arena_radius + 6.0:
			box = box.expand(point)
	if with_arena:
		var reach := Vector3(1, 0, 1) * route.path.arena_radius
		box = box.expand(route.path.arena - reach).expand(route.path.arena + reach)
	# Die Maschine GEOKERN braucht Platz für ihre Ringe.
	var machine := route.path.machine
	if machine.w > 0.0:
		var spread := Vector3(1, 0, 1) * 46.0 * machine.w
		var spot := Vector3(machine.x, box.position.y, machine.z)
		box = box.expand(spot - spread).expand(spot + spread)
	var center := box.get_center()
	center.y = route.base - 3.0
	var arena := route.path.arena
	var limit := route.path.arena_radius + 3.0
	var skip := func(p: Vector3) -> bool:
		return route.is_tunnel(p) or not with_arena and p.y > arena.y - 3.0 and Vector2(p.x - arena.x, p.z - arena.z).length() < limit
	works.cavern(center, Vector2(box.size.x, box.size.z) * 0.5 + Vector2.ONE * margin, height, skylight, roughness, skip, color, route.path.points.size(), 4.2, 0.62, surface)
	return box


# --- Leitungen und Leuchten --------------------------------------------------

## Mit Folie isolierte Leitung, Spannringe in [param band].
func foil_pipe(points: PackedVector3Array, radius := 0.9, band := Color(0.75, 0.10, 0.07), color := FOIL) -> void:
	var curve := Curve3D.new()
	for k in points.size():
		var before := points[k] - points[maxi(k - 1, 0)]
		var after := points[mini(k + 1, points.size() - 1)] - points[k]
		var tangent := (before.normalized() + after.normalized()).normalized() * minf(maxf(before.length(), after.length()) * 0.3, radius * 2.4)
		curve.add_point(points[k], -tangent, tangent)
	var length := curve.get_baked_length()
	var count := maxi(2, roundi(length / 1.6))
	var line := PackedVector3Array()
	for k in count + 1:
		line.append(curve.sample_baked(length * k / count))
	g.tube(Surface.ARMOR, line, radius, 14, color)
	for k in count:
		if k % 3 == 1:
			var middle := line[k].lerp(line[k + 1], 0.5)
			var along := (line[k + 1] - line[k]).normalized()
			for shift: float in [-0.36, 0.36]:
				g.tube(Surface.STEEL, [middle + along * (shift - 0.11), middle + along * (shift + 0.11)], radius * 1.12, 14, band)


## Laterne auf einem Mast.
func lantern(position: Vector3, height := 5.0, color := AMBER) -> void:
	g.push(position)
	g.box(Surface.STEEL, Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 1.0), 0.1, true, DARK)
	g.box(Surface.STEEL, Vector3(0, height * 0.5, 0), Vector3(0.36, height, 0.36), 0.06, true, DARK)
	g.box(Surface.STEEL, Vector3(0, height, 0), Vector3(1.1, 0.2, 1.1), 0.05, false, DARK)
	g.box(Surface.STEEL, Vector3(0, height + 1.5, 0), Vector3(1.2, 0.26, 1.2), 0.08, false, DARK)
	for k in 4:
		g.push(Vector3(0, height, 0), k * PI * 0.5)
		for x: float in [-0.22, 0.22]:
			g.quad(Surface.GLOW, Vector3(x - 0.17, 0.16, 0.42), Vector3(x + 0.17, 0.16, 0.42), Vector3(x + 0.17, 1.34, 0.42), Vector3(x - 0.17, 1.34, 0.42), Color(color, 1.0), 4.0)
		g.box(Surface.STEEL, Vector3(0.46, 0.75, 0.46), Vector3(0.12, 1.3, 0.12), 0.0, false, DARK)
		g.pop()
	g.add_lamp(Vector3(0, height + 0.7, 0), color, 60.0, 20.0)
	g.pop()


## Gezackter Blitz, flackert.
func lightning(from: Vector3, to: Vector3, color := PLASMA, jag := 1.2, width := 0.14) -> void:
	var count := maxi(4, roundi(from.distance_to(to) / 1.8))
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.8 else Vector3.RIGHT).normalized()
	var tone := Color(color.lerp(Color.WHITE, 0.35), 0.3 + g.random.randf() * 0.5)
	var previous := from
	for k in count:
		var next := from.lerp(to, float(k + 1) / count)
		if k < count - 1:
			next += side.rotated(along, g.random.randf() * TAU) * jag * g.random.randf()
		for m in 2:
			var across := side.rotated(along, PI * 0.5 * m) * width * 0.5
			g.quad(Surface.GLOW, previous - across, previous + across, next + across, next - across, tone, 9.0)
		if k % 4 == 2 and jag > 0.5:
			var end := next + (side.rotated(along, g.random.randf() * TAU) + along).normalized() * jag * 1.8
			g.quad(Surface.GLOW, next - side * width * 0.3, next + side * width * 0.3, end + side * 0.01, end - side * 0.01, tone, 9.0)
		previous = next


## Säule aus Energie mit weichem Schein.
func energy_column(base: Vector3, radius: float, height: float, color := PLASMA, energy := 160.0) -> void:
	g.push(base)
	g.cylinder(Surface.GLOW, Vector3.ZERO, radius * 0.3, radius * 0.3, height, 14, false, Color(color.lerp(Color.WHITE, 0.45), 1.0))
	g.cylinder(Surface.BEAM, Vector3.ZERO, radius * 0.6, radius * 0.6, height, 18, false, Color(color * 0.7, 1.0))
	g.cylinder(Surface.BEAM, Vector3.ZERO, radius, radius, height, 22, false, Color(color * 0.35, 0.9))
	works.light_shaft(Vector3.ZERO, height, radius * 5.0, Color(color * 0.16, 1.0), Color(color * 0.16, 1.0))
	var count := maxi(1, roundi(height / 14.0))
	for k in count:
		for m in 3:
			g.add_lamp(LevelGeometry.polar(radius * 1.5 + 0.5, TAU * m / 3.0, height * (k + 0.5) / count), color, energy / 2.0, 20.0 + radius * 6.0)
	g.pop()


# --- Tore und Wände ----------------------------------------------------------

## Achteckiges Panzertor aus gestaffelten Rahmen. [param open]: 0 = zu (sperrt), 1 = ganz offen.
func gate(position: Vector3, yaw: float, width: float, height: float, open := 0.7, lamp := AMBER,
		color := LIGHT, seam := Color.BLACK) -> void:
	g.push(position, yaw)
	var cut := minf(width, height) * 0.28
	works.frame(LevelIndustry.chamfer(width, height, cut), width * 0.09, 0.9, 2.6, DARK, Surface.ARMOR)
	works.frame(LevelIndustry.chamfer(width * 1.16, height * 1.08, cut * 1.1), width * 0.13, 1.7, 4.2, color, Surface.ARMOR)
	works.frame(LevelIndustry.chamfer(width * 1.4, height * 1.21, cut * 1.25), width * 0.10, 0.7, 3.2, DARK, Surface.ARMOR)
	var w := width * 0.5
	for side: float in [-1.0, 1.0]:
		# Leisten auf Pfosten, Schrägen und Fuß
		var x := side * (w * 1.16 + width * 0.065)
		var middle := height * 0.42
		kit.light_strip(Vector3(x, middle - height * 0.13, 1.72), Vector3(x, middle + height * 0.13, 1.72), Vector3.BACK, lamp, 13.0, width * 0.035, 18.0)
		var a := Vector3(side * (w * 1.22 - cut * 0.12), height * 1.08 - cut * 0.85, 1.72)
		var b := Vector3(side * (w * 1.16 - cut * 0.85), height * 1.16 - cut * 0.12, 1.72)
		kit.light_strip(a.lerp(b, 0.25), a.lerp(b, 0.75), Vector3.BACK, lamp, 13.0, width * 0.035, 18.0)
		g.box(Surface.ARMOR, Vector3(x, height * 0.08, 1.9), Vector3(width * 0.2, height * 0.16, 1.2), 0.2, false, DARK)
		if open < 0.999:
			var leaf := w * (1.0 - open)
			var from := side * w
			var to := side * (w - leaf)
			g.box(Surface.ARMOR, Vector3((from + to) * 0.5, height * 0.5, -0.5), Vector3(leaf, height, 0.7), 0.05, true, color)
			var stripes := minf(leaf * 0.7, 3.0)
			var c := (from + to) * 0.5
			for k in 3:
				g.box(Surface.STEEL, Vector3(c, height * (0.2 + k * 0.3), -0.08), Vector3(leaf * 0.86, height * 0.05, 0.24), 0.05, false, DARK)
			g.quad(Surface.PAINT, Vector3(c - stripes * 0.5, height * 0.29, -0.14), Vector3(c + stripes * 0.5, height * 0.29, -0.14), Vector3(c + stripes * 0.5, height * 0.41, -0.14), Vector3(c - stripes * 0.5, height * 0.41, -0.14), HAZARD)
			if seam != Color.BLACK:
				kit.light_strip(Vector3(to + side * 0.12, 0.3, -0.12), Vector3(to + side * 0.12, height * 0.95, -0.12), Vector3.BACK, seam, 14.0, 0.2, 20.0)
	kit.light_strip(Vector3(-width * 0.14, height * 1.145, 1.72), Vector3(width * 0.14, height * 1.145, 1.72), Vector3.BACK, lamp, 16.0, width * 0.04, 20.0)
	g.pop()


## Runde Druckschleuse, die Scheibe steht zur Seite gerollt.
func round_gate(position: Vector3, yaw: float, radius: float, lamp := TEAL, second := AMBER, color := LIGHT) -> void:
	g.push(position, yaw)
	var hub := radius * 0.72
	for part: Array in [[1.0, 0.10, 0.8, 3.0, DARK], [1.1, 0.16, 2.0, 4.6, color], [1.28, 0.10, 0.9, 3.4, DARK]]:
		works.frame(LevelIndustry.arch(radius * part[0], hub, 22), radius * part[1], part[2], part[3], part[4], Surface.ARMOR)
	for k in 9:
		var angle := lerpf(-0.35, PI + 0.35, k / 8.0)
		var middle := Vector3(cos(angle), sin(angle), 0) * radius * 1.18 + Vector3(0, hub, 2.02)
		var along := Vector3(-sin(angle), cos(angle), 0) * radius * 0.13
		kit.light_strip(middle - along, middle + along, Vector3.BACK, lamp if k % 2 == 0 else second, 12.0, radius * 0.06, 18.0)
		var bolt := Vector3(cos(angle + 0.2), sin(angle + 0.2), 0) * radius * 1.33 + Vector3(0, hub, 1.0)
		g.box(Surface.STEEL, bolt, Vector3.ONE * radius * 0.12, 0.1, false, DARK)
	# Zahnscheibe
	g.push(Vector3(radius * 2.25, hub, -0.4), 0.0, PI * 0.5)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -0.5), Vector2(radius, -0.5), Vector2(radius, 0.4), Vector2(radius * 0.7, 0.7), Vector2(0.01, 0.7)], 24, color)
	for k in 12:
		g.push(Vector3.ZERO, TAU * k / 12.0)
		g.box(Surface.STEEL, Vector3(radius * 1.04, 0, 0), Vector3(radius * 0.16, 0.8, radius * 0.2), 0.06, false, DARK)
		g.box(Surface.STEEL, Vector3(radius * 0.4, 0.75, 0), Vector3(radius * 0.7, 0.16, 0.22), 0.04, false, DARK)
		g.pop()
	g.pop()
	g.pop()


## Gebäudeblock als Kulisse: abgestufte Panzerwände mit Rippen und Lichtschlitzen.
func bastion(position: Vector3, yaw: float, size: Vector3, lamp := AMBER, color := LIGHT, taper := 0.82, solid := true) -> void:
	g.push(position, yaw)
	buttress(Vector3.ZERO, Vector3(0, size.y, 0), Vector2(size.x, size.z), Vector2(size.x * taper, size.z * taper), 0.0, color, solid)
	g.box(Surface.ARMOR, Vector3(0, size.y + size.y * 0.04, 0), Vector3(size.x * taper * 0.8, size.y * 0.1, size.z * taper * 0.8), 0.2, false, DARK)
	var ribs := maxi(2, roundi(size.x / 5.0))
	for face in 4:
		var wide := size.x if face % 2 == 0 else size.z
		var deep := size.z if face % 2 == 0 else size.x
		var count := ribs if face % 2 == 0 else maxi(2, roundi(size.z / 5.0))
		g.push(Vector3.ZERO, face * PI * 0.5)
		for k in count + 1:
			var x := (float(k) / count - 0.5) * wide * 0.94
			buttress(Vector3(x, 0, deep * 0.5), Vector3(x * taper, size.y * 1.02, deep * 0.5 * taper), Vector2(0.7, 1.0), Vector2(0.5, 0.8), 0.0, DARK, false)
		for k in count:
			for row in maxi(1, roundi(size.y / 8.0)):
				if g.random.randf() < 0.55:
					continue
				var t := (row + 0.55) / maxi(1, roundi(size.y / 8.0))
				var scale := lerpf(1.0, taper, t)
				var x := ((k + 0.5) / count - 0.5) * wide * 0.94 * scale
				var z := deep * 0.5 * scale + 0.1
				kit.light_strip(Vector3(x - 0.7, size.y * t, z), Vector3(x + 0.7, size.y * t, z), Vector3(0, 0.1, 1), lamp, 7.0, 0.34, 12.0)
		g.pop()
	g.pop()


# --- Hütte und Schmiede ------------------------------------------------------

## Runder Ofenturm mit glühenden Öffnungen und Umgängen.
func furnace(center: Vector3, radius: float, height: float, floors := 3, color := LAVA, fall := false, solid := true) -> void:
	g.push(center)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius, radius * 0.86, height, 24, solid, DARK * 1.25)
	for f in floors:
		var y := height * (0.16 + 0.78 * f / floors)
		var tall := height * 0.42 / floors
		var r := lerpf(radius, radius * 0.86, y / height)
		g.ring(Surface.ARMOR, r * 0.95, r * 1.2, y - 0.8, y, 0, TAU, 24, false, LIGHT)
		g.ring(Surface.ARMOR, r * 0.95, r * 1.14, y + tall + 0.2, y + tall + 1.1, 0, TAU, 24, false, DARK)
		for k in 12:
			var a := TAU * (k + 0.5) / 12.0
			g.push(LevelGeometry.polar(r * 0.985, a, y), atan2(cos(a), sin(a)))
			var w := r * 0.19
			if k % 3 != 2:
				g.quad(Surface.GLOW, Vector3(-w, 0.4, 0.12), Vector3(w, 0.4, 0.12), Vector3(w, tall, 0.12), Vector3(-w, tall, 0.12), Color(color * 0.85, 1.0), 9.0)
				for bar in 3:
					g.box(Surface.STEEL, Vector3((bar - 1) * w * 0.66, tall * 0.5 + 0.2, 0.2), Vector3(0.16, tall, 0.16), 0.0, false, DARK)
				if k % 3 == 0:
					g.add_lamp(Vector3(0, tall * 0.5, 2.2), color, 90.0, 22.0)
			g.box(Surface.ARMOR, Vector3(r * 0.262, tall * 0.5, 0.15), Vector3(r * 0.09, tall + 1.0, 0.7), 0.08, false, LIGHT)
			g.pop()
	g.ring(Surface.ARMOR, radius * 0.6, radius * 1.02, height, height + 1.6, 0, TAU, 24, false, LIGHT)
	g.cylinder(Surface.ENERGY, Vector3(0, height, 0), radius * 0.62, radius * 0.62, 0.6, 20, false, Color(color, 1.0))
	if fall:
		lava_fall(Vector3(0, 0, radius * 1.0), 0.0, radius * 0.7, height * 0.42, color)
	g.pop()


## Glühender Block.
func ingot(position: Vector3, yaw := 0.0, size := Vector3(4.2, 0.8, 1.5), color := LAVA) -> void:
	g.push(position, yaw)
	g.box(Surface.ENERGY, Vector3(0, size.y * 0.5, 0), size, 0.06, false, Color(color.lerp(Color.WHITE, 0.15), 1.0))
	g.add_lamp(Vector3(0, size.y + 0.9, 0), color, 34.0, 13.0)
	g.pop()


## Gerinne mit flüssigem Metall.
func channel(from: Vector3, to: Vector3, width := 2.4, color := LAVA) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP).normalized() * width * 0.5
	g.quad(Surface.ENERGY, from - side, from + side, to + side, to - side, Color(color, 1.0), 9.0)
	for s: float in [-1.0, 1.0]:
		var shift := side * s * (1.0 + 0.5 / width)
		works.beam(from + shift, to + shift, 0.6, DARK, true, Surface.ARMOR)
	var count := maxi(1, roundi(from.distance_to(to) / 9.0))
	for k in count:
		g.add_lamp(from.lerp(to, (k + 0.5) / count) + Vector3.UP * 1.6, color, 45.0, 15.0)


## Rollenbahn mit glühenden Blöcken, läuft entlang x.
func conveyor(position: Vector3, yaw: float, length: float, blocks := 3) -> void:
	g.push(position, yaw)
	for z: float in [-1.5, 1.5]:
		g.box(Surface.ARMOR, Vector3(0, 0.75, z), Vector3(length, 1.5, 0.7), 0.1, false, DARK)
		for k in roundi(length / 6.0):
			var x := (k + 0.5) * 6.0 - length * 0.5
			g.box(Surface.ARMOR, Vector3(x, 0.9, z * 1.12), Vector3(1.7, 2.0, 0.9), 0.2, false, LIGHT)
			kit.light_strip(Vector3(x - 0.4, 1.2, z * 1.12 + signf(z) * 0.46), Vector3(x + 0.4, 1.2, z * 1.12 + signf(z) * 0.46), Vector3(0, 0, signf(z)), AMBER, 4.0, 0.2, 8.0)
	for k in roundi(length / 0.9):
		var x := (k + 0.5) * 0.9 - length * 0.5
		g.tube(Surface.STEEL, [Vector3(x, 1.0, -1.2), Vector3(x, 1.0, 1.2)], 0.3, 8, Color(0.5, 0.5, 0.52))
	for k in blocks:
		ingot(Vector3(((k + 0.5) / blocks - 0.5) * length, 1.32, 0))
	g.add_box_solid(Vector3(0, 0.9, 0), Vector3(length, 1.8, 3.9))
	g.pop()


## Schmiedepresse über einer Rollenbahn.
func press(position: Vector3, yaw: float, height := 13.0) -> void:
	g.push(position, yaw)
	for side: float in [-1.0, 1.0]:
		buttress(Vector3(0, 0, side * 4.6), Vector3(0, height, side * 3.8), Vector2(3.4, 2.2), Vector2(2.6, 2.0), 0.0, LIGHT)
		kit.light_strip(Vector3(1.6, height * 0.4, side * 4.3), Vector3(1.6, height * 0.6, side * 4.2), Vector3.RIGHT, AMBER, 10.0, 0.4, 14.0)
		lathe(Surface.STEEL, Vector3(0, height * 0.42, side * 1.5), [Vector2(0.42, 0), Vector2(0.42, height * 0.6)], 12, Color(1.3, 1.3, 1.3))
	g.box(Surface.ARMOR, Vector3(0, height, 0), Vector3(5.4, 3.2, 11.0), 0.3, false, YELLOW * 0.8)
	g.box(Surface.ARMOR, Vector3(0, height * 0.62, 0), Vector3(4.4, height * 0.3, 4.4), 0.3, false, DARK)
	g.box(Surface.ARMOR, Vector3(0, height * 0.42, 0), Vector3(5.0, 1.6, 5.0), 0.3, false, YELLOW)
	lathe(Surface.ARMOR, Vector3(0, 2.6, 0), [Vector2(0.9, 0), Vector2(1.5, 0.4), Vector2(1.7, height * 0.42 - 2.6)], 16, DARK)
	g.quad(Surface.PAINT, Vector3(-2.6, height - 1.2, 5.52), Vector3(2.6, height - 1.2, 5.52), Vector3(2.6, height - 0.2, 5.52), Vector3(-2.6, height - 0.2, 5.52), HAZARD)
	torus(Surface.GLOW, Vector3(0, 2.75, 0), 1.25, 0.14, Color(LAVA, 1.0), 18)
	g.add_lamp(Vector3(0, 2.4, 0), LAVA, 80.0, 16.0)
	g.add_box_solid(Vector3(0, height * 0.55, 0), Vector3(4.4, height * 0.7, 4.4))
	g.pop()


# --- Spulen und Pylone -------------------------------------------------------

## Glühende Spule in einem Glaszylinder.
func coil(base: Vector3, radius: float, height: float, color := AMBER, turns := 7) -> void:
	g.push(base)
	for y: float in [0.0, height]:
		lathe(Surface.ARMOR, Vector3(0, y - 0.4, 0), [Vector2(0.01, 0), Vector2(radius * 1.3, 0), Vector2(radius * 1.3, 0.55), Vector2(radius * 1.1, 0.8), Vector2(0.01, 0.8)], 18, DARK)
	var line := PackedVector3Array()
	var steps := turns * 12
	for k in steps + 1:
		line.append(LevelGeometry.polar(radius * 0.66, TAU * k / 12.0, 0.5 + (height - 1.0) * k / steps))
	g.tube(Surface.GLOW, line, radius * 0.09, 6, Color(color, 1.0))
	g.cylinder(Surface.GLOW, Vector3(0, 0.4, 0), radius * 0.16, radius * 0.16, height - 0.8, 10, false, Color(color.lerp(Color.WHITE, 0.4), 1.0))
	g.cylinder(Surface.PANE, Vector3(0, 0.4, 0), radius * 0.95, radius * 0.95, height - 0.8, 20, false, Color(color * 0.6, 0.12))
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		works.beam(LevelGeometry.polar(radius * 1.08, a, 0), LevelGeometry.polar(radius * 1.08, a, height), radius * 0.16, DARK)
	g.add_lamp(Vector3(0, height * 0.5, 0), color, 80.0, 20.0)
	g.add_lamp(Vector3(0, height * 0.5, radius * 2.0), color, 60.0, 20.0)
	g.pop()


## Hängebrückenpylon: zwei schräge Beine, dazwischen eine Spule. Der Weg führt entlang z hindurch.
func pylon(position: Vector3, yaw: float, height := 26.0, half := 5.6, color := AMBER, accent := TEAL, drop := 0.0) -> void:
	g.push(position, yaw)
	if drop > 4.0:
		for side: float in [-1.0, 1.0]:
			buttress(Vector3(side * half * 1.2, -drop, 0), Vector3(side * half, -3.4, 0), Vector2(5.4, 7.0), Vector2(3.6, 5.4), 0.0, DARK * 1.2)
			works.beam(Vector3(-half, -drop * (0.35 + side * 0.15), 0), Vector3(half, -drop * (0.35 + side * 0.15), 0), 1.6, DARK, false, Surface.ARMOR)
	for side: float in [-1.0, 1.0]:
		buttress(Vector3(side * half, -4, 0), Vector3(side * half * 0.36, height, 0), Vector2(3.0, 4.6), Vector2(1.9, 2.8), 0.0, LIGHT)
		g.box(Surface.ARMOR, Vector3(side * half * 1.06, 1.0, 0), Vector3(3.6, 3.4, 5.6), 0.3, true, DARK)
		for z: float in [-1.0, 1.0]:
			var a := Vector3(side * half * 0.86, height * 0.2, z * 2.3)
			var b := Vector3(side * half * 0.64, height * 0.52, z * 2.0)
			kit.light_strip(a, b, Vector3(0, 0, z), color, 10.0, 0.36, 18.0)
	g.box(Surface.ARMOR, Vector3(0, height * 0.9, 0), Vector3(half * 1.3, height * 0.1, 3.6), 0.3, false, DARK)
	g.box(Surface.ARMOR, Vector3(0, height * 1.02, 0), Vector3(half * 1.05, height * 0.1, 3.4), 0.4, false, LIGHT)
	g.box(Surface.ARMOR, Vector3(0, height * 0.32, 0), Vector3(half * 1.5, 1.2, 3.2), 0.2, false, DARK)
	for z: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(-half * 0.3, height * 0.9, z * 1.82), Vector3(half * 0.3, height * 0.9, z * 1.82), Vector3(0, 0, z), accent, 12.0, 0.6, 18.0)
	coil(Vector3(0, height * 0.35, 0), minf(half * 0.32, 1.9), height * 0.48, color, 8)
	g.pop()


## Tragseil mit Hängern bis auf die Höhe [param deck_height].
func suspension(a: Vector3, b: Vector3, sag: float, deck_height: float, radius := 0.32, step := 4.0) -> void:
	var count := maxi(6, roundi(a.distance_to(b) / step))
	var line := PackedVector3Array()
	for k in count + 1:
		var t := float(k) / count
		line.append(a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
	g.tube(Surface.STEEL, line, radius, 8, DARK)
	for k in range(1, count):
		if line[k].y - deck_height > 0.8:
			g.tube(Surface.STEEL, [line[k], Vector3(line[k].x, deck_height, line[k].z)], 0.06, 5, Color(0.12, 0.12, 0.13))


## Riesiges Rohr aus Panzersegmenten, etwa unter einer Brücke.
func giant_tube(from: Vector3, to: Vector3, radius: float, lamp := AMBER) -> void:
	g.tube(Surface.ARMOR, [from, to], radius, 18, LIGHT)
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP).normalized()
	var count := maxi(1, roundi(from.distance_to(to) / 5.0))
	for k in count:
		var p := from.lerp(to, (k + 0.5) / count)
		g.tube(Surface.ARMOR, [p - along * 0.5, p + along * 0.5], radius * 1.1, 18, DARK)
		for s: float in [-1.0, 1.0]:
			var spot := p + along * 2.5 + side * s * radius * 1.0
			kit.light_strip(spot - along * 1.2, spot + along * 1.2, side * s, lamp, 8.0, 0.3, 14.0)


## Glaskuppel mit Wabenmuster.
func hex_dome(center: Vector3, radius: float, color := TEAL, flat := 0.75) -> void:
	g.push(center)
	var shape := Vector3(radius, radius * flat, radius)
	var edges: Dictionary[Vector3i, Vector3] = {}
	for face in LevelGeometry.get_icosphere(2):
		var middle := (face[0] + face[1] + face[2]).normalized()
		if middle.y > 0.0:
			g.triangle(Surface.PANE, face[0] * shape, face[1] * shape, face[2] * shape, Color(color * 0.6, 0.10))
		for k in 3:
			var key := Vector3i(((face[k] + face[(k + 1) % 3]) * 400.0).round())
			if edges.has(key):
				if minf(middle.y, edges[key].y) > -0.05:
					g.tube(Surface.GLOW, [edges[key] * shape, middle * shape], 0.045, 4, Color(color * 0.55, 1.0))
			else:
				edges[key] = middle
	g.ring(Surface.ARMOR, radius * 0.97, radius * 1.05, 0.0, 0.8, 0, TAU, 30, false, DARK)
	var hull := PackedVector3Array()
	for k in 14:
		hull.append(LevelGeometry.polar(radius, TAU * k / 14.0))
		hull.append(LevelGeometry.polar(radius * 0.75, TAU * k / 14.0, radius * flat * 0.7))
	g.add_convex_solid(hull)
	g.pop()


## Station auf Stützen: runder Bau mit Fensterband, darauf ein Turm oder eine Kuppel.
func outpost(center: Vector3, radius: float, height: float, base: float, with_dome := false, lamp := AMBER) -> void:
	g.push(center)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.7, -2.6), Vector2(radius * 1.25, -0.6), Vector2(radius * 1.25, 0.2), Vector2(0.01, 0.2)], 26, LIGHT)
	for k in 6:
		var a := TAU * k / 6.0
		buttress(LevelGeometry.polar(radius * 0.5, a, base - center.y), LevelGeometry.polar(radius * 0.8, a, -1.6), Vector2(2.0, 2.0), Vector2(1.6, 1.6), -a, DARK * 1.2, false)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var spot := LevelGeometry.polar(radius * 1.26, a, -0.2)
		var side := LevelGeometry.polar(radius * 0.1, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1, a), lamp, 6.0, 0.26, 12.0)
	if with_dome:
		hex_dome(Vector3(0, 0.2, 0), radius, TEAL)
		g.cylinder(Surface.ARMOR, Vector3(0, 0.2, 0), radius * 0.2, radius * 0.16, radius * 0.4, 12, false, DARK)
		for k in 5:
			var a := TAU * k / 5.0
			kit.crate(LevelGeometry.polar(radius * 0.55, a, 0.2), -a, Vector3(1.6, 1.2, 1.2), true)
		g.add_lamp(Vector3(0, radius * 0.45, 0), TEAL, 80.0, radius * 1.8)
	else:
		lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.92, 0.2), Vector2(radius * 0.98, 1.2)], 26, DARK)
		lathe(Surface.GLOW, Vector3.ZERO, [Vector2(radius * 0.94, 1.2), Vector2(radius * 0.94, 3.4)], 26, Color(lamp * 0.42, 1.0))
		lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.04, 3.4), Vector2(radius * 1.0, 4.6), Vector2(radius * 0.6, 5.6), Vector2(radius * 0.42, 5.8), Vector2(radius * 0.4, height), Vector2(0.01, height + 0.6)], 26, LIGHT)
		for k in 26:
			works.beam(LevelGeometry.polar(radius * 0.96, TAU * k / 26.0, 1.2), LevelGeometry.polar(radius * 0.96, TAU * k / 26.0, 3.4), 0.2, DARK)
		for k in 6:
			var a := TAU * k / 6.0
			works.beam(LevelGeometry.polar(radius * 0.42, a, 5.4), LevelGeometry.polar(radius * 0.42, a, height + 1.5), 0.7, DARK, false, Surface.ARMOR)
			var spot := LevelGeometry.polar(radius * 0.41, a + PI / 6.0)
			kit.light_strip(spot + Vector3.UP * (height * 0.55), spot + Vector3.UP * (height * 0.9), LevelGeometry.polar(1, a + PI / 6.0), lamp, 9.0, 0.5, 16.0)
		for k in 3:
			g.tube(Surface.STEEL, [LevelGeometry.polar(radius * 0.2, k * 2.1, height), LevelGeometry.polar(radius * 0.2, k * 2.1, height * (1.25 + k * 0.1))], 0.1, 5, DARK)
	g.pop()


# --- Druckanlagen ------------------------------------------------------------

## Liegender Drucktank entlang x mit Spannringen und Wannen.
func pressure_tank(position: Vector3, yaw: float, length: float, radius: float, lamp := TEAL, color := LIGHT) -> void:
	g.push(position, yaw)
	g.push(Vector3(0, radius * 1.25, 0), 0.0, 0.0, PI * 0.5)
	var h := length * 0.5
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -h - radius * 0.55), Vector2(radius * 0.55, -h - radius * 0.45), Vector2(radius * 0.9, -h - radius * 0.18), Vector2(radius, -h),
			Vector2(radius, h), Vector2(radius * 0.9, h + radius * 0.18), Vector2(radius * 0.55, h + radius * 0.45), Vector2(0.01, h + radius * 0.55)], 26, color)
	var bands := maxi(2, roundi(length / 4.0))
	for k in bands + 1:
		var y := lerpf(-h, h, float(k) / bands)
		lathe(Surface.STEEL, Vector3(0, y, 0), [Vector2(radius * 0.98, -0.35), Vector2(radius * 1.07, -0.3), Vector2(radius * 1.07, 0.3), Vector2(radius * 0.98, 0.35)], 26, BRASS if k % 2 == 0 else DARK)
	g.pop()
	for x: float in [-0.32, 0.32]:
		g.box(Surface.ARMOR, Vector3(x * length, radius * 0.35, 0), Vector3(1.4, radius * 0.7, radius * 1.9), 0.15, true, DARK)
	for z: float in [-1.0, 1.0]:
		for k in bands:
			var x := lerpf(-h, h, (k + 0.5) / bands)
			kit.light_strip(Vector3(x - 0.9, radius * 1.25, z * radius * 1.02), Vector3(x + 0.9, radius * 1.25, z * radius * 1.02), Vector3(0, 0, z), lamp, 7.0, 0.24, 12.0)
	g.add_box_solid(Vector3(0, radius * 1.25, 0), Vector3(length, radius * 2.0, radius * 1.9))
	g.pop()


## Stehender Hydraulikkolben.
func piston(base: Vector3, radius: float, height: float, stroke := 0.55, solid := true) -> void:
	g.push(base)
	var low := height * stroke
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.5, 0), Vector2(radius * 1.4, 0.8), Vector2(radius, 1.0), Vector2(radius, low), Vector2(radius * 1.16, low), Vector2(radius * 1.16, low + 0.9), Vector2(radius * 0.6, low + 0.9)], 20, DARK)
	for y: float in [0.3, 0.62, 0.94]:
		lathe(Surface.STEEL, Vector3(0, low * y, 0), [Vector2(radius, -0.26), Vector2(radius * 1.12, -0.2), Vector2(radius * 1.12, 0.2), Vector2(radius, 0.26)], 20, BRASS)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.6, low + 0.9), Vector2(radius * 0.6, height - 1.0)], 18, Color(1.7, 1.7, 1.72))
	lathe(Surface.ARMOR, Vector3(0, height - 1.0, 0), [Vector2(radius * 0.6, 0), Vector2(radius * 1.3, 0.2), Vector2(radius * 1.3, 1.0), Vector2(0.01, 1.0)], 20, DARK)
	if solid:
		g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.8, height, radius * 1.8))
	g.pop()


# --- Schwerkraft -------------------------------------------------------------

## Strahler: Ring mit vier Klauen. Über Kopf mit [param down].
func emitter(center: Vector3, radius: float, color := PLASMA, down := false) -> void:
	g.push(center, 0.0, PI if down else 0.0)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.7, -1.4), Vector2(radius * 1.05, -1.0), Vector2(radius * 1.1, 0.3), Vector2(radius * 0.9, 0.7), Vector2(radius * 0.62, 0.3), Vector2(radius * 0.6, -1.0)], 28, LIGHT)
	torus(Surface.GLOW, Vector3(0, 0.62, 0), radius * 0.76, radius * 0.045, Color(color, 1.0), 28)
	for k in 6:
		var a := TAU * k / 6.0
		g.push(LevelGeometry.polar(radius * 1.05, a), atan2(cos(a), sin(a)))
		buttress(Vector3(0, -0.6, 0.2), Vector3(0, radius * 0.5, -radius * 0.26), Vector2(radius * 0.2, radius * 0.3), Vector2(radius * 0.1, radius * 0.12), 0.0, DARK, false)
		g.pop()
	g.add_lamp(Vector3(0, 2.0, 0), color, 70.0, 16.0 + radius)
	g.pop()


## Schwebender Felsbrocken mit leuchtender Unterseite.
func floating_rock(center: Vector3, size: Vector3, color := PLASMA, surface := Surface.ROCK) -> void:
	g.rock(center, size, roundi(center.x * 3.0 + center.z * 7.0 + center.y), false, Color(0.9, 0.9, 1.0), surface, 2)
	if size.x > 5.0:
		g.add_lamp(center + Vector3.DOWN * size.y * 0.75, color, 40.0, 10.0 + size.x)


# --- Festung -----------------------------------------------------------------

func turret(position: Vector3, yaw: float, scale := 1.0, lamp := RED) -> void:
	g.push(position, yaw)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(1.7 * scale, 0), Vector2(1.4 * scale, 0.9 * scale), Vector2(0.9 * scale, 1.2 * scale), Vector2(0.9 * scale, 1.8 * scale)], 16, DARK)
	g.hexahedron(Surface.ARMOR, [Vector3(-1.4, 1.6, 1.5) * scale, Vector3(1.4, 1.6, 1.5) * scale, Vector3(1.6, 1.6, -1.8) * scale, Vector3(-1.6, 1.6, -1.8) * scale,
			Vector3(-0.8, 2.9, 0.6) * scale, Vector3(0.8, 2.9, 0.6) * scale, Vector3(1.1, 3.2, -1.6) * scale, Vector3(-1.1, 3.2, -1.6) * scale], false, LIGHT)
	for x: float in [-0.55, 0.55]:
		g.tube(Surface.STEEL, [Vector3(x, 2.2, 0.8) * scale, Vector3(x, 2.3, 4.6) * scale], 0.2 * scale, 10, DARK)
		g.tube(Surface.STEEL, [Vector3(x, 2.29, 4.2) * scale, Vector3(x, 2.3, 4.9) * scale], 0.28 * scale, 10, DARK)
	kit.light_strip(Vector3(-0.3, 2.5, 1.16) * scale, Vector3(0.3, 2.5, 1.16) * scale, Vector3(0, 0.4, 1), lamp, 6.0, 0.2, 9.0)
	g.add_box_solid(Vector3(0, 1.5, 0) * scale, Vector3(3.0, 3.0, 3.2) * scale)
	g.pop()


## Radpanzer.
func armored_car(position: Vector3, yaw := 0.0, lamp := AMBER) -> void:
	g.push(position, yaw)
	for x: float in [-1.6, 1.6]:
		for k in 4:
			g.tube(Surface.STEEL, [Vector3(x - 0.4, 0.85, 3.3 - k * 2.2), Vector3(x + 0.4, 0.85, 3.3 - k * 2.2)], 0.85, 16, DARK * 0.6)
			g.tube(Surface.ARMOR, [Vector3(x - 0.43, 0.85, 3.3 - k * 2.2), Vector3(x + 0.43, 0.85, 3.3 - k * 2.2)], 0.4, 12, LIGHT)
	g.hexahedron(Surface.ARMOR, [Vector3(-1.5, 0.9, 4.4), Vector3(1.5, 0.9, 4.4), Vector3(1.5, 0.9, -4.4), Vector3(-1.5, 0.9, -4.4),
			Vector3(-1.9, 1.9, 3.6), Vector3(1.9, 1.9, 3.6), Vector3(1.9, 1.9, -4.6), Vector3(-1.9, 1.9, -4.6)], false, LIGHT)
	g.hexahedron(Surface.ARMOR, [Vector3(-1.9, 1.9, 3.6), Vector3(1.9, 1.9, 3.6), Vector3(1.9, 1.9, -4.6), Vector3(-1.9, 1.9, -4.6),
			Vector3(-1.3, 3.1, 1.6), Vector3(1.3, 3.1, 1.6), Vector3(1.4, 3.1, -4.2), Vector3(-1.4, 3.1, -4.2)], false, LIGHT * 0.85)
	for x: float in [-1.1, 1.1]:
		kit.light_strip(Vector3(x - 0.3, 1.5, 4.0), Vector3(x + 0.3, 1.5, 4.0), Vector3(0, 0.6, 1), LevelKit.WHITE, 12.0, 0.2, 14.0)
	for side: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(side * 1.93, 1.7, 1.0), Vector3(side * 1.93, 1.7, 2.4), Vector3(side, 0, 0), lamp, 5.0, 0.14, 9.0)
	turret(Vector3(0, 2.6, -1.6), 0.0, 0.62)
	g.add_box_solid(Vector3(0, 1.7, 0), Vector3(4.0, 3.4, 9.0))
	g.pop()


## Mauerring um eine offene Arena. Der Eingang liegt bei +Z.
func rampart(radius: float, height: float, gate_width: float, color := LIGHT, lamp := AMBER, accent := TEAL, towers := 8) -> void:
	var count := 40
	var half := asin(clampf(gate_width * 0.5 / radius, 0.0, 1.0))
	for k in count:
		var a := PI * 0.5 + half + (TAU - half * 2.0) * k / count
		var b := PI * 0.5 + half + (TAU - half * 2.0) * (k + 1) / count
		var m := (a + b) * 0.5
		var width := 2.0 * (radius + 1.0) * tan((b - a) * 0.5) + 0.1
		g.push(LevelGeometry.polar(radius + 1.0, m), atan2(-cos(m), -sin(m)))
		g.box(Surface.ARMOR, Vector3(0, height * 0.5, 0), Vector3(width, height, 2.0), 0.08, true, color)
		g.box(Surface.ARMOR, Vector3(0, height + 0.4, 0), Vector3(width, 0.8, 2.6), 0.15, false, DARK)
		g.box(Surface.ARMOR, Vector3(width * 0.5, height * 0.5, 1.1), Vector3(0.7, height, 0.6), 0.12, false, DARK)
		g.box(Surface.STEEL, Vector3(0, height * 0.32, 1.05), Vector3(width * 0.62, height * 0.36, 0.2), 0.08, false, DARK * 0.8)
		if k % 2 == 0:
			kit.light_strip(Vector3(-width * 0.26, height * 0.68, 1.06), Vector3(width * 0.26, height * 0.68, 1.06), Vector3.BACK, lamp, 11.0, 0.3, 17.0)
		elif k % 4 == 1:
			kit.light_strip(Vector3(0, height * 0.2, 1.2), Vector3(0, height * 0.44, 1.2), Vector3.BACK, accent, 11.0, 0.3, 15.0)
		g.pop()
	for k in towers:
		var a := PI * 0.5 + TAU * (k + 0.5) / towers
		bastion(LevelGeometry.polar(radius + 5.5, a), atan2(-cos(a), -sin(a)), Vector3(6.5, height * (1.9 + 0.5 * (k % 2)), 6.5), lamp, color, 0.78, false)


## Bewegliche Sperrwand auf Schienen.
func barrier_wall(position: Vector3, yaw: float, width: float, height: float, lamp := AMBER) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, height * 0.5, 0), Vector3(width, height, 1.8), 0.25, true, LIGHT)
	g.box(Surface.ARMOR, Vector3(0, 0.7, 0), Vector3(width + 0.8, 1.4, 3.0), 0.25, true, DARK)
	for z: float in [-1.0, 1.0]:
		for x: float in [-0.36, 0.0, 0.36]:
			g.box(Surface.ARMOR, Vector3(x * width, height * 0.55, z * 0.95), Vector3(width * 0.2, height * 0.72, 0.4), 0.15, false, DARK)
		for x: float in [-0.18, 0.18]:
			kit.light_strip(Vector3(x * width, height * 0.25, z * 0.92), Vector3(x * width, height * 0.85, z * 0.92), Vector3(0, 0, z), lamp, 11.0, 0.32, 16.0)
	g.pop()


# --- Kern --------------------------------------------------------------------

## Wabe als Leuchtrahmen mit Glasfüllung in der xy-Ebene.
func hexagon(center: Vector3, size: float, color := AMBER, fill := 0.25) -> void:
	var points := PackedVector3Array()
	for k in 7:
		var a := TAU * k / 6.0 + PI / 6.0
		points.append(Vector3(cos(a), sin(a), 0))
	for k in 6:
		g.quad(Surface.GLOW, center + points[k] * size * 0.94, center + points[k] * size, center + points[k + 1] * size, center + points[k + 1] * size * 0.94, Color(color, 1.0), 9.0)
		g.triangle(Surface.PANE, center, center + points[k] * size * 0.94, center + points[k + 1] * size * 0.94, Color(color * 0.8, fill))


## Bogen aus Panzerrahmen und leuchtenden Waben.
func comb_arch(position: Vector3, yaw: float, radius: float, color := AMBER, wall := LIGHT) -> void:
	g.push(position, yaw)
	var center := radius * 0.35
	works.frame(LevelIndustry.arch(radius, center, 20), radius * 0.07, 1.2, 3.0, DARK, Surface.ARMOR)
	works.frame(LevelIndustry.arch(radius * 1.32, center, 20), radius * 0.09, 1.6, 3.6, wall, Surface.ARMOR)
	var count := 15
	for side: float in [1.0, -1.0]:
		g.push(Vector3(0, center, 0.0), 0.0 if side > 0.0 else PI)
		for k in count:
			var a := lerpf(-0.3, PI + 0.3, float(k) / (count - 1))
			var p := Vector3(cos(a), sin(a), 0) * radius * 1.195
			g.push(p + Vector3(0, 0, 0.6 if side > 0.0 else 0.9), 0.0, 0.0, a)
			hexagon(Vector3.ZERO, radius * 0.125, color, 0.45)
			g.pop()
			if side > 0.0 and k % 2 == 1:
				g.add_lamp(p + Vector3(0, 0, 2.5), color, 55.0, 17.0)
		g.pop()
	g.pop()


## Schlanker Obelisk mit Leuchtkanten.
func obelisk(position: Vector3, yaw: float, height: float, width := 3.0, color := AMBER, solid := true) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.6, 0), Vector3(width * 1.7, 1.2, width * 1.7), 0.2, solid, DARK)
	buttress(Vector3(0, 1.0, 0), Vector3(0, height * 0.9, 0), Vector2(width, width), Vector2(width * 0.6, width * 0.6), 0.0, LIGHT, solid)
	buttress(Vector3(0, height * 0.9, 0), Vector3(0, height, 0), Vector2(width * 0.6, width * 0.6), Vector2(0.1, 0.1), 0.0, DARK, false)
	for k in 4:
		g.push(Vector3.ZERO, k * PI * 0.5)
		var a := Vector3(0, height * 0.16, width * 0.485)
		var b := Vector3(0, height * 0.84, width * 0.32)
		kit.light_strip(a, b, Vector3(0, 0.02, 1), color, 11.0, width * 0.14, 17.0)
		g.pop()
	g.pop()


## Tesla-Turm mit gestapelten Leuchtringen.
func tesla(position: Vector3, height: float, radius := 1.6, color := PLASMA, solid := true) -> void:
	g.push(position)
	lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 1.9, 0), Vector2(radius * 1.7, 1.2), Vector2(radius, 2.0), Vector2(radius * 0.55, height * 0.45), Vector2(radius * 0.5, height)], 16, DARK)
	var rings := maxi(4, roundi(height * 0.5 / 1.3))
	for k in rings:
		var y := height * 0.46 + height * 0.5 * k / rings
		var r := radius * lerpf(1.7, 1.05, float(k) / rings)
		torus(Surface.ARMOR if k % 2 == 0 else Surface.GLOW, Vector3(0, y, 0), r if k % 2 == 0 else r * 0.86, radius * (0.22 if k % 2 == 0 else 0.13), LIGHT if k % 2 == 0 else Color(color, 1.0), 20)
	cap(Surface.GLOW, Vector3(0, height, 0), radius * 0.9, radius * 0.9, Color(color.lerp(Color.WHITE, 0.3), 1.0), 16)
	torus(Surface.ARMOR, Vector3(0, height, 0), radius * 1.05, radius * 0.2, LIGHT, 20)
	for k in 3:
		g.add_lamp(LevelGeometry.polar(radius * 2.6, TAU * k / 3.0, height * 0.75), color, 70.0, 24.0)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		kit.light_strip(LevelGeometry.polar(radius * 1.62, a, 1.3), LevelGeometry.polar(radius * 1.2, a, 1.9), LevelGeometry.polar(1, a, 0.4), color, 6.0, 0.4, 10.0)
	if solid:
		g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 2.4, height, radius * 2.4))
	g.pop()


## Senkrechter Schacht mit Lichtkern, Ringen und schrägen Pfeilern: Aufzug und Erdkern.
func core_shaft(center: Vector3, radius: float, bottom: float, top: float, color := GOLD, ring_step := 12.0) -> void:
	energy_column(Vector3(center.x, bottom, center.z), radius * 0.34, top - bottom, color, 420.0)
	var count := maxi(1, floori((top - bottom) / ring_step))
	for k in count:
		var y := bottom + ring_step * (k + 0.5)
		if absf(y - center.y) < 3.5:
			continue
		var r := radius * (0.72 + 0.16 * (k % 2))
		g.push(Vector3(center.x, y, center.z))
		lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(r * 0.84, -0.8), Vector2(r, -1.0), Vector2(r * 1.06, 0.0), Vector2(r, 1.0), Vector2(r * 0.84, 0.8), Vector2(r * 0.84, -0.8)], 28, LIGHT)
		torus(Surface.GLOW, Vector3.ZERO, r * 0.82, 0.18, Color(color, 1.0), 28)
		g.pop()


## Verwehte Säulen aus Dampf.
func steam(foot: Vector3, height := 7.0, width := 3.0, color := Color(0.10, 0.095, 0.09)) -> void:
	works.light_shaft(foot, height, width, color, Color.BLACK, 0.8)


# --- Arena -------------------------------------------------------------------

## Boden einer Bossarena mit Ringen und Leuchtfeldern. Baut um den Ursprung.
func arena_floor(radius: float, lamp := AMBER, hot := true, second := Color.BLACK) -> void:
	g.ring(Surface.PLATES, 0.0, radius + 0.8, -1.2, 0.0, 0, TAU, 60, true)
	kit.paint_ring(Vector3.ZERO, radius * 0.30, 0.4, 0, TAU, HAZARD)
	kit.paint_ring(Vector3.ZERO, radius * 0.82, 0.24)
	for k in 20:
		var a := TAU * (k + 0.5) / 20.0
		var p := LevelGeometry.polar(radius * 0.88, a, 0.03)
		var t := LevelGeometry.polar(0.9, a + PI * 0.5)
		kit.light_strip(p - t, p + t, Vector3.UP, second if second != Color.BLACK and k % 2 == 0 else lamp, 7.0, 0.26, 10.0)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		var p := LevelGeometry.polar(radius * 0.56, a)
		if not hot:
			works.grate(p, Vector2(4.4, 3.0))
		else:
			hot_grate(p, Vector2(4.4, 3.0), lamp)


## Rost, unter dem die Glut steht.
func hot_grate(center: Vector3, size: Vector2, color := LAVA) -> void:
	var h := size * 0.5
	var up := Vector3.UP * 0.02
	g.quad(Surface.ENERGY, center + Vector3(-h.x, 0, h.y) + up, center + Vector3(h.x, 0, h.y) + up, center + Vector3(h.x, 0, -h.y) + up, center + Vector3(-h.x, 0, -h.y) + up, Color(color * 0.85, 1.0), 9.0)
	for k in roundi(size.x / 0.4) + 1:
		g.box(Surface.STEEL, center + Vector3(-h.x + k * 0.4, 0.04, 0), Vector3(0.13, 0.05, size.y), 0.0, false, DARK)
	for z: float in [-1.0, -0.33, 0.33, 1.0]:
		g.box(Surface.STEEL, center + Vector3(0, 0.045, z * h.y), Vector3(size.x + 0.1, 0.05, 0.14), 0.0, false, DARK)
	g.add_lamp(center + Vector3.UP * 1.2, color, 26.0, 11.0)


## Deckungen am Rand der Arena, der Eingang (+Z) bleibt frei.
func arena_props(radius: float, count := 7, lamp := AMBER) -> void:
	for k in count:
		var a := PI * 0.5 + TAU * (k + 1.0) / (count + 1.0)
		var p := LevelGeometry.polar(radius * 0.93, a)
		var yaw := atan2(-cos(a), -sin(a))
		match k % 3:
			0: kit.crate_stack(p, yaw)
			1: kit.barrier(p, yaw)
			2: kit.bollard(p, 2.6, lamp)


## Mächtige Säule aus Rippen mit leuchtendem Kern, begehbar umrundet von einem Ringsteg.
func lift_column(center: Vector3, radius: float, bottom: float, top: float, color := GOLD, ribs := 12, band := 11.0) -> void:
	g.push(Vector3(center.x, bottom, center.z))
	var height := top - bottom
	g.cylinder(Surface.GLOW, Vector3.ZERO, radius * 0.80, radius * 0.80, height - 0.4, 24, false, Color(color * 0.62, 1.0))
	for k in ribs:
		var a := TAU * k / ribs
		works.beam(LevelGeometry.polar(radius * 0.9, a), LevelGeometry.polar(radius * 0.9, a, height), radius * (0.24 if k % 3 == 0 else 0.15), DARK * 1.2, false, Surface.ARMOR)
	var count := maxi(1, roundi(height / band))
	for k in count + 1:
		var y := height * k / count
		lathe(Surface.ARMOR, Vector3(0, y, 0), [Vector2(radius * 0.85, -1.1), Vector2(radius * 1.02, -0.9), Vector2(radius * 1.02, 0.9), Vector2(radius * 0.85, 1.1)], 24, LIGHT if k % 2 == 0 else DARK)
		if k < count:
			for m in 4:
				g.add_lamp(LevelGeometry.polar(radius + 2.5, TAU * (m + 0.5) / 4.0, y + height / count * 0.5), color, 150.0, 26.0)
	g.pop()
	var hull := PackedVector3Array()
	for k in 16:
		hull.append(Vector3(center.x, bottom, center.z) + LevelGeometry.polar(radius, TAU * k / 16.0))
		hull.append(Vector3(center.x, top, center.z) + LevelGeometry.polar(radius, TAU * k / 16.0))
	g.add_convex_solid(hull)


## Schwebender Riesenring aus Panzersegmenten mit Leuchtbändern, etwa um einen Reaktor.
func orbit_ring(center: Vector3, radius: float, tilt := 0.0, yaw := 0.0, color := PLASMA, segments := 20) -> void:
	g.push(center, yaw, tilt)
	for k in segments:
		var a := TAU * k / segments
		var b := TAU * (k + 0.86) / segments
		works.beam(LevelGeometry.polar(radius, a), LevelGeometry.polar(radius, b), radius * 0.06, LIGHT if k % 3 else DARK, false, Surface.ARMOR)
	torus(Surface.GLOW, Vector3.ZERO, radius * 0.955, 0.12, Color(color, 1.0), 48)
	g.pop()
	for k in 6:
		g.add_lamp(center + LevelGeometry.polar(radius * 0.9, TAU * k / 6.0), color, 90.0, 26.0)


## Leitstand mit Fensterfront auf einem Sockel, vorn +Z.
func control_room(position: Vector3, yaw: float, width := 12.0, lift := 5.0, color := TEAL) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, lift * 0.5, -3.4), Vector3(width, lift, 6.0), 0.3, true, DARK * 1.2)
	g.box(Surface.ARMOR, Vector3(0, lift + 0.2, -2.6), Vector3(width + 1.6, 0.9, 8.6), 0.2, true, LIGHT)
	g.box(Surface.ARMOR, Vector3(0, lift + 5.0, -2.6), Vector3(width + 1.6, 1.6, 8.8), 0.4, true, LIGHT)
	g.box(Surface.ARMOR, Vector3(0, lift + 2.6, -6.4), Vector3(width, 4.4, 0.6), 0.1, true, DARK)
	g.quad(Surface.GLOW, Vector3(-width * 0.48, lift + 1.0, -6.0), Vector3(width * 0.48, lift + 1.0, -6.0), Vector3(width * 0.48, lift + 4.2, -6.0), Vector3(-width * 0.48, lift + 4.2, -6.0), Color(color * 0.16, 1.0), 9.0)
	var panes := roundi(width / 2.4)
	for k in panes + 1:
		var x := (float(k) / panes - 0.5) * width
		works.beam(Vector3(x, lift + 0.6, 1.2), Vector3(x, lift + 4.4, 0.6), 0.24, DARK)
		if k < panes:
			var next := x + width / panes
			g.quad(Surface.PANE, Vector3(x, lift + 0.6, 1.2), Vector3(next, lift + 0.6, 1.2), Vector3(next, lift + 4.4, 0.6), Vector3(x, lift + 4.4, 0.6), Color(color * 0.5, 0.16), 9.0)
			if k % 2 == 0:
				kit.console(Vector3((x + next) * 0.5, lift + 0.65, -5.0), 0.0, 2.0, color)
	for x: float in [-0.3, 0.3]:
		kit.light_strip(Vector3(x * width - 1.0, lift + 4.1, -2.0), Vector3(x * width + 1.0, lift + 4.1, -2.0), Vector3.DOWN, color, 14.0, 0.4, 14.0)
		kit.light_strip(Vector3(x * width - 1.0, lift + 5.0, 1.84), Vector3(x * width + 1.0, lift + 5.0, 1.84), Vector3.BACK, AMBER, 9.0, 0.3, 14.0)
		kit.light_strip(Vector3(x * width - 0.8, lift * 0.55, -0.38), Vector3(x * width + 0.8, lift * 0.55, -0.38), Vector3.BACK, AMBER, 8.0, 0.3, 13.0)
	g.pop()


## Rolltor aus Panzerlamellen, halb geöffnet. Reine Kulisse, dahinter ein beleuchteter Gang.
func shutter(position: Vector3, yaw: float, width := 11.0, height := 8.0, lamp := AMBER) -> void:
	g.push(position, yaw)
	works.frame(LevelIndustry.chamfer(width, height, 2.0), 1.6, 1.2, 3.0, LIGHT, Surface.ARMOR)
	works.tunnel(LevelIndustry.chamfer(width, height, 2.0), 12.0, 4.0, 0.4, DARK * 1.4, lamp, Surface.ARMOR)
	g.box(Surface.PLATES, Vector3(0, -0.4, -6), Vector3(width, 0.8, 12), 0.0, true)
	g.box(Surface.ARMOR, Vector3(0, height * 0.5, -12), Vector3(width, height, 0.6), 0.1, true, DARK)
	for row in 2:
		for k in 4:
			var x := ((k + 0.5) / 4.0 - 0.5) * width * 0.98
			g.hexahedron(Surface.ARMOR, [Vector3(x - width * 0.115, height * (0.42 + row * 0.27), 0.9), Vector3(x + width * 0.115, height * (0.42 + row * 0.27), 0.9), Vector3(x + width * 0.115, height * (0.42 + row * 0.27), -0.2), Vector3(x - width * 0.115, height * (0.42 + row * 0.27), -0.2),
					Vector3(x - width * 0.115, height * (0.66 + row * 0.27), 0.4), Vector3(x + width * 0.115, height * (0.66 + row * 0.27), 0.4), Vector3(x + width * 0.115, height * (0.66 + row * 0.27), -0.2), Vector3(x - width * 0.115, height * (0.66 + row * 0.27), -0.2)], true, LIGHT)
		kit.light_strip(Vector3(-width * 0.4, height * (0.41 + row * 0.27), 0.5), Vector3(width * 0.4, height * (0.41 + row * 0.27), 0.5), Vector3.DOWN, lamp, 12.0, 0.4, 14.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0.2), Vector3(width, height, 1.0))
	g.pop()

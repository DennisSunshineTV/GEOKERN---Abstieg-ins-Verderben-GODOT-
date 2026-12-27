class_name LevelIndustry
extends RefCounted
## Bergbau und Schwerindustrie: Stege, Tunnel, Gleise, Krane, Fahrzeuge, Höhlen.
##
## Wie im LevelKit steht jeder Baustein auf seiner Position und zeigt mit +Z nach vorn.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const YELLOW := LevelKit.YELLOW
const AMBER := LevelKit.AMBER
const HAZARD := LevelKit.HAZARD
const RUST := Color(0.95, 0.66, 0.45)
const BLUE := Color(0.34, 0.72, 0.95)
const LEFT := 1
const RIGHT := 2

var g: LevelGeometry
var kit: LevelKit
## Stege ohne Gitterfelder, für Beläge, die darüber gelegt werden
var plain_decks := false


func _init(geometry: LevelGeometry, level_kit: LevelKit) -> void:
	g = geometry
	kit = level_kit


## Drehung, mit der -Z von [param from] nach [param to] zeigt.
static func yaw_to(from: Vector3, to: Vector3) -> float:
	return atan2(from.x - to.x, from.z - to.z)


# --- Träger und Stege --------------------------------------------------------

## Vierkantträger zwischen zwei Punkten.
func beam(a: Vector3, b: Vector3, thickness := 0.2, color := DARK, solid := false,
		surface := Surface.STEEL) -> void:
	var d := b - a
	var length := d.length()
	g.push(a, atan2(-d.x, -d.z), asin(clampf(d.y / length, -1.0, 1.0)))
	# Fachwerk besteht aus Tausenden Streben. Dünne bleiben kantig und grob unterteilt, das
	# sieht niemand und spart in manchen Leveln die Hälfte aller Dreiecke.
	var is_thin := thickness < 0.3
	var before := g.coarseness
	g.coarseness = before * (2.5 if is_thin else 1.6)
	g.box(surface, Vector3(0, 0, -length * 0.5), Vector3(thickness, thickness, length), 0.0 if is_thin else 0.02, solid, color)
	g.coarseness = before
	g.pop()


## Stahlsteg mit Gitterrost, Fachwerk und Geländer. Oberkante liegt auf den Punkten.
func deck(from: Vector3, to: Vector3, width := 4.0, rails := LEFT | RIGHT, truss := 1.4,
		lit := true) -> void:
	var d := to - from
	var length := d.length()
	g.push(from, yaw_to(from, to), asin(d.y / length))
	g.box(Surface.PLATES, Vector3(0, -0.1, -length * 0.5), Vector3(width, 0.2, length), 0.03, true)
	var fields := maxi(1, roundi(length / 3.4))
	for k in 0 if plain_decks else fields:
		var z := -length * (k + 0.5) / fields
		var h := Vector2(width * 0.27, length / fields * 0.5 - 0.25)
		g.quad(Surface.GRATE, Vector3(-h.x, 0.02, z + h.y), Vector3(h.x, 0.02, z + h.y), Vector3(h.x, 0.02, z - h.y), Vector3(-h.x, 0.02, z - h.y))
	for side: float in [-1.0, 1.0]:
		var x := side * width * 0.5
		g.box(Surface.STEEL, Vector3(x, -0.24, -length * 0.5), Vector3(0.2, 0.6, length), 0.04, false, DARK)
		if truss > 0.0:
			beam(Vector3(x, -truss, -0.2), Vector3(x, -truss, 0.2 - length), 0.16)
			for k in fields:
				var a := -length * k / fields
				var b := -length * (k + 1) / fields
				var up := k % 2 == 0
				beam(Vector3(x, -0.45 if up else -truss, a), Vector3(x, -truss if up else -0.45, b), 0.11)
		if rails & (LEFT if side < 0.0 else RIGHT):
			kit.railing([Vector3(x - side * 0.08, 0, -0.1), Vector3(x - side * 0.08, 0, 0.1 - length)], kit.rail, false)
			if lit:
				for k in range(1, fields, 2):
					var z := -length * k / fields
					var outward := Vector3(-side, 0, 0)
					kit.light_strip(Vector3(x - side * 0.1, 0.18, z - 0.4), Vector3(x - side * 0.1, 0.18, z + 0.4), outward, AMBER, 4.0, 0.09, 6.5, k % 5 == 1)
	g.pop()


## Steg mit Bruchstellen zum Überspringen. [param breaks] sind Anteile der Strecke.
func broken_deck(from: Vector3, to: Vector3, breaks: Array[float], width := 4.0, truss := 1.4,
		gap := 2.2) -> void:
	var length := from.distance_to(to)
	var along := (to - from) / length
	var start := 0.0
	for k in breaks.size() + 1:
		var end := length if k == breaks.size() else breaks[k] * length - gap * 0.5
		deck(from + along * start, from + along * end, width, LEFT | RIGHT, truss)
		start = end + gap


## Runder Steg um ein Bauwerk. An den Winkeln in [param openings] bleibt das Geländer offen.
func ring_walk(center: Vector3, inner: float, outer: float, openings: Array[float]) -> void:
	g.push(center)
	g.ring(Surface.PLATES, inner, outer, -0.4, 0.0, 0, TAU, 40, true)
	g.ring(Surface.STEEL, outer - 0.1, outer + 0.15, -0.7, 0.06, 0, TAU, 40, false, DARK)
	var steps := roundi(TAU * outer / 1.6)
	for k in steps:
		var a := TAU * k / steps
		var b := TAU * (k + 1) / steps
		var is_open := false
		for angle in openings:
			if absf(wrapf((a + b) * 0.5 - angle, -PI, PI)) * outer < 2.9:
				is_open = true
		if is_open:
			continue
		kit.railing([LevelGeometry.polar(outer - 0.15, a), LevelGeometry.polar(outer - 0.15, b)])
		if k % 4 == 0:
			var spot := LevelGeometry.polar(outer - 0.28, (a + b) * 0.5, 0.16)
			var side := LevelGeometry.polar(0.4, (a + b) * 0.5 + PI * 0.5)
			kit.light_strip(spot - side, spot + side, -LevelGeometry.polar(1.0, (a + b) * 0.5), AMBER, 5.0, 0.1, 7.0)
	g.pop()


## Fester Boden aus Stahlplatten mit Randträger.
func platform(center: Vector3, size: Vector2, thickness := 0.8, surface := Surface.PLATES) -> void:
	g.box(surface, center + Vector3.DOWN * thickness * 0.5, Vector3(size.x, thickness, size.y), 0.05, true)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, center + Vector3(side * size.x * 0.5, -thickness * 0.55, 0), Vector3(0.3, thickness, size.y + 0.3), 0.05, false, DARK)
		g.box(Surface.STEEL, center + Vector3(0, -thickness * 0.55, side * size.y * 0.5), Vector3(size.x + 0.3, thickness, 0.3), 0.05, false, DARK)


## In den Boden eingelassener Gitterrost.
func grate(center: Vector3, size: Vector2) -> void:
	var h := size * 0.5
	g.quad(Surface.GRATE, center + Vector3(-h.x, 0.02, h.y), center + Vector3(h.x, 0.02, h.y),
			center + Vector3(h.x, 0.02, -h.y), center + Vector3(-h.x, 0.02, -h.y))
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, center + Vector3(side * h.x, 0.02, 0), Vector3(0.12, 0.05, size.y), 0.01, false, DARK)


## Fachwerkturm unter einem Steg. [param top] ist die Mitte der Oberkante.
func trestle(top: Vector3, height: float, size := Vector2(3.0, 2.0), yaw := 0.0,
		color := DARK) -> void:
	g.push(top + Vector3.DOWN * height, yaw)
	var corners: Array[Vector3] = [Vector3(-size.x, 0, size.y) * 0.5, Vector3(size.x, 0, size.y) * 0.5,
			Vector3(size.x, 0, -size.y) * 0.5, Vector3(-size.x, 0, -size.y) * 0.5]
	var floors := maxi(1, roundi(height / maxf(size.x, 2.4)))
	for k in 4:
		var a := corners[k]
		var b := corners[(k + 1) % 4]
		beam(a, a + Vector3.UP * height, 0.34, color)
		for f in floors:
			var low := Vector3.UP * height * f / floors
			var high := Vector3.UP * height * (f + 1) / floors
			beam(a + high, b + high, 0.16, color)
			if (f + k) % 2 == 0:
				beam(a + low, b + high, 0.13, color)
			else:
				beam(b + low, a + high, 0.13, color)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(size.x + 0.3, height, size.y + 0.3))
	g.pop()


# --- Tunnel ------------------------------------------------------------------

## Bogenprofil von rechts unten nach links unten, Boden auf y = 0.
static func arch(radius: float, center_y: float, segments := 14) -> PackedVector2Array:
	var low := asin(clampf(-center_y / radius, -1.0, 1.0))
	var points := PackedVector2Array()
	for k in segments + 1:
		var a := lerpf(low, PI - low, float(k) / segments)
		points.append(Vector2(cos(a) * radius, center_y + sin(a) * radius))
	return points


## Eckiges Profil mit abgeschrägten oberen Ecken.
static func chamfer(width: float, height: float, cut: float) -> PackedVector2Array:
	var w := width * 0.5
	return PackedVector2Array([Vector2(w, 0), Vector2(w, height - cut), Vector2(w - cut, height),
			Vector2(cut - w, height), Vector2(-w, height - cut), Vector2(-w, 0)])


static func _grown(profile: PackedVector2Array, offset: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in profile.size():
		var before := (profile[k] - profile[maxi(k - 1, 0)]).normalized()
		var after := (profile[mini(k + 1, profile.size() - 1)] - profile[k]).normalized()
		var along := (before + after).normalized()
		var stretch := 1.0 / maxf(along.dot(after if after else before), 0.5)
		points.append(profile[k] + Vector2(along.y, -along.x) * offset * stretch)
	points[0].y = profile[0].y
	points[-1].y = profile[-1].y
	return points


## Rahmen aus einem Profil: Vorderseite, Innen- und Außenfläche. Vorn ist +Z.
func frame(profile: PackedVector2Array, thickness: float, front: float, depth: float,
		color := LIGHT, surface := Surface.CONCRETE, solid := true) -> void:
	var outer := _grown(profile, thickness)
	var back := front - depth
	for k in profile.size() - 1:
		var a := profile[k]
		var b := profile[k + 1]
		var c := outer[k + 1]
		var d := outer[k]
		g.quad(surface, _at(a, front), _at(d, front), _at(c, front), _at(b, front), color)
		g.quad(surface, _at(d, back), _at(a, back), _at(b, back), _at(c, back), color)
		g.quad(surface, _at(a, back), _at(a, front), _at(b, front), _at(b, back), color)
		g.quad(surface, _at(d, front), _at(d, back), _at(c, back), _at(c, front), color)
		if solid:
			g.add_convex_solid([_at(a, front), _at(b, front), _at(c, front), _at(d, front),
					_at(a, back), _at(b, back), _at(c, back), _at(d, back)])


static func _at(point: Vector2, z: float) -> Vector3:
	return Vector3(point.x, point.y, z)


## Tunnelröhre von z = 0 bis -length mit Rippen, Leitungen und Lampen.
func tunnel(profile: PackedVector2Array, length: float, rib_step := 6.0, rib := 0.5,
		color := Color.WHITE, lamp := AMBER, surface := Surface.CONCRETE) -> void:
	var outer := _grown(profile, 0.8)
	var count := profile.size() - 1
	for k in count:
		var a := profile[k]
		var b := profile[k + 1]
		g.quad(surface, _at(a, -length), _at(a, 0), _at(b, 0), _at(b, -length), color)
		g.add_convex_solid([_at(a, 0), _at(b, 0), _at(outer[k], 0), _at(outer[k + 1], 0),
				_at(a, -length), _at(b, -length), _at(outer[k], -length), _at(outer[k + 1], -length)])
	var ribs := maxi(1, roundi(length / rib_step))
	var inner := _grown(profile, -rib)
	for r in ribs:
		var z := -length * (r + 0.5) / ribs
		frame(inner, rib + 0.1, z + 0.45, 0.9, LIGHT if r % 2 == 0 else color, surface, true)
		# Lampen links, rechts und oben im Wechsel
		var at_left := r % 2 == 0
		for part: Array in [[0.24 if at_left else 0.76, 9.0], [0.5, 7.0]]:
			var place: float = part[0] * count
			var k := clampi(int(place), 0, count - 1)
			var spot := profile[k].lerp(profile[k + 1], place - k)
			var along := (profile[k + 1] - profile[k]).normalized()
			var inward := Vector3(-along.y, along.x, 0)
			var from := _at(spot, z - length / ribs * 0.5) + inward * 0.03
			var half := Vector3(along.x, along.y, 0) * 0.9 if part[0] != 0.5 else Vector3(0, 0, 1.1)
			kit.light_strip(from - half, from + half, inward, lamp, part[1], 0.2, 13.0, r == ribs - 2)
	for side: float in [-1.0, 1.0]:
		var foot := profile[0] if side > 0.0 else profile[-1]
		var x := foot.x - side * (rib + 0.3)
		kit.pipe([Vector3(x, 0.35, -0.5), Vector3(x, 0.35, 0.5 - length)], 0.16, DARK, true)


## Außenhaut einer frei stehenden Röhre von z = 0 bis -length, mit Spanten.
func shell(profile: PackedVector2Array, offset: float, length: float, color := LIGHT, surface := Surface.ARMOR) -> void:
	var outer := _grown(profile, offset)
	for k in outer.size() - 1:
		g.quad(surface, _at(outer[k], 0), _at(outer[k], -length), _at(outer[k + 1], -length), _at(outer[k + 1], 0), color)
	var ribs := maxi(1, roundi(length / 6.0))
	for r in ribs:
		frame(outer, 0.5, -length * (r + 0.5) / ribs + 0.6, 1.2, DARK, surface, false)


# --- Gleise und Fahrzeuge ----------------------------------------------------

## Schienen mit Schwellen, flach genug zum Darüberlaufen.
func track(points: PackedVector3Array, gauge := 1.6) -> void:
	var curve := Curve3D.new()
	for k in points.size():
		var tangent := (points[mini(k + 1, points.size() - 1)] - points[maxi(k - 1, 0)]) / 5.5
		curve.add_point(points[k], -tangent, tangent)
	var length := curve.get_baked_length()
	var count := roundi(length / 0.9)
	var previous := Transform3D()
	for k in count + 1:
		var spot := curve.sample_baked(length * k / count)
		var ahead := curve.sample_baked(minf(length * k / count + 0.3, length))
		var behind := curve.sample_baked(maxf(length * k / count - 0.3, 0.0))
		var yaw := yaw_to(behind, ahead)
		var frame_here := Transform3D(Basis(Vector3.UP, yaw), spot)
		g.push(spot, yaw)
		g.box(Surface.STEEL, Vector3(0, 0.0, 0), Vector3(gauge + 1.0, 0.07, 0.26), 0.01, false, Color(0.42, 0.32, 0.25))
		g.pop()
		if k > 0 and k % 3 == 0 or k == count:
			for side: float in [-1.0, 1.0]:
				var offset := Vector3(side * gauge * 0.5, 0.06, 0)
				beam(previous * offset, frame_here * offset, 0.09, Color(1.1, 0.95, 0.85))
			previous = frame_here
		elif k == 0:
			previous = frame_here


func _wheel(center: Vector3, radius: float, width: float, color := Color(0.16, 0.16, 0.17)) -> void:
	# Achse entlang X
	g.push(center + Vector3(-width * 0.5, 0, 0), 0.0, 0.0, -PI * 0.5)
	g.cylinder(Surface.STEEL, Vector3.ZERO, radius, radius, width, 18, false, color)
	g.cylinder(Surface.STEEL, Vector3(0, width, 0), radius * 0.55, radius * 0.45, 0.08, 12, false, DARK)
	g.pop()
	g.push(center + Vector3(width * 0.5, 0, 0), 0.0, 0.0, PI * 0.5)
	g.cylinder(Surface.STEEL, Vector3(0, width - 0.01, 0), radius, radius * 0.96, 0.05, 18, false, color)
	g.cylinder(Surface.STEEL, Vector3(0, width, 0), radius * 0.55, radius * 0.45, 0.1, 12, false, DARK)
	g.pop()


## Schienenwagen, beladen mit Erz oder Behältern. Länge 5 m in Fahrtrichtung Z.
func wagon(position: Vector3, yaw := 0.0, with_ore := false, color := DARK) -> void:
	g.push(position, yaw)
	for z: float in [-1.6, 1.6]:
		for x: float in [-0.8, 0.8]:
			_wheel(Vector3(x, 0.42, z), 0.38, 0.16)
	g.box(Surface.STEEL, Vector3(0, 0.82, 0), Vector3(2.1, 0.32, 5.0), 0.05, false, YELLOW)
	if with_ore:
		g.hexahedron(Surface.STEEL, [Vector3(-0.85, 0.98, 2.1), Vector3(0.85, 0.98, 2.1), Vector3(0.85, 0.98, -2.1), Vector3(-0.85, 0.98, -2.1),
				Vector3(-1.2, 2.3, 2.45), Vector3(1.2, 2.3, 2.45), Vector3(1.2, 2.3, -2.45), Vector3(-1.2, 2.3, -2.45)], false, RUST)
		for k in 5:
			var z := -2.0 + k
			beam(Vector3(-0.88, 0.98, z), Vector3(-1.24, 2.35, z * 1.15), 0.12, RUST * 0.8)
			beam(Vector3(0.88, 0.98, z), Vector3(1.24, 2.35, z * 1.15), 0.12, RUST * 0.8)
		_ore(Vector3(0, 2.25, 0), Vector2(1.0, 2.1), 16)
	else:
		g.box(Surface.STEEL, Vector3(0, 1.85, 0), Vector3(2.1, 1.75, 4.7), 0.14, false, color)
		for z: float in [-2.1, -0.7, 0.7, 2.1]:
			g.box(Surface.STEEL, Vector3(0, 1.85, z), Vector3(2.24, 1.86, 0.16), 0.04, false, color * 1.25)
		kit.light_strip(Vector3(1.13, 1.5, -0.4), Vector3(1.13, 1.5, 0.4), Vector3.RIGHT, AMBER, 3.0, 0.1, 6.0)
		kit.light_strip(Vector3(-1.13, 1.5, -0.4), Vector3(-1.13, 1.5, 0.4), Vector3.LEFT, AMBER, 3.0, 0.1, 6.0)
	g.add_box_solid(Vector3(0, 1.38, 0), Vector3(2.3, 2.75, 5.0))
	g.pop()


func _ore(center: Vector3, half: Vector2, count: int) -> void:
	for k in count:
		var spot := center + Vector3(g.random.randf_range(-half.x, half.x) * 0.8, g.random.randf_range(-0.1, 0.25), g.random.randf_range(-half.y, half.y) * 0.9)
		var size := g.random.randf_range(0.5, 1.0)
		g.rock(spot, Vector3(size, size * 0.8, size), 40 + k, false, Color(0.45, 0.46, 0.5), Surface.ROCK, 1)


## Muldenkipper, etwa 8 m lang, Führerhaus vorn (+Z).
func dump_truck(position: Vector3, yaw := 0.0) -> void:
	g.push(position, yaw)
	for x: float in [-1.75, 1.75]:
		_wheel(Vector3(x, 1.15, 2.3), 1.15, 0.85)
		_wheel(Vector3(x, 1.15, -2.0), 1.15, 0.95)
	g.box(Surface.STEEL, Vector3(0, 1.5, 0.1), Vector3(2.0, 0.8, 7.4), 0.1, false, DARK)
	# Motorhaube mit Kühlergrill
	g.box(Surface.STEEL, Vector3(0.5, 2.25, 3.1), Vector3(2.4, 1.5, 1.7), 0.1, false, YELLOW)
	g.quad(Surface.GRATE, Vector3(-0.45, 1.65, 3.97), Vector3(1.45, 1.65, 3.97), Vector3(1.45, 2.85, 3.97), Vector3(-0.45, 2.85, 3.97), DARK)
	g.box(Surface.STEEL, Vector3(0, 1.2, 4.0), Vector3(3.9, 0.55, 0.4), 0.08, false, YELLOW * 0.9)
	g.box(Surface.STEEL, Vector3(0, 3.05, 2.9), Vector3(4.0, 0.16, 2.3), 0.04, false, YELLOW)
	# Führerhaus
	g.box(Surface.STEEL, Vector3(-1.0, 3.9, 2.5), Vector3(1.6, 1.6, 1.5), 0.08, false, YELLOW)
	g.box(Surface.GLASS, Vector3(-1.0, 4.05, 2.5), Vector3(1.4, 0.85, 1.64), 0.02, false, Color(0.7, 0.8, 0.85))
	g.box(Surface.GLASS, Vector3(-1.0, 4.05, 2.5), Vector3(1.74, 0.85, 1.25), 0.02, false, Color(0.7, 0.8, 0.85))
	kit.railing([Vector3(1.95, 3.13, 1.9), Vector3(1.95, 3.13, 3.95), Vector3(-0.1, 3.13, 3.95)])
	# Mulde mit Vordach
	g.hexahedron(Surface.STEEL, [Vector3(-1.5, 2.2, 1.0), Vector3(1.5, 2.2, 1.0), Vector3(1.4, 2.6, -4.2), Vector3(-1.4, 2.6, -4.2),
			Vector3(-2.3, 4.7, 1.7), Vector3(2.3, 4.7, 1.7), Vector3(2.3, 4.3, -4.8), Vector3(-2.3, 4.3, -4.8)], false, YELLOW)
	g.box(Surface.STEEL, Vector3(0, 4.85, 2.4), Vector3(4.4, 0.18, 2.2), 0.05, false, YELLOW)
	for k in 5:
		var z := 0.6 - k * 1.2
		for side: float in [-1.0, 1.0]:
			beam(Vector3(side * 1.52, 2.35, z), Vector3(side * 2.36, 4.5, z + 0.1), 0.18, YELLOW * 0.75)
	for x: float in [-1.55, 1.55]:
		kit.light_strip(Vector3(x - 0.22, 1.55, 4.21), Vector3(x + 0.22, 1.55, 4.21), Vector3.BACK, LevelKit.WHITE, 12.0, 0.24, 14.0)
	g.add_box_solid(Vector3(0, 2.3, -0.2), Vector3(4.4, 4.6, 8.6))
	g.pop()


# --- Große Maschinen ---------------------------------------------------------

## Bohrkopf einer Tunnelmaschine: Scheibe mit Schneidarmen, zeigt nach +Z.
func cutter_wheel(center: Vector3, radius: float, arms := 10) -> void:
	g.push(center)
	g.push(Vector3(0, 0, -2.0), 0.0, PI * 0.5)
	g.cylinder(Surface.STEEL, Vector3.ZERO, radius, radius * 0.96, 2.0, 40, true, DARK * 0.8)
	g.cylinder(Surface.STEEL, Vector3(0, 2.0, 0), radius * 0.3, radius * 0.26, 2.2, 24, false, RUST)
	g.cylinder(Surface.STEEL, Vector3(0, 4.2, 0), radius * 0.16, radius * 0.12, 0.7, 20, false, DARK)
	g.pop()
	for k in arms:
		g.push(Vector3.ZERO, 0.0, 0.0, TAU * k / arms)
		var w := radius * 0.2
		g.hexahedron(Surface.STEEL, [Vector3(-w * 0.55, radius * 0.26, 1.5), Vector3(w * 0.55, radius * 0.26, 1.5), Vector3(w * 0.55, radius * 0.26, 0), Vector3(-w * 0.55, radius * 0.26, 0),
				Vector3(-w * 1.15, radius * 1.02, 1.1), Vector3(w * 1.15, radius * 1.02, 1.1), Vector3(w * 1.15, radius * 1.02, 0), Vector3(-w * 1.15, radius * 1.02, 0)], false, RUST)
		for m in 3:
			var y := radius * (0.42 + 0.21 * m)
			g.box(Surface.STEEL, Vector3(0, y, 1.45), Vector3(w * (1.0 + m * 0.35), radius * 0.15, 0.7), 0.12, false, DARK * (1.0 + 0.2 * (m % 2)))
		g.box(Surface.STEEL, Vector3(w * 0.5, radius * 1.03, 0.9), Vector3(w * 0.5, radius * 0.09, 1.6), 0.1, false, RUST * 1.2)
		g.box(Surface.STEEL, Vector3(-w * 0.5, radius * 1.03, 0.9), Vector3(w * 0.5, radius * 0.09, 1.6), 0.1, false, RUST * 1.2)
		if k % 2 == 0:
			kit.light_strip(Vector3(w * 1.7, radius * 0.6, 0.02), Vector3(w * 2.0, radius * 0.82, 0.02), Vector3.BACK, AMBER, 12.0, 0.35, 14.0, k == 4)
		g.pop()
	g.pop()


## Schaufelrad mit Ausleger. Das Rad steht in der YZ-Ebene, der Ausleger führt nach -Z.
func bucket_wheel(center: Vector3, yaw: float, radius: float, boom: float) -> void:
	g.push(center, yaw)
	g.push(Vector3(-0.9, 0, 0), 0.0, 0.0, -PI * 0.5)
	g.cylinder(Surface.STEEL, Vector3.ZERO, radius * 0.86, radius * 0.86, 1.8, 32, true, RUST)
	g.cylinder(Surface.STEEL, Vector3(0, -0.5, 0), radius * 0.34, radius * 0.34, 2.8, 20, false, DARK)
	g.pop()
	for k in 12:
		g.push(Vector3.ZERO, 0.0, TAU * k / 12.0)
		g.hexahedron(Surface.STEEL, [Vector3(-1.2, radius * 0.82, 0.9), Vector3(1.2, radius * 0.82, 0.9), Vector3(1.2, radius * 0.82, -0.9), Vector3(-1.2, radius * 0.82, -0.9),
				Vector3(-1.4, radius * 1.12, 1.3), Vector3(1.4, radius * 1.12, 1.3), Vector3(1.4, radius * 1.04, -0.5), Vector3(-1.4, radius * 1.04, -0.5)], false, YELLOW * 0.85)
		for side: float in [-1.0, 1.0]:
			beam(Vector3(side * 0.98, radius * 0.3, 0), Vector3(side * 0.98, radius * 0.84, 0), 0.34, YELLOW * 0.7)
		g.pop()
	for side: float in [-1.0, 1.0]:
		var x := side * 1.9
		beam(Vector3(x, 0, 0), Vector3(x, 0.5, -boom), 0.5, YELLOW)
		beam(Vector3(x, 2.4, -radius - 1.0), Vector3(x, 3.4, -boom), 0.4, YELLOW)
		var fields := roundi(boom / 3.0)
		for k in range(2, fields):
			var a := -boom * k / fields
			var b := -boom * (k + 1) / fields
			beam(Vector3(x, 0.3, a), Vector3(x, 3.0, b), 0.2, YELLOW * 0.8)
			beam(Vector3(x, 0.3, b), Vector3(x, 3.0, b), 0.2, YELLOW * 0.8)
	kit.light_strip(Vector3(-1.3, 1.6, -radius - 1.2), Vector3(1.3, 1.6, -radius - 1.2), Vector3.BACK, LevelKit.WHITE, 16.0, 0.3, 18.0)
	g.pop()


## Turmdrehkran. Der Ausleger zeigt nach -Z und trägt eine Kiste.
func crane(position: Vector3, yaw: float, height: float, reach: float, drop := 6.0) -> void:
	g.push(position, yaw)
	trestle(Vector3(0, height, 0), height, Vector2(2.2, 2.2), 0.0, YELLOW)
	g.box(Surface.STEEL, Vector3(0, height + 0.6, 0), Vector3(2.8, 1.2, 2.8), 0.12, false, DARK)
	g.box(Surface.STEEL, Vector3(1.9, height + 0.9, -0.8), Vector3(1.3, 1.6, 1.6), 0.08, false, YELLOW)
	g.box(Surface.CONCRETE, Vector3(0, height + 1.4, 5.0), Vector3(2.2, 1.8, 2.0), 0.1, false, DARK)
	for x: float in [-0.7, 0.7]:
		beam(Vector3(x, height + 1.3, 5.5), Vector3(x, height + 1.3, -reach), 0.22, YELLOW)
	beam(Vector3(0, height + 3.0, 1.0), Vector3(0, height + 2.6, -reach), 0.2, YELLOW)
	var fields := roundi(reach / 1.8)
	for k in fields:
		var a := -reach * k / fields
		var b := -reach * (k + 1) / fields
		for x: float in [-0.7, 0.7]:
			beam(Vector3(x, height + 1.3, a), Vector3(0, height + 2.8, (a + b) * 0.5), 0.1, YELLOW)
			beam(Vector3(0, height + 2.8, (a + b) * 0.5), Vector3(x, height + 1.3, b), 0.1, YELLOW)
	hanging_load(Vector3(0, height + 1.2, -reach * 0.82), drop)
	kit.light_strip(Vector3(-0.3, height + 1.1, -reach * 0.98), Vector3(0.3, height + 1.1, -reach * 0.98), Vector3.DOWN, LevelKit.RED, 8.0, 0.2, 9.0)
	g.pop()


## Last am Haken: Rolle, Seile und Kiste.
func hanging_load(top: Vector3, drop: float, solid := false) -> void:
	g.push(top)
	g.box(Surface.STEEL, Vector3(0, -0.4, 0), Vector3(1.3, 0.8, 1.3), 0.1, false, YELLOW)
	for x: float in [-0.25, 0.25]:
		g.tube(Surface.STEEL, [Vector3(x, 0, 0), Vector3(x, -drop + 2.2, 0)], 0.05, 5, Color(0.12, 0.12, 0.13))
	g.box(Surface.STEEL, Vector3(0, -drop + 2.0, 0), Vector3(0.7, 0.7, 0.7), 0.1, false, YELLOW)
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.6, 0.6]:
			g.tube(Surface.STEEL, [Vector3(0, -drop + 1.8, 0), Vector3(x, -drop, z)], 0.035, 5, Color(0.12, 0.12, 0.13))
	kit.crate(Vector3(0, -drop - 1.3, 0), 0.0, Vector3(2.6, 1.3, 1.5), true, YELLOW)
	if solid:
		g.add_box_solid(Vector3(0, -drop - 0.65, 0), Vector3(2.6, 1.3, 1.5))
	g.pop()


## Flutlichtmast mit sichtbarem Lichtkegel. Leuchtet nach +Z.
func floodlight(position: Vector3, yaw: float, height := 11.0, color := LevelKit.WHITE) -> void:
	g.push(position, yaw)
	trestle(Vector3(0, height, 0), height, Vector2(1.1, 1.1))
	g.box(Surface.CONCRETE, Vector3(0, 0.5, 0), Vector3(2.0, 1.0, 2.0), 0.1, true, LIGHT)
	g.push(Vector3(0, height + 0.8, 0.3), 0.0, 0.45)
	g.box(Surface.STEEL, Vector3.ZERO, Vector3(3.2, 1.7, 0.3), 0.06, false, DARK)
	for k in 8:
		var x := -1.17 + (k % 4) * 0.78
		var y := -0.4 + (k / 4) * 0.8
		g.quad(Surface.GLOW, Vector3(x - 0.29, y - 0.29, 0.17), Vector3(x + 0.29, y - 0.29, 0.17), Vector3(x + 0.29, y + 0.29, 0.17), Vector3(x - 0.29, y + 0.29, 0.17), color, 4.0)
	g.add_lamp(Vector3(0, 0, 1.0), color, 130.0, 34.0, Vector3.BACK)
	g.pop()
	light_cone(Vector3(0, height + 0.8, 0.6), Vector3(0, -0.52, 1).normalized(), 14.0, 4.0, color * 0.14)
	g.pop()


## Roter Warnpfosten.
func beacon(position: Vector3) -> void:
	g.push(position)
	g.box(Surface.STEEL, Vector3(0, 0.3, 0), Vector3(0.7, 0.6, 0.7), 0.06, true, DARK)
	g.box(Surface.STEEL, Vector3(0, 1.4, 0), Vector3(0.28, 2.2, 0.28), 0.04, true, DARK)
	for k in 4:
		g.push(Vector3(0, 2.62, 0), k * PI * 0.5)
		g.quad(Surface.GLOW, Vector3(-0.13, -0.14, 0.13), Vector3(0.13, -0.14, 0.13),
				Vector3(0.13, 0.14, 0.13), Vector3(-0.13, 0.14, 0.13), LevelKit.RED, 4.0)
		g.pop()
	g.box(Surface.STEEL, Vector3(0, 2.8, 0), Vector3(0.4, 0.08, 0.4), 0.02, false, DARK)
	g.add_lamp(Vector3(0, 2.6, 0), LevelKit.RED, 12.0, 10.0)
	g.pop()


# --- Licht und Dunst ---------------------------------------------------------

## Kegel aus gekreuzten Lichtflächen.
func light_cone(from: Vector3, direction: Vector3, length: float, radius: float, color: Color) -> void:
	var side := direction.cross(Vector3.UP).normalized()
	var up := side.cross(direction)
	var bright := Color(color, 0.5)
	var dark := Color(0, 0, 0, 0.5)
	for k in 3:
		var across := side.rotated(direction, PI * k / 3.0)
		var end := from + direction * length
		for s: float in [-1.0, 1.0]:
			g.sheet(Surface.BEAM, [from, from + across * s * 0.6, end + across * s * radius, end], [bright, dark, dark, dark])


## Senkrechter Vorhang aus Licht, Dunst oder Wasser zwischen zwei Bodenpunkten. [param flow]
## 0 = stürzt herab, 0,5 = ruhig, 1 = steigt auf.
func curtain(a: Vector3, b: Vector3, height: float, bottom: Color, top := Color.BLACK, flow := 0.5) -> void:
	var middle := (a + b) * 0.5
	var up := Vector3.UP * height
	var dark := Color(0, 0, 0, flow)
	var low := Color(bottom, flow)
	var high := Color(top, flow)
	g.sheet(Surface.BEAM, [a, middle, middle + up, a + up], [dark, low, high, dark], 2, 10)
	g.sheet(Surface.BEAM, [middle, b, b + up, middle + up], [low, dark, dark, high], 2, 10)


## Lichtkegel durch eine Öffnung in der Decke. Mit [param flow] ungleich 0,5 strömt stattdessen
## Dunst auf oder ab.
func light_shaft(foot: Vector3, height: float, width: float, bottom: Color, top := Color.BLACK, flow := 0.5) -> void:
	if is_equal_approx(flow, 0.5):
		var color := bottom.lerp(top, 0.7) * 0.95
		# Alle Strahlen eines Levels fallen gleich schräg ein.
		var lean := Vector3(0.10, 0, -0.07) * height
		for k in 3:
			var off := LevelGeometry.polar(maxf(width, height * 0.22) * (0.0 if k == 0 else 0.34), k * 2.4 + foot.x)
			var size: float = maxf(width, height * 0.22) * [0.85, 0.50, 0.38][k]
			g.shaft(foot + off * 1.3 - lean, foot + off + lean + Vector3.UP * height, size, size * 0.55, color * (1.0 - 0.1 * k))
		return
	for k in 3:
		var across := Vector3.RIGHT.rotated(Vector3.UP, PI * k / 3.0 + 0.3) * width * 0.5
		curtain(foot - across, foot + across, height, bottom, top, flow)


# --- Fels --------------------------------------------------------------------

## Geschlossene Höhle: Wand und Decke aus einem Stück. [param skylight] ist der Anteil
## der offenen Decke (0 = geschlossen). [param skip] lässt Öffnungen für Tunnel frei.
func cavern(center: Vector3, radii: Vector2, height: float, skylight := 0.0, roughness := 3.0,
		skip := Callable(), color := Color.WHITE, seed_value := 1, step := 2.8, squareness := 0.55,
		surface := Surface.ROCK) -> void:
	var noise := rock_noise(seed_value)
	var around := roundi((radii.x + radii.y) * 3.4 / step)
	var wall := maxi(2, roundi(height * 0.7 / step))
	var roof := maxi(2, roundi(minf(radii.x, radii.y) / (step * 1.4)))
	# Offene Decken bekommen einen Kragen nach oben, sonst wirkt der Rand dünn wie Papier.
	var collar := 3 if skylight > 0.0 else 0
	var at := func(i: int, j: int) -> Vector3:
		# i läuft so herum, dass die Innenseite sichtbar ist
		var angle := TAU * (i % around) / around
		var c := cos(angle)
		var s := sin(angle)
		var shape := Vector2(signf(c) * pow(absf(c), squareness), signf(s) * pow(absf(s), squareness))
		var scale := 1.0
		var y := 0.0
		var t := clampf(float(j - wall) / roof, 0.0, 1.0)
		if j <= wall:
			y = height * 0.7 * j / wall
		else:
			scale = lerpf(1.0, skylight, t) * (1.0 + maxi(j - wall - roof, 0) * 0.05)
			y = height * (0.7 + 0.3 * sin(t * PI * 0.5)) + maxi(j - wall - roof, 0) * step
		var p := Vector3(shape.x * radii.x * scale, y, shape.y * radii.y * scale)
		var shift := rock_shift(noise, center + p, roughness * clampf(0.35 + y / height, 0.35, 1.0)) * Vector3(1, 0.6 if j > 0 else 0.0, 1)
		# Quer zur Fläche nur wenig verschieben. Sonst faltet sich der Fels über sich selbst
		# und einzelne Dreiecke zeigen nach oben.
		var outward := Vector3(shape.x * radii.y, 0, shape.y * radii.x).normalized()
		if j > wall and j <= wall + roof:
			outward = outward.lerp(Vector3.UP, minf(t * 3.0, 1.0)).normalized()
		var across := outward * shift.dot(outward)
		return center + p + across + (shift - across).limit_length(step * 0.35)
	g.rock_sheet(around, wall + roof + collar, at, skip, color, surface)


## Felswand entlang einer Linie. Sichtbar von der Seite, von der aus die Linie nach
## rechts läuft. [param lean] kippt die Oberkante nach hinten (Meter).
func cliff(line: PackedVector3Array, height: float, lean := 4.0, roughness := 3.0, skip := Callable(),
		color := Color.WHITE, seed_value := 1, step := 2.8, surface := Surface.ROCK) -> void:
	var noise := rock_noise(seed_value)
	var curve := Curve3D.new()
	for point in line:
		curve.add_point(point)
	var length := curve.get_baked_length()
	var nu := maxi(2, roundi(length / step))
	var nv := maxi(2, roundi(height / step))
	var at := func(i: int, j: int) -> Vector3:
		var d := length * i / nu
		var p := curve.sample_baked(d)
		var along := (curve.sample_baked(minf(d + 0.5, length)) - curve.sample_baked(maxf(d - 0.5, 0.0))).normalized()
		var back := Vector3.UP.cross(along)
		var t := float(j) / nv
		p += Vector3.UP * height * t + back * lean * t
		return p + rock_shift(noise, p, roughness * lerpf(0.4, 1.0, t)) * Vector3(1, 0.6 if j > 0 else 0.0, 1)
	g.rock_sheet(nu, nv, at, skip, color, surface)


static func rock_noise(seed_value: int) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.045
	noise.fractal_octaves = 3
	noise.fractal_gain = 0.55
	return noise


static func rock_shift(noise: FastNoiseLite, p: Vector3, amount: float) -> Vector3:
	# Waagerecht gestaucht, dadurch entstehen senkrechte Rippen wie an echten Klippen.
	var q := p * Vector3(1.6, 0.55, 1.6)
	return Vector3(noise.get_noise_3dv(q), noise.get_noise_3dv(q + Vector3(70, 0, 0)), noise.get_noise_3dv(q + Vector3(0, 0, 130))) * amount * 1.8


## Unebener Boden mit Kollision. [param height] liefert zu (x, z) die Höhe.
func ground(area: Rect2, height: Callable, step := 2.5, color := Color.WHITE, surface := Surface.ROCK) -> void:
	g.terrain(surface, area, step, height, true, color)


## Bucht in der Schachtwand: beleuchteter Raum mit Balkon davor. Öffnet nach +Z.
func ledge(position: Vector3, yaw: float, width := 8.0, depth := 4.0, rails := true, lit := true) -> void:
	g.push(position, yaw)
	platform(Vector3(0, 0, depth * 0.5), Vector2(width, depth), 0.6)
	platform(Vector3(0, 0, -2.6), Vector2(width - 1.0, 5.2), 0.5)
	var profile := chamfer(width - 2.0, 3.6, 0.9)
	frame(profile, 0.8, 0.35, 0.9, LIGHT, Surface.STEEL)
	tunnel(profile, 5.0, 2.5, 0.2, DARK, LevelKit.WHITE if lit else AMBER, Surface.STEEL)
	g.box(Surface.STEEL, Vector3(0, 1.9, -5.2), Vector3(width, 4.2, 0.4), 0.05, true, DARK)
	for x: float in [-1.0, 1.0]:
		beam(Vector3(x * width * 0.42, -0.6, depth - 0.3), Vector3(x * width * 0.42, -3.6, 0), 0.24)
		kit.light_strip(Vector3(x * (width * 0.5 - 0.6), 1.2, 0.38), Vector3(x * (width * 0.5 - 0.6), 2.4, 0.38), Vector3.BACK, AMBER, 8.0, 0.16, 11.0)
	kit.console(Vector3(-width * 0.2, 0, -4.4), 0.0, 1.8, LevelKit.TEAL, lit)
	kit.crate(Vector3(width * 0.25, 0, -4.0), 0.2)
	if rails:
		kit.railing([Vector3(-width * 0.5 + 0.1, 0, 0.6), Vector3(-width * 0.5 + 0.1, 0, depth - 0.1), Vector3(width * 0.5 - 0.1, 0, depth - 0.1), Vector3(width * 0.5 - 0.1, 0, 0.6)])
	g.pop()

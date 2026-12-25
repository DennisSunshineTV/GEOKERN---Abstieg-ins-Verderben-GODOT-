class_name LevelRuins
extends RefCounted
## Überreste der Stadt: Autowracks, Hochhausgerippe, Hochstraße, Laternen und Schilder.
##
## Wie im LevelKit steht jeder Baustein auf seiner Position und zeigt mit +Z nach vorn.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT

## Felder der Schildertafel (tools/textures/sign_atlas.gd).
enum Sign { RESTRICTED, CORE_BANNER, RADIATION, HAZARD, GEOKERN, SECTOR_1, TO_GATE, EVACUATION,
		TURN_BACK, IT_LIVES, NOTICE, SECTOR_2, TO_SHAFT, SECTOR_3, LONG_BANNER, STRIPES }

const PAINTS: Array[Color] = [Color(1.0, 0.98, 0.92), Color(0.62, 0.74, 0.86), Color(0.86, 0.58, 0.46),
		Color(0.70, 0.76, 0.62), Color(0.55, 0.55, 0.57)]

var g: LevelGeometry
var kit: LevelKit
var nature: LevelNature
var _wall := FastNoiseLite.new()


func _init(geometry: LevelGeometry, level_kit: LevelKit) -> void:
	g = geometry
	kit = level_kit
	nature = level_kit.nature
	_wall.frequency = 0.16
	_wall.seed = 3


# --- Schilder ----------------------------------------------------------------

## Aufschrift auf einer Wand. [param center] liegt auf der Fläche, vorn ist +Z.
func decal(kind: Sign, center: Vector3, yaw: float, width: float, tone := Color.WHITE, pitch := 0.0) -> void:
	g.push(center, yaw, pitch)
	var h := width * 0.5
	var n := Vector3.BACK
	g.card(Surface.SIGN, [Vector3(-h, -h, 0.02), Vector3(h, -h, 0.02), Vector3(h, h, 0.02), Vector3(-h, h, 0.02)],
			[n, n, n, n], get_cell(kind), Color(tone, 0.0), Color(tone, 0.0), 3, 3)
	g.pop()


static func get_cell(kind: Sign) -> Rect2:
	return Rect2(Vector2(kind % 4, kind / 4) * 0.25, Vector2.ONE * 0.25).grow(-0.0015)


## Blechschild auf zwei Pfosten.
func signpost(kind: Sign, position: Vector3, yaw: float, width := 2.2, height := 1.6) -> void:
	g.push(position, yaw, g.random.randf_range(-0.05, 0.05), g.random.randf_range(-0.10, 0.10))
	for side: float in [-0.7, 0.7]:
		g.tube(Surface.RUST, [Vector3(side * width * 0.5, -0.1, -0.06), Vector3(side * width * 0.5, height + width * 0.32, -0.06)], 0.035, 6, DARK)
	g.box(Surface.RUST, Vector3(0, height, 0), Vector3(width * 0.96, width * 0.58, 0.03), 0.0, false, DARK)
	decal(kind, Vector3(0, height, 0.0), 0.0, width)
	g.pop()


# --- Fahrzeuge ---------------------------------------------------------------

## Ausgebranntes Auto, 4,5 m lang. Vorn ist +Z.
func car(position: Vector3, yaw := 0.0, paint := 0, tall := false) -> void:
	var color := PAINTS[paint % PAINTS.size()]
	var black := Color(0.05, 0.05, 0.055)
	g.push(position, yaw, g.random.randf_range(-0.02, 0.02), g.random.randf_range(-0.035, 0.035))
	# Karosserie: Querschnitte von hinten nach vorn (z, halbe Breite, Unterkante, Oberkante)
	var body: Array[PackedVector3Array] = []
	for s: Array in [[-2.24, 0.60, 0.42, 0.62], [-2.20, 0.78, 0.34, 0.80], [-2.05, 0.86, 0.30, 0.93], [-1.45, 0.90, 0.28, 0.97], [-0.6, 0.91, 0.26, 0.96],
			[0.4, 0.91, 0.26, 0.93], [0.95, 0.90, 0.27, 0.91], [1.55, 0.88, 0.28, 0.85], [2.02, 0.84, 0.30, 0.76], [2.20, 0.76, 0.33, 0.66], [2.26, 0.58, 0.40, 0.55]]:
		body.append(_body_section(s[0], s[1], s[2], s[3]))
	g.loft(Surface.RUST, body, color)
	g.quad(Surface.STEEL, Vector3(-0.58, 0.40, 2.255), Vector3(0.58, 0.40, 2.255), Vector3(0.58, 0.57, 2.255), Vector3(-0.58, 0.57, 2.255), black, 9.0)
	g.quad(Surface.RUST, Vector3(0.60, 0.42, -2.235), Vector3(-0.60, 0.42, -2.235), Vector3(-0.60, 0.65, -2.235), Vector3(0.60, 0.65, -2.235), color, 9.0)
	# Dach und Säulen, die Scheiben sind längst herausgebrochen
	var top := 1.72 if tall else 1.43
	var back := -1.95 if tall else -1.55
	var roof: Array[PackedVector3Array] = []
	for s: Array in [[back + 0.42, 0.60, top - 0.10], [back + 0.62, 0.66, top - 0.02], [-0.4, 0.69, top], [0.18, 0.67, top - 0.02], [0.36, 0.61, top - 0.09]]:
		roof.append(PackedVector3Array([Vector3(s[1] + 0.04, s[2] - 0.09, s[0]), Vector3(s[1], s[2] - 0.02, s[0]), Vector3(s[1] * 0.7, s[2] + 0.035, s[0]), Vector3(0, s[2] + 0.05, s[0]),
				Vector3(-s[1] * 0.7, s[2] + 0.035, s[0]), Vector3(-s[1], s[2] - 0.02, s[0]), Vector3(-s[1] - 0.04, s[2] - 0.09, s[0])]))
	g.loft(Surface.RUST, roof, color)
	roof.reverse()
	g.loft(Surface.RUST, roof, black * 2.0)
	for side: float in [-1.0, 1.0]:
		for pillar: Array in [[1.02, 0.90, 0.36], [-0.42, 0.95, -0.36], [back + 0.02, 0.96, back + 0.44]]:
			g.tube(Surface.RUST, [Vector3(side * 0.83, pillar[1], pillar[0]), Vector3(side * 0.66, top - 0.08, pillar[2])], 0.042, 6, color)
		g.tube(Surface.RUST, [Vector3(side * 0.67, top - 0.08, back + 0.44), Vector3(side * 0.67, top - 0.08, 0.36)], 0.04, 6, color)
	# Innenraum: dunkle Wanne, Sitze, Lenkrad
	g.quad(Surface.STEEL, Vector3(-0.78, 1.005, 0.95), Vector3(0.78, 1.005, 0.95), Vector3(0.78, 1.005, back + 0.05), Vector3(-0.78, 1.005, back + 0.05), black, 9.0)
	for side: float in [-0.38, 0.38]:
		g.box(Surface.STEEL, Vector3(side, 1.10, -0.25), Vector3(0.48, 0.34, 0.14), 0.05, false, black * 2.2)
		g.box(Surface.STEEL, Vector3(side, 1.30, -0.29), Vector3(0.24, 0.16, 0.10), 0.03, false, black * 2.2)
	g.box(Surface.STEEL, Vector3(0, 1.06, -1.12), Vector3(1.25, 0.26, 0.16), 0.05, false, black * 2.0)
	# Türfugen, Griffe, Stoßstangen, Lampen
	for side: float in [-1.0, 1.0]:
		for z: float in [0.86, -0.38, -1.32]:
			g.box(Surface.STEEL, Vector3(side * 0.905, 0.62, z), Vector3(0.02, 0.60, 0.02), 0.0, false, black)
		for z: float in [-0.22, -1.16]:
			g.box(Surface.STEEL, Vector3(side * 0.925, 0.80, z), Vector3(0.03, 0.035, 0.15), 0.0, false, black * 3.0)
		g.box(Surface.GLASS, Vector3(side * 0.60, 0.62, 2.21), Vector3(0.34, 0.14, 0.08), 0.02, false, Color(1.5, 1.45, 1.3))
		g.box(Surface.STEEL, Vector3(side * 0.66, 0.74, -2.20), Vector3(0.26, 0.13, 0.06), 0.02, false, Color(0.55, 0.10, 0.07))
		for z: float in [1.36, -1.36]:
			_wheel(Vector3(side * 0.80, 0.30, z), side)
	g.box(Surface.STEEL, Vector3(0, 0.60, 2.24), Vector3(0.72, 0.12, 0.04), 0.01, false, black)
	g.box(Surface.STEEL, Vector3(0, 0.42, 2.25), Vector3(1.50, 0.14, 0.10), 0.03, false, black * 3.5)
	g.box(Surface.STEEL, Vector3(0, 0.46, -2.24), Vector3(1.55, 0.15, 0.10), 0.03, false, black * 3.5)
	g.add_box_solid(Vector3(0, 0.50, 0), Vector3(1.84, 1.0, 4.5))
	g.add_box_solid(Vector3(0, top * 0.5 + 0.4, -0.55), Vector3(1.45, top - 0.8, 1.9))
	g.pop()


static func _body_section(z: float, w: float, low: float, high: float) -> PackedVector3Array:
	var h := high - low
	var right: Array[Vector2] = [Vector2(w * 0.90, low), Vector2(w * 0.985, low + h * 0.14), Vector2(w, low + h * 0.45), Vector2(w * 0.985, low + h * 0.74),
			Vector2(w * 0.95, low + h * 0.90), Vector2(w * 0.84, high), Vector2(w * 0.45, high + 0.03)]
	var points := PackedVector3Array()
	for p in right:
		points.append(Vector3(p.x, p.y, z))
	points.append(Vector3(0, high + 0.04, z))
	for k in range(right.size() - 1, -1, -1):
		points.append(Vector3(-right[k].x, right[k].y, z))
	return points


func _wheel(center: Vector3, side: float) -> void:
	g.push(center, 0.0, 0.0, -PI * 0.5 * side)
	# Dunkler Radkasten, darin der platte Reifen
	g.cylinder(Surface.STEEL, Vector3(0, 0.0, 0), 0.40, 0.40, 0.118, 18, false, Color(0.03, 0.03, 0.03))
	g.cylinder(Surface.STEEL, Vector3(0, -0.06, 0), 0.31, 0.30, 0.20, 18, false, Color(0.11, 0.11, 0.115))
	g.cylinder(Surface.RUST, Vector3(0, 0.12, 0), 0.19, 0.17, 0.035, 12, false, Color(0.8, 0.75, 0.7))
	g.pop()


## Querschnitt zweier Fahrspuren mit Laternen und Autos am Rand gibt es im Level selbst.
func lamp_post(position: Vector3, yaw: float, height := 7.0, tilt := 0.0) -> void:
	g.push(position, yaw, tilt)
	g.cylinder(Surface.RUST, Vector3(0, -0.2, 0), 0.13, 0.07, height, 10, true, DARK)
	g.tube(Surface.RUST, [Vector3(0, height - 0.25, 0), Vector3(0, height + 0.25, 0.6), Vector3(0, height + 0.3, 1.7)], 0.05, 6, DARK)
	g.box(Surface.STEEL, Vector3(0, height + 0.28, 1.95), Vector3(0.26, 0.13, 0.62), 0.04, false, DARK * 0.7)
	g.box(Surface.CONCRETE, Vector3(0, 0.15, 0), Vector3(0.6, 0.3, 0.6), 0.06, true)
	g.pop()


# --- Hochhäuser --------------------------------------------------------------

## Gerippe eines Hochhauses. [param decay] 0 = fast heil, 1 = nur noch Stützen. Oben ist es
## immer stärker zerstört, dort scheint der Himmel durch.
func tower(position: Vector3, yaw: float, size: Vector3, decay := 0.5, seed_value := 1, overgrown := true) -> void:
	g.push(position, yaw)
	g.coarseness = 7.0
	var floors := maxi(3, roundi(size.y / 3.7))
	var step := size.y / floors
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.33
	var bays := Vector2i(maxi(2, roundi(size.x / 3.6)), maxi(2, roundi(size.z / 3.6)))
	# Anteil der noch stehenden Geschosse je Ecke
	var lost := func(x: float, z: float, level: int) -> bool:
		var limit := 1.0 - decay * (0.10 + 0.42 * absf(noise.get_noise_2d(x * 1.4 + 20.0, z * 1.4)) + 0.14 * (x + z))
		return float(level) / floors > limit
	var tone := Color(0.72, 0.71, 0.69)
	for f in floors + 1:
		var y := f * step
		# Decken als Streifen, damit die Bruchkante ausgefranst ist
		for k in bays.x:
			var x := (k + 0.5) / bays.x * 2.0 - 1.0
			var from := -1.0
			var to := 1.0
			if lost.call(x, 1.0, f):
				to = noise.get_noise_2d(k * 3.0, f * 2.0) * 0.8
			if lost.call(x, -1.0, f):
				from = maxf(from, noise.get_noise_2d(k * 3.0 + 50.0, f * 2.0) * 0.8)
			if lost.call(x, 0.0, f) and lost.call(x, 1.0, f) or to - from < 0.15:
				continue
			g.box(Surface.CONCRETE, Vector3(x * size.x * 0.5, y, (from + to) * 0.25 * size.z), Vector3(size.x / bays.x + 0.02, 0.42, (to - from) * 0.5 * size.z), 0.0, false, tone * 0.9)
	for side in 4:
		var is_wide := side % 2 == 0
		var count := bays.x if is_wide else bays.y
		var width := size.x if is_wide else size.z
		var depth := size.z if is_wide else size.x
		var turn := side * PI * 0.5
		g.push(Vector3.ZERO, turn)
		for k in count + 1:
			var u := float(k) / count * 2.0 - 1.0
			var here := Vector3(u, 0, 1.0).rotated(Vector3.UP, turn)
			var level := floors
			while level > 1 and lost.call(here.x, here.z, level):
				level -= 1
			var extra := step * (0.25 + 0.5 * absf(noise.get_noise_2d(k * 7.0, side * 9.0)))
			g.box(Surface.CONCRETE, Vector3(u * width * 0.5, (level * step + extra) * 0.5, depth * 0.5 - 0.3), Vector3(0.62, level * step + extra, 0.62), 0.0, false, tone * 1.08)
			if k == count:
				continue
			var middle := Vector3((k + 0.5) / count * 2.0 - 1.0, 0, 1.0).rotated(Vector3.UP, turn)
			var x := middle.dot(Vector3.RIGHT.rotated(Vector3.UP, turn)) * width * 0.5
			var half := width / count * 0.5
			for f in floors:
				if lost.call(middle.x, middle.z, f + 1):
					continue
				var state := noise.get_noise_3d(k * 5.0, f * 3.0, side * 11.0) * 0.5 + 0.5 + decay * 0.12 + float(f) / floors * 0.08
				if state > 0.70:
					continue
				_bay(x, half, f * step + 0.2, (f + 1) * step - 0.2, depth * 0.5 - 0.12, state, tone * (0.86 + 0.28 * noise.get_noise_2d(k * 13.0, f * 17.0 + side)))
		if overgrown:
			for k in count * 2:
				var u := nature.random.randf_range(-0.96, 0.9)
				var f := nature.random.randi_range(1, floors)
				var here := Vector3(u, 0, 1.0).rotated(Vector3.UP, turn)
				if lost.call(here.x, here.z, f):
					continue
				nature.hang(Vector3(u * width * 0.5, f * step + 0.15, depth * 0.5 + 0.02), Vector3(u * width * 0.5 + 2.6, f * step + 0.15, depth * 0.5 + 0.02), Vector3.BACK, nature.random.randf_range(3.0, 8.5), 0.55)
			nature.ivy(Vector3(-width * 0.5, 0, depth * 0.5), Vector3(width * 0.5, 0, depth * 0.5), size.y * 0.45, Vector3.BACK, 0.42)
		g.pop()
	# Dunkler Kern: Aufzugsschacht und Innenwände
	var core := size.y * (1.0 - decay * 0.42)
	g.box(Surface.CONCRETE, Vector3(0, core * 0.5, 0), Vector3(size.x * 0.46, core, size.z * 0.46), 0.0, false, tone * 0.40)
	g.add_box_solid(Vector3(0, core * 0.5, 0), Vector3(size.x * 0.9, core, size.z * 0.9))
	g.coarseness = 1.0
	g.pop()


## Fassadenfeld: Brüstung, Sturz, Laibung und dahinter ein dunkler Raum.
func _bay(x: float, half: float, low: float, high: float, z: float, state: float, color: Color) -> void:
	var sill := low + (high - low) * 0.32
	var lintel := low + (high - low) * 0.86
	var a := x - half + 0.28
	var b := x + half - 0.28
	g.quad(Surface.CONCRETE, Vector3(a, low, z), Vector3(b, low, z), Vector3(b, sill, z), Vector3(a, sill, z), color)
	g.quad(Surface.CONCRETE, Vector3(a, sill, z), Vector3(b, sill, z), Vector3(b, sill, z - 0.35), Vector3(a, sill, z - 0.35), color)
	if state < 0.62:
		g.quad(Surface.CONCRETE, Vector3(a, lintel, z), Vector3(b, lintel, z), Vector3(b, high, z), Vector3(a, high, z), color)
	if state < 0.56:
		var m := (a + b) * 0.5
		g.quad(Surface.CONCRETE, Vector3(m - 0.16, sill, z), Vector3(m + 0.16, sill, z), Vector3(m + 0.16, lintel, z), Vector3(m - 0.16, lintel, z), color)
	if state < 0.52:
		g.quad(Surface.GLASS, Vector3(a, sill, z - 0.3), Vector3(b, sill, z - 0.3), Vector3(b, high, z - 0.3), Vector3(a, high, z - 0.3), Color(0.7, 0.75, 0.8))


# --- Hochstraße --------------------------------------------------------------

## Fahrbahn auf Pfeilern entlang von Punkten (Oberkante). [param gaps] nennt die Felder, die
## eingestürzt sind.
func overpass(points: PackedVector3Array, width := 9.0, gaps: Array[int] = [], overgrown := true) -> void:
	var curve := Curve3D.new()
	for k in points.size():
		var tangent := (points[mini(k + 1, points.size() - 1)] - points[maxi(k - 1, 0)]) / 6.0
		curve.add_point(points[k], -tangent, tangent)
	var length := curve.get_baked_length()
	var fields := maxi(1, roundi(length / 12.0))
	g.coarseness = 2.2
	for k in fields:
		var a := curve.sample_baked(length * k / fields)
		var b := curve.sample_baked(length * (k + 1) / fields)
		var along := (b - a).normalized()
		var flat := Vector3(along.x, 0, along.z).normalized()
		var yaw := atan2(-flat.x, -flat.z)
		var across := flat.cross(Vector3.UP)
		# Pfeiler mit Kopfbalken
		g.push(Vector3(a.x, 0, a.z), yaw)
		kit.pier(Vector3.ZERO, 0.0, a.y - 1.6, Vector2(2.6, 1.7), Vector2(width * 0.62, 2.0), false, Color(0.92, 0.91, 0.88))
		g.box(Surface.CONCRETE, Vector3(0, a.y - 1.45, 0), Vector3(width * 0.96, 0.7, 2.2), 0.08, false, Color(0.9, 0.89, 0.86))
		g.pop()
		if overgrown:
			nature.ivy(Vector3(a.x, 0, a.z) - across * 1.6 - flat * 1.05, Vector3(a.x, 0, a.z) + across * 1.6 - flat * 1.05, a.y - 1.0, -flat, 0.8)
			nature.ivy(Vector3(a.x, 0, a.z) + across * 1.6 + flat * 1.05, Vector3(a.x, 0, a.z) - across * 1.6 + flat * 1.05, a.y - 1.0, flat, 0.8)
		if k in gaps:
			_fallen_span(a, b, width, yaw)
			continue
		var middle := (a + b) * 0.5
		var reach := a.distance_to(b) + 0.15
		g.push(middle, yaw, asin(clampf((b - a).normalized().y, -1.0, 1.0)))
		g.box(Surface.CONCRETE, Vector3(0, -0.45, 0), Vector3(width, 0.5, reach), 0.06, true)
		g.quad(Surface.ASPHALT, Vector3(-width * 0.5 + 0.4, -0.185, reach * 0.5), Vector3(width * 0.5 - 0.4, -0.185, reach * 0.5), Vector3(width * 0.5 - 0.4, -0.185, -reach * 0.5), Vector3(-width * 0.5 + 0.4, -0.185, -reach * 0.5))
		for x: float in [-0.36, -0.12, 0.12, 0.36]:
			g.box(Surface.CONCRETE, Vector3(x * width, -0.98, 0), Vector3(0.55, 0.75, reach), 0.04, false, Color(0.82, 0.81, 0.79))
		for side: float in [-1.0, 1.0]:
			var x := side * (width * 0.5 - 0.15)
			g.box(Surface.CONCRETE, Vector3(x, 0.12, 0), Vector3(0.38, 0.75, reach), 0.05, false, LIGHT)
			for m in 5:
				if g.random.randf() < 0.75:
					g.box(Surface.RUST, Vector3(x, 0.85, (m / 4.0 - 0.5) * reach * 0.96), Vector3(0.09, 0.75, 0.09), 0.0, false, DARK)
			g.tube(Surface.RUST, [Vector3(x, 1.18, -reach * 0.5), Vector3(x, 1.18 - g.random.randf() * 0.2, 0), Vector3(x, 1.18, reach * 0.5)], 0.045, 5, DARK)
			if overgrown:
				nature.hang(Vector3(side * width * 0.5, 0.3, -reach * 0.5), Vector3(side * width * 0.5, 0.3, reach * 0.5), Vector3(side, 0, 0), 4.6, 0.75)
		if overgrown:
			for m in 9:
				var spot := Vector3(nature.random.randf_range(-0.46, 0.46) * width, -0.18, nature.random.randf_range(-0.5, 0.5) * reach)
				if m % 3 == 0:
					nature.bush(spot, nature.random.randf_range(1.1, 2.0), m == 3)
				else:
					nature.tuft(spot, 0.8, 3)
		g.pop()
	g.coarseness = 1.0


## Eingestürztes Feld: Platte schräg am Pfeiler, Bewehrung ragt heraus.
func _fallen_span(a: Vector3, b: Vector3, width: float, yaw: float) -> void:
	var reach := a.distance_to(b)
	var pitch := -asin(clampf(a.y / reach, 0.0, 0.86))
	g.push(a + Vector3.DOWN * 0.8, yaw, pitch)
	g.box(Surface.CONCRETE, Vector3(0, -0.2, -reach * 0.48), Vector3(width * 0.94, 0.5, reach * 0.92), 0.08, true)
	for x: float in [-0.34, 0.0, 0.34]:
		g.box(Surface.CONCRETE, Vector3(x * width, -0.7, -reach * 0.46), Vector3(0.5, 0.6, reach * 0.86), 0.05, false, Color(0.82, 0.81, 0.79))
	g.pop()
	rebar(a + Vector3.DOWN * 0.5, yaw, width, 9)
	rebar(b + Vector3.DOWN * 0.5, yaw + PI, width, 9)


## Herausragende Bewehrung an einer Bruchkante, zeigt nach -Z.
func rebar(center: Vector3, yaw: float, width: float, count := 8) -> void:
	g.push(center, yaw)
	for k in count:
		var x := (g.random.randf() - 0.5) * width * 0.94
		var reach := g.random.randf_range(0.4, 1.3)
		g.tube(Surface.RUST, [Vector3(x, 0, 0.2), Vector3(x + g.random.randf_range(-0.1, 0.1), g.random.randf_range(-0.15, 0.1), -reach * 0.55),
				Vector3(x + g.random.randf_range(-0.3, 0.3), g.random.randf_range(-0.7, 0.15), -reach)], 0.022, 5, Color(0.8, 0.7, 0.6))
	g.pop()

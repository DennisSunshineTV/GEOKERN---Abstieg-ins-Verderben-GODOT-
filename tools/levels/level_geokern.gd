extends LevelPlan
## Die Maschine GEOKERN aus beweglichen Stücken (siehe GeokernMachine): die Kugel und drei
## Riesenringe. Dazu der Schacht durch alle Erdschichten für die Schlusssequenz (siehe
## Ending). Alle Stücke stehen im Ursprung und haben keine Kollision.
##
## godot --headless --path . --script res://tools/bake_level.gd -- geokern [Stück]

const FOLDER := "res://src/levels/geokern"
## Halbmesser der Kugel, siehe GeokernMachine.
const SPHERE := 36.0
const COLUMNS := 20
const ROWS := 9
## Breitengrad der Pole im Bogenmaß.
const REACH := 1.32
const EMBER := Color(1.0, 0.44, 0.10)
## Die Lampen sind fast weiß, weil das Leuchten am Ende von Rot nach Blau wechselt.
const GLEAM := Color(1.0, 0.86, 0.74)
const HULL := Color(0.82, 0.79, 0.76)


func get_parts() -> PackedStringArray:
	return ["sphere", "ring_a", "ring_b", "ring_c", "strata"]


func build_part(id: String, geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 50 + id.length() + id.unicode_at(id.length() - 1), Vector3.ZERO, -60.0)
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.9
	baker.min_sky = 0.85
	baker.damp = 0.4
	baker.cover_area = Rect2i(0, 0, 1, 1)
	# Alles steht weit weg, große Flächen brauchen keine feine Unterteilung.
	g.coarseness = 4.0
	# Kugel und Ringe sieht man immer ganz: je Material ein einziges Stück.
	if id != "strata":
		g.chunk_size = INF
	match id:
		"sphere": _sphere()
		"ring_a": _ring(47.0, 5.0, 3.0, 8)
		"ring_b": _ring(57.0, 3.6, 4.4, 6)
		"ring_c": _ring(68.0, 6.4, 3.4, 10)
		"strata": _strata(baker)


## Punkt auf der Kugel. [param along] läuft rundum, [param lift] vom Süd- zum Nordpol (-1 bis 1).
func _on_sphere(radius: float, along: float, lift: float) -> Vector3:
	return LevelGeometry.polar(radius * cos(lift * REACH), along, radius * sin(lift * REACH))


## Panzerkugel: ein Teil der Felder ist verschlossen, durch die übrigen sieht man die Glut.
func _sphere() -> void:
	for k in COLUMNS:
		var points := PackedVector3Array()
		for j in 17:
			points.append(_on_sphere(SPHERE + 0.3, TAU * k / COLUMNS, j / 8.0 - 1.0))
		g.tube(Surface.ARMOR, points, 0.62, 6, HULL * 0.8)
	for row in ROWS + 1:
		var at := _on_sphere(SPHERE + 0.2, 0.0, row * 2.0 / ROWS - 1.0)
		mantle.torus(Surface.ARMOR, Vector3(0, at.y, 0), at.x, 0.55, HULL * 0.7, 40)
	for k in COLUMNS:
		for row in ROWS:
			_panel(TAU * (k + 0.5) / COLUMNS, (row + 0.5) * 2.0 / ROWS - 1.0, row == ROWS / 2)
	# Gürtel mit Umlauf
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(37, -3.4), Vector2(40.4, -2.4), Vector2(40.4, -0.5), Vector2(38.8, 0.0), Vector2(40.4, 0.5), Vector2(40.4, 2.4), Vector2(37, 3.4)], 48, HULL * 0.9)
	mantle.torus(Surface.GLOW, Vector3.ZERO, 39.2, 0.42, Color(EMBER, 1.0), 72)
	for k in 16:
		var a := TAU * k / 16.0
		g.push(LevelGeometry.polar(40.6, a), PI * 0.5 - a)
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(4.4, 7.6, 2.4), 0.5, false, DARK if k % 2 else YELLOW * 0.9)
		_slit(Vector3(0, 2.4, 1.24), 2.6)
		_slit(Vector3(0, -2.4, 1.24), 2.6)
		g.add_lamp(Vector3(0, 14.0 if k % 2 else -14.0, 9.0), GLEAM, 420.0, 40.0)
		g.pop()
	# Pole mit den Tragsäulen
	for side: float in [-1.0, 1.0]:
		var profile := PackedVector2Array()
		for p: Vector2 in [Vector2(11.4, 33.4), Vector2(12.6, 35.6), Vector2(9.0, 38.6), Vector2(7.0, 44.0), Vector2(8.6, 46.0), Vector2(8.6, 49.0), Vector2(5.0, 51.0), Vector2(5.0, 96.0)]:
			profile.append(Vector2(p.x, p.y * side))
		if side < 0.0:
			profile.reverse()
		mantle.lathe(Surface.ARMOR, Vector3.ZERO, profile, 24, HULL * 0.75)
		mantle.torus(Surface.GLOW, Vector3(0, side * 41.0, 0), 8.1, 0.5, Color(EMBER, 1.0), 32)
		for k in 6:
			g.add_lamp(LevelGeometry.polar(17.0, TAU * k / 6.0, side * 42.0), GLEAM, 260.0, 34.0)


## Ein Feld der Kugel: Panzerplatte oder Gitter vor der Glut.
func _panel(along: float, lift: float, is_belt: bool) -> void:
	var spot := _on_sphere(SPHERE + 0.7, along, lift)
	var width := TAU * Vector2(spot.x, spot.z).length() / COLUMNS
	var height := SPHERE * REACH * 2.0 / ROWS
	g.push(spot, PI * 0.5 - along, -lift * REACH)
	if is_belt or g.random.randf() < 0.26 + absf(lift) * 0.32:
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(width * 0.90, height * 0.88, 1.5), 0.3, false, HULL * g.random.randf_range(0.7, 1.05))
		if g.random.randf() < 0.55:
			g.box(Surface.ARMOR, Vector3(0, height * 0.12, 0.8), Vector3(width * 0.5, height * 0.36, 0.9), 0.0, false, DARK * 0.8)
			_slit(Vector3(0, -height * 0.24, 0.80), width * 0.56)
	else:
		for x: float in [-0.25, 0.0, 0.25]:
			g.box(Surface.STEEL, Vector3(x * width, 0, 0), Vector3(0.34, height, 0.5), 0.0, false, DARK * 0.7)
		g.box(Surface.STEEL, Vector3(0, 0, 0.1), Vector3(width, 0.4, 0.5), 0.0, false, DARK * 0.7)
	g.pop()


func _slit(center: Vector3, width: float, height := 0.55) -> void:
	var half := Vector2(width, height) * 0.5
	g.quad(Surface.GLOW, center + Vector3(-half.x, -half.y, 0), center + Vector3(half.x, -half.y, 0),
			center + Vector3(half.x, half.y, 0), center + Vector3(-half.x, half.y, 0), Color(EMBER, 1.0), 9.0)


## Riesenring um die Hochachse: zwei Gurte, dazwischen Streben, Motorblöcke und Leuchtbänder.
func _ring(radius: float, width: float, height: float, blocks: int) -> void:
	var parts := 72
	for side: float in [-1.0, 1.0]:
		var edge := radius + side * width * 0.5
		g.ring(Surface.ARMOR, edge - 0.7, edge + 0.7, -height * 0.5, height * 0.5, 0, TAU, parts, false, HULL * 0.85)
		g.ring(Surface.GLOW, edge + side * 0.74 - 0.06, edge + side * 0.74 + 0.06, -0.28, 0.28, 0, TAU, parts, false, Color(EMBER, 1.0))
	g.ring(Surface.ARMOR, radius - width * 0.5, radius + width * 0.5, -height * 0.16, height * 0.16, 0, TAU, parts, false, DARK * 0.7)
	for k in 48:
		var a := TAU * k / 48.0
		var slant := 0.05 if k % 2 else -0.05
		for side: float in [-1.0, 1.0]:
			works.beam(LevelGeometry.polar(radius - width * 0.4, a, side * height * 0.3), LevelGeometry.polar(radius + width * 0.4, a + slant, side * height * 0.3), 0.4, DARK * 0.8)
	for k in blocks:
		var a := TAU * k / blocks
		var is_big := k % 2 == 0
		var size := Vector3(9.0 if is_big else 5.0, height * (1.9 if is_big else 1.5), width + 3.4)
		g.push(LevelGeometry.polar(radius, a), PI * 0.5 - a)
		g.box(Surface.ARMOR, Vector3.ZERO, size, 0.6, false, HULL if is_big else YELLOW * 0.85)
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(size.x * 0.6, size.y * 1.22, size.z * 0.62), 0.4, false, DARK * 0.8)
		for side: float in [0.0, PI]:
			g.push(Vector3.ZERO, side)
			for y: float in [-0.28, 0.28]:
				_slit(Vector3(0, size.y * y, size.z * 0.5 + 0.03), size.x * 0.62, 0.5)
			g.pop()
		for side: float in [-1.0, 1.0]:
			g.add_lamp(Vector3(0, side * (size.y * 0.5 + 5.0), 0), GLEAM, 200.0, 28.0)
			g.add_lamp(Vector3(size.x * side, 0, -size.z), GLEAM, 200.0, 28.0)
		g.pop()


# --- Schacht durch die Erdschichten --------------------------------------------------

## Höhe einer Schicht, siehe Ending.LAYER_HEIGHT.
const LAYER := 46.0


## Fünf Schichten übereinander, unten der Kern, oben die Kruste. Die Kamera steigt in der
## Mitte auf, darum steht alles Sehenswerte an der Wand.
func _strata(baker: LevelBaker) -> void:
	g.coarseness = 1.6
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.8
	baker.min_sky = 0.5
	var height := LAYER
	var looks: Array[Array] = [
		[Surface.MAGMA, Color(1.0, 0.86, 0.66), Color(1.0, 0.66, 0.24)],
		[Surface.ROCK, Color(0.52, 0.50, 0.58), Color(0.62, 0.50, 1.0)],
		[Surface.MAGMA, Color(0.82, 0.66, 0.58), Color(1.0, 0.40, 0.12)],
		[Surface.ROCK, Color(0.62, 0.68, 0.70), Color(0.24, 0.86, 0.92)],
		[Surface.ROCK, Color(0.80, 0.72, 0.62), Color(1.0, 0.80, 0.52)],
	]
	for k in looks.size():
		var base := k * height
		_shaft_wall(base, height, looks[k][0], looks[k][1], k)
		for m in 9:
			var a := TAU * m / 9.0 + k
			g.add_lamp(LevelGeometry.polar(8.0, a, base + height * (0.15 + 0.09 * m)), looks[k][2], 190.0, 26.0)
		if k > 0:
			_shelf(base, looks[k][1] * 0.8, looks[k][0])
	_core_layer(0.0, height)
	_crystal_layer(height, height)
	_lava_layer(height * 2.0, height)
	_station_layer(height * 3.0, height)
	_crust_layer(height * 4.0, height)


func _shaft_wall(base: float, height: float, surface: Surface, color: Color, seed_value: int) -> void:
	var line := PackedVector3Array()
	for k in 33:
		var a := TAU * k / 32.0
		line.append(LevelGeometry.polar(19.0 + 2.4 * sin(a * 3.0 + seed_value), a, base - 1.0))
	works.cliff(line, height + 3.0, 0.0, 4.2, Callable(), color, 70 + seed_value, 2.6, surface)


## Vorsprung aus Brocken an der Grenze zweier Schichten.
func _shelf(at: float, color: Color, surface: Surface) -> void:
	for k in 22:
		var a := TAU * k / 22.0 + g.random.randf() * 0.2
		var size := g.random.randf_range(3.0, 6.4)
		mantle.floating_rock(LevelGeometry.polar(18.6, a, at + g.random.randf_range(-1.4, 1.4)), Vector3(size, size * 0.6, size), Color(color, 1.0) * 0.4, surface)


func _wall_spot(a: float, y: float, inset := 0.0) -> Vector3:
	return LevelGeometry.polar(17.4 - inset, a, y)


func _core_layer(base: float, height: float) -> void:
	for k in 4:
		var y := base + 6.0 + k * 10.0
		mantle.orbit_ring(Vector3(0, y, 0), 14.6 - 0.6 * (k % 2), 0.10 * (1.0 if k % 2 else -1.0), k, Color(1.0, 0.70, 0.30), 22)
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		mantle.buttress(_wall_spot(a, base - 2.0), _wall_spot(a, base + height * 0.8, 1.0), Vector2(3.4, 4.0), Vector2(2.0, 2.4), atan2(-cos(a), -sin(a)), HULL * 0.7, false)
		var b := a + 0.5
		mantle.lava_fall(_wall_spot(b, base - 2.0), atan2(-cos(b), -sin(b)), 3.4, height * 0.9, Color(1.0, 0.62, 0.20))


func _crystal_layer(base: float, height: float) -> void:
	for k in 16:
		var a := TAU * k * 0.38
		var y := base + 4.0 + (height - 8.0) * k / 16.0
		var inward := Vector3(-cos(a), 0.55, -sin(a))
		depths.cluster(_wall_spot(a, y, 2.2), inward, g.random.randf_range(5.0, 8.4), [Color(0.62, 0.34, 1.0), Color(0.30, 0.60, 1.0), Color(0.86, 0.40, 1.0)][k % 3], 7)
		if k % 2 == 0:
			g.add_lamp(_wall_spot(a, y, 4.0), Color(0.60, 0.44, 1.0), 120.0, 18.0)


func _lava_layer(base: float, height: float) -> void:
	for k in 7:
		var a := TAU * k / 7.0
		var yaw := atan2(-cos(a), -sin(a))
		mantle.lava_fall(_wall_spot(a, base - 1.0, 0.4), yaw, 2.6 + (k % 3), height * [0.96, 0.6, 0.82][k % 3], LAVA)
		g.add_lamp(_wall_spot(a, base + height * 0.4, 5.0), LAVA, 200.0, 24.0)
		var b := a + 0.45
		mantle.floating_rock(LevelGeometry.polar(12.5, b, base + 6.0 + (k * 17 % 5) * 7.0), Vector3(3.0, 4.4, 3.0), LAVA, Surface.MAGMA)


func _station_layer(base: float, height: float) -> void:
	for k in 3:
		mantle.torus(Surface.ARMOR, Vector3(0, base + 6.0 + k * 14.0, 0), 16.6, 0.9, HULL * 0.6, 40)
		mantle.torus(Surface.GLOW, Vector3(0, base + 6.0 + k * 14.0, 0), 15.8, 0.16, Color(TEAL, 1.0), 40)
	for k in 6:
		var a := TAU * k / 6.0
		var yaw := atan2(-cos(a), -sin(a))
		mantle.bastion(_wall_spot(a, base + 1.0, -2.0), yaw, Vector3(7.0, height * [0.86, 0.6, 0.74][k % 3], 6.0), TEAL, HULL * 0.8, 0.9, false)
		var b := a + 0.52
		labs.power_tube(_wall_spot(b, base, 1.0), _wall_spot(b, base + height, 1.0), 1.3, -INF, TEAL)


func _crust_layer(base: float, height: float) -> void:
	for k in 8:
		var a := TAU * k / 8.0
		var yaw := atan2(-cos(a), -sin(a))
		kit.pipe([_wall_spot(a, base), _wall_spot(a, base + height * 0.5, 0.6), _wall_spot(a, base + height, 0.2)], 0.5, IRON_PIPE if k % 2 else DARK)
		g.push(_wall_spot(a + 0.4, base + 6.0 + (k * 13 % 4) * 9.0, 0.4), atan2(-cos(a + 0.4), -sin(a + 0.4)))
		works.ledge(Vector3.ZERO, 0.0, 7.0, 4.0, true, true)
		g.pop()
		mantle.lantern(_wall_spot(a + 0.2, base + 4.0 + k * 4.4, 1.4), 2.4, Color(1.0, 0.80, 0.52))
		for m in 3:
			var from := _wall_spot(a + m * 0.16, base + height + 2.0, 1.0)
			kit.vines(from, _wall_spot(a + m * 0.16 + 0.3, base + height + 2.0, 1.0), Vector3(-cos(a), 0, -sin(a)), 9.0, 3.0)


const IRON_PIPE := Color(0.46, 0.30, 0.22)

extends LevelPlan
## Level 39 „Sektor Null“: vergessener Hochsicherheitsbunker aus rissigem Beton. Warnlicht,
## Pulte voller Papier, der große Erdglobus, Entschlüsselungsraum, Kommandozentrale und
## die Schleuse für den letzten Abstieg.

const LAMP := Color(1.0, 0.86, 0.68)
const HOLO := Color(0.34, 0.68, 1.0)
const CEMENT := Color(0.60, 0.585, 0.56)
const ROCK := Color(0.46, 0.44, 0.42)
const OLD_RAIL := Color(0.50, 0.40, 0.30)
const WALL := 6.6

var ruins: LevelRuins


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 39, Vector3(0, 0, 16), -26.0)
	g.chunk_size = 48.0
	ruins = LevelRuins.new(g, kit)
	route.support = LevelRoute.Support.PIER
	route.accent = RED
	route.rail = OLD_RAIL
	kit.rail = OLD_RAIL
	route.stone = ROCK
	route.wall = CEMENT * 0.9
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.66
	baker.min_sky = 0.40
	baker.damp = 0.7
	baker.dress = _get_style()
	baker.ground_cover = Color(0.16, 0.16, 0.13, 0.36)
	baker.wet = 0.9

	_airlock()
	route.tunnel(14, LevelIndustry.chamfer(7.6, 6.0, 1.2), 3.0, RED, Surface.CONCRETE)
	_guard_room()
	route.checkpoint()
	_globe_walk()
	_record_room()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.deck(10)
	route.broken_deck(18, 1)
	_cipher_room()
	route.checkpoint()
	route.tunnel(20, LevelIndustry.chamfer(7.6, 6.0, 1.2), 3.0, LAMP, Surface.CONCRETE)
	route.stairs(-3.8, 5.0)
	_command_room()
	route.checkpoint()
	route.arc(20.0, -PI * 0.5, 5.0)
	route.gap(2.1)
	route.deck(12, 0.0, 5.0)
	_descent_lock()
	route.checkpoint()
	route.tunnel(16, LevelIndustry.chamfer(7.6, 6.0, 1.2), 3.0, RED, Surface.CONCRETE)
	route.checkpoint(-2.0)
	_arena()
	_hall()
	_finish(baker)


## Trockener Verfall: Papier, Betonbrocken, etwas Moos in den Ecken.
func _get_style() -> LevelDresser.Style:
	var style := LevelDresser.station()
	style.stones = 1.0
	style.stone_tint = Color(0.88, 0.85, 0.80)
	style.paper = 1.4
	style.plants = 0.25
	style.plant_kinds = [LevelNature.Plant.DRY_GRASS, LevelNature.Plant.GRASS]
	style.ivy = 0.2
	return style


# --- Bausteine ------------------------------------------------------------------

## Seitenwände und Decke eines Raums auf der Fläche um den Ursprung. Vorn und hinten
## bleiben Durchgänge, an den Seiten Fensterbänder in die Halle.
func _room(length: float, width: float, height := WALL, windows := true) -> void:
	var x := width * 0.5 + 0.1
	var z := length * 0.5 + 0.1
	for side: float in [-1.0, 1.0]:
		var openings: Array[Vector4] = []
		if windows:
			openings = [Vector4(length * 0.18, length * 0.24, 1.5, height - 1.8), Vector4(length * 0.58, length * 0.24, 1.5, height - 1.8)]
		station.wall(Vector3(side * x, 0, z), Vector3(side * x, 0, -z), height, openings, CEMENT, Surface.CONCRETE, 0.7)
		for k in 4:
			var spot := z - 1.0 - k * (length - 2.0) / 3.0
			g.box(Surface.CONCRETE, Vector3(side * (x - 0.5), height * 0.5, spot), Vector3(0.8, height, 1.0), 0.12, true, CEMENT * 0.85)
		kit.pipe([Vector3(side * (x - 0.8), height - 0.8, z - 0.6), Vector3(side * (x - 0.8), height - 0.8, -z + 0.6)], 0.16, RED * 0.55)
	for end: float in [-1.0, 1.0]:
		var door := 6.4
		station.wall(Vector3(-x, 0, end * z), Vector3(x, 0, end * z), height, [Vector4(x - door * 0.5, door, 0.0, 4.9)] as Array[Vector4], CEMENT, Surface.CONCRETE, 0.7)
		crust.alarm(Vector3(end * 4.6, 3.4, end * (z - 0.5)), PI if end > 0.0 else 0.0)
	station.ceiling(Vector3(0, height, 0), Vector2(width + 1.0, length + 1.0), 8.0, LAMP, 70.0)
	for k in 5:
		ruins.rebar(Vector3(g.random.randf_range(-0.3, 0.3) * width, height - 0.1, g.random.randf_range(-0.4, 0.4) * length), g.random.randf() * TAU, 1.4, 4)


## Pult mit zwei Bildschirmen und verstreuten Blättern.
func _workplace(position: Vector3, yaw: float, color := HOLO) -> void:
	station.desk(position, yaw, 2.8, color)
	station.papers(position + Vector3(sin(yaw), 0, cos(yaw)) * 1.6, 1.8, 8)


## Großer Globus auf einem Projektionstisch.
func _globe(position: Vector3, size: float, table: float) -> void:
	labs.holo_table(position, table, HOLO)
	_hologram(Hologram.Kind.GLOBE, position + Vector3.UP * (size + 2.0), 0.0, size)
	g.add_lamp(position + Vector3.UP * (size + 2.0), HOLO, 34.0 * size, size * 5.0)


# --- Räume ----------------------------------------------------------------------

func _airlock() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.4), PI, 7.6, 6.0, 0.0, RED, CEMENT * 1.1)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 9.6, 3.4, 0), Vector3(2.4, 8.4, 20.0), 0.3, true, CEMENT)
		crust.alarm(Vector3(x * 8.2, 3.0, 4.0), -x * PI * 0.5)
		crust.alarm(Vector3(x * 8.2, 3.0, -6.0), -x * PI * 0.5)
	works.grate(Vector3(0, 0, 0), Vector2(3.0, 14))
	kit.crate_stack(Vector3(6.0, 0, 6.8), 0.2)
	_workplace(Vector3(-6.0, 0, 1.0), PI * 0.5, RED)
	kit.rubble(Vector3(6.2, 0, -6.4), 1.8, 10, 0.7)
	g.pop()


func _guard_room() -> void:
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, route.yaw)
	_room(23, 23)
	for x: float in [-1.0, 1.0]:
		_workplace(Vector3(x * 9.0, 0, 6.6), -x * PI * 0.5, RED if x > 0.0 else HOLO)
		kit.barrier(Vector3(x * 4.6, 0, -2.0), x * 0.5, 3.0)
	crust.servers(Vector3(-9.2, 0, -5.4), PI * 0.5, 4, RED, true)
	station.shelf(Vector3(9.6, 0, -4.6), -PI * 0.5, 5.0, 4)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 14))
	g.pop()


## Bogengang um den großen Globus auf seiner Kreisschiene.
func _globe_walk() -> void:
	route.deck(6)
	var center := route.arc(18.0, PI * 0.5, 6.0)
	g.push(center, route.yaw)
	g.cylinder(Surface.CONCRETE, Vector3(0, route.base - center.y, 0), 10.5, 9.6, center.y - route.base - 1.2, 26, false, CEMENT * 0.7)
	mantle.lathe(Surface.CONCRETE, Vector3.ZERO, [Vector2(9.0, -2.6), Vector2(11.4, -1.6), Vector2(11.4, -0.8), Vector2(0.01, -0.8)], 30, CEMENT * 0.8)
	mantle.torus(Surface.STEEL, Vector3(0, -0.6, 0), 10.4, 0.18, DARK * 0.7, 48)
	mantle.torus(Surface.STEEL, Vector3(0, -0.6, 0), 9.4, 0.18, DARK * 0.7, 48)
	_globe(Vector3(0, -0.8, 0), 6.2, 5.6)
	for k in 10:
		kit.bollard(LevelGeometry.polar(8.2, TAU * k / 10.0, -0.8), 1.4, RED if k % 5 == 0 else HOLO)
	g.pop()
	route.deck(6)


## Archiv mit den verschlüsselten Forschungsaufzeichnungen.
func _record_room() -> void:
	var center := route.platform(27, 25, 0, 0.0, false)
	g.push(center, route.yaw)
	_room(27, 25)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			station.shelf(Vector3(x * 10.6, 0, 9.0 - k * 9.0), -x * PI * 0.5, 5.6, 4)
		_workplace(Vector3(x * 6.6, 0, 3.6), x * 0.3, HOLO if x < 0.0 else RED)
		kit.barrier(Vector3(x * 5.4, 0, -5.6), -x * 0.4, 3.0)
	station.papers(Vector3(0, 0, 4.0), 5.0, 26)
	works.grate(Vector3(0, 0, -2.0), Vector2(3.4, 14))
	kit.rubble(Vector3(-9.0, 0, -11.0), 1.8, 10, 0.7)
	g.pop()


## Hier liegt der Auftrag, für den ASTRAVORN gebaut wurde.
func _cipher_room() -> void:
	var center := route.platform(25, 25, 0, 0.0, false)
	g.push(center, route.yaw)
	_room(25, 25, 7.4)
	labs.holo_table(Vector3(-7.4, 0, -6.4), 2.6, HOLO)
	_hologram(Hologram.Kind.STRATA, Vector3(-7.4, 1.2, -6.4), 0.5, 0.62)
	for x: float in [-1.0, 1.0]:
		crust.servers(Vector3(x * 10.4, 0, 5.0), -x * PI * 0.5, 5, HOLO if x < 0.0 else RED, x > 0.0)
		kit.barrier(Vector3(x * 4.4, 0, 1.0), x * 0.4, 3.0)
	_workplace(Vector3(8.0, 0, -7.0), -0.5, HOLO)
	crust.cable_bundle([Vector3(-9.6, 0, 4.0), Vector3(-4.0, 0, 2.6), Vector3(2.0, 0, -1.0), Vector3(9.6, 0, 3.0)])
	works.grate(Vector3(0, 0, -2.0), Vector2(3.4, 14))
	g.pop()


## Kommandozentrale: zwei Reihen Pulte vor einem Globus, darüber die Galerie.
func _command_room() -> void:
	var center := route.platform(30, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	_room(30, 27, 9.4)
	_globe(Vector3(-8.4, 0, -10.0), 2.4, 2.4)
	for x: float in [-1.0, 1.0]:
		# Galerie über den Pulten
		g.box(Surface.CONCRETE, Vector3(x * 11.4, 4.6, 0), Vector3(4.0, 0.5, 29.0), 0.08, false, CEMENT * 0.9)
		kit.railing([Vector3(x * 9.5, 4.85, 14.2), Vector3(x * 9.5, 4.85, -14.2)], OLD_RAIL)
		for z: float in [10.0, 0.0, -10.0]:
			g.box(Surface.CONCRETE, Vector3(x * 9.7, 2.2, z), Vector3(0.7, 4.4, 0.7), 0.1, true, CEMENT * 0.85)
		crust.servers(Vector3(x * 11.9, 4.85, 5.0), -x * PI * 0.5, 4, RED, x > 0.0)
		for z: float in [9.4, 3.4]:
			_workplace(Vector3(x * 7.0, 0, z), x * 0.2, HOLO)
	kit.console(Vector3(8.6, 0, -11.6), 0.0, 3.0, RED)
	kit.barrier(Vector3(-3.4, 0, -3.8), 0.4, 3.0)
	kit.barrier(Vector3(4.2, 0, -4.6), -0.5, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 18))
	station.papers(Vector3(0, 0, 6.0), 4.0, 20)
	g.pop()


## Schleuse für den letzten Abstieg.
func _descent_lock() -> void:
	var center := route.platform(25, 25, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.vault(Vector3(0, 0, -13.0), 0.0, 4.6, 1.0, RED)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 17.0, -14, -8), -x * 0.4, Vector3(13, 34, 11), RED, CEMENT * 1.2)
		kit.console(Vector3(x * 7.6, 0, -9.6), 0.0, 2.6, RED if x > 0.0 else HOLO)
		kit.barrier(Vector3(x * 5.0, 0, 1.0), x * 0.4, 3.0)
		crust.servers(Vector3(x * 11.2, 0, 4.0), -x * PI * 0.5, 3, RED, x < 0.0)
		works.floodlight(Vector3(x * 10.8, 0, 11.0), x * 0.6, 7.0, LAMP)
	kit.paint_ring(Vector3.ZERO, 6.6, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	g.pop()


## Runder Sperrsaal mit zwei Galerien. Über der Mitte schwebt das Modell der Erde.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, LAMP, false, RED)
	var sides := 24
	var width := 2.0 * 34.0 * tan(PI / sides) + 0.1
	for k in sides:
		var a := PI * 0.5 + TAU * k / sides
		var is_gate := k == 0
		g.push(LevelGeometry.polar(34.4, a), atan2(-cos(a), -sin(a)))
		var bottom := 6.6 if is_gate else -4.0
		g.box(Surface.CONCRETE, Vector3(0, (26.0 + bottom) * 0.5, -0.2), Vector3(width, 26.0 - bottom, 1.4), 0.1, true, CEMENT * (0.86 if k % 2 else 0.95))
		g.box(Surface.CONCRETE, Vector3(width * 0.5, 11.0, 0.8), Vector3(1.4, 30.0, 1.3), 0.2, false, CEMENT * 0.7)
		if not is_gate:
			match k % 4:
				0: crust.servers(Vector3(0, 0.0, 1.1), 0.0, 5, RED if k % 8 else HOLO, k % 3 == 0)
				1, 3: crust.alarm(Vector3(0, 4.6, 0.6), 0.0)
				2:
					kit.console(Vector3(0, 0, 1.4), 0.0, 3.4, HOLO)
					station.papers(Vector3(0, 0, 3.0), 2.0, 8)
		if k % 2 == 1:
			kit.light_strip(Vector3(-2.0, 7.3, 1.4), Vector3(2.0, 7.3, 1.4), Vector3.DOWN, LAMP, 90.0, 0.6, 26.0, k % 5 == 0)
		elif k % 4 == 2:
			mantle.shutter(Vector3(0, 8.8, -0.4), 0.0, 6.0, 5.4, RED)
		g.pop()
	for height: float in [8.0, 17.0]:
		g.ring(Surface.CONCRETE, 30.6, 34.4, height, height + 0.7, 0, TAU, 48, false, CEMENT * 0.8)
		var rail := PackedVector3Array()
		for k in 49:
			rail.append(LevelGeometry.polar(30.8, TAU * k / 48.0, height + 0.7))
		kit.railing(rail, OLD_RAIL)
	mantle.torus(Surface.STEEL, Vector3(0, 24.0, 0), 13.0, 0.4, DARK * 0.7, 48)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		works.beam(LevelGeometry.polar(13.0, a, 24.0), LevelGeometry.polar(33.6, a, 25.0), 0.6, DARK, false, Surface.ARMOR)
		var spot := LevelGeometry.polar(13.0, a, 23.5)
		var side := LevelGeometry.polar(1.2, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, Vector3.DOWN, LAMP if k % 2 else RED, 70.0, 0.6, 34.0)
	_hologram(Hologram.Kind.GLOBE, Vector3(0, 20.0, 0), 0.0, 5.4)
	g.add_lamp(Vector3(0, 18, 0), HOLO, 220.0, 40.0)
	g.add_lamp(Vector3(0, 24, 0), LAMP, 420.0, 56.0)
	kit.paint_ring(Vector3.ZERO, 16.0, 0.4, 0, TAU, HAZARD)
	mantle.arena_props(30.0, 5, RED)
	g.pop()


## Die Halle, in die der Bunker gebaut wurde: roher Fels, Betonpfeiler, Warnlicht.
func _hall() -> void:
	var box := mantle.enclose(route, 38.0, 60.0, Surface.ROCK, 0.0, 6.0, ROCK * 1.1, -1, true)
	var area := Rect2(box.position.x - 40, box.position.z - 40, box.size.x + 80, box.size.z + 80)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 1.4 * sin(x * 0.09) + 1.4 * cos(z * 0.08), 8.0, ROCK * 0.6)
	# Flutlicht über den Stegen, sonst verschwindet die Halle im Schwarz
	for k in range(4, route.path.points.size() - 4, 5):
		var spot := route.path.points[k]
		if spot.distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(spot + Vector3.UP * 22.0, LAMP, 330.0, 46.0)
	var index := [0]
	_scatter(box.grow(6.0), 14, 16.0, 20.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 2 == 0:
			g.box(Surface.CONCRETE, spot + Vector3.UP * 32.0, Vector3(6.0, 68.0, 6.0), 0.5, false, CEMENT * 0.8)
			for side: float in [-1.0, 1.0]:
				kit.light_strip(spot + Vector3(side * 3.1, 34.0, -1.2), spot + Vector3(side * 3.1, 34.0, 1.2), Vector3(side, 0, 0), RED if index[0] % 4 == 0 else LAMP, 150.0, 1.0, 46.0)
		else:
			mantle.bastion(spot, yaw, Vector3(14, 46, 11), RED if index[0] % 3 == 0 else LAMP, CEMENT * 1.1)
			g.add_lamp(spot + Vector3.UP * 40.0, LAMP, 260.0, 48.0))

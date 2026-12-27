extends LevelPlan
## Level 16 „Falsches Echo“: verlassene Kommunikationsanlage voller Projektionen.
## Dunkler Korridor mit Holowänden, Relaisturm, Empfangsdeck, Spiegelgang, Protokollraum.

const COLD := Color(0.60, 0.82, 0.92)
const SHADE := Color(0.40, 0.40, 0.42)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 16, Vector3(0, 0, 16), -34.0)
	route.support = LevelRoute.Support.PIER
	route.accent = RED
	route.rail = SHADE
	kit.rail = route.rail
	route.stone = Color(0.52, 0.62, 0.68)
	route.wall = DARK
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.62
	baker.min_sky = 0.40
	baker.damp = 0.85
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.14, 0.145, 0.14, 0.36)
	baker.wet = 1.0

	_landing()
	route.holo(9.0, 7.4, 4.6)
	route.holo(20.0, 7.4, 4.6)
	route.holo(31.0, 7.4, 4.6)
	route.tunnel(38, PackedVector2Array(), 4.0, TEAL)
	_projection_deck()
	route.checkpoint()
	route.deck(14)
	var tower := route.ring(6.4, 10.4, PI * 0.5)
	labs.relay_tower(tower + Vector3.DOWN * (tower.y - route.base), 5.4, 86.0, 58.0, 17.0)
	route.deck(8)
	route.stairs(3.8)
	_receiver_deck()
	route.checkpoint()
	route.holo(8.0, 5.4, 4.0)
	route.deck(16, 0.0, 6.0)
	route.broken_deck(18, 1)
	route.holo(6.0, 5.4, 4.0)
	route.deck(12, 0.0, 6.0)
	_generator_deck()
	route.checkpoint()
	route.arc(19.0, -PI * 0.5)
	route.holo(8.0, 7.4, 4.6)
	route.holo(19.0, 7.4, 4.6)
	route.tunnel(26, PackedVector2Array(), 4.0, TEAL)
	_protocol_room()
	route.checkpoint()
	route.deck(10)
	route.tunnel(14, PackedVector2Array(), 4.0, RED)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Anlegedeck mit den ersten Gestalten hinter dem Geländer.
func _landing() -> void:
	var center := route.platform(20, 15, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.cable_bundle([Vector3(-6.4, 0, 9.0), Vector3(-5.6, 0, 3.0), Vector3(-6.0, 0, -4.0), Vector3(-5.0, 0, -9.4)], [DARK * 0.25, DARK * 0.3])
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 14))
	crust.servers(Vector3(6.4, 0, 3.0), -PI * 0.5, 3, TEAL, true)
	kit.crate_stack(Vector3(5.6, 0, -7.0), 0.2, false)
	for x: float in [-1.0, 1.0]:
		_figure_perch(Vector3(x * 12.5, -1.0, -3.0 + x * 3.0), -x * PI * 0.5, 2.2)
		crust.alarm(Vector3(x * 7.6, 2.2, 9.6), PI)
	g.pop()


## Sockel mit einer überlebensgroßen, gestörten Projektion.
func _figure_perch(spot: Vector3, yaw: float, size := 1.6) -> void:
	var foot := g.to_world(spot).y - route.base
	g.cylinder(Surface.ARMOR, spot + Vector3.DOWN * foot, 2.0, 1.5, foot - 0.4, 12, false, DARK * 0.5)
	g.cylinder(Surface.ARMOR, spot + Vector3.DOWN * 0.4, 2.0, 2.2, 0.4, 16, false, DARK * 0.6)
	mantle.torus(Surface.GLOW, spot, 1.3, 0.05, Color(TEAL, 1.0), 20)
	g.add_lamp(spot + Vector3.UP * 2.4, TEAL, 64.0, 14.0)
	_hologram(Hologram.Kind.FIGURE, spot + Vector3.UP * 0.05, yaw, size)


func _projection_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(26, 25, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		crust.great_dish(Vector3(x * 23.0, 7.0, 2.0), -x * 1.1, 8.4, TEAL)
		g.cylinder(Surface.CONCRETE, Vector3(x * 23.0, route.base - center.y, 2.0), 4.4, 3.8, 41.0, 14, false, DARK * 0.8)
		_figure_perch(Vector3(x * 15.6, -0.6, -8.0), -x * 1.2, 1.7)
		crust.servers(Vector3(x * 11.4, 0, 6.0), -x * PI * 0.5, 4, TEAL if x < 0.0 else RED, x > 0.0)
	labs.mirror(Vector3(-7.6, 0, -10.6), 0.3)
	labs.mirror(Vector3(8.0, 0, -10.4), -0.35)
	kit.barrier(Vector3(5.4, 0, 1.0), 0.5, 3.0)
	kit.crate_stack(Vector3(-5.8, 0, 4.4), 0.7, false)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	kit.paint_ring(Vector3.ZERO, 5.6, 0.3, 0, TAU, HAZARD)
	g.pop()


## Empfangsdeck: fünf Signale, drei davon sind Fälschungen.
func _receiver_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 29, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		crust.signal_mast(Vector3(x * 20.0, -6.0, -8.0), 36.0, TEAL if x > 0.0 else RED)
		g.cylinder(Surface.ARMOR, Vector3(x * 20.0, route.base - center.y, -8.0), 5.2, 4.8, center.y - 6.0 - route.base, 14, false, DARK * 0.6)
		crust.great_dish(Vector3(x * 12.0, 0, 11.4), x * 2.4, 2.4, TEAL)
		_figure_perch(Vector3(x * 18.0, -0.8, 5.0), -x * PI * 0.5, 1.9)
	crust.cable_bundle([Vector3(-12.6, 0, 6.0), Vector3(-9.0, 0, 0), Vector3(-10.0, 0, -8.0)], [DARK * 0.25, DARK * 0.3])
	works.grate(Vector3(0, 0, 0), Vector2(5.0, 5.0))
	works.grate(Vector3(0, 0, 9.0), Vector2(3.4, 8.0))
	kit.crate_stack(Vector3(11.6, 0, -11.4), 0.2)
	labs.mirror(Vector3(-11.0, 0, -12.4), 0.5)
	kit.paint_ring(Vector3.ZERO, 7.4, 0.3)
	g.pop()


## Hier stehen die Projektionsgeneratoren zwischen Spiegelwänden.
func _generator_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 27, 0, 0.0, false)
	g.push(center, yaw)
	for k in 4:
		var side := -1.0 if k % 2 == 0 else 1.0
		labs.mirror(Vector3(side * 11.6, 0, 8.6 - (k / 2) * 14.0), -side * (PI * 0.5 - 0.2), 3.6, 5.0)
	for x: float in [-1.0, 1.0]:
		_figure_perch(Vector3(x * 16.6, -0.5, 1.6), -x * PI * 0.5, 2.0)
		_figure_perch(Vector3(x * 18.0, -2.0, -10.0), -x * 1.2, 1.5)
		kit.barrier(Vector3(x * 5.6, 0, -4.6), x * 0.4, 3.0)
	crust.servers(Vector3(0.0, 0, -13.0) + Vector3.RIGHT * 8.0, 0.0, 3, RED, true)
	works.grate(Vector3(0, 0, 2.0), Vector2(4.0, 12))
	kit.crate_stack(Vector3(-9.6, 0, -11.6), 1.4)
	g.pop()


## Geschlossener Raum mit dem Notfallprotokoll.
func _protocol_room() -> void:
	route.has_railing = false
	var center := route.platform(27, 27, 0, 0.0, false)
	route.has_railing = true
	g.push(center, route.yaw)
	var tone := DARK * 0.9
	for z: float in [13.8, -13.8]:
		station.wall(Vector3(-13.9, -0.4, z), Vector3(13.9, -0.4, z), 9.0, [Vector4(10.7, 6.4, 0, 6.4)], tone, Surface.ARMOR)
	for x: float in [-13.8, 13.8]:
		station.wall(Vector3(x, -0.4, 13.8), Vector3(x, -0.4, -13.8), 9.0, [], tone, Surface.ARMOR)
	station.ceiling(Vector3(0, 8.6, 0), Vector2(27.6, 27.6), 9.0, TEAL, 40.0, 2, DARK * 0.7)
	for x: float in [-1.0, 1.0]:
		crust.servers(Vector3(x * 12.6, 0, 6.4), -x * PI * 0.5, 6, TEAL)
		crust.servers(Vector3(x * 12.6, 0, -7.4), -x * PI * 0.5, 5, RED, true)
		labs.mirror(Vector3(x * 8.4, 0, -11.8), -x * 0.4, 3.0, 4.4, RED if x > 0.0 else TEAL)
		_hologram(Hologram.Kind.FIGURE, Vector3(x * 8.0, 0.05, 1.0), -x * PI * 0.5, 1.1)
		kit.light_strip(Vector3(x * 13.36, 5.4, -3.0), Vector3(x * 13.36, 5.4, 3.0), Vector3(-x, 0, 0), RED, 20.0, 0.3, 16.0, true)
	for k in 5:
		kit.cable(Vector3(-9 + k * 4.0, 8.2, 8 - k * 3.0), Vector3(-6 + k * 3.4, 8.2, 1 - k * 1.6), 2.4 + k % 3, 0.08)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 20))
	g.pop()


## Sendeplattform unter dem großen Ring, umstellt von Gestalten: Bühne des Echozwillings.
func _arena() -> void:
	var center := route.arena(31.0)
	g.push(center, route.yaw)
	mantle.arena_floor(31.0, TEAL, false, RED)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(6, -34), Vector2(9, -16), Vector2(29, -3), Vector2(32.6, 0), Vector2(32.6, 1.0)], 40, DARK * 0.7)
	crust.parapet(31.4, 9.0, DARK * 0.7, RED)
	labs.relay_tower(Vector3(0, route.base - center.y, -56.0), 8.4, 100.0, 66.0, 24.0, TEAL, false)
	for x: float in [-1.0, 1.0]:
		crust.great_dish(Vector3(x * 44.0, 12.0, -22.0), -x * 0.9, 13.0, TEAL)
		g.cylinder(Surface.CONCRETE, Vector3(x * 44.0, route.base - center.y, -22.0), 7.0, 6.0, center.y + 12.0 - route.base, 14, false, DARK * 0.7)
		crust.great_dish(Vector3(x * 46.0, 4.0, 14.0), -x * 1.7, 8.0, RED)
		g.cylinder(Surface.CONCRETE, Vector3(x * 46.0, route.base - center.y, 14.0), 5.0, 4.0, center.y + 4.0 - route.base, 14, false, DARK * 0.7)
	for k in 9:
		var a := PI * 0.5 + TAU * (k + 1.0) / 10.0
		_figure_perch(LevelGeometry.polar(37.0, a, -0.8), atan2(-cos(a), -sin(a)), 2.4)
	g.add_lamp(Vector3(0, 24, 0), COLD, 420.0, 54.0)
	works.light_shaft(Vector3(0, 0, -14), 115.0, 22.0, Color(0.02, 0.045, 0.05), Color(0.06, 0.12, 0.135))
	g.pop()


## Dunkle, dunstige Höhle mit weiteren Schüsseln und Masten.
func _cavern() -> void:
	var box := mantle.enclose(route, 60.0, 82.0, Surface.ROCK, 0.0, 11.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 70, box.position.z - 70, box.size.x + 140, box.size.z + 140)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.2 * sin(x * 0.07) + 2.0 * cos(z * 0.08), 7.0, route.stone * 0.55)
	var wide := box.grow(18.0)
	_scatter(wide, 6, 24.0, 28.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(34.0, 48.0)
		g.cylinder(Surface.CONCRETE, spot, 5.2, 4.0, height, 14, false, DARK * 0.7)
		crust.great_dish(spot + Vector3.UP * height, yaw, g.random.randf_range(8.0, 11.0), TEAL))
	_scatter(wide, 5, 20.0, 26.0, func(spot: Vector3, _yaw: float) -> void:
		crust.signal_mast(spot, g.random.randf_range(48.0, 66.0), RED if g.random.randf() < 0.5 else TEAL))
	_scatter(wide, 9, 13.0, 16.0, func(spot: Vector3, yaw: float) -> void:
		g.push(spot + Vector3.UP * (route.position.y - route.base - g.random.randf_range(0.0, 5.0)))
		_figure_perch(Vector3.ZERO, yaw, g.random.randf_range(2.2, 3.4))
		g.pop())
	_scatter(wide, 9, 13.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 115.0, 17.0, Color(0.015, 0.035, 0.04), Color(0.06, 0.12, 0.135))
		g.add_lamp(spot + Vector3.UP * 30.0, COLD, 330.0, 52.0))

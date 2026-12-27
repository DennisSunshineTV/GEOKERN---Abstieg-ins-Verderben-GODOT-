extends LevelPlan
## Level 6 „Signalbruch“: verlassene Kommunikationszentrale über einer blauen Schlucht.
## Serversteg, Kontrollrotunde mit Riesenschüssel, Antennendeck, Speicherraum, Sendemast.

const BLUE := LevelCrust.BLUE
const COLD := Color(0.62, 0.78, 1.0)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 6, Vector3(0, 0, 18), -34.0)
	route.support = LevelRoute.Support.TRESTLE
	route.accent = BLUE
	route.stone = Color(0.80, 0.86, 0.95)
	route.wall = DARK * 1.6
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.66
	baker.min_sky = 0.42
	baker.damp = 0.8
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.17, 0.17, 0.165, 0.38)
	baker.wet = 1.0

	_server_walk()
	route.stairs(3.8, 5.0)
	_control_deck()
	route.checkpoint()
	route.deck(20)
	route.broken_deck(26, 2, 0.6)
	_antenna_deck()
	route.checkpoint()
	route.deck(12, -0.6)
	for k in 3:
		route.gap(2.0, 0.25)
		route.slab(4.4, 0.0, 15.0)
	route.gap(2.0)
	route.deck(8)
	route.tunnel(12, PackedVector2Array(), 4.0, BLUE)
	_memory_room()
	route.checkpoint()
	route.tunnel(8, PackedVector2Array(), 4.0, BLUE)
	route.stairs(2.85)
	route.broken_deck(26, 2)
	_mast_deck()
	route.checkpoint()
	route.deck(12)
	route.tunnel(20, PackedVector2Array(), 4.0, BLUE)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Wartungssteg mit Serverschränken und dicken Kabeln (Bildvorlage, linker Rand).
func _server_walk() -> void:
	var center := route.platform(30, 12, 0, 0.0, false)
	g.push(center, route.yaw)
	g.box(Surface.CONCRETE, Vector3(-9.0, 4.0, 0), Vector3(6.0, 17.0, 31), 0.2, true, DARK * 0.9)
	g.box(Surface.CONCRETE, Vector3(-3.6, 10.4, 0), Vector3(7.0, 1.2, 31), 0.2, false, DARK * 0.8)
	crust.servers(Vector3(-5.1, 0, 4.0), PI * 0.5, 5)
	crust.servers(Vector3(-5.1, 0, -6.0), PI * 0.5, 3, BLUE, true)
	for z: float in [9.6, -1.2, -11.0]:
		g.box(Surface.CONCRETE, Vector3(-5.6, 5.0, z), Vector3(1.4, 10.0, 1.5), 0.12, true, DARK * 1.2)
		kit.light_strip(Vector3(-4.84, 4.6, z - 0.6), Vector3(-4.84, 4.6, z + 0.6), Vector3.RIGHT, AMBER, 26.0, 0.3, 16.0)
	crust.cable_bundle([Vector3(-4.0, 0, 8.0), Vector3(-2.6, 0, 4.0), Vector3(-1.4, 0, -1.0), Vector3(-1.8, 0, -6.0), Vector3(-3.8, 0, -9.0)])
	for k in 5:
		kit.cable(Vector3(-5.4, 9.8, 13.0 - k * 5.4), Vector3(-4.6, 4.8, 9.0 - k * 4.8), 1.8, 0.09)
	kit.crate_stack(Vector3(-3.8, 0, 12.6), 0.1, false)
	kit.crate_stack(Vector3(4.4, 0, -2.6), 1.6, false)
	kit.crate_stack(Vector3(4.2, 0, 11.4), 1.4)
	works.grate(Vector3(2.0, 0, -4), Vector2(2.6, 14))
	works.grate(Vector3(2.0, 0, 9), Vector2(2.6, 7))
	g.pop()


## Deck vor der Kontrollrotunde mit der großen Schüssel (Bildvorlage, Mitte).
func _control_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(26, 26, 1, 0.0, false)
	g.push(center, yaw)
	crust.rotunda(Vector3(-24.0, 0.0, -4.0), 11.0, 8.0, route.base)
	crust.great_dish(Vector3(-24.0, 11.4, -4.0), 1.1, 11.0)
	crust.great_dish(Vector3(-14.0, 8.7, 5.0), 0.4, 3.6)
	crust.great_dish(Vector3(-17.0, 8.7, -14.5), 1.9, 3.8)
	crust.servers(Vector3(-9.5, 0, -11.6), 0.0, 3)
	crust.servers(Vector3(8.0, 0, -11.6), 0.0, 4, BLUE, true)
	crust.cable_bundle([Vector3(-12.6, 0, -4), Vector3(-7.0, 0, -5.0), Vector3(-3.0, 0, -8.6), Vector3(4.0, 0, -9.6), Vector3(10.0, 0, -9.8)])
	kit.console(Vector3(-11.6, 0, 3.0), PI * 0.5, 2.4, BLUE)
	kit.console(Vector3(-11.6, 0, 6.4), PI * 0.5, 2.4, RED)
	kit.crate_stack(Vector3(9.6, 0, 10.0), 0.2)
	works.grate(Vector3(0, 0, 2), Vector2(3.0, 16))
	works.floodlight(Vector3(11.2, 0, 11.4), 3.9, 8.0, COLD)
	g.pop()


## Offenes Antennendeck, hier greifen die Sicherheitsdrohnen an.
func _antenna_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(25, 24, -1, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		crust.signal_mast(Vector3(x * 17.5, -8.0, -5.0), 30.0)
		works.trestle(Vector3(x * 17.5, -8.0, -5.0), center.y - 8.0 - route.base, Vector2(5, 5))
	crust.great_dish(Vector3(-9.6, 0, 9.4), 2.4, 2.6)
	crust.great_dish(Vector3(9.4, 0, 9.8), -2.4, 2.4)
	kit.barrier(Vector3(5.0, 0, -8.0), 0.4, 3.0)
	kit.crate_stack(Vector3(9.4, 0, -9.6), 0.3)
	kit.paint_ring(Vector3.ZERO, 6.0, 0.4, 0, TAU, HAZARD)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 4.4))
	crust.cable_bundle([Vector3(-9.4, 0, 6.6), Vector3(-8.4, 0, 0), Vector3(-9.8, 0, -8)])
	g.pop()


## Geschlossener Speicherraum voller Serverreihen, hier liegen die Bruchstücke.
func _memory_room() -> void:
	route.has_railing = false
	var center := route.platform(28, 28, 0, 0.0, false)
	route.has_railing = true
	g.push(center, route.yaw)
	var tone := DARK * 1.7
	for z: float in [14.2, -14.2]:
		station.wall(Vector3(-14.4, -0.4, z), Vector3(14.4, -0.4, z), 9.6, [Vector4(11.2, 6.4, 0, 6.4)], tone, Surface.CONCRETE)
	for x: float in [-14.2, 14.2]:
		station.wall(Vector3(x, -0.4, 14.2), Vector3(x, -0.4, -14.2), 9.6, [], tone, Surface.CONCRETE)
	station.ceiling(Vector3(0, 9.2, 0), Vector2(28.4, 28.4), 7.0, COLD, 60.0, 2, DARK)
	for x: float in [-1.0, 1.0]:
		crust.servers(Vector3(x * 13.0, 0, 8.4), -x * PI * 0.5, 6)
		crust.servers(Vector3(x * 13.0, 0, -8.4), -x * PI * 0.5, 6, BLUE if x > 0 else RED, true)
		crust.servers(Vector3(x * 8.4, 0, 3.4), PI, 3)
		crust.servers(Vector3(x * 8.4, 0, 2.1), 0.0, 3)
		crust.servers(Vector3(x * 8.4, 0, -8.6), 0.0, 3, RED if x < 0 else BLUE, true)
		kit.light_strip(Vector3(x * 13.7, 6.6, 0.0), Vector3(x * 13.7, 6.6, 3.0), Vector3(-x, 0, 0), BLUE, 26.0, 0.4, 18.0, true)
	for k in 6:
		kit.cable(Vector3(-10 + k * 4.0, 8.8, 9 - k * 3.0), Vector3(-7 + k * 3.4, 8.8, 2 - k * 1.6), 2.6 + k % 3, 0.08)
	crust.cable_bundle([Vector3(-11.4, 0, 12.0), Vector3(-6.0, 0, 10.8), Vector3(-3.4, 0, 6.0), Vector3(-3.6, 0, -4.0), Vector3(-8.0, 0, -11.6)])
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 22))
	station.papers(Vector3(2.4, 0, 5.0), 3.0, 14)
	kit.rubble(Vector3(11.0, 0, -12.0), 1.4, 9, 0.6)
	g.pop()


## Deck am Fuß des zentralen Sendemasts.
func _mast_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(26, 24, 1, 0.0, false)
	g.push(center, yaw)
	g.cylinder(Surface.ARMOR, Vector3(-20.0, route.base - center.y, 0), 9.0, 7.0, center.y - route.base, 18, false, DARK)
	crust.signal_mast(Vector3(-20.0, 0, 0), 58.0, BLUE)
	works.deck(Vector3(-11.6, 0, 0), Vector3(-15.0, 0, 0), 4.0)
	crust.servers(Vector3(-10.9, 0, 8.0), PI * 0.5, 3)
	crust.servers(Vector3(-10.9, 0, -8.0), PI * 0.5, 3)
	crust.cable_bundle([Vector3(-12.0, 0, 1.0), Vector3(-6.0, 0, 1.6), Vector3(-2.0, 0, 6.0), Vector3(-2.4, 0, 11.0)])
	kit.console(Vector3(7.0, 0, -12.0), 0.0, 3.0, BLUE)
	kit.crate_stack(Vector3(9.8, 0, 10.0), 0.4)
	works.grate(Vector3(0, 0, -3), Vector2(4.0, 8.0))
	g.pop()


## Runde Sendeplattform frei über der Schlucht: Bühne des Funkspalters.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, BLUE, false, RED)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(6, -34), Vector2(9, -16), Vector2(30, -3), Vector2(33.6, 0), Vector2(33.6, 1.0)], 40, DARK * 1.1)
	crust.parapet(32.4, 9.0, DARK, BLUE)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		var p := LevelGeometry.polar(41.0, a, -5.0)
		if k % 2 == 0:
			crust.signal_mast(p, 34.0)
		else:
			crust.great_dish(p + Vector3.UP * 4.0, atan2(-cos(a), -sin(a)), 6.6)
		works.beam(LevelGeometry.polar(33.0, a, -1.5), p, 1.2, DARK, false, Surface.ARMOR)
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		crust.servers(LevelGeometry.polar(29.6, a), atan2(-cos(a), -sin(a)), 3, BLUE if k % 2 else RED, k % 3 == 0)
	g.add_lamp(Vector3(0, 24, 0), COLD, 420.0, 54.0)
	works.light_shaft(Vector3(0, 0, -18), 46.0, 14.0, Color(0.03, 0.045, 0.07), Color(0.13, 0.17, 0.24))
	g.pop()


## Blaue Schlucht mit Masten auf Felsnadeln und fernen Stegen.
func _cavern() -> void:
	var box := mantle.enclose(route, 62.0, 72.0, Surface.ROCK, 0.24, 11.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 70, box.position.z - 70, box.size.x + 140, box.size.z + 140)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.2 * sin(x * 0.07) + 2.0 * cos(z * 0.08), 6.0, route.stone * 0.7)
	var wide := box.grow(20.0)
	_scatter(wide, 9, 19.0, 24.0, func(spot: Vector3, _yaw: float) -> void:
		var height := g.random.randf_range(22.0, 40.0)
		depths.mesa(spot + Vector3.UP * height, 5.0, height + 2.0, roundi(spot.x * 3.0), route.stone, 1.3)
		crust.signal_mast(spot + Vector3.UP * height, g.random.randf_range(16.0, 26.0)))
	_scatter(wide, 5, 20.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 17.0
		var up := Vector3.UP * g.random.randf_range(26.0, 40.0)
		works.deck(spot + up - way, spot + up + way, 4.0)
		for side: float in [-0.7, 0.7]:
			works.trestle(spot + up + way * side + Vector3.DOWN * 1.4, up.y, Vector2(3, 3), yaw))
	_scatter(wide, 8, 14.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 64.0, 9.0, Color(0.02, 0.03, 0.05), Color(0.12, 0.17, 0.26))
		g.add_lamp(spot + Vector3.UP * 26.0, COLD, 340.0, 50.0))

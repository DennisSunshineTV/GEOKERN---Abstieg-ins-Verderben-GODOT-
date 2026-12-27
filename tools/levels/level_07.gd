extends LevelPlan
## Level 7 „Schwarzes Depot“: riesige unterirdische Lagerhalle. Laufende Förderbänder,
## Containerstapel, Hochregale mit Laufgängen, hängende Lasten und Schwerlastkräne.

const DUST := Color(1.0, 0.82, 0.58)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 7, Vector3(0, 0, 18), -11.6)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.98, 0.90, 0.80)
	route.wall = LIGHT * 0.8
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.68
	baker.min_sky = 0.46
	baker.damp = 0.7
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.21, 0.185, 0.15, 0.45)
	baker.wet = 1.0

	_entrance()
	route.belt(24, 2.6)
	_sorting_hall()
	route.checkpoint()
	# Über Container hinauf zum Laufgang
	route.gap(1.6, 0.9)
	route.cargo(6.4)
	route.gap(1.9, 1.0)
	route.cargo(6.4, 0.0, LevelCrust.BLUE_PAINT)
	route.gap(2.0, 0.9)
	route.cargo(6.4, 0.0, LevelCrust.GREY_PAINT)
	route.gap(1.9, 0.4)
	route.deck(24, 0.0, 4.6)
	_cell_store()
	route.checkpoint()
	route.belt(22, -2.0)
	for k in 2:
		route.gap(2.1, 0.2)
		route.slab(4.4, 0.0, 17.0)
	route.gap(2.0)
	route.deck(8)
	_workshop()
	route.checkpoint()
	route.stairs(-3.8)
	route.belt(26, 3.0)
	_shaft_control()
	route.checkpoint()
	route.tunnel(22, LevelIndustry.chamfer(9, 7.0, 2.2), 4.0, AMBER, Surface.CONCRETE)
	route.checkpoint(-2.0)
	_arena()
	_warehouse()
	_finish(baker)


## Eingang neben der Rollenbahn (Bildvorlage).
func _entrance() -> void:
	var center := route.platform(30, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	g.box(Surface.CONCRETE, Vector3(-11.0, 3.0, 10.0), Vector3(5.0, 15.0, 10.0), 0.2, true, DARK * 1.3)
	g.quad(Surface.PAINT, Vector3(-8.44, 2.2, 13.0), Vector3(-8.44, 2.2, 7.0), Vector3(-8.44, 5.2, 7.0), Vector3(-8.44, 5.2, 13.0), HAZARD)
	kit.light_strip(Vector3(-8.4, 1.4, 9.2), Vector3(-8.4, 1.4, 10.8), Vector3.RIGHT, AMBER, 28.0, 0.4, 16.0)
	kit.pipe([Vector3(-8.0, 1.6, 14.0), Vector3(-8.0, 1.6, 4.0), Vector3(-8.0, 0.2, 3.4)], 0.3, DARK)
	crust.roller_belt(Vector3(-4.8, 1.0, 13.0), Vector3(-4.8, 1.0, -13.0), 2.6, 0.0)
	crust.container(Vector3(-4.8, 1.0, 6.4), 0.0, LevelCrust.GREY_PAINT, Vector3(2.0, 1.7, 3.6))
	crust.container(Vector3(-4.8, 1.0, -4.6), 0.0, LevelCrust.RED_PAINT, Vector3(2.0, 1.7, 3.6))
	kit.crate_stack(Vector3(6.6, 0, 8.8), 1.5)
	kit.crate_stack(Vector3(6.4, 0, -1.0), 0.2)
	crust.container(Vector3(6.9, 0, -9.0), 0.06, LevelCrust.BLUE_PAINT)
	works.grate(Vector3(1.8, 0, 6), Vector2(3.2, 8))
	works.grate(Vector3(1.8, 0, -7), Vector2(3.2, 8))
	kit.paint_line([Vector3(-2.6, 0, 14), Vector3(-2.6, 0, -14)], 0.3, HAZARD)
	kit.paint_line([Vector3(4.6, 0, 14), Vector3(4.6, 0, -14)], 0.2)
	g.pop()


## Sortierhalle mit Containergassen.
func _sorting_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 30, 1, 0.0, false)
	g.push(center, yaw)
	crust.container_stack(Vector3(-12.4, 0, 6.5), 0.0, 3)
	crust.container_stack(Vector3(-12.4, 0, -1.0), 0.05, 2)
	crust.container_stack(Vector3(-10.6, 0, -12.2), PI * 0.5, 3)
	crust.container_stack(Vector3(-4.1, 0, -12.4), PI * 0.5, 2)
	crust.container_stack(Vector3(12.6, 0, 8.0), 0.0, 2)
	kit.crate_stack(Vector3(6.2, 0, 10.8), 0.2)
	kit.barrier(Vector3(-6.0, 0, 6.8), 0.3, 3.4)
	kit.barrier(Vector3(6.4, 0, -4.6), -0.2, 3.4)
	works.grate(Vector3(0, 0, 3), Vector2(4.4, 9))
	kit.paint_ring(Vector3.ZERO, 7.0, 0.4, 0, TAU, HAZARD)
	works.floodlight(Vector3(13.4, 0, 12.6), 3.9, 9.0, DUST)
	g.pop()


## Regalgassen, in denen die Energiezellen liegen.
func _cell_store() -> void:
	var yaw := route.yaw
	var center := route.platform(26, 26, -1, 0.0, false)
	g.push(center, yaw)
	station.shelf(Vector3(11.4, 0, 5.0), -PI * 0.5, 9.0, 4)
	station.shelf(Vector3(11.4, 0, -6.0), -PI * 0.5, 9.0, 4)
	station.shelf(Vector3(3.4, 0, -11.4), 0.0, 9.0, 4)
	station.shelf(Vector3(-5.0, 0, 5.8), 0.0, 6.0, 2)
	station.shelf(Vector3(5.6, 0, 3.0), PI * 0.5, 6.0, 2)
	kit.crate_stack(Vector3(-10.4, 0, 10.6), 0.2)
	crust.container(Vector3(-11.0, 0, 5.4), 0.0, LevelCrust.GREY_PAINT)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 9))
	kit.paint_line([Vector3(-2.4, 0, 12), Vector3(-2.4, 0, -9.8), Vector3(-12, 0, -9.8)], 0.3, HAZARD)
	g.pop()


## Werkstatt mit dem Reparaturmodul.
func _workshop() -> void:
	var yaw := route.yaw
	var center := route.platform(25, 25, -1, 0.0, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(17.4, -0.6, 0), -PI * 0.5, 14.0, 4.6, AMBER)
	station.assembly_line(Vector3(8.4, 0, 10.0), 0.0, 13.0, 2.8)
	station.robot_arm(Vector3(8.4, 8.6, 4.0), Vector3(0, -6.0, 0.6))
	station.gantry(Vector3(8.4, 9.4, 12.0), 0.0, 24.0)
	kit.console(Vector3(0.0, 0, -11.6), 0.0, 2.6, AMBER)
	station.cart(Vector3(-6.6, 0, 8.8), 0.5)
	crust.container(Vector3(-10.4, 0, 5.8), 0.0, LevelCrust.RED_PAINT)
	kit.crate_stack(Vector3(6.4, 0, -9.6), 0.3)
	works.grate(Vector3(-1.0, 0, 1), Vector2(3.4, 10))
	kit.paint_ring(Vector3.ZERO, 5.0, 0.3, 0, TAU, HAZARD)
	g.pop()


## Steuerung des Versorgungsschachts am Hallenende.
func _shaft_control() -> void:
	var center := route.platform(23, 24, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, -11.4), 0.0, 9.0, 7.0, 1.0, AMBER, LIGHT * 0.8)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 13.0, 5.0, -12.6), Vector3(15, 20, 3), 0.3, true, DARK * 1.5)
		kit.light_strip(Vector3(x * 7.4, 3.0, -11.06), Vector3(x * 7.4, 5.4, -11.06), Vector3.BACK, AMBER, 20.0, 0.4, 16.0)
		crust.container_stack(Vector3(x * 10.2, 0, 7.4), 0.0, 2)
	kit.crate_stack(Vector3(-9.0, 0, -6.6), 0.1)
	kit.crate_stack(Vector3(9.4, 0, -6.0), 1.2, false)
	works.grate(Vector3(0, 0, 2), Vector2(4.0, 10))
	kit.paint_line([Vector3(-2.8, 0, 11), Vector3(-2.8, 0, -10)], 0.3, HAZARD)
	kit.paint_line([Vector3(2.8, 0, 11), Vector3(2.8, 0, -10)], 0.3, HAZARD)
	g.pop()


## Verladehof: Containerwände, Regale und der Kran über allem.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, AMBER, false)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(34.6, -11), Vector2(35.4, 0), Vector2(35.4, 1.2)], 40, DARK * 1.3)
	for k in 17:
		var a := PI * 0.5 + TAU * (k + 1.0) / 18.0
		var p := LevelGeometry.polar(35.6, a)
		crust.container_stack(p, -a, 2 + k % 2, false)
		crust.container_stack(LevelGeometry.polar(35.6, a + 0.168), -a - 0.168, 3 - k % 2, false)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		crust.rack(LevelGeometry.polar(47.0, a, route.base - center.y), atan2(-cos(a), -sin(a)), 4, 5, 6.0)
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		works.floodlight(LevelGeometry.polar(32.0, a), atan2(-cos(a), -sin(a)), 9.0, DUST)
	for p: Array in [[Vector3(-19, 0, 10), 0.4], [Vector3(20, 0, 8), -0.5], [Vector3(-17, 0, -16), 1.2], [Vector3(18, 0, -15), 2.0]]:
		kit.barrier(p[0], p[1], 5.0, 1.3)
	for x: float in [-15.0, 15.0]:
		station.gantry(Vector3(x, 24.0, 40.0), 0.0, 80.0)
	works.hanging_load(Vector3(-15.0, 23.0, -20.0), 8.0)
	works.hanging_load(Vector3(15.0, 23.0, 12.0), 7.0)
	g.add_lamp(Vector3(0, 26, 0), DUST, 460.0, 56.0)
	works.light_shaft(Vector3(4, 0, -6), 40.0, 12.0, Color(0.05, 0.04, 0.03), Color(0.24, 0.20, 0.14))
	g.pop()


## Halle im Fels: Hochregale, Kräne, Container am Boden.
func _warehouse() -> void:
	var box := mantle.enclose(route, 36.0, 48.0, Surface.ROCK, 0.0, 6.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	works.ground(area, func(_x: float, _z: float) -> float: return route.base, 7.0, Color(0.55, 0.53, 0.5), Surface.CONCRETE)
	var wide := box.grow(10.0)
	_scatter(wide, 10, 20.0, 27.0, func(spot: Vector3, yaw: float) -> void:
		crust.rack(spot, yaw, 3, 4, 6.2))
	_scatter(wide, 14, 11.0, 12.0, func(spot: Vector3, yaw: float) -> void:
		crust.container_stack(spot, yaw, 2, false)
		crust.container_stack(spot + Vector3(cos(yaw), 0, -sin(yaw)) * 3.2, yaw, g.random.randi_range(1, 3), false))
	_scatter(wide, 5, 13.0, 40.0, func(spot: Vector3, yaw: float) -> void:
		works.crane(spot, yaw, 25.0, 16.0, 8.0))
	_scatter(wide, 9, 9.0, 24.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 44.0, 8.0, Color(0.04, 0.034, 0.025), Color(0.22, 0.18, 0.12))
		g.add_lamp(spot + Vector3.UP * 24.0, DUST, 380.0, 48.0))

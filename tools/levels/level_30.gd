extends LevelPlan
## Level 30 „Druckschwelle“, Hauptlevel: Druckschleuse im dunklen Fels. Panzerröhren,
## Kolbenreihen, tiefe Schächte, Ausrüstungskammer und das große Drucktor als Arena.

const ROCK := Color(0.52, 0.52, 0.55)
const STEEL := Color(0.86, 0.87, 0.90)
const CRIMSON := Color(0.62, 0.13, 0.10)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 30, Vector3(0, 0, 14), -32.0)
	route.support = LevelRoute.Support.PIER
	route.stone = ROCK
	route.wall = STEEL * 0.75
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.65
	baker.min_sky = 0.40
	baker.damp = 0.6
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.13, 0.125, 0.12, 0.34)
	baker.wet = 0.85

	_outer_lock()
	route.tunnel(24, LevelIndustry.chamfer(10, 8.4, 2.8), 4.0, WHITE)
	route.platform(18, 18, 0)
	route.checkpoint()
	_piston_way()
	_control_deck()
	route.checkpoint()
	_deep_shaft()
	_maintenance()
	route.checkpoint()
	route.tunnel(18, PackedVector2Array(), 4.0, AMBER)
	_suit_chamber()
	route.checkpoint()
	route.stairs(-3.8)
	route.broken_deck(28, 2)
	route.platform(18, 20, 0)
	g.push(route.position, route.yaw)
	mantle.round_gate(Vector3(0, 0, 0.4), 0.0, 5.4, AMBER, RED, STEEL)
	for x: float in [-1.0, 1.0]:
		mantle.piston(Vector3(x * 11.6, -16.0, 6.0), 1.8, 30.0, 0.5)
	g.pop()
	route.tunnel(24, LevelIndustry.chamfer(8.4, 7.0, 2.4), 4.0, WHITE)
	route.checkpoint(-2.0)
	_arena()
	_shaft_walls()
	_finish(baker)


## Äußere Druckkammer: rundes Schott zwischen Hydraulikzylindern.
func _outer_lock() -> void:
	route.platform(24, 26, 0, 0.0, false)
	g.push(route.position, route.yaw)
	depths.mesa(Vector3(0, -1.0, 13), 20.0, 31.0, 30, ROCK, 1.2)
	for part: Array in [[Vector3(-21, -2, 12), Vector3(14, 34, 30)], [Vector3(21, -2, 12), Vector3(14, 32, 30)], [Vector3(0, 6, 29), Vector3(44, 34, 12)]]:
		kit.boulder(part[0], part[1] * 1.2, ROCK, 3)
	mantle.round_gate(Vector3(0, 0, 0.2), 0.0, 9.0, WHITE, AMBER, STEEL)
	for x: float in [-1.0, 1.0]:
		for z: float in [3.0, 9.0]:
			mantle.piston(Vector3(x * 15.4, -6.0, z), 1.7, 26.0, 0.46 + z * 0.01)
		mantle.armored_car(Vector3(x * 8.6, 0, 18.0), x * 0.3)
		kit.paint_line([Vector3(x * 4.6, 0, 23), Vector3(x * 4.6, 0, 1)], 0.35, HAZARD)
		works.floodlight(Vector3(x * 10.6, 0, 11.0), x * -0.6, 8.0)
	g.pop()


## Steg zwischen zwei Reihen riesiger Zylinder.
func _piston_way() -> void:
	var from := route.position
	route.deck(40, 0.0, 6.0)
	g.push(from, route.yaw)
	for k in 5:
		for x: float in [-1.0, 1.0]:
			mantle.piston(Vector3(x * 8.6, -24.0, -4.0 - k * 8.0), 2.0, 40.0, 0.62 + 0.07 * ((k + int(x > 0.0)) % 3))
			g.box(Surface.ARMOR, Vector3(x * 12.6, 2.0, -4.0 - k * 8.0), Vector3(3.0, 44.0, 3.4), 0.4, false, DARK * 1.3)
			kit.light_strip(Vector3(x * 11.06, 3.0, -4.0 - k * 8.0), Vector3(x * 11.06, 8.0, -4.0 - k * 8.0), Vector3(-x, 0, 0), WHITE if k % 2 else AMBER, 18.0, 0.5, 18.0)
	for k in 2:
		works.deck(Vector3(-14, 13.0 + k * 3.0, -12.0 - k * 16.0), Vector3(14, 13.0 + k * 3.0, -12.0 - k * 16.0), 3.0)
	g.pop()


## Druckregelung mit Tanks.
func _control_deck() -> void:
	var center := route.platform(20, 22, 1, 0.0, false)
	g.push(center, route.yaw + PI * 0.5)
	mantle.pressure_tank(Vector3(-16.0, -2.4, 0), PI * 0.5, 14.0, 3.2, AMBER, STEEL)
	mantle.control_room(Vector3(0, 0, -11.0), 0.0, 14.0, 4.4, AMBER)
	mantle.pressure_tank(Vector3(17.0, -7.0, -9.0), PI * 0.5, 12.0, 3.0, AMBER, STEEL)
	kit.console(Vector3(-5.0, 0, -7.0), 0.0, 2.4, AMBER)
	kit.console(Vector3(5.0, 0, -7.0), 0.0, 2.4, AMBER)
	kit.paint_ring(Vector3.ZERO, 6.4, 0.3, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(5, 5))
	for x: float in [-7.0, 7.0]:
		crust.alarm(Vector3(x, 0, 7.6), PI)
	g.pop()


## Senkrechter Schacht mit Platten an Seilen.
func _deep_shaft() -> void:
	route.deck(8)
	var from := route.position
	for k in 4:
		route.gap(2.05, [0.3, -0.25, 0.35, 0.1][k])
		route.slab(4.6, 0.0, 22.0)
	route.gap(2.05)
	route.deck(8)
	g.push(from + route.forward() * 14.0, route.yaw)
	for k in 6:
		var y := -26.0 + k * 9.0
		mantle.torus(Surface.ARMOR, Vector3(0, y, 0), 15.5, 1.0, DARK * 1.4, 34)
		mantle.torus(Surface.GLOW, Vector3(0, y - 0.7, 0), 14.7, 0.12, Color(AMBER if k % 2 else RED, 1.0), 34)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		if absf(sin(a)) < 0.93:
			works.beam(LevelGeometry.polar(15.6, a, -30.0), LevelGeometry.polar(15.6, a, 26.0), 1.1, STEEL * 0.6, false, Surface.ARMOR)
	for k in 4:
		g.add_lamp(LevelGeometry.polar(11.0, TAU * k / 4.0, -8.0), AMBER, 80.0, 20.0)
	g.pop()


## Wartungsbereich, in dem das Druckschutzmodul liegt.
func _maintenance() -> void:
	var center := route.platform(20, 20, -1, 0.0, false)
	g.push(center, route.yaw - PI * 0.5)
	mantle.shutter(Vector3(11.4, 0, -1.0), -PI * 0.5, 10.0, 7.4, AMBER)
	mantle.bastion(Vector3(17.5, -14, -1.0), -PI * 0.5, Vector3(17, 34, 9), AMBER, DARK * 1.4)
	station.shelf(Vector3(-4.0, 0, -9.0), 0.0, 9.0, 3)
	for z: float in [-4.0, 4.0]:
		station.robot_arm(Vector3(7.6, 8.4, z), Vector3(5.8, 1.8, z * 0.6), true)
	kit.crate_stack(Vector3(-7.4, 0, 7.0), 0.3)
	kit.crate(Vector3(6.6, 0, 7.6), 1.1)
	kit.paint_ring(Vector3.ZERO, 5.4, 0.3, 0, TAU, HAZARD)
	works.floodlight(Vector3(-8.6, 0, -1.0), 1.4, 7.0)
	g.pop()


## Kammer mit Prüfringen, in der Taven den Anzug aufrüstet.
func _suit_chamber() -> void:
	var center := route.platform(20, 22, 1, 0.0, false)
	g.push(center, route.yaw + PI * 0.5)
	for k in 3:
		mantle.torus(Surface.ARMOR, Vector3(0, 8.0 + k * 2.2, 0), 7.4 - k * 1.2, 0.36, STEEL, 34)
		mantle.torus(Surface.GLOW, Vector3(0, 7.7 + k * 2.2, 0), 7.4 - k * 1.2, 0.1, Color(TEAL if k == 1 else AMBER, 1.0), 34)
	for k in 6:
		works.beam(LevelGeometry.polar(7.4, TAU * k / 6.0, 8.0), LevelGeometry.polar(4.0, TAU * k / 6.0, 24.0), 0.3, DARK * 1.4)
	g.add_lamp(Vector3(0, 7, 0), WHITE, 150.0, 22.0)
	for z: float in [-7.4, 0.0, 7.4]:
		station.pod(Vector3(-9.4, 0, z * 0.8), PI * 0.5, TEAL)
	mantle.bastion(Vector3(-16.0, -14, 0), PI * 0.5, Vector3(22, 34, 8), AMBER, DARK * 1.4)
	kit.paint_ring(Vector3.ZERO, 6.0, 0.4, 0, TAU, Color(0.4, 0.9, 0.9))
	works.grate(Vector3.ZERO, Vector2(4.6, 4.6))
	g.pop()


## Das große Drucktor: gestaffelte Ringe, zwölf Riegel, rote Keile (Vorlagenbild).
func _great_lock(position: Vector3, radius: float) -> void:
	g.push(position, 0.0, PI * 0.5)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, 0.6), Vector2(radius * 0.60, 0.6), Vector2(radius * 0.62, 1.4), Vector2(radius * 0.70, 1.4), Vector2(radius * 0.72, 0.4), Vector2(radius * 0.98, 0.4), Vector2(radius * 1.0, 2.6), Vector2(radius * 1.14, 2.6), Vector2(radius * 1.16, -1.0)], 44, STEEL * 0.72)
	mantle.lathe(Surface.ARMOR, Vector3(0, 0.6, 0), [Vector2(0.01, 1.4), Vector2(radius * 0.11, 1.4), Vector2(radius * 0.14, 0.9), Vector2(radius * 0.14, 0.0)], 24, STEEL * 0.8)
	for k in 12:
		g.push(Vector3.ZERO, TAU * k / 12.0)
		g.box(Surface.ARMOR, Vector3(radius * 0.38, 0.8, 0), Vector3(radius * 0.44, 0.7, 0.8), 0.12, false, STEEL * 0.42)
		g.box(Surface.ARMOR, Vector3(radius * 0.86, 0.9, 0), Vector3(radius * 0.26, 1.4, 2.0), 0.24, false, STEEL * 0.7 if k % 3 else CRIMSON)
		for turn: float in [-0.1, 0.1]:
			var a := Vector3(cos(turn), 0, sin(turn)) * radius * 0.66 + Vector3.UP * 1.46
			var b := Vector3(cos(turn * 0.2), 0, sin(turn * 0.2)) * radius * 0.66 + Vector3.UP * 1.46
			kit.light_strip(a, b, Vector3.UP, AMBER, 14.0, 0.4, 20.0)
		g.pop()
	for k in 3:
		g.push(Vector3.ZERO, PI * 0.5 + TAU * k / 3.0)
		g.box(Surface.ARMOR, Vector3(radius * 1.02, 2.6, 0), Vector3(radius * 0.5, 1.8, 4.4), 0.4, false, CRIMSON)
		g.pop()
	g.pop()


func _arena() -> void:
	var center := route.arena(37.0)
	g.push(center, route.yaw)
	mantle.arena_floor(37.0, WHITE, false, AMBER)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(30, -30), Vector2(38.2, -0.8), Vector2(38.2, 1.2)], 44, DARK * 1.4)
	crust.parapet(37.8, 9.0, STEEL * 0.6, WHITE, 1.6)
	mantle.arena_props(37.0, 6, AMBER)
	kit.paint_ring(Vector3.ZERO, 20.0, 0.5, 0, TAU, HAZARD)
	_great_lock(Vector3(0, 17.0, -46.5), 21.5)
	for x: float in [-1.0, 1.0]:
		g.add_lamp(Vector3(x * 15.0, 24.0, -33.0), WHITE, 420.0, 36.0)
		g.add_lamp(Vector3(x * 9.0, 3.0, -38.0), AMBER, 150.0, 24.0)
	g.box(Surface.ARMOR, Vector3(0, 10.0, -51.0), Vector3(74, 74, 6), 0.8, false, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var a := PI * 1.5 + x * (0.62 + k * 0.36)
			var spot := LevelGeometry.polar(43.5, a, -12.0)
			mantle.piston(spot, 2.8, 44.0, 0.52 + 0.06 * k, false)
			g.box(Surface.ARMOR, spot * Vector3(1.12, 1, 1.12) + Vector3(0, 20, 0), Vector3(7, 60, 7), 0.6, false, DARK * 1.3)
		mantle.bastion(LevelGeometry.polar(45.0, PI * 0.5 + x * 0.55, -12.0), -x * 0.5, Vector3(16, 34, 10), AMBER, DARK * 1.5)
		works.floodlight(Vector3(x * 27.0, 0, -22.0), x * -0.8, 12.0)
	works.light_shaft(Vector3(0, 0, -6), 40.0, 22.0, Color(0.05, 0.05, 0.052), Color(0.19, 0.19, 0.20))
	g.add_lamp(Vector3(0, 27, 0), Color(0.94, 0.95, 1.0), 560.0, 60.0)
	g.pop()


func _shaft_walls() -> void:
	var box := mantle.enclose(route, 30.0, 90.0, Surface.ROCK, 0.0, 7.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	mantle.lava(area, route.base, LAVA, 120.0)
	mantle.lava_land(area, route.base, 0.82, 8.0, Surface.ROCK, 30)
	var index := [0]
	_scatter(box.grow(10.0), 10, 17.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			mantle.piston(spot, 3.0, 84.0, 0.5, false)
		elif index[0] % 3 == 1:
			mantle.bastion(spot - Vector3.UP * 2.0, yaw, Vector3(15, 50, 12), AMBER, DARK * 1.4)
		else:
			depths.mesa(spot + Vector3.UP * 60.0, 8.0, 64.0, roundi(spot.x), ROCK, 1.15))

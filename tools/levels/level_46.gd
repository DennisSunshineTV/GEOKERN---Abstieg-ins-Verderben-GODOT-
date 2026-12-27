extends LevelPlan
## Level 46 „Notkühlung“: die Kühlhalle von GEOKERN. Links stehen die letzten blauen
## Kühltanks, rechts glühen die Reaktorwände. Dazwischen liegt der Steg mit den Ventilen.

const ICE := Color(0.20, 0.58, 1.0)
const COOL := Color(0.62, 0.84, 1.0)
const ROCK := Color(0.60, 0.62, 0.68)
const IRON := LevelReactor.IRON


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 46, Vector3(0, 0, 16), -30.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.PIER
	route.stone = ROCK
	route.wall = IRON * 0.8
	route.accent = COOL
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.70
	baker.min_sky = 0.40
	baker.damp = 0.8
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.12, 0.125, 0.13, 0.36)
	baker.wet = 0.95

	_lock()
	route.deck(8, 0.0, 5.0)
	route.checkpoint()
	_pump_hall()
	route.checkpoint()
	_promenade()
	_valve_station()
	route.checkpoint()
	route.trap_deck(3, 5.0, 0.8)
	route.broken_deck(18, 1)
	_pipe_deck()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.deck(8, 0.0, 5.0)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	for k in 3:
		route.slab([4.6, 4.4, 4.8][k], 0.0, 22.0)
		route.gap(2.1, [0.3, -0.3, 0.2][k])
	_exchange_deck()
	route.checkpoint()
	route.stairs(-3.8, 5.0)
	route.tunnel(20, LevelIndustry.chamfer(7.6, 6.0, 1.2), 4.0, COOL)
	_control_deck()
	route.checkpoint()
	route.arc(60.0, 0.24)
	route.deck(8, 0.0, 5.0)
	route.checkpoint(-2.0)
	_arena()
	_hall()
	_finish(baker)


func _lock() -> void:
	var center := route.platform(20, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 9.8), 0.0, 8.4, 7.0, 0.0, COOL, IRON)
	g.box(Surface.ARMOR, Vector3(0, 9, 11.8), Vector3(28, 24, 3.0), 0.3, true, DARK * 1.2)
	labs.frozen_pipe([Vector3(-10.6, 1.2, 9.6), Vector3(-10.8, 1.2, 0.0), Vector3(-10.8, 1.2, -10.0)], 1.2)
	kit.crate_stack(Vector3(6.6, 0, 5.8), 0.2)
	kit.crate_stack(Vector3(-6.8, 0, 6.0), -0.2, false)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 14))
	crust.alarm(Vector3(4.8, 0, 8.4), PI)
	mantle.steam(Vector3(-8.6, 0, -6.0), 6.0, 2.6)
	g.pop()


## Pumpenvorplatz: Rohrbögen, Pumpen, der erste Tank ragt daneben auf.
func _pump_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 22, 0, 0.0, false)
	g.push(center, yaw)
	reactor.tank(Vector3(-22.0, -30.0, -2.0), 8.0, 58.0, ICE)
	reactor.hot_wall(Vector3(24.0, -30.0, 0.0), -PI * 0.5, 40.0, 66.0)
	mantle.lava_fall(Vector3(21.4, -30.0, -14.0), -PI * 0.5, 4.6, 44.0, LAVA)
	for z: float in [-6.0, 6.0]:
		_pump(Vector3(-8.6, 0, z), 0.0)
	kit.pipe([Vector3(-11.4, 1.6, 11.0), Vector3(-11.4, 1.6, -11.0)], 0.9, IRON * 0.8)
	kit.crate_stack(Vector3(8.8, 0, 7.8), 0.4)
	kit.barrier(Vector3(3.6, 0, -1.6), 0.3, 3.0)
	kit.barrier(Vector3(-2.4, 0, 3.4), -0.3, 3.0)
	works.grate(Vector3.ZERO, Vector2(4.4, 15))
	mantle.steam(Vector3(-9.6, 0, 0.0), 8.0, 3.0)
	mantle.steam(Vector3(10.2, -2.0, -8.0), 9.0, 3.4, Color(0.12, 0.08, 0.055))
	g.pop()


## Pumpe mit Motorhaube und Handrad.
func _pump(position: Vector3, yaw: float) -> void:
	g.push(position, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.4, 0), Vector3(3.4, 0.8, 4.0), 0.1, true, DARK * 1.3)
	g.push(Vector3(0, 1.6, -1.4), 0.0, PI * 0.5)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 1.05, 1.05, 2.8, 18, false, IRON * 0.8)
	g.pop()
	g.add_box_solid(Vector3(0, 1.4, 0), Vector3(2.4, 1.6, 3.2))
	_wheel(Vector3(1.5, 1.7, 0.2), 0.7, true)
	kit.light_strip(Vector3(1.72, 0.55, -1.2), Vector3(1.72, 0.55, 1.2), Vector3.RIGHT, COOL, 6.0, 0.14, 10.0)
	g.pop()


## Handrad, liegend oder ([param upright]) seitlich an einer Maschine.
func _wheel(center: Vector3, radius: float, upright := false, color := IRON) -> void:
	g.push(center, 0.0, 0.0, -PI * 0.5 if upright else 0.0)
	mantle.torus(Surface.STEEL, Vector3.ZERO, radius, radius * 0.10, color, 24)
	for k in 6:
		g.tube(Surface.STEEL, [Vector3.ZERO, LevelGeometry.polar(radius, TAU * k / 6.0)], radius * 0.05, 5, color * 0.8)
	g.cylinder(Surface.STEEL, Vector3.DOWN * radius * 0.5, radius * 0.14, radius * 0.14, radius * 0.7, 10, false, DARK)
	g.pop()


## Breiter Steg zwischen Tanks und Glut (Vorlagenbild).
func _promenade() -> void:
	g.push(route.position, route.yaw)
	reactor.tank(Vector3(-20.0, -30.0, -18.0), 8.0, 62.0, ICE)
	reactor.tank(Vector3(-24.0, -30.0, -39.0), 9.0, 70.0, ICE)
	kit.pipe([Vector3(-9.0, -3.0, 2.0), Vector3(-6.2, 1.0, -4.0), Vector3(-6.2, 1.0, -26.0), Vector3(-9.0, -4.0, -32.0)], 1.1, IRON * 0.8)
	g.pop()
	route.deck(16, 0.0, 6.0)
	route.arc(70.0, 0.16)
	route.gap(2.1)
	route.deck(6, 0.0, 6.0)


## Ventilturm mit großem Handrad und Treppe. Der Weg führt daran vorbei.
func _valve_station() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, yaw)
	reactor.hot_wall(Vector3(27.0, -30.0, 0.0), -PI * 0.5, 36.0, 70.0)
	g.push(Vector3(8.6, 0, 1.0))
	mantle.lathe(Surface.ARMOR, Vector3(0, -30, 0), [Vector2(4.6, 0), Vector2(4.6, 28.0), Vector2(3.4, 30.0), Vector2(3.4, 33.6), Vector2(4.4, 34.2), Vector2(4.4, 34.6), Vector2(2.2, 34.7), Vector2(1.8, 38.4), Vector2(0.8, 39.0), Vector2(0.6, 40.6)], 24, IRON * 0.8)
	g.add_box_solid(Vector3(0, 4.0, 0), Vector3(6.4, 8.0, 6.4))
	_wheel(Vector3(0, 10.8, 0), 3.6)
	for k in 6:
		var a := TAU * k / 6.0
		g.box(Surface.GLOW, LevelGeometry.polar(3.42, a, 2.0), Vector3(0.5, 1.6, 0.5), 0.0, false, Color(EMBER_LIGHT, 1.0))
	var rail := PackedVector3Array()
	for k in 13:
		rail.append(LevelGeometry.polar(4.2, TAU * k / 12.0, 4.62))
	kit.railing(rail, YELLOW)
	g.add_lamp(Vector3(-4.6, 3.0, 0), EMBER_LIGHT, 60.0, 16.0)
	g.pop()
	labs.frozen_pipe([Vector3(8.6, 7.0, 4.6), Vector3(8.6, 7.0, 12.0), Vector3(8.6, -8.0, 17.0)], 1.5, false)
	kit.pipe([Vector3(8.6, 7.0, -2.0), Vector3(8.6, 7.0, -13.0), Vector3(20.0, 7.0, -15.0), Vector3(27.0, 7.0, -15.0)], 1.5, IRON * 0.7)
	_pump(Vector3(-9.2, 0, 5.0), 0.0)
	kit.console(Vector3(-9.6, 0, -4.0), PI * 0.5, 3.0, COOL)
	kit.barrier(Vector3(-2.8, 0, -2.0), 0.2, 3.0)
	works.grate(Vector3(-1.0, 0, 0), Vector2(4.0, 15))
	mantle.steam(Vector3(4.4, 0, 7.0), 9.0, 3.0)
	mantle.steam(Vector3(-10.0, 0, -9.6), 7.0, 2.8)
	g.pop()


const EMBER_LIGHT := Color(1.0, 0.56, 0.18)


## Vereistes Rohrdeck: Hier ist das Kühlmittel ausgelaufen.
func _pipe_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, yaw)
	reactor.tank(Vector3(-23.0, -30.0, 0.0), 8.6, 66.0, ICE)
	labs.frozen_pipe([Vector3(-13.4, 2.0, 14.0), Vector3(-12.6, 2.0, 4.0), Vector3(-12.6, 6.4, -1.0), Vector3(-13.0, 6.4, -14.0)], 1.4)
	labs.snow_heap(Vector3(-9.4, 0, 6.0), Vector3(3.6, 1.0, 4.4))
	labs.snow_heap(Vector3(8.6, 0, -8.4), Vector3(3.4, 0.8, 3.0))
	labs.icicles(Vector3(-12.8, 5.2, -2.0), Vector3(-12.8, 5.2, -12.0), 9, 1.6)
	kit.crate_stack(Vector3(8.8, 0, 6.6), 0.2)
	labs.fan(Vector3(12.2, 3.0, 0.0), -PI * 0.5, 2.6)
	kit.barrier(Vector3(2.8, 0, -2.6), 0.3, 3.0)
	kit.barrier(Vector3(-3.2, 0, 1.6), -0.2, 3.0)
	works.grate(Vector3.ZERO, Vector2(4.4, 14))
	mantle.steam(Vector3(-7.0, 0, -8.0), 5.0, 3.4, Color(0.10, 0.13, 0.17))
	g.pop()


## Wärmetauscher: rechts geben heiße Rippen ihre Glut ab.
func _exchange_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, yaw)
	reactor.hot_wall(Vector3(17.0, -14.0, 0.0), -PI * 0.5, 30.0, 38.0)
	reactor.tank(Vector3(-23.0, -34.0, 2.0), 8.0, 66.0, ICE)
	for z: float in [-7.0, 0.0, 7.0]:
		mantle.pressure_tank(Vector3(-12.8, 0.4, z), PI * 0.5, 5.4, 1.5, COOL, IRON * 0.8)
	mantle.hot_grate(Vector3(7.4, 0, 0.0), Vector2(3.4, 9.0))
	kit.crate_stack(Vector3(8.8, 0, 9.0), 0.1)
	kit.barrier(Vector3(-3.0, 0, -3.0), 0.4, 3.0)
	kit.barrier(Vector3(2.6, 0, 3.6), -0.3, 3.0)
	works.grate(Vector3(-0.6, 0, 0), Vector2(3.4, 14))
	mantle.steam(Vector3(9.0, 0, -7.0), 8.0, 3.0, Color(0.13, 0.085, 0.06))
	g.pop()


func _control_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 23, 0, 0.0, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(14.4, 0, 1.0), -PI * 0.5, 13.0, 3.4, COOL)
	g.box(Surface.ARMOR, Vector3(18.0, -8.0, 1.0), Vector3(8, 16, 15), 0.4, false, DARK)
	kit.console(Vector3(9.4, 0, -4.6), -PI * 0.5, 3.0, COOL)
	kit.console(Vector3(9.4, 0, 5.6), -PI * 0.5, 3.0, RED)
	_pump(Vector3(-9.0, 0, -3.0), 0.0)
	reactor.tank(Vector3(-22.0, -30.0, -8.0), 7.4, 60.0, ICE)
	kit.crate_stack(Vector3(-8.8, 0, 8.4), 0.2)
	kit.barrier(Vector3(0.8, 0, -1.6), 0.1, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 15))
	crust.alarm(Vector3(6.4, 0, -11.0), PI)
	g.pop()


## Verteilerkreuz: vier Hauptventile, siehe boss_46_valve_rider.gd.
func _arena() -> void:
	var radius := 30.0
	var center := route.arena(radius)
	var depth := center.y - route.base
	g.push(center, route.yaw)
	mantle.arena_floor(radius, COOL, false, EMBER_LIGHT)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.55, -depth), Vector2(radius * 0.6, -14), Vector2(radius + 0.6, -3.6), Vector2(radius + 0.8, -1.1)], 48, DARK * 1.2)
	crust.parapet(radius, 8.0, IRON * 0.6, COOL)
	# Rohre laufen in Kreuzform zur Mitte
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		works.grate(LevelGeometry.polar(radius * 0.44, a), Vector2(2.6, 2.6))
		var warm := k in [0, 3]
		kit.pipe([LevelGeometry.polar(radius + 1.0, a, 1.8), LevelGeometry.polar(radius + 8.0, a, 1.8), LevelGeometry.polar(radius + 11.0, a, 9.0), LevelGeometry.polar(radius + 15.0, a, 22.0)], 1.5, IRON * 0.8)
		g.add_lamp(LevelGeometry.polar(radius + 5.0, a, 7.0), EMBER_LIGHT if warm else ICE, 260.0, 38.0)
	for k in 3:
		var a := PI * (0.86 + 0.2 * k)
		reactor.tank(LevelGeometry.polar(radius + 13.0 + 2.0 * (k % 2), a, -depth), 7.4, depth + 30.0 + 6.0 * k, ICE)
	for k in 3:
		var a := -PI * (0.02 + 0.17 * k) + 0.3
		var spot := LevelGeometry.polar(radius + 14.0, a, -depth)
		reactor.hot_wall(spot, atan2(-cos(a), -sin(a)), 20.0, depth + 34.0)
	mantle.lava_fall(LevelGeometry.polar(radius + 9.0, 0.02, -depth), atan2(-1.0, 0.0), 5.0, depth + 20.0, LAVA)
	# Turm mit dem Hauptrad hinter der Arena
	g.push(LevelGeometry.polar(radius + 17.0, -PI * 0.5, -depth))
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(9.0, 0), Vector2(9.0, depth - 2.0), Vector2(7.0, depth + 1.0), Vector2(7.0, depth + 12.0), Vector2(8.6, depth + 13.0), Vector2(8.6, depth + 14.6), Vector2(4.0, depth + 15.2), Vector2(3.0, depth + 22.0), Vector2(1.4, depth + 23.0), Vector2(1.2, depth + 27.0)], 32, IRON * 0.8)
	_wheel(Vector3(0, depth + 27.4, 0), 8.0)
	for k in 9:
		var a := TAU * k / 9.0
		g.box(Surface.GLOW, LevelGeometry.polar(7.05, a, depth + 6.0), Vector3(1.0, 5.0, 1.0), 0.0, false, Color(EMBER_LIGHT, 1.0))
	for x: float in [-1.0, 1.0]:
		g.add_lamp(Vector3(x * 10.0, depth + 20.0, 13.0), EMBER_LIGHT if x > 0.0 else ICE, 420.0, 44.0)
	g.add_lamp(Vector3(0, depth + 7.0, 12.0), EMBER_LIGHT, 300.0, 40.0)
	g.pop()
	mantle.orbit_ring(Vector3(0, 30, 0), radius * 0.95, 0.0, 0.0, COOL, 30)
	g.add_lamp(Vector3(0, 24, 0), Color(0.90, 0.93, 1.0), 860.0, 66.0)
	mantle.steam(LevelGeometry.polar(radius + 4.0, 2.4, -2.0), 10.0, 4.0)
	mantle.steam(LevelGeometry.polar(radius + 4.0, 0.5, -2.0), 10.0, 4.0, Color(0.13, 0.085, 0.06))
	g.pop()


## Halle: links die blaue Wanne, rechts die Glut, dazwischen eine Trennmauer unter dem Steg.
func _hall() -> void:
	var box := mantle.enclose(route, 42.0, 92.0, Surface.ROCK, 0.0, 7.0, ROCK, -1, true)
	var low := box.position - Vector3(60, 0, 60)
	var high := box.end + Vector3(60, 0, 60)
	# Die Grenze folgt grob dem Weg, damit beide Farben überall neben dem Steg liegen.
	var points := route.path.points
	var step := maxi(3, roundi(points.size() / 5.0))
	var top := high.z
	for k in range(0, points.size(), step):
		var last := k + step >= points.size()
		var bottom := low.z if last else points[k + step].z
		var middle := points[mini(k + step / 2, points.size() - 1)].x
		mantle.lava(Rect2(low.x, bottom, middle - low.x, top - bottom), route.base, ICE * 0.8, 260.0, 34.0)
		mantle.lava(Rect2(middle, bottom, high.x - middle, top - bottom), route.base, LAVA, 260.0, 34.0)
		g.box(Surface.CONCRETE, Vector3(middle, route.base + 3.0, (top + bottom) * 0.5), Vector3(5.0, 7.0, top - bottom + 5.0), 0.3, false, ROCK)
		top = bottom
	for k in range(4, points.size() - 4, 5):
		if points[k].distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(points[k] + Vector3.UP * 20.0, Color(0.84, 0.90, 1.0), 300.0, 44.0)
	_scatter(box.grow(4.0), 16, 25.0, 23.0, func(spot: Vector3, yaw: float) -> void:
		var beside := route.path.points[0]
		for point in route.path.points:
			if absf(point.z - spot.z) < absf(beside.z - spot.z):
				beside = point
		if spot.x < beside.x:
			reactor.tank(spot, 7.6, g.random.randf_range(48.0, 74.0), ICE)
		else:
			reactor.hot_wall(spot, yaw, 20.0, g.random.randf_range(46.0, 70.0))
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 3.4, yaw, 4.0, 44.0, LAVA))

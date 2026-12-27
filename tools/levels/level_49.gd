extends LevelPlan
## Level 49 „Letzter Zugang“: die gepanzerte Brücke vor dem Zentrum von GEOKERN. Unten
## glüht das Gestein, über dem Tor drehen sich die Ringe der Maschine, Platten brechen weg.

const GLOWING := Color(1.0, 0.56, 0.20)
const ALERT := Color(1.0, 0.18, 0.10)
const ROCK := Color(0.72, 0.64, 0.60)
const IRON := LevelReactor.IRON
const WIDTH := 8.0
const DEPTH := 42.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 49, Vector3(0, 0, 16), -DEPTH)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.NONE
	route.stone = ROCK
	route.stone_surface = Surface.MAGMA
	route.wall = IRON * 0.8
	route.accent = GLOWING
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.72
	baker.min_sky = 0.46
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.15, 0.13, 0.115, 0.4)

	_lock()
	route.checkpoint()
	_span(18.0)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_station(0)
	route.checkpoint()
	route.debris(20.0, 18.0)
	_span(10.0)
	route.gap(2.15, -0.3)
	_span(12.0)
	_station(1)
	route.checkpoint()
	for k in 3:
		route.crumble(CrumblingPlate.Kind.METAL, [0.0, 0.3, -0.3][k])
		route.gap([1.6, 1.7, 1.9][k])
	_span(10.0)
	_station(2)
	route.checkpoint()
	route.debris(20.0, 20.0)
	route.stairs(3.8, 5.0)
	_span(9.0)
	route.gap(2.15, 0.3)
	_span(9.0)
	_station(3)
	route.checkpoint()
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.7)
	_span(8.0)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_station(4)
	route.checkpoint()
	route.debris(14.0, 14.0)
	_span(16.0)
	route.checkpoint(-2.0)
	_arena()
	_abyss()
	_finish(baker)


func _lock() -> void:
	var center := route.platform(20, 20, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 9.8), 0.0, 9.0, 7.4, 0.0, ALERT, IRON)
	g.box(Surface.ARMOR, Vector3(0, 4, 12.2), Vector3(40, 70, 3.6), 0.3, true, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 17.0, -DEPTH, 6.0), 0.0, Vector3(12, 66, 12), ALERT, IRON)
		crust.alarm(Vector3(x * 5.2, 0, 8.4), PI)
		kit.crate_stack(Vector3(x * 7.4, 0, 4.0), x * 0.3, x > 0.0)
	works.grate(Vector3.ZERO, Vector2(4.0, 15))
	g.pop()


## Brückenstück mit Panzerträgern und roten Pfosten.
func _span(length: float) -> void:
	g.push(route.position, route.yaw)
	reactor.bridge_sides(length, WIDTH, ALERT)
	for k in maxi(1, roundi(length / 8.0)):
		var z := -(k + 0.5) * length / maxi(1, roundi(length / 8.0))
		kit.paint_line([Vector3(-WIDTH * 0.5 + 0.9, 0.02, z - 1.6), Vector3(-WIDTH * 0.5 + 0.9, 0.02, z + 1.6)], 0.4, HAZARD)
		works.grate(Vector3(1.6, 0, z), Vector2(2.0, 3.2))
	g.pop()
	route.deck(length, 0.0, WIDTH)


## Brückenkopf: breite Kampffläche auf gespreizten Pfeilern.
func _station(kind: int) -> void:
	var size: float = [24.0, 23.0, 24.0, 23.0, 24.0][kind]
	var yaw := route.yaw
	var center := route.platform(size, 22, 0, 0.0, false)
	reactor.spread_pier(center, yaw, center.y - route.base, 22.0)
	g.push(center, yaw)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(side * 11.8, -1.2, 0), Vector3(1.4, 2.6, size + 0.6), 0.2, false, IRON * 0.7)
		for z: float in [-0.42, 0.0, 0.42]:
			g.box(Surface.ARMOR, Vector3(side * 11.9, 0.6, z * size), Vector3(1.2, 2.6, 1.3), 0.14, true, IRON * 0.6)
			g.box(Surface.GLOW, Vector3(side * 11.9, 2.02, z * size), Vector3(0.94, 0.24, 1.0), 0.0, false, Color(ALERT, 1.0))
			g.add_lamp(Vector3(side * 11.2, 3.0, z * size), ALERT, 40.0, 14.0)
	kit.paint_ring(Vector3.ZERO, 6.4, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(4.4, 4.4))
	match kind:
		0:
			crust.container(Vector3(8.0, 0, 5.4), 0.1, IRON * 0.6, Vector3(2.6, 2.6, 5.4))
			mantle.turret(Vector3(-8.0, 0, 6.6), 0.3, 1.0, ALERT)
			kit.rubble(Vector3(7.6, 0, -7.6), 2.0, 10, 0.8)
		1:
			kit.console(Vector3(9.6, 0, -2.0), -PI * 0.5, 3.0, GLOWING)
			kit.crate_stack(Vector3(-8.4, 0, 7.6), 0.3)
			works.floodlight(Vector3(-9.6, 0, -8.6), 0.4, 9.0, GLOWING)
		2:
			for x: float in [-1.0, 1.0]:
				mantle.barrier_wall(Vector3(x * 7.4, 0, 1.0), 0.0, 5.0, 2.4, GLOWING)
			kit.crate_stack(Vector3(8.6, 0, 8.4), 0.2)
		3:
			mantle.armored_car(Vector3(-7.6, 0, 4.0), 0.4, ALERT)
			kit.console(Vector3(9.6, 0, 3.0), -PI * 0.5, 3.0, ALERT)
			kit.rubble(Vector3(6.6, 0, -8.0), 2.2, 12, 1.0)
		4:
			mantle.turret(Vector3(8.2, 0, 6.4), -0.3, 1.0, ALERT)
			mantle.turret(Vector3(-8.2, 0, 6.4), 0.3, 1.0, ALERT)
			kit.crate_stack(Vector3(-8.6, 0, -4.0), 0.2)
	kit.barrier(Vector3(-2.8, 0, -3.0), 0.3, 3.0)
	kit.barrier(Vector3(3.2, 0, 2.0), -0.3, 3.0)
	g.pop()


## Vorplatz des Reaktortors. Der Nullriegel hängt davor, siehe boss_49_null_bolt.gd.
func _arena() -> void:
	var radius := 30.0
	var center := route.arena(radius)
	var depth := center.y - route.base
	g.push(center, route.yaw)
	mantle.arena_floor(radius, GLOWING, false, ALERT)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.5, -depth), Vector2(radius * 0.55, -16), Vector2(radius * 0.86, -5.0), Vector2(radius + 0.8, -1.1)], 44, IRON * 0.6)
	crust.parapet(radius, 9.0, IRON * 0.6, ALERT)
	for k in 12:
		var a := PI * 0.5 + TAU * (k + 0.5) / 12.0
		g.push(LevelGeometry.polar(radius + 1.8, a), atan2(-cos(a), -sin(a)))
		g.box(Surface.ARMOR, Vector3(0, 0.8, 0), Vector3(1.6, 4.4, 1.8), 0.2, false, IRON * 0.6)
		g.box(Surface.GLOW, Vector3(0, 3.14, 0), Vector3(1.2, 0.28, 1.4), 0.0, false, Color(ALERT, 1.0))
		g.add_lamp(Vector3(0, 4.4, 1.6), ALERT, 60.0, 17.0)
		g.pop()
	# Torwand
	reactor.reactor_gate(Vector3(0, -3.0, -radius - 13.0), 0.0, 17.0, ALERT)
	g.box(Surface.ARMOR, Vector3(0, -depth * 0.5 - 1.5, -radius - 13.0), Vector3(66, depth - 3.0, 9.0), 0.4, false, IRON * 0.55)
	g.box(Surface.ARMOR, Vector3(0, -4.0, -radius - 6.0), Vector3(24, 2.0, 12.0), 0.3, false, IRON * 0.7)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 44.0, -4.0, -radius - 16.0), Vector3(34, depth * 2.0 - 8.0, 8.0), 0.5, false, IRON * 0.7)
		mantle.bastion(Vector3(x * 40.0, -depth, -radius - 9.0), 0.0, Vector3(13, depth + 46.0, 12), ALERT, IRON)
		mantle.buttress(Vector3(x * 62.0, -depth, -radius + 12.0), Vector3(x * 50.0, 40.0, -radius - 12.0), Vector2(9, 13), Vector2(5, 7), 0.0, IRON * 0.8, false)
		mantle.lava_fall(Vector3(x * 54.0, -depth, -radius - 11.4), 0.0, 6.0, depth + 16.0, LAVA)
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.84, 0.66), 640.0, 60.0)
	g.add_lamp(Vector3(0, 12, -radius + 2.0), GLOWING, 420.0, 40.0)
	g.pop()
	_place_machine(center + Vector3(0, 56.0, -radius - 74.0), 0.72)


## Glutsee mit Ringstegen und Felsnadeln links und rechts der Brücke.
func _abyss() -> void:
	var middle := route.path.arena + Vector3(0, 0, route.path.arena_radius)
	for side: float in [-1.0, 1.0]:
		var spot := Vector3(side * 52.0, -20.0, middle.z + 26.0)
		reactor.broken_ring(spot, 26.0, 30.0, [Vector2(0.0, 2.6), Vector2(3.0, 5.9)], GLOWING)
		reactor.broken_ring(spot + Vector3(side * 6.0, 9.0, 96.0), 24.0, 28.0, [Vector2(0.4, 3.4), Vector2(4.0, 6.0)], GLOWING)
	var box := mantle.enclose(route, 62.0, 150.0, Surface.MAGMA, 0.0, 12.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 90, box.position.z - 90, box.size.x + 180, box.size.z + 180)
	mantle.lava(area, route.base, LAVA, 360.0, 40.0)
	for k in range(4, route.path.points.size() - 4, 5):
		var spot := route.path.points[k]
		if spot.distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(spot + Vector3.UP * 20.0, Color(1.0, 0.80, 0.62), 300.0, 44.0)
	var wide := box.grow(34.0)
	wide.size.z -= 70.0
	wide.position.z += 70.0
	_scatter(wide, 14, 30.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(44.0, 84.0)
		if g.random.randf() < 0.5:
			var lean := Vector3(sin(yaw), 0, cos(yaw))
			mantle.buttress(spot - lean * 9.0, spot + lean * 4.0 + Vector3.UP * height, Vector2(9, 11), Vector2(5, 6), yaw, IRON * 0.8, false)
			mantle.bastion(spot + lean * 4.0, yaw, Vector3(10, height * 0.9, 9), ALERT, IRON, 0.8)
		else:
			depths.mesa(spot + Vector3.UP * height * 0.8, 8.0, height * 0.8 + 3.0, roundi(spot.x), ROCK, 1.2, Surface.MAGMA)
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 8.0, yaw, 4.6, height * 0.8, LAVA))

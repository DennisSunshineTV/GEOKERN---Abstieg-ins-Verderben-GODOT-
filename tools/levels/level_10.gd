extends LevelPlan
## Level 10 „Krustentor“: Schleusenanlage in einer Granitschlucht über tosendem Wasser.
## Laternenstege, Druckkammer, Hydraulik und Verriegelungen, am Ende das riesige Tor.

const WATER := -17.0
const COLD := Color(0.84, 0.91, 1.0)
const FOAM := Color(0.16, 0.24, 0.26)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 10, Vector3(0, 0, 18), -24.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.86, 0.88, 0.92)
	route.rail = Color(0.22, 0.21, 0.20)
	route.wall = LIGHT * 0.75
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.70
	baker.min_sky = 0.40
	baker.damp = 0.9
	baker.dress = LevelDresser.overgrown()
	baker.ground_cover = Color(0.20, 0.195, 0.155, 0.45)
	baker.wet = 1.0

	_lantern_walk()
	route.bridge(16, 0, 6.0)
	route.tunnel(20, LevelIndustry.chamfer(9, 7.0, 2.2), 4.0, AMBER)
	_hydraulics()
	route.checkpoint()
	route.bridge(28, 2, 5.4)
	_locks()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.bridge(16, 1, 5.4)
	var guard := route.plateau(15.5)
	_guard_rock(guard)
	route.checkpoint(1.0)
	route.bridge(22, 1, 5.4)
	_gate_control()
	route.checkpoint()
	route.tunnel(14, LevelIndustry.chamfer(9, 7.0, 2.2), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_canyon()
	_finish(baker)


## Laternen beiderseits eines Weges von [param from] nach [param to].
func _lanterns(from: Vector3, to: Vector3, count: int, half: float) -> void:
	for k in count:
		for side: float in [-1.0, 1.0]:
			crust.post_lantern(from.lerp(to, (k + 0.5) / count) + Vector3(side * half, 0, 0))


## Nasser Laternensteg an der Felswand (Bildvorlage, links unten).
func _lantern_walk() -> void:
	var center := route.platform(30, 11, 0, 0.0, false)
	g.push(center, route.yaw)
	_lanterns(Vector3(0, 0, 14), Vector3(0, 0, -14), 4, 4.5)
	works.grate(Vector3(0, 0, 0), Vector2(2.6, 24))
	kit.crate_stack(Vector3(-3.9, 0, 11.6), 1.5, false)
	kit.crate_stack(Vector3(3.8, 0, 0.4), 1.6, false)
	g.pop()
	for k in 5:
		depths.mesa(center + Vector3(-13.0 - 3.0 * (k % 2), 9.0 + k * 3.0, 14.0 - k * 8.0), 7.5, 40.0 + k * 3.0, 40 + k, route.stone, 1.25)


## Äußere Druckkammer mit zwei Hydraulikkolben.
func _hydraulics() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 1, 0.0, false)
	g.push(center, yaw)
	for z: float in [-8.0, 8.0]:
		_great_piston(Vector3(-19.0, WATER - center.y - 2.0, z), 34.0)
	kit.pipe([Vector3(-13.0, 1.4, 11.0), Vector3(-10.4, 1.4, 11.0), Vector3(-10.4, 1.4, -11.4), Vector3(-13.4, 1.4, -11.4)], 0.34, YELLOW * 0.7)
	kit.pipe([Vector3(-13.0, 0.6, 11.8), Vector3(-9.6, 0.6, 11.8), Vector3(-9.6, 0.6, -12.2), Vector3(-13.4, 0.6, -12.2)], 0.24, DARK)
	mantle.pressure_tank(Vector3(6.4, 0, 10.6), PI * 0.5, 7.0, 1.7, AMBER)
	kit.console(Vector3(-2.4, 0, -12.6), 0.0, 2.6, AMBER)
	kit.barrier(Vector3(5.0, 0, 2.0), 0.5, 3.0)
	kit.crate_stack(Vector3(10.6, 0, 4.0), 0.2, false)
	works.grate(Vector3(0, 0, 2), Vector2(4.0, 12))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.4, 0, TAU, HAZARD)
	crust.post_lantern(Vector3(12.4, 0, 12.2))
	crust.post_lantern(Vector3(-5.6, 0, 12.4))
	g.pop()


## Deck mit den drei Hauptverriegelungen.
func _locks() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, -1, 0.0, false)
	g.push(center, yaw)
	mantle.gate(Vector3(0, 0, -14.6), 0.0, 13.0, 12.0, 0.0, RED, DARK * 1.5)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 12.6, 6.0, -16.4), Vector3(9.0, 36, 5), 0.3, true, DARK * 1.5)
		_great_piston(Vector3(x * 12.6, 1.0, -12.0) if x > 0.0 else Vector3(-19.0, WATER - center.y, 6.0), 17.0 if x > 0.0 else 34.0)
	for z: float in [-2.0, 7.0]:
		crust.alarm(Vector3(13.2, 1.8, z), -PI * 0.5)
	kit.crate_stack(Vector3(10.4, 0, 9.8), 0.2)
	kit.barrier(Vector3(4.6, 0, 3.6), -0.5, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.4, 0, TAU, HAZARD)
	crust.post_lantern(Vector3(-12.2, 0, 12.2))
	g.pop()


func _guard_rock(center: Vector3) -> void:
	g.push(center, route.yaw)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 0.5) / 7.0
		if absf(cos(a)) > 0.45:
			crust.post_lantern(LevelGeometry.polar(12.6, a))
	kit.boulder(Vector3(-8.0, 0.6, -5.4), Vector3(3.2, 2.6, 2.6), route.stone)
	kit.boulder(Vector3(7.8, 0.5, 5.2), Vector3(2.8, 2.2, 3.0), route.stone)
	g.pop()


## Torsteuerung unmittelbar vor der Arena.
func _gate_control() -> void:
	var center := route.platform(25, 25, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.control_room(Vector3(17.6, -0.6, 0), -PI * 0.5, 14.0, 4.2, AMBER)
	_great_piston(Vector3(-18.0, WATER - center.y - 2.0, 0.0), 40.0)
	kit.console(Vector3(-8.0, 0, -10.8), 0.0, 3.0, AMBER)
	kit.console(Vector3(8.0, 0, -10.8), 0.0, 3.0, RED)
	kit.crate_stack(Vector3(-9.6, 0, 8.8), 0.3)
	kit.barrier(Vector3(5.6, 0, 5.0), 0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	for x: float in [-11.4, 11.4]:
		crust.post_lantern(Vector3(x, 0, 11.4))
	g.pop()


## Verchromter Kolben mit gelben Manschetten auf einem Betonsockel.
func _great_piston(foot: Vector3, height: float) -> void:
	g.push(foot)
	g.box(Surface.CONCRETE, Vector3(0, height * 0.12, 0), Vector3(6.0, height * 0.24, 6.0), 0.3, true, LIGHT * 0.8)
	g.cylinder(Surface.ARMOR, Vector3(0, height * 0.24, 0), 2.3, 2.1, height * 0.10, 20, true, YELLOW * 0.85)
	g.cylinder(Surface.STEEL, Vector3(0, height * 0.34, 0), 1.25, 1.25, height * 0.42, 20, true, Color(1.9, 1.95, 2.0))
	g.cylinder(Surface.ARMOR, Vector3(0, height * 0.70, 0), 2.1, 2.1, height * 0.10, 20, false, YELLOW * 0.85)
	g.cylinder(Surface.ARMOR, Vector3(0, height * 0.80, 0), 1.8, 2.6, height * 0.20, 20, true, DARK)
	kit.light_strip(Vector3(-1.2, height * 0.18, 3.02), Vector3(1.2, height * 0.18, 3.02), Vector3.BACK, AMBER, 26.0, 0.3, 18.0)
	g.pop()


## Plattform vor dem Krustentor.
func _arena() -> void:
	var center := route.arena(37.0)
	g.push(center, route.yaw)
	mantle.arena_floor(37.0, AMBER, false, RED)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(34, -26), Vector2(35, -6), Vector2(38.6, -1), Vector2(38.6, 1.0)], 44, DARK * 1.7)
	crust.parapet(37.4, 9.0, DARK * 1.4, AMBER)
	for k in 13:
		var a := PI * 0.5 + TAU * (k + 1.0) / 14.0
		crust.post_lantern(LevelGeometry.polar(35.6, a))
	crust.sluice_gate(Vector3(0, -8.0, -50.0), 0.0, 48.0, 62.0, 2.2)
	for x: float in [-1.0, 1.0]:
		depths.mesa(Vector3(x * 53.0, 66.0, -50.0), 19.0, 94.0, 71 + int(x), route.stone, 1.15)
		depths.mesa(Vector3(x * 60.0, 44.0, -22.0), 13.0, 72.0, 81 + int(x), route.stone, 1.25)
		mantle.steam(Vector3(x * 9.0, -6.0, -47.0), 26.0, 9.0, Color(0.13, 0.14, 0.15))
		depths.waterfall(Vector3(x * 46.0, WATER - center.y, -22.0 + 3.4 * x), Vector3(x * 46.0, WATER - center.y, -22.0 - 3.4 * x), 44.0 - WATER + center.y)
	g.add_lamp(Vector3(0, 30, -6), COLD, 620.0, 72.0)
	works.light_shaft(Vector3(0, -8, -30), 74.0, 24.0, Color(0.06, 0.065, 0.07), Color(0.28, 0.31, 0.34))
	g.pop()


## Granitschlucht, unten das Wasser, darüber ferne Stege.
func _canyon() -> void:
	var box := mantle.enclose(route, 50.0, 96.0, Surface.ROCK, 0.36, 12.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 90, box.position.z - 90, box.size.x + 180, box.size.z + 180)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.0 * sin(x * 0.06) + 2.0 * cos(z * 0.07), 9.0, route.stone * 0.6)
	depths.water(area, WATER, FOAM)
	var wide := box.grow(16.0)
	_scatter(wide, 12, 20.0, 22.0, func(spot: Vector3, _yaw: float) -> void:
		var height := g.random.randf_range(14.0, 52.0)
		depths.mesa(spot + Vector3.UP * height, g.random.randf_range(5.0, 9.0), height + 2.0, roundi(spot.x * 3.0), route.stone, 1.3))
	_scatter(wide, 5, 22.0, 30.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 18.0
		var up := Vector3.UP * g.random.randf_range(16.0, 34.0)
		crust.concrete_deck(spot + up - way, spot + up + way, 5.0, route.base, true, true)
		for k in 4:
			crust.post_lantern(spot + up + way * (0.5 * k - 0.75)))
	_scatter(wide, 9, 13.0, 20.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 80.0, 11.0, Color(0.05, 0.055, 0.06), Color(0.20, 0.23, 0.26))
		mantle.steam(spot + Vector3.UP * (WATER - route.base), 13.0, 9.0, Color(0.11, 0.12, 0.13))
		g.add_lamp(spot + Vector3.UP * 34.0, COLD, 460.0, 58.0))

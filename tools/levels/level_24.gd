extends LevelPlan
## Level 24 „Brennender Abgrund“: Hängebrücken über der offenen Lavaschlucht unter
## brennenden Wolken. Riesenrohr mit Pylonen, abgerissene Brückenteile, Plaza als Arena.


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 12, Vector3(0, 0, 14), -36.0)
	route.stone = Color(0.82, 0.78, 0.76)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.5
	baker.lamp_limit = 0.7
	baker.min_sky = 0.40
	baker.damp = 0.35
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.14, 0.115, 0.10, 0.44)
	baker.wet = 0.45

	_cave()
	route.checkpoint()
	_great_bridge()
	route.support = LevelRoute.Support.ROCK
	route.platform(18, 18, 1)
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	_wreck()
	route.support = LevelRoute.Support.ROCK
	_guard_house()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.broken_deck(30, 2, 1.5)
	route.support = LevelRoute.Support.PIER
	route.platform(16, 16, 0)
	_pylon_pair(route.position, route.yaw, 34.0)
	route.deck(34)
	route.platform(14, 10, 0, 0.0, false)
	route.checkpoint(-3.0)
	_arena()
	_gorge()
	_finish(baker)


## Höhlenausgang mit Panzerportal (Bild 1).
func _cave() -> void:
	route.support = LevelRoute.Support.ROCK
	var center := route.plateau(12.0)
	g.push(center, 0.0)
	for part: Array in [[Vector3(-13, 0, 2), Vector3(10, 20, 18)], [Vector3(14, 0, 4), Vector3(10, 17, 16)], [Vector3(0, 0, 14), Vector3(26, 20, 9)], [Vector3(0, 13, 4), Vector3(30, 9, 20)]]:
		kit.boulder(part[0], part[1] * 1.2, route.stone, 3)
	kit.crate_stack(Vector3(-5.6, 0, -3.0), 0.3)
	kit.crate(Vector3(-5.0, 0, 0.5), 0.8)
	kit.rubble(Vector3(5.5, 0, -1.0), 2.6, 9, 0.7)
	g.pop()
	var portal := route.position
	route.tunnel(12, LevelIndustry.chamfer(8.4, 7.0, 2.4), 4.0, AMBER)
	g.push(portal, route.yaw)
	for k in 3:
		mantle.foil_pipe([Vector3(-13.0, 1.5 + k * 1.7, 5), Vector3(-9.0, 2.0 + k * 1.7, 2.5), Vector3(-7.4, 3.4 + k * 1.6, 0.0), Vector3(-7.4, 3.4 + k * 1.6, -8)], 0.62, Color(1.1, 0.6, 0.15), DARK * 1.6)
	for x: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(x * 5.6, 1.4, 0.86), Vector3(x * 5.6, 3.8, 0.86), Vector3.BACK, TEAL, 12.0, 0.36, 15.0)
	g.pop()


## Hängebrücke auf dem Riesenrohr.
func _great_bridge() -> void:
	route.support = LevelRoute.Support.ROCK
	route.platform(12, 12, 0, 0.0, false)
	route.support = LevelRoute.Support.NONE
	var from := route.position
	var length := 104.0
	route.deck(length * 0.5, 3.0, 5.0)
	route.deck(length * 0.5, -3.0, 5.0)
	g.push(from, route.yaw)
	mantle.giant_tube(Vector3(0, -4.6, 4), Vector3(0, -1.6, -length * 0.5), 3.0)
	mantle.giant_tube(Vector3(0, -1.6, -length * 0.5), Vector3(0, -4.6, -length - 4), 3.0)
	for part: Array in [[-4.0, 0.0], [-length * 0.5, 3.0], [4.0 - length, 0.0]]:
		mantle.pylon(Vector3(0, part[1], part[0]), 0.0, 27.0, 6.0, AMBER, TEAL, 40.0)
	for x: float in [-2.9, 2.9]:
		mantle.suspension(Vector3(x, 27.5, -4), Vector3(x, 30.5, -length * 0.5), 9.0, 2.4)
		mantle.suspension(Vector3(x, 30.5, -length * 0.5), Vector3(x, 27.5, 4 - length), 9.0, 2.4)
		mantle.suspension(Vector3(x, 27.5, -4), Vector3(x, 22, 30), 2.0, 60.0)
		mantle.suspension(Vector3(x, 27.5, 4 - length), Vector3(x * 4, 20, -length - 46), 3.0, 60.0)
	g.pop()


## Abgerissene Brückenstücke an Trossen (Bild 2).
func _wreck() -> void:
	for k in 5:
		route.gap(2.15, [-0.3, 0.3, -0.5, 0.4, 0.2][k])
		var before := route.position
		route.slab([5.0, 4.0, 6.0, 4.2, 5.0][k], 0.0, 18.0)
		g.push(before, route.yaw)
		for m in 7:
			var x := g.random.randf_range(-2.0, 2.0)
			var end := Vector3(x + g.random.randf_range(-1.5, 1.5), g.random.randf_range(-5.5, -2.0), -g.random.randf_range(0.5, 4.0))
			kit.cable(Vector3(x, -0.5, -0.2), end, 0.6, 0.05)
		g.pop()
	var line := route.position
	for x: float in [-3.0, 3.0]:
		mantle.suspension(line + Vector3.UP * 18.0 + route.right() * x + route.forward() * 3.0, line + Vector3.UP * 18.0 + route.right() * x - route.forward() * 38.0, 1.5, 90.0)
	route.gap(2.1)


## Wachhaus am Fels, der Weg führt hindurch.
func _guard_house() -> void:
	route.platform(16, 14, 0)
	route.stairs(2.85, 4.4)
	var at := route.position
	g.push(at, route.yaw)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 10.5, -7, -8), 0.0, Vector3(9, 20, 14), AMBER, LIGHT)
	g.box(Surface.ARMOR, Vector3(0, 11.0, -8), Vector3(16, 4.5, 14), 0.5, false, DARK * 1.3)
	kit.light_strip(Vector3(-2, 10.4, -0.94), Vector3(2, 10.4, -0.94), Vector3.BACK, TEAL, 14.0, 0.5, 18.0)
	g.pop()
	route.tunnel(16, LevelIndustry.chamfer(7.6, 6.2, 1.9), 3.0, AMBER)
	route.platform(16, 16, -1)


func _pylon_pair(from: Vector3, yaw: float, length: float) -> void:
	g.push(from, yaw)
	for z: float in [-2.5, 2.5 - length]:
		mantle.pylon(Vector3(0, 0, z), 0.0, 25.0, 5.6, AMBER, TEAL, 40.0)
	for x: float in [-2.6, 2.6]:
		mantle.suspension(Vector3(x, 25.5, -2.5), Vector3(x, 25.5, 2.5 - length), 7.0, 1.2)
	g.pop()


## Offene Lavaschlucht unter dem Himmel, in der Ferne die Kuppelfestung.
func _gorge() -> void:
	var box := mantle.enclose(route, 62.0, 40.0, Surface.MAGMA, 1.0, 16.0, Color(0.85, 0.80, 0.78), -1, true)
	var area := Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160)
	mantle.lava(area, route.base, LAVA, 240.0, 36.0)
	mantle.lava_land(area, route.base, 0.5, 13.0)
	var wide := box.grow(44.0)
	_scatter(wide, 15, 21.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(24.0, 56.0)
		var radius := g.random.randf_range(8.0, 14.0)
		depths.mesa(spot + Vector3.UP * height, radius, height + 4.0, roundi(spot.x), route.stone, 1.05, Surface.MAGMA)
		if g.random.randf() < 0.7:
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * radius, yaw, 5.0, height))
	# Kuppelfestung am Horizont hinter der Arena
	var far := route.path.arena + route.forward() * 105.0 + route.right() * 34.0 + Vector3.UP * 8.0
	depths.mesa(far, 34.0, 50.0, 71, route.stone, 1.25, Surface.MAGMA)
	mantle.furnace(far, 21.0, 10.0, 1, LAVA, false, false)
	mantle.cap(Surface.ARMOR, far + Vector3.UP * 11.0, 19.0, 13.0, DARK * 1.6, 30)
	for k in 9:
		var a := TAU * k / 9.0
		mantle.obelisk(far + LevelGeometry.polar(28.0, a), 0.0, 24.0 + 12.0 * (k % 2), 4.0, LAVA, false)
	mantle.lava_fall(far - route.forward() * 33.0 + Vector3.DOWN * 40.0, route.yaw, 9.0, 40.0)


## Offene Plaza mit zwei Pylonen (Bild 3).
func _arena() -> void:
	var center := route.arena(36.0)
	g.push(center, route.yaw)
	mantle.arena_floor(36.0, LAVA, true, AMBER)
	mantle.arena_props(36.0, 7, TEAL)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(24, -26), Vector2(31, -5), Vector2(37.2, -0.8), Vector2(37.2, 1.2)], 40, DARK * 1.2)
	depths.mesa(Vector3(0, -8, 0), 27.0, 30.0, 88, route.stone, 1.3, Surface.MAGMA)
	for k in 40:
		var a := PI * 0.5 + 0.09 + (TAU - 0.18) * k / 40.0
		var b := PI * 0.5 + 0.09 + (TAU - 0.18) * (k + 1) / 40.0
		var m := (a + b) * 0.5
		kit.railing([LevelGeometry.polar(36.4, a), LevelGeometry.polar(36.4, b)], DARK * 1.7)
		if k % 4 == 2:
			g.push(LevelGeometry.polar(36.4, m), atan2(-cos(m), -sin(m)))
			g.box(Surface.ARMOR, Vector3(0, 0.8, 0), Vector3(3.0, 1.9, 1.4), 0.3, true, DARK)
			kit.light_strip(Vector3(-0.9, 0.9, 0.72), Vector3(0.9, 0.9, 0.72), Vector3.BACK, TEAL if k % 8 == 2 else AMBER, 10.0, 0.4, 15.0)
			g.pop()
	kit.paint_ring(Vector3.ZERO, 16.0, 0.3, 0, TAU, Color(0.4, 0.9, 0.9))
	for x: float in [-1.0, 1.0]:
		mantle.pylon(Vector3(x * 27.0, 0, -13.0), x * -0.5, 32.0, 6.4, AMBER, TEAL)
		mantle.suspension(Vector3(x * 27.0, 32, -13), Vector3(x * 70.0, 14, 24), 5.0, 90.0, 0.5)
	g.pop()

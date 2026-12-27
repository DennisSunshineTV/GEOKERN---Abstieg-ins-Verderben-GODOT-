extends LevelPlan
## Level 33 „Tiefenfestung“: Festung in grauer Schlucht unter Gewitterwolken. A-Tor, Innenhof
## mit Panzerläden, Brücken zwischen den Türmen, offener Ringhof als Arena.

const STEEL := Color(0.92, 0.95, 1.0)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 15, Vector3(0, 0, 18), -26.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.78, 0.82, 0.88)
	route.wall = STEEL
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.65
	baker.min_sky = 0.30
	baker.damp = 0.5
	baker.dress = LevelDresser.outpost()
	baker.ground_cover = Color(0.20, 0.19, 0.165, 0.44)
	baker.wet = 0.8

	_approach()
	_courtyard()
	route.checkpoint()
	route.stairs(3.8)
	route.deck(30, 0.0, 5.0)
	route.platform(14, 14, 1)
	route.checkpoint()
	_tower_bridges()
	route.platform(16, 16, -1)
	route.checkpoint()
	route.broken_deck(28, 2)
	var tower := route.ring(6.0, 9.6, PI * 0.5, -1.0)
	mantle.lift_column(tower, 6.02, route.base, tower.y + 34.0, LevelMantle.GOLD, 12, 9.0)
	route.deck(20)
	route.stairs(-2.85)
	route.platform(16, 16, 1)
	route.checkpoint()
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, AMBER, STEEL)
	g.pop()
	route.tunnel(20, PackedVector2Array(), 4.0, TEAL)
	route.checkpoint(-2.0)
	_arena()
	_canyon()
	_finish(baker)


## Auffahrt zum riesigen A-Tor (Bild 1).
func _approach() -> void:
	route.platform(30, 36, 0, 0.0, false)
	var at := route.position
	g.push(at, route.yaw)
	depths.mesa(Vector3(0, -0.9, 15), 27.0, 27.0, 15, route.stone, 1.2)
	mantle.armored_car(Vector3(-13.0, 0, 17), 0.5)
	kit.crate_stack(Vector3(-13.5, 0, 26), 0.2)
	kit.crate_stack(Vector3(13.6, 0, 20), 1.4)
	for x: float in [-1.0, 1.0]:
		for z: float in [4.0, 14.0, 24.0]:
			kit.bollard(Vector3(x * 6.4, 0, z))
		kit.paint_line([Vector3(x * 5.0, 0, 29), Vector3(x * 5.0, 0, 1)], 0.35)
		# Schräge Flanken des A-Tors
		mantle.buttress(Vector3(x * 17.0, -8, 6.0), Vector3(x * 4.6, 37, -7.0), Vector2(7.5, 9.0), Vector2(4.0, 6.0), 0.0, STEEL)
		mantle.buttress(Vector3(x * 22.0, -10, 1.0), Vector3(x * 9.5, 27, -8.0), Vector2(7.0, 9.0), Vector2(4.0, 6.0), 0.0, DARK * 1.5)
		kit.light_strip(Vector3(x * 14.4, 3.6, 7.62), Vector3(x * 12.2, 11.0, 5.35), Vector3(0, 0.28, 1), AMBER, 18.0, 1.5, 24.0)
		mantle.turret(Vector3(x * 26.0, 12.0, 6.0), x * -0.3, 1.5)
		g.box(Surface.ARMOR, Vector3(x * 27.0, 2.0, 0), Vector3(14, 20, 14), 0.4, true, DARK * 1.4)
		works.floodlight(Vector3(x * 16.4, 0, 9.0), x * -0.4, 9.0)
	g.box(Surface.ARMOR, Vector3(0, 27, -7.0), Vector3(12, 22, 7), 0.6, false, STEEL)
	kit.light_strip(Vector3(0, 20, -3.46), Vector3(0, 36, -3.46), Vector3.BACK, AMBER, 26.0, 1.5, 32.0)
	mantle.gate(Vector3(0, 0, 0.0), 0.0, 13.0, 13.0, 0.9, AMBER, STEEL)
	g.pop()
	route.tunnel(30, LevelIndustry.chamfer(11, 9.6, 3.4), 4.0, AMBER)


## Innenhof mit Panzerläden, Leitstand und Freitreppe (Bild 2).
func _courtyard() -> void:
	var center := route.platform(34, 44, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.shutter(Vector3(-21.0, 0, 7), PI * 0.5, 11.0, 8.4, AMBER)
	mantle.shutter(Vector3(-21.0, 0, -9), PI * 0.5, 9.0, 7.6, AMBER)
	mantle.control_room(Vector3(19.5, 0, 6), -PI * 0.5, 14.0, 5.6, AMBER)
	mantle.shutter(Vector3(21.0, 0, -9), -PI * 0.5, 9.0, 7.0, TEAL)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 12.0, 0, -21.5), 0.0, Vector3(14, 26, 8), AMBER, STEEL)
		mantle.bastion(Vector3(x * 17.0, 0, 21.0), 0.0, Vector3(14, 24, 8), AMBER, DARK * 1.5)
		for z: float in [-15.6, -1.0, 14.0]:
			kit.bollard(Vector3(x * 13.5, 0, z), 2.6)
		kit.paint_line([Vector3(x * 4.0, 0, 16), Vector3(x * 4.0, 0, 2), Vector3(x * 9.0, 0, -4), Vector3(x * 9.0, 0, -16)], 0.35)
	works.grate(Vector3(-7, 0, 4), Vector2(5, 9))
	works.grate(Vector3(7, 0, -2), Vector2(5, 9))
	kit.crate_stack(Vector3(-10.5, 0, 12.5), 0.3)
	kit.crate_stack(Vector3(10.5, 0, 13.0), 2.0)
	kit.crate_stack(Vector3(8.6, 0, -12.5), 0.9)
	for p: Vector3 in [Vector3(-4, 11, 4), Vector3(8, 14, -8)]:
		station.drone(p, 0.5, 1.5)
		works.light_cone(p + Vector3.DOWN * 0.8, Vector3(-0.3, -1, 0.2).normalized(), 12.0, 3.4, Color(0.16, 0.18, 0.15))
	works.deck(Vector3(-24, 9.4, -16.8), Vector3(24, 9.4, -16.8), 3.0)
	g.pop()


## Stege zwischen Wehrtürmen.
func _tower_bridges() -> void:
	route.deck(22)
	var spot := route.position
	route.platform(12, 12, 0)
	mantle.bastion(spot + route.right() * 12.0 + route.forward() * 6.0 + Vector3.DOWN * 26.0, route.yaw, Vector3(11, 48, 11), AMBER, STEEL)
	mantle.turret(spot - route.right() * 4.0 + route.forward() * 9.6, route.yaw - 0.6, 1.0)
	route.gap()
	route.slab(4.4, 0.3, 14.0)
	route.gap()
	route.slab(4.4, 0.3, 14.0)
	route.gap()
	route.deck(16, 0.6)


## Schlucht mit Festungstürmen und Verbindungsbrücken.
func _canyon() -> void:
	var box := mantle.enclose(route, 58.0, 46.0, Surface.ROCK, 1.0, 14.0, Color(0.66, 0.70, 0.78), -1, true)
	works.ground(Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160), func(x: float, z: float) -> float:
		return route.base + 1.5 * sin(x * 0.07) + 1.8 * cos(z * 0.06), 6.0, Color(0.6, 0.64, 0.7))
	var wide := box.grow(40.0)
	_scatter(wide, 12, 20.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(44.0, 74.0)
		mantle.bastion(spot - Vector3.UP * 2.0, yaw, Vector3(13, height, 12), AMBER, STEEL * 0.9, 0.6)
		mantle.obelisk(spot + Vector3.UP * (height - 3.0), yaw, height * 0.3, 4.0, AMBER, false))
	_scatter(wide, 4, 16.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		depths.mesa(spot + Vector3.UP * 20.0, 6.0, 22.0, roundi(spot.x), route.stone, 1.0)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 6.0, yaw, 4.0, 20.0, AMBER))


## Offener Ringhof unter den Wolken (Bild 3).
func _arena() -> void:
	var center := route.arena(37.0)
	g.push(center, route.yaw)
	mantle.arena_floor(37.0, AMBER, false, TEAL)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(34, -26), Vector2(40, -4), Vector2(40, 1.2)], 40, DARK * 1.3)
	mantle.rampart(37.4, 10.0, 11.0, STEEL, AMBER, AMBER, 8)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		if k < 7:
			mantle.turret(LevelGeometry.polar(38.4, a, 10.8), atan2(-cos(a), -sin(a)), 1.2)
	for r: float in [9.0, 16.0]:
		for k in 40:
			var a := TAU * k / 40.0
			var b := TAU * (k + 0.9) / 40.0
			var up := Vector3.UP * 0.02
			if k % 10 != 9:
				g.quad(Surface.GLOW, LevelGeometry.polar(r, b) + up, LevelGeometry.polar(r + 0.32, b) + up, LevelGeometry.polar(r + 0.32, a) + up, LevelGeometry.polar(r, a) + up, Color(AMBER, 1.0), 9.0)
			if k % 7 == 0:
				g.add_lamp(LevelGeometry.polar(r, a, 1.0), AMBER, 16.0, 9.0)
	# Panzersperren als Deckung
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		var p := LevelGeometry.polar(27.0, a)
		g.push(p, atan2(-cos(a), -sin(a)))
		mantle.buttress(Vector3.ZERO, Vector3(0, 2.0, -0.3), Vector2(5.0, 2.4), Vector2(4.0, 1.2), 0.0, STEEL)
		for x: float in [-1.4, 1.4]:
			kit.light_strip(Vector3(x, 0.5, 1.12), Vector3(x, 1.5, 0.72), Vector3(0, 0.4, 1), AMBER, 8.0, 0.34, 12.0)
		g.pop()
	g.add_lamp(Vector3(0, 22, 0), Color(0.75, 0.85, 1.0), 300.0, 56.0)
	for k in 5:
		mantle.steam(LevelGeometry.polar(31.0, TAU * (k + 0.2) / 5.0), 7.0, 5.0, Color(0.07, 0.08, 0.09))
	g.pop()

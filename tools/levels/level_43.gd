extends LevelPlan
## Level 43 „Letzte Barriere“: innerster Verteidigungsring vor dem Kern. Brücke zum
## Achtecktor, Schienenplattformen mit Sperrwänden, Laternenreaktoren, Ringhalle.


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 19, Vector3(0, 0, 18), -32.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.74, 0.78, 0.84)
	baker.lamp_scale = 1.75
	baker.lamp_limit = 0.65
	baker.min_sky = 0.30
	baker.damp = 0.6
	baker.dress = LevelDresser.outpost()
	baker.ground_cover = Color(0.18, 0.17, 0.155, 0.42)
	baker.wet = 0.8

	_bridge()
	route.platform(16, 18, 0)
	route.checkpoint()
	_barrier_deck(30.0, 24.0)
	route.stairs(2.85)
	route.platform(14, 16, -1)
	route.checkpoint()
	route.broken_deck(24, 2)
	var reactor := route.ring(4.4, 8.4, -PI * 0.5, 1.0)
	_lantern_reactor(reactor, 4.42)
	route.deck(12)
	_barrier_deck(26.0, 22.0)
	route.checkpoint(-3.0)
	for k in 3:
		route.gap(2.15, 0.3)
		route.slab(4.4)
	route.gap(2.1)
	route.platform(16, 16, 1)
	route.checkpoint()
	route.deck(10)
	route.stairs(-3.8)
	_barrier_deck(24.0, 20.0)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, TEAL)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 13.0, -14, -4), 0.0, Vector3(11, 32, 8), TEAL, LIGHT)
	g.pop()
	route.tunnel(24, PackedVector2Array(), 4.0, TEAL)
	route.checkpoint(-2.0)
	_arena()
	_canyon()
	_finish(baker)


## Lange Brücke zum Achtecktor (Bild 1).
func _bridge() -> void:
	route.platform(48, 20, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.0), 0.0, 14.0, 13.0, 0.66, AMBER, LIGHT, AMBER)
	g.box(Surface.ARMOR, Vector3(0, 21, -4), Vector3(26, 9, 7), 0.6, false, LIGHT)
	kit.light_strip(Vector3(-2, 19.6, -0.46), Vector3(2, 19.6, -0.46), Vector3.BACK, AMBER, 18.0, 0.9, 24.0)
	for x: float in [-1.0, 1.0]:
		mantle.buttress(Vector3(x * 16.0, -14, 3.0), Vector3(x * 9.0, 24, -4.0), Vector2(7, 8), Vector2(4, 5), 0.0, LIGHT)
		mantle.bastion(Vector3(x * 28.0, -26, -6), 0.0, Vector3(18, 44, 12), AMBER, DARK * 1.6)
		for z: float in [8.0, 30.0]:
			_teal_pylon(Vector3(x * 17.0, -26, z), 62.0 if z < 20.0 else 52.0)
		for k in 5:
			var z := 5.0 + k * 9.0
			g.box(Surface.ARMOR, Vector3(x * 9.2, 0.7, z), Vector3(1.2, 1.8, 1.4), 0.25, true, DARK)
			kit.bollard(Vector3(x * 9.2, 1.5, z), 1.4)
		for k in 4:
			var p := Vector3(x * 4.6, 0.03, 44.0 - k * 11.0)
			kit.light_strip(p, p + Vector3(0, 0, -3.4), Vector3.UP, AMBER, 7.0, 0.36, 10.0)
		works.grate(Vector3(x * 2.2, 0, 32), Vector2(2.6, 24))
	kit.crate_stack(Vector3(-7.2, 0, 40), 0.1)
	kit.crate_stack(Vector3(-7.2, 0, 35.5), 0.0)
	mantle.gate(Vector3(0, 0, 48.4), PI, 9.0, 8.0, 0.0, AMBER)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 11.0, 7, 49.4), Vector3(10, 16, 3), 0.3, true, DARK * 1.2)
	# Ringturm hoch über dem Tor
	var top := Vector3(0, 34, -11)
	mantle.lift_column(top, 7.0, 14.0, 78.0, TEAL, 12, 12.0)
	for k in 2:
		mantle.orbit_ring(top + Vector3.UP * (k * 13.0), 20.0 - k * 4.0, 0.0, 0.0, AMBER, 26)
	g.pop()
	route.tunnel(20, LevelIndustry.chamfer(10, 8.4, 2.8), 4.0, TEAL)


func _teal_pylon(foot: Vector3, height: float) -> void:
	mantle.buttress(foot, foot + Vector3.UP * height, Vector2(6, 6), Vector2(3.6, 3.6), 0.0, LIGHT, false)
	for k in 4:
		g.push(foot, k * PI * 0.5)
		for row in 2:
			var y := height * (0.62 + row * 0.18)
			var z := lerpf(3.0, 1.8, y / height) + 0.06
			kit.light_strip(Vector3(-0.5, y, z), Vector3(0.5, y + height * 0.1, z - 0.12), Vector3.BACK, TEAL if row else AMBER, 14.0, 0.8, 24.0)
		g.pop()


## Breite Plattform mit Schienen und versetzten Sperrwänden (Bild 2).
func _barrier_deck(length: float, width: float) -> void:
	route.platform(length, width, 0, 0.0, false)
	g.push(route.position, route.yaw)
	var walls := roundi(length / 8.0)
	for k in walls:
		var side := -1.0 if k % 2 == 0 else 1.0
		var z := length - 5.0 - k * (length - 8.0) / maxi(1, walls - 1)
		var wide := width * 0.5 - 3.4
		mantle.barrier_wall(Vector3(side * (wide * 0.5 + 2.2), 0, z), 0.0, wide, 4.6)
		for shift: float in [-1.3, 1.3]:
			g.box(Surface.STEEL, Vector3(0, 0.03, z + shift), Vector3(width * 0.92, 0.07, 0.16), 0.01, false, DARK)
		kit.crate_stack(Vector3(-side * (width * 0.5 - 2.2), 0, z), side * 1.4, k % 2 == 0)
	kit.paint_line([Vector3(0, 0, length - 1), Vector3(0, 0, 1)], 0.4, HAZARD)
	for x: float in [-1.0, 1.0]:
		kit.bollard(Vector3(x * (width * 0.5 - 0.9), 0, 1.2), 2.4, RED if x > 0 else AMBER)
	g.pop()


## Reaktor wie eine Laterne: Bernsteinkern zwischen türkisen Kränzen.
func _lantern_reactor(center: Vector3, radius: float, solid := true) -> void:
	g.cylinder(Surface.ARMOR, Vector3(center.x, route.base, center.z), radius, radius, center.y - route.base + 1.2, 22, solid, DARK * 1.3)
	g.push(center)
	for y: float in [1.2, 9.6]:
		mantle.lathe(Surface.ARMOR, Vector3(0, y, 0), [Vector2(radius * 0.9, 0), Vector2(radius * 1.05, 0.3), Vector2(radius * 1.05, 1.1), Vector2(radius * 0.7, 1.6), Vector2(0.01, 1.6)], 22, LIGHT)
		mantle.torus(Surface.GLOW, Vector3(0, y + 0.7, 0), radius * 1.06, 0.14, Color(TEAL, 1.0), 30)
	mantle.coil(Vector3(0, 2.8, 0), radius * 0.6, 6.8, AMBER, 5)
	for k in 6:
		works.beam(LevelGeometry.polar(radius * 0.84, TAU * k / 6.0, 2.0), LevelGeometry.polar(radius * 0.84, TAU * k / 6.0, 10.0), 0.36, DARK)
	mantle.lathe(Surface.ARMOR, Vector3(0, 11.0, 0), [Vector2(radius * 0.6, 0), Vector2(radius * 0.3, 1.6), Vector2(radius * 0.14, 6.0)], 14, DARK)
	for k in 4:
		g.add_lamp(LevelGeometry.polar(radius + 2.0, TAU * k / 4.0, 6.0), AMBER if k % 2 else TEAL, 70.0, 20.0)
	if solid:
		g.add_box_solid(Vector3(0, 6, 0), Vector3(radius * 1.6, 12, radius * 1.6))
	g.pop()


func _canyon() -> void:
	var box := mantle.enclose(route, 54.0, 62.0, Surface.ROCK, 0.9, 13.0, Color(0.62, 0.66, 0.72), -1, true)
	var area := Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160)
	mantle.lava(area, route.base, LAVA, 190.0, 36.0)
	mantle.lava_land(area, route.base, 0.62, 10.0)
	var wide := box.grow(34.0)
	_scatter(wide, 8, 20.0, 26.0, func(spot: Vector3, _yaw: float) -> void:
		_teal_pylon(spot, g.random.randf_range(56.0, 84.0)))
	_scatter(wide, 7, 17.0, 22.0, func(spot: Vector3, _yaw: float) -> void:
		_lantern_reactor(spot + Vector3.UP * g.random.randf_range(28.0, 38.0), 4.6, false))
	_scatter(wide, 5, 16.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		depths.mesa(spot + Vector3.UP * 40.0, 8.0, 43.0, roundi(spot.x), route.stone, 1.05)
		depths.waterfall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 8.0 + Vector3(cos(yaw), 0, -sin(yaw)) * 2.4,
				spot + Vector3(sin(yaw), 0, cos(yaw)) * 8.0 - Vector3(cos(yaw), 0, -sin(yaw)) * 2.4, 40.0, Color(0.42, 0.46, 0.50), 0.8, Color(0.7, 0.85, 1.0)))


## Ringhalle mit türkisem Kernstrahl (Bild 3).
func _arena() -> void:
	var center := route.arena(36.0)
	g.push(center, route.yaw)
	mantle.arena_floor(36.0, AMBER, false, TEAL)
	station.round_hall(36.6, 36.0, Vector2(9, 8), 12.0, DARK * 1.7, AMBER, Surface.ARMOR)
	mantle.arena_props(36.0, 6, AMBER)
	for part: Array in [[7.0, TEAL], [12.0, AMBER], [25.0, AMBER]]:
		for k in 40:
			var a := TAU * k / 40.0
			var b := TAU * (k + 0.9) / 40.0
			var up := Vector3.UP * 0.02
			if k % 10 != 9:
				g.quad(Surface.GLOW, LevelGeometry.polar(part[0], b) + up, LevelGeometry.polar(part[0] + 0.34, b) + up, LevelGeometry.polar(part[0] + 0.34, a) + up, LevelGeometry.polar(part[0], a) + up, Color(part[1], 1.0), 9.0)
			if k % 8 == 0:
				g.add_lamp(LevelGeometry.polar(part[0], a, 1.0), part[1], 18.0, 10.0)
	for y: float in [19.0, 24.0, 29.0]:
		station.ring_light(Vector3(0, y, 0), 34.0 - (y - 19.0) * 0.6, 1.3, AMBER, 50.0, 36, 6)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		mantle.buttress(LevelGeometry.polar(33.0, a), LevelGeometry.polar(27.0, a, 35.0), Vector2(3.6, 4.0), Vector2(2.4, 3.0), atan2(-cos(a), -sin(a)), DARK * 1.4)
	mantle.energy_column(Vector3(0, 0.4, -27.0), 1.8, 36.0, TEAL, 260.0)
	mantle.emitter(Vector3(0, 0.8, -27.0), 3.4, TEAL)
	g.add_lamp(Vector3(0, 26, 0), Color(0.75, 0.95, 0.95), 420.0, 56.0)
	g.pop()

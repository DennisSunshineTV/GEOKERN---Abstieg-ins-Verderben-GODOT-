extends LevelPlan
## Level 31 „Druckzone“: Hydraulikanlage gegen den Druck des unteren Erdmantels. Runde
## Druckschleuse, Tankhalle mit Kolben über dem Tiefwasserbecken, Kolbenhalle als Arena.

const DEEP := Color(0.05, 0.42, 0.44)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 13, Vector3(0, 0, 16), -18.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.85, 0.88, 0.9)
	baker.lamp_scale = 1.9
	baker.lamp_limit = 0.65
	baker.min_sky = 0.42
	baker.damp = 0.75
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.13, 0.135, 0.125, 0.36)

	_lock()
	route.platform(20, 16, 0)
	route.checkpoint()
	_tank_hall()
	route.platform(16, 16, 1)
	route.checkpoint()
	route.stairs(3.8)
	route.deck(14)
	var hub := route.ring(5.6, 9.2, PI * 0.5)
	_piston_cluster(hub)
	route.broken_deck(26, 2)
	route.platform(14, 14, -1)
	route.checkpoint()
	route.stairs(-3.8)
	for k in 3:
		route.gap(2.15, 0.25)
		route.slab(4.2, 0.0, 20.0)
	route.gap(2.1)
	route.platform(16, 16, 1)
	var last := route.path.points.size()
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, TEAL)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 13.0, -12, -4), 0.0, Vector3(11, 28, 8), AMBER, DARK * 1.3)
	g.pop()
	route.checkpoint()
	route.tunnel(26, LevelIndustry.arch(5.0, 3.2), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_basin(last)
	_finish(baker)


## Riesige Druckschleuse mit Leitstand (Bild 1).
func _lock() -> void:
	route.platform(26, 38, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.round_gate(Vector3(0, 0, -0.8), 0.0, 8.4)
	g.box(Surface.ARMOR, Vector3(0, 21.5, -4), Vector3(44, 8, 4), 0.3, true, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 18.6, 10, -4.4), Vector3(9, 24, 4), 0.3, true, DARK * 1.2)
	mantle.control_room(Vector3(-14.0, 0, 14), PI * 0.5, 14.0, 5.4)
	kit.stairs(Vector3(-11.0, 0, 5.6), -PI * 0.5 + PI, 2.4, 2.66, 0.34, Surface.PLATES)
	mantle.foil_pipe([Vector3(-9, 15, 26), Vector3(-9, 16, 14), Vector3(-9, 18, 4), Vector3(-9, 18, -4)], 1.4, DARK, LIGHT)
	kit.crate_stack(Vector3(-15.0, 0, 23.0), 0.1)
	kit.crate_stack(Vector3(14.8, 0, 8.0), 1.3)
	kit.crate(Vector3(16.0, 0, 14.0), 0.4, Vector3(2.4, 1.6, 1.6))
	mantle.lantern(Vector3(16.5, 0, 20.0), 4.2, WHITE)
	for x: float in [-3.4, 3.4]:
		works.grate(Vector3(x, 0, 13), Vector2(2.4, 20))
		for k in 4:
			var p := Vector3(x * 1.7, 0.03, 23.0 - k * 5.5)
			kit.light_strip(p, p + Vector3(0, 0, -2.2), Vector3.UP, AMBER, 6.0, 0.3, 9.0)
	mantle.steam(Vector3(12.0, 0, 2.5), 9.0, 4.0)
	mantle.steam(Vector3(-11.0, 0, 2.5), 6.0, 3.0)
	# Rückwand
	mantle.gate(Vector3(0, 0, 26.6), PI, 9.0, 8.0, 0.0, AMBER)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 13.5, 7, 27.4), Vector3(14, 14, 3), 0.3, true, DARK * 1.2)
	g.pop()
	route.tunnel(38, LevelIndustry.arch(6.4, 4.4, 18), 3.0, AMBER)


## Steg zwischen Drucktanks und Tiefwasserbecken (Bild 2).
func _tank_hall() -> void:
	var from := route.position
	route.deck(56, 0.0, 6.0)
	g.push(from, route.yaw)
	g.box(Surface.PLATES, Vector3(-10.2, -0.5, -28), Vector3(14.2, 1.0, 56), 0.0, true)
	for k in 5:
		kit.pier(Vector3(-10.5, -18, -5 - k * 11.5), 0.0, 17.0, Vector2(6, 4), Vector2(11, 4), false, DARK * 1.2)
	for z: float in [-17.0, -42.0]:
		mantle.pressure_tank(Vector3(-11.0, 0, z), PI * 0.5, 17.0, 4.0, AMBER)
		for k in 2:
			mantle.piston(Vector3(-11.0, 8.6, z - 4.0 + k * 8.0), 1.1, 11.0, 0.45, false)
	g.box(Surface.ARMOR, Vector3(-11.0, 20.4, -29), Vector3(5, 2, 54), 0.3, false, DARK * 1.3)
	for z: float in [-3.0, -29.0, -55.0]:
		mantle.buttress(Vector3(-17.0, -18, z), Vector3(-13.0, 21, z), Vector2(3, 3), Vector2(2.4, 2.4), 0.0, LIGHT, false)
	kit.console(Vector3(-5.2, 0, -4.4), PI * 0.5, 4.0, TEAL)
	kit.console(Vector3(-5.2, 0, -29.5), PI * 0.5, 3.0, TEAL)
	kit.crate_stack(Vector3(-5.4, 0, -54.0), 0.2)
	mantle.foil_pipe([Vector3(9, 13, 2), Vector3(9, 13, -16), Vector3(9, 9, -26), Vector3(9, -4, -30), Vector3(9, -17, -30)], 1.7, LevelMantle.BRASS, LIGHT)
	mantle.steam(Vector3(-6.4, 0, -29.0), 7.0, 3.0)
	# Quersteg über dem Becken
	works.deck(Vector3(-13, 11.0, -50), Vector3(40, 11.0, -50), 3.0)
	g.pop()


func _piston_cluster(center: Vector3) -> void:
	var foot := Vector3(center.x, route.base, center.z)
	g.push(foot)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 5.6, 5.6, center.y - route.base + 0.5, 28, true, DARK * 1.2)
	g.push(Vector3(0, center.y - route.base + 0.5, 0))
	for k in 4:
		mantle.piston(LevelGeometry.polar(3.0, TAU * (k + 0.5) / 4.0), 1.15, 15.0, [0.4, 0.6, 0.5, 0.66][k])
	mantle.lathe(Surface.ARMOR, Vector3(0, 15.0, 0), [Vector2(4.6, 0), Vector2(5.2, 0.4), Vector2(5.2, 2.4), Vector2(3.0, 3.6), Vector2(0.01, 3.8)], 24, LIGHT)
	g.pop()
	g.pop()


func _basin(last: int) -> void:
	var box := mantle.enclose(route, 28.0, 58.0, Surface.ROCK, 0.0, 6.0, Color(0.72, 0.78, 0.8), last)
	depths.water(Rect2(box.position.x - 40, box.position.z - 40, box.size.x + 80, box.size.z + 80), route.base + 2.0, DEEP)
	var wide := box.grow(17.0)
	var index := [0]
	_scatter(wide, 10, 14.0, 19.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			mantle.piston(spot, 2.6, 34.0, 0.5, false)
		elif index[0] % 3 == 1:
			mantle.bastion(spot, yaw, Vector3(11, 36, 9), AMBER if index[0] % 2 else TEAL, DARK * 1.5)
		else:
			station.core_column(spot, 2.6, 26.0))
	for k in 18:
		var spot := route.path.sample(route.path.get_length() * 0.66 * k / 18.0)
		g.add_lamp(Vector3(spot.x + 13.0, route.base + 4.0, spot.z + 7.0), TEAL, 130.0, 26.0)


## Kolbenhalle unter der türkisen Kuppel (Bild 3).
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, AMBER, false, TEAL)
	station.round_hall(34.6, 30.0, Vector2(9, 8), 11.0, DARK * 1.7, TEAL, Surface.ARMOR)
	mantle.arena_props(34.0, 7, AMBER)
	mantle.hex_dome(Vector3(0, 30.0, 0), 13.0, TEAL, 0.5)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		var p := LevelGeometry.polar(29.6, a)
		if k % 2 == 0:
			mantle.piston(p, 1.7, 26.0, 0.6)
			g.push(p, atan2(-cos(a), -sin(a)))
			g.box(Surface.ARMOR, Vector3(0, 2.0, 0.6), Vector3(4.6, 4.0, 4.0), 0.5, true, DARK)
			g.quad(Surface.PAINT, Vector3(-1.6, 0.8, 2.62), Vector3(1.6, 0.8, 2.62), Vector3(1.6, 3.2, 2.62), Vector3(-1.6, 3.2, 2.62), HAZARD)
			g.pop()
		else:
			g.push(LevelGeometry.polar(31.0, a))
			mantle.coil(Vector3(0, 5.0, 0), 1.7, 8.0, TEAL, 1)
			g.box(Surface.ARMOR, Vector3(0, 2.3, 0), Vector3(4.4, 4.6, 4.4), 0.4, true, DARK)
			g.pop()
	g.add_lamp(Vector3(0, 24, 0), Color(0.7, 0.95, 0.95), 460.0, 54.0)
	works.light_shaft(Vector3.ZERO, 30.0, 22.0, Color(0.02, 0.05, 0.05), Color(0.08, 0.24, 0.23))
	for k in 6:
		mantle.steam(LevelGeometry.polar(27.0, TAU * (k + 0.2) / 6.0), 7.0, 4.0)
	g.pop()

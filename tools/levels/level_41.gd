extends LevelPlan
## Level 41 „Kernschleuse“: Schleusentor zur Kernregion unter falschem Abendhimmel. Drei
## Wabenbögen, Maschinenhalle um die Bernsteinsäule, Obeliskenhalle als Arena.

const HONEY := LevelMantle.GOLD


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 17, Vector3(0, 0, 16), -30.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.8, 0.8, 0.84)
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.68
	baker.min_sky = 0.34
	baker.damp = 0.6
	baker.dress = LevelDresser.outpost()
	baker.ground_cover = Color(0.22, 0.19, 0.155, 0.44)
	baker.wet = 0.7

	_arches()
	route.platform(16, 20, 0)
	route.checkpoint()
	route.deck(18, 0.0, 5.0)
	var hub := route.ring(8.0, 13.0, -PI * 0.5, 1.0)
	_honey_column(hub)
	route.deck(16)
	route.stairs(-2.85)
	route.platform(20, 20, -1)
	route.checkpoint()
	_comb_door(route.position - route.forward() * 7.0 + route.right() * 19.0, route.yaw + PI * 0.5)
	route.broken_deck(28, 2)
	route.stairs(3.8)
	route.platform(16, 16, 1)
	route.checkpoint()
	for k in 3:
		route.gap(2.15, 0.2)
		route.slab(4.4, 0.0, 18.0)
	route.gap(2.1)
	route.deck(14)
	route.platform(18, 18, -1)
	route.checkpoint()
	_comb_door(route.position - route.forward() * 7.0 + route.right() * 17.0, route.yaw + PI * 0.5)
	route.deck(12)
	g.push(route.position, route.yaw)
	mantle.comb_arch(Vector3(0, 0, 0.6), 0.0, 6.6, HONEY)
	g.pop()
	route.tunnel(24, LevelIndustry.arch(5.4, 3.4), 3.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_valley()
	_finish(baker)


## Brücke unter den drei Wabenbögen (Bild 1).
func _arches() -> void:
	route.platform(44, 22, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.comb_arch(Vector3(0, 0, 16), 0.0, 14.0, HONEY)
	mantle.comb_arch(Vector3(0, 0, 8), 0.0, 10.6, HONEY)
	mantle.gate(Vector3(0, 0, 0.4), 0.0, 9.0, 8.4, 0.72, HONEY, LIGHT, HONEY)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 18.0, -10, -4), 0.0, Vector3(20, 34, 10), HONEY, LIGHT)
		mantle.bastion(Vector3(x * 34.0, -24, -10), 0.0, Vector3(16, 62, 14), HONEY, DARK * 1.6, 0.65)
		for z: float in [22.0, 30.0, 38.0]:
			g.box(Surface.ARMOR, Vector3(x * 10.2, 0.8, z), Vector3(1.4, 1.9, 2.6), 0.3, true, DARK)
			kit.light_strip(Vector3(x * 9.48, 0.9, z - 0.8), Vector3(x * 9.48, 0.9, z + 0.8), Vector3(-x, 0, 0), HONEY, 10.0, 0.34, 14.0)
		kit.paint_line([Vector3(x * 3.2, 0, 43), Vector3(x * 3.2, 0, 2)], 0.35)
	for k in 3:
		mantle.hot_grate(Vector3(0, 0, 36.0 - k * 7.0), Vector2(2.0, 4.0), HONEY)
	kit.crate_stack(Vector3(7.4, 0, 35), 0.2)
	kit.crate_stack(Vector3(7.6, 0, 26), 1.5)
	kit.crate(Vector3(-7.6, 0, 31), 0.6)
	mantle.gate(Vector3(0, 0, 44.4), PI, 9.0, 8.0, 0.0, AMBER)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 11.0, 7, 45.4), Vector3(10, 16, 3), 0.3, true, DARK * 1.2)
	g.pop()
	route.tunnel(22, LevelIndustry.chamfer(9, 8.0, 2.4), 3.0, HONEY)


## Bernsteinsäule mit dicken Kabeln (Bild 2).
func _honey_column(center: Vector3) -> void:
	mantle.lift_column(center, 8.02, route.base, center.y + 46.0, HONEY, 15, 9.0)
	for k in 10:
		var a := TAU * k / 10.0
		var points := PackedVector3Array()
		for m in 9:
			var t := m / 8.0
			points.append(center + LevelGeometry.polar(8.6 + 3.2 * sin(t * PI), a + t * 0.35, 9.0 + t * 26.0))
		g.tube(Surface.ARMOR, points, 0.6, 10, DARK)
	mantle.torus(Surface.ARMOR, center + Vector3.UP * 8.0, 9.4, 1.2, LIGHT, 32)
	mantle.torus(Surface.ARMOR, center + Vector3.UP * 36.0, 10.0, 1.5, LIGHT, 32)


## Runde Wabentür in einer Panzerwand, reine Kulisse.
func _comb_door(position: Vector3, yaw: float) -> void:
	g.push(position, yaw + PI)
	g.box(Surface.ARMOR, Vector3(0, 5, -2.4), Vector3(24, 38, 3.6), 0.3, true, DARK * 1.3)
	mantle.comb_arch(Vector3(0, 0, -0.4), 0.0, 6.4, HONEY)
	for q in range(-3, 4):
		for r in range(-3, 4):
			var p := Vector3((q + r * 0.5) * 2.0, r * 1.73 + 2.6, -0.5)
			if Vector2(p.x, p.y - 2.3).length() < 5.7 and p.y > 0.7:
				mantle.hexagon(p, 1.12, HONEY, 0.7)
	g.quad(Surface.GLOW, Vector3(-5.8, 0, -0.58), Vector3(5.8, 0, -0.58), Vector3(5.8, 8.6, -0.58), Vector3(-5.8, 8.6, -0.58), Color(HONEY * 0.16, 1.0), 9.0)
	g.box(Surface.ARMOR, Vector3(0, 3.0, -0.3), Vector3(2.0, 2.0, 0.7), 0.3, false, LIGHT)
	for part: Array in [[Vector3(0, 6.2, -0.3), Vector3(0.7, 4.6, 0.5)], [Vector3(0, 1.0, -0.3), Vector3(0.7, 2.0, 0.5)], [Vector3(3.4, 3.0, -0.3), Vector3(4.8, 0.7, 0.5)], [Vector3(-3.4, 3.0, -0.3), Vector3(4.8, 0.7, 0.5)]]:
		g.box(Surface.ARMOR, part[0], part[1], 0.1, false, DARK)
	g.add_lamp(Vector3(0, 4, 3.0), HONEY, 140.0, 24.0)
	works.platform(Vector3(0, 0, 3.4), Vector2(16, 6), 0.8)
	g.pop()


## Tal mit Bergen, Wasserfällen und Wehrbrücken.
func _valley() -> void:
	var box := mantle.enclose(route, 60.0, 44.0, Surface.ROCK, 1.0, 14.0, Color(0.72, 0.72, 0.78), -1, true)
	var area := Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160)
	depths.water(area, route.base + 1.0, Color(0.06, 0.40, 0.44))
	var wide := box.grow(42.0)
	_scatter(wide, 9, 19.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(24.0, 42.0)
		depths.mesa(spot + Vector3.UP * height, 10.0, height + 3.0, roundi(spot.x), route.stone, 1.05)
		depths.waterfall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 10.0 + Vector3(cos(yaw), 0, -sin(yaw)) * 3.0,
				spot + Vector3(sin(yaw), 0, cos(yaw)) * 10.0 - Vector3(cos(yaw), 0, -sin(yaw)) * 3.0, height, Color(0.55, 0.56, 0.60), 0.8, Color(0.8, 0.85, 1.0)))
	_scatter(wide, 8, 20.0, 28.0, func(spot: Vector3, yaw: float) -> void:
		mantle.bastion(spot - Vector3.UP * 2.0, yaw, Vector3(13, g.random.randf_range(46.0, 70.0), 11), HONEY, LIGHT * 0.9, 0.62))
	for k in 16:
		var spot := route.path.sample(route.path.get_length() * 0.7 * k / 16.0)
		g.add_lamp(Vector3(spot.x + 9.0, route.base + 5.0, spot.z + 6.0), TEAL, 120.0, 26.0)


## Halle der Obelisken (Bild 3).
func _arena() -> void:
	var center := route.arena(35.0)
	g.push(center, route.yaw)
	mantle.arena_floor(35.0, HONEY, true)
	station.round_hall(35.6, 34.0, Vector2(10, 9), 12.0, DARK * 1.8, HONEY, Surface.ARMOR)
	mantle.arena_props(35.0, 5, AMBER)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		mantle.obelisk(LevelGeometry.polar(29.5, a), atan2(-cos(a), -sin(a)), 13.0, 2.8, HONEY)
	# Wabenbögen über der Halle
	for k in 4:
		g.push(Vector3(0, 2.0, 0), k * PI * 0.25 + 0.39)
		for m in 11:
			var a := lerpf(0.42, PI - 0.42, m / 10.0)
			if m % 5 == 0:
				continue
			g.push(Vector3(cos(a) * 32.0, sin(a) * 28.0, 0), 0.0, 0.0, a + PI * 0.5)
			g.box(Surface.ARMOR, Vector3(0, -1.2, 0), Vector3(6.6, 0.9, 5.4), 0.3, false, LIGHT)
			g.push(Vector3(0, -0.6, 0), 0.0, -PI * 0.5)
			mantle.hexagon(Vector3(-1.6, 0, 0), 1.5, HONEY, 0.6)
			mantle.hexagon(Vector3(1.6, 0, 0), 1.5, HONEY, 0.6)
			g.pop()
			g.add_lamp(Vector3(0, 1.6, 0), HONEY, 60.0, 20.0)
			g.pop()
		g.pop()
	# Stufen zum Sockel des Wächters
	g.push(Vector3(0, 0, -20))
	for k in 3:
		g.cylinder(Surface.ARMOR, Vector3(0, k * 0.35, 0), 9.0 - k * 0.7, 9.0 - k * 0.7, 0.35, 32, true, LIGHT if k % 2 else DARK)
	g.pop()
	works.light_shaft(Vector3(0, 1.0, -20), 34.0, 7.0, Color(HONEY * 0.34, 1.0), Color(HONEY * 0.08, 1.0))
	g.add_lamp(Vector3(0, 26, 0), Color(1.0, 0.86, 0.66), 480.0, 56.0)
	g.pop()

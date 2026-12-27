extends LevelPlan
## Level 25 „Aschestollen“: verschütteter Wartungsstollen im schwarzen Vulkangestein.
## Riesige Grubenlüfter, entgleiste Loren, Aschezonen mit wenig Sicht, Halde als Arena.

const ASH := Color(0.46, 0.44, 0.435)
const RUST := LevelIndustry.RUST


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 25, Vector3(0, 0, 12), -14.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = ASH
	route.stone_surface = Surface.MAGMA
	route.wall = DARK * 1.8
	route.rail = RUST * 0.8
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.15
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.155, 0.148, 0.142, 0.72)

	_portal()
	route.tunnel(24, LevelIndustry.chamfer(9, 7.2, 2.5), 4.0, AMBER)
	route.platform(16, 18, 0)
	route.checkpoint()
	_ash_run()
	route.platform(18, 18, -1)
	route.checkpoint()
	route.haze(14.0, 20.0)
	route.broken_deck(28, 2)
	_fan_station()
	route.checkpoint()
	_wheel_view()
	route.platform(16, 16, 1)
	route.checkpoint()
	route.deck(8)
	for k in 3:
		route.gap(1.9)
		route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	route.deck(8)
	route.platform(16, 16, 0)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.4, 1.0, AMBER, DARK * 1.7)
	_heap(Vector3(-13, -2, 4), 8.0)
	_heap(Vector3(13, -2, 3), 7.0)
	g.pop()
	route.tunnel(22, LevelIndustry.chamfer(8, 6.4, 1.9), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_cave()
	_finish(baker)


## Aschehaufen mit einzelnen Brocken.
func _heap(foot: Vector3, size: float) -> void:
	kit.boulder(foot, Vector3(size * 2.0, size * 0.9, size * 1.7), ASH * 0.9, 3)
	for k in 5:
		var a := g.random.randf() * TAU
		kit.boulder(foot + LevelGeometry.polar(size * 0.95, a), Vector3.ONE * g.random.randf_range(0.8, 2.2), ASH * 0.8, 1)


## Notleuchte auf einem verbogenen Kasten.
func _lamp_box(at: Vector3, yaw := 0.0) -> void:
	g.push(at, yaw)
	g.box(Surface.ARMOR, Vector3(0, 0.75, 0), Vector3(0.62, 1.5, 0.5), 0.06, true, RUST * 0.7)
	kit.light_strip(Vector3(0, 0.6, 0.26), Vector3(0, 1.25, 0.26), Vector3.BACK, AMBER, 26.0, 0.34, 14.0)
	g.pop()


## Vorplatz mit großem Lüfter, Gleis und Lore (Vorlagenbild).
func _portal() -> void:
	route.platform(20, 20, 0, 0.0, false)
	g.push(route.position, route.yaw)
	depths.mesa(Vector3(0, -0.9, 10), 17.0, 13.0, 25, ASH, 1.35, Surface.MAGMA)
	labs.fan(Vector3(-13.0, 5.0, 4.0), 0.75, 5.6)
	g.box(Surface.ARMOR, Vector3(-14.6, 4.4, 2.6), Vector3(13.5, 13.0, 3.0), 0.4, true, DARK * 1.3)
	_heap(Vector3(-12.5, -1.0, 10.0), 5.5)
	_heap(Vector3(14.5, -1.0, 14.0), 6.0)
	works.track([Vector3(7.2, 0.02, 19), Vector3(7.4, 0.02, 8), Vector3(8.6, 0.02, 0), Vector3(12.0, -0.6, -8)])
	works.wagon(Vector3(7.4, 0.12, 9.0), 0.03, true, RUST)
	works.wagon(Vector3(8.3, 0.12, 2.6), 0.16, true, RUST * 0.8)
	for x: float in [-1.0, 1.0]:
		_lamp_box(Vector3(x * 5.4, 0, 1.6), x * -0.3)
		_lamp_box(Vector3(x * 9.2, 0, 17.0), x * -0.9)
	kit.cable(Vector3(-9, 9.5, 5), Vector3(8, 10, -1), 2.2, 0.09)
	kit.cable(Vector3(-9, 9.0, 4), Vector3(9, 9, -1), 2.8, 0.06)
	g.pop()


## Verwehter Stollen. Hier sieht man kaum die Hand vor Augen.
func _ash_run() -> void:
	route.haze(12.0, 22.0)
	route.deck(24, -1.9, 5.0)
	g.push(route.position, route.yaw)
	_heap(Vector3(-9.5, -4, 14), 6.5)
	_heap(Vector3(9.0, -4, 6), 6.0)
	works.trestle(Vector3(-6.0, 9.0, 10), 22.0, Vector2(2.4, 2.4))
	works.beam(Vector3(-6.0, 9.0, 10), Vector3(7.5, 6.0, 4), 0.5, RUST)
	g.pop()
	route.haze(14.0, 22.0)
	route.tunnel(28, LevelIndustry.chamfer(9, 7.2, 2.5), 4.0, AMBER)


## Lüftungsstation: drei große Lüfter rund um die Fläche.
func _fan_station() -> void:
	var center := route.platform(22, 22, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		labs.fan(Vector3(x * 14.8, 5.4, -1.0), -x * PI * 0.5, 5.0)
		g.box(Surface.ARMOR, Vector3(x * 16.6, 2.0, -1.0), Vector3(2.8, 17.0, 14.0), 0.4, false, DARK * 1.4)
		for z: float in [-7.4, 5.4]:
			mantle.buttress(Vector3(x * 16.0, -14, z), Vector3(x * 13.8, 12.0, z), Vector2(3, 3), Vector2(2, 2), 0.0, RUST * 0.7, false)
			_lamp_box(Vector3(x * 9.6, 0, z), -x * PI * 0.5)
		kit.pipe([Vector3(x * 15.5, 12.0, 5), Vector3(x * 11.0, 14.5, 0), Vector3(x * 4.0, 15.0, -9), Vector3(x * 4.0, 15.0, -26)], 0.8, RUST * 0.6)
		kit.console(Vector3(x * 6.8, 0, 8.6), PI, 2.2, AMBER)
	kit.paint_ring(Vector3.ZERO, 6.4, 0.3, 0, TAU, HAZARD)
	works.grate(Vector3(0, 0, 0), Vector2(5, 5))
	works.floodlight(Vector3(-9.4, 0, -9.0), 0.8, 8.0, AMBER)
	g.pop()


## Aufstieg mit Blick auf das Schaufelrad.
func _wheel_view() -> void:
	route.stairs(3.8)
	var from := route.position
	route.deck(26, 0.0, 5.0)
	g.push(from, route.yaw)
	works.bucket_wheel(Vector3(-24.0, -9.0, -20.0), 0.5, 8.0, 18.0)
	works.deck(Vector3(8.0, 7.6, 4), Vector3(26.0, 9.6, -40), 3.4)
	for k in 4:
		works.trestle(Vector3(10.5 + k * 4.6, 6.5 + k * 0.5, -2.0 - k * 11.0), 22.0, Vector2(2.4, 2.4))
	_heap(Vector3(11.0, -6, -9), 7.0)
	g.pop()


## Halde unter dem Förderturm. Die Lüfter des Kampfes stellt der Boss auf.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, AMBER, true)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(29, -14), Vector2(33.2, -0.6), Vector2(33.2, 1.2)], 40, DARK * 1.4)
	crust.parapet(32.8, 9.0, DARK * 1.5, AMBER, 1.5)
	mantle.arena_props(32.0, 5, AMBER)
	works.track([Vector3(-22, 0.03, 20), Vector3(-25, 0.03, 0), Vector3(-20, 0.03, -20)])
	works.wagon(Vector3(-25.0, 0.12, -1.0), 0.0, true, RUST)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		_heap(LevelGeometry.polar(41.0, a, -2.5), 7.5)
		if k % 2 == 0:
			works.floodlight(LevelGeometry.polar(34.5, a, -0.5), atan2(-cos(a), -sin(a)), 12.0, AMBER)
	works.crane(Vector3(30.0, -10.0, -30.0), -2.4, 40.0, 22.0, 10.0)
	works.cutter_wheel(Vector3(0, 13.0, -44.0), 11.0)
	works.light_shaft(Vector3.ZERO, 36.0, 26.0, Color(0.05, 0.042, 0.036), Color(0.17, 0.145, 0.125))
	g.add_lamp(Vector3(0, 22, 0), Color(1.0, 0.74, 0.5), 420.0, 50.0)
	g.pop()


func _cave() -> void:
	var box := mantle.enclose(route, 27.0, 46.0, Surface.MAGMA, 0.0, 9.0, ASH, -1, true)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	mantle.lava(area, route.base, LAVA, 160.0)
	mantle.lava_land(area, route.base, 0.8, 8.0, Surface.MAGMA, 25)
	var wide := box.grow(12.0)
	var index := [0]
	_scatter(wide, 9, 15.0, 20.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			works.crane(spot, yaw + PI, 28.0, 13.0, 8.0)
		elif index[0] % 3 == 1:
			depths.mesa(spot + Vector3.UP * 26.0, 7.0, 30.0, roundi(spot.x), ASH, 1.25, Surface.MAGMA)
		else:
			_heap(spot, 9.0))

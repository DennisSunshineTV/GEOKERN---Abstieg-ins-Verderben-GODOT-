extends LevelPlan
## Level 22 „Magmastrom“: Forschungsstation auf Felsen im Lavasee. Fachwerkbrücke, Stations-
## turm, Glaskuppeln, schwebende Schienenwagen, Ringgalerie als Arena.


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 10, Vector3(0, 0, 12), -28.0)
	route.stone = Color(0.8, 0.77, 0.77)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.75
	baker.min_sky = 0.42
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.115, 0.10, 0.095, 0.44)

	_landing()
	route.deck(54, 4.0, 5.0)
	route.support = LevelRoute.Support.ROCK
	_station_hub()
	route.support = LevelRoute.Support.TRESTLE
	route.checkpoint()
	route.deck(20)
	_rail_ride()
	_lab()
	route.checkpoint()
	route.broken_deck(26, 2, -2.0)
	route.support = LevelRoute.Support.ROCK
	route.platform(16, 16, 1)
	route.checkpoint()
	route.deck(14)
	route.gap()
	route.rock(3.4, -0.3)
	route.gap(1.9)
	route.rock(3.0, 0.4)
	route.gap(1.9)
	route.plateau(9.0, PI * 0.5)
	route.support = LevelRoute.Support.PIER
	route.deck(26, 1.5)
	route.platform(12, 14, 0)
	route.checkpoint()
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, TEAL)
	g.pop()
	route.tunnel(24, PackedVector2Array(), 4.0, TEAL)
	route.checkpoint(-2.0)
	_arena()
	_lake()
	_finish(baker)


## Schleuse mit türkisem Innenraum am Beginn der Brücke (Bild 1).
func _landing() -> void:
	route.platform(20, 26, 0, 0.0, false)
	var at := route.position
	g.push(at, route.yaw)
	mantle.gate(Vector3(0, 0, 20.4), PI, 12.0, 10.0, 1.0, AMBER)
	g.push(Vector3(0, 0, 20.4), PI)
	works.tunnel(LevelIndustry.chamfer(12, 10, 2.8), 16, 5.4, 0.45, LIGHT, TEAL, Surface.ARMOR)
	g.box(Surface.PLATES, Vector3(0, -0.5, -8), Vector3(13, 1, 16.4), 0.0, true)
	g.box(Surface.ARMOR, Vector3(0, 5, -16), Vector3(14, 11, 0.8), 0.1, true, DARK)
	kit.crate_stack(Vector3(-3.6, 0, -10), 0.4)
	kit.console(Vector3(3.4, 0, -14), 0.0, 2.4, TEAL)
	g.pop()
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 13.5, 7, 22.0), Vector3(11, 16, 4), 0.3, true, DARK * 1.2)
	kit.crate_stack(Vector3(-8.6, 0, 17), 0.2)
	kit.crate(Vector3(-8.6, 0, 12.5), 0.5)
	kit.bollard(Vector3(8.6, 0, 3.0))
	kit.bollard(Vector3(-8.6, 0, 3.0))
	works.grate(Vector3(0, 0, 14), Vector2(5, 14))
	g.quad(Surface.PAINT, Vector3(-4.5, 0.014, 4.4), Vector3(4.5, 0.014, 4.4), Vector3(4.5, 0.014, 3.2), Vector3(-4.5, 0.014, 3.2), HAZARD)
	g.pop()


## Turm der Station auf dem großen Felsen, der Ringsteg führt außen herum.
func _station_hub() -> void:
	route.platform(8, 10, 0, 0.0, false)
	var center := route.ring(9.0, 13.0, -PI * 0.5)
	depths.mesa(center + Vector3.DOWN * 0.8, 10.5, center.y - route.base, 77, route.stone, 1.5, Surface.MAGMA)
	g.push(center)
	g.cylinder(Surface.ARMOR, Vector3(0, -1.0, 0), 9.05, 9.05, 2.2, 32, true, DARK)
	mantle.lathe(Surface.GLOW, Vector3.ZERO, [Vector2(8.7, 1.2), Vector2(8.7, 4.4)], 32, Color(TEAL * 0.30, 1.0))
	for k in 24:
		works.beam(LevelGeometry.polar(8.85, TAU * k / 24.0, 1.0), LevelGeometry.polar(8.85, TAU * k / 24.0, 4.6), 0.34, DARK)
		if k % 3 == 0:
			g.add_lamp(LevelGeometry.polar(10.5, TAU * k / 24.0, 3.0), TEAL, 26.0, 12.0)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(8.6, 4.4), Vector2(10.2, 5.0), Vector2(10.0, 6.4), Vector2(6.0, 8.0), Vector2(5.0, 8.2), Vector2(4.6, 22.0), Vector2(6.0, 23.0), Vector2(6.0, 24.0), Vector2(0.01, 24.6)], 32, LIGHT)
	g.add_convex_solid([Vector3(-6, 1, -6), Vector3(6, 1, -6), Vector3(6, 1, 6), Vector3(-6, 1, 6), Vector3(-6, 8, -6), Vector3(6, 8, -6), Vector3(6, 8, 6), Vector3(-6, 8, 6)])
	for k in 6:
		var a := TAU * k / 6.0
		works.beam(LevelGeometry.polar(5.2, a, 7.6), LevelGeometry.polar(5.0, a, 27.0), 1.0, DARK, false, Surface.ARMOR)
		var spot := LevelGeometry.polar(4.75, a + PI / 6.0)
		kit.light_strip(spot + Vector3.UP * 11.0, spot + Vector3.UP * 20.0, LevelGeometry.polar(1, a + PI / 6.0), AMBER if k % 2 else TEAL, 12.0, 0.7, 20.0)
	for k in 3:
		g.tube(Surface.STEEL, [LevelGeometry.polar(2.0, k * 2.1, 24), LevelGeometry.polar(2.0, k * 2.1, 31.0 + k * 2.0)], 0.12, 5, DARK)
	g.pop()


## Wagen auf Schwebeschienen über dem Strom (Bild 2).
func _rail_ride() -> void:
	var from := route.position
	for k in 4:
		route.gap(2.1, 0.0)
		route.slab(5.0)
	route.gap(2.1)
	var to := route.position
	var side := route.right() * 1.4
	for s: float in [-1.0, 1.0]:
		works.beam(from + side * s + Vector3(0, -1.5, 0), to + side * s + Vector3(0, -1.5, 0), 0.7, LIGHT, false, Surface.ARMOR)
	for k in 3:
		works.trestle(from.lerp(to, (k + 0.5) / 3.0) + Vector3.DOWN * 1.9, from.y - route.base - 1.9, Vector2(3.4, 2.4), route.yaw)


## Labor unter der Glaskuppel.
func _lab() -> void:
	route.stairs(2.3, 5.0)
	var center := route.platform(26, 26, -1, 0.0, false)
	g.push(center, route.yaw - PI * 0.5)
	g.push(Vector3(7.0, 0, 5.6))
	mantle.hex_dome(Vector3.ZERO, 5.5)
	station.core_column(Vector3.ZERO, 1.5, 4.2)
	g.pop()
	kit.console(Vector3(-9, 0, 3), PI * 0.5, 3.0, TEAL)
	station.desk(Vector3(-9.4, 0, 7.5), PI * 0.5)
	kit.crate_stack(Vector3(10.0, 0, -9.5), 0.3)
	station.dish(Vector3(-10.6, 0, 11), 0.6, 2.0)
	kit.bollard(Vector3(3.4, 0, -11.6), 2.2, TEAL)
	g.pop()


func _lake() -> void:
	var box := mantle.enclose(route, 40.0, 78.0, Surface.MAGMA, 0.0, 10.0, Color(0.8, 0.77, 0.77), -1, true)
	var area := Rect2(box.position.x - 50, box.position.z - 50, box.size.x + 100, box.size.z + 100)
	mantle.lava(area, route.base, LAVA, 260.0)
	mantle.lava_land(area, route.base, 0.33, 8.0)
	var wide := box.grow(28.0)
	_scatter(wide, 8, 17.0, 18.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(26.0, 52.0)
		depths.mesa(spot + Vector3.UP * height, 7.0, height + 3.0, roundi(spot.x), Color(0.8, 0.77, 0.77), 1.0, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 6.9, yaw, 5.0, height))
	var index := [0]
	_scatter(wide, 6, 20.0, 26.0, func(spot: Vector3, _yaw: float) -> void:
		index[0] += 1
		mantle.outpost(spot + Vector3.UP * g.random.randf_range(26.0, 36.0), g.random.randf_range(7.0, 10.0), 16.0, route.base, index[0] % 2 == 0))


## Ringgalerie über dem See (Bild 3).
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, AMBER, true, TEAL)
	mantle.arena_props(34.0, 6, AMBER)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(20, -20), Vector2(30, -4), Vector2(35.2, -0.6), Vector2(35.2, 1.2)], 40, DARK * 1.2)
	var ring := PackedVector3Array()
	for k in 41:
		ring.append(LevelGeometry.polar(33.8, PI * 0.5 + lerpf(0.16, TAU - 0.16, k / 40.0)))
	kit.railing(ring, DARK * 1.6)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		var p := LevelGeometry.polar(31.0, a)
		_tank(p, 11.0)
		works.beam(p + Vector3.UP * 12.0, LevelGeometry.polar(24.0, a, 20.0), 1.4, LIGHT, false, Surface.ARMOR)
		works.beam(LevelGeometry.polar(36.5, a, -18.0), LevelGeometry.polar(33.0, a, 20.0), 1.8, DARK, false, Surface.ARMOR)
	for part: Array in [[22.0, 3.0, 20.0, TEAL], [32.0, 2.6, 19.0, AMBER]]:
		g.ring(Surface.ARMOR, part[0], part[0] + part[1], part[2], part[2] + 1.4, 0, TAU, 40, false, LIGHT)
		station.ring_light(Vector3(0, part[2] - 0.1, 0), part[0] + part[1] * 0.5, 0.6, part[3], 34.0, 32, 4)
	g.add_lamp(Vector3(0, 15, 0), Color(1.0, 0.72, 0.45), 320.0, 48.0)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		var foot := LevelGeometry.polar(58.0, a, -26.0)
		depths.mesa(foot + Vector3.UP * 50.0, 9.0, 52.0, 900 + k, Color(0.8, 0.77, 0.77), 1.0, Surface.MAGMA)
		mantle.lava_fall(foot - LevelGeometry.polar(9.0, a), atan2(-cos(a), -sin(a)), 7.0, 50.0)
	g.pop()


## Bernsteinfarbener Tank zwischen Stahlrippen.
func _tank(position: Vector3, height: float) -> void:
	g.push(position)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(2.6, 0), Vector2(2.4, 1.6), Vector2(1.7, 2.0)], 16, LIGHT)
	g.cylinder(Surface.GLOW, Vector3(0, 2.0, 0), 1.2, 1.2, height - 3.5, 14, false, Color(AMBER * 0.7, 1.0))
	for k in 5:
		mantle.torus(Surface.ARMOR, Vector3(0, 2.6 + k * (height - 4.6) / 4.0, 0), 1.5, 0.22, DARK, 16)
	for k in 6:
		works.beam(LevelGeometry.polar(1.7, TAU * k / 6.0, 1.6), LevelGeometry.polar(1.7, TAU * k / 6.0, height - 1.0), 0.26, DARK)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(1.6, height - 1.5), Vector2(2.4, height - 1.1), Vector2(2.2, height + 0.4), Vector2(0.01, height + 1.0)], 16, LIGHT)
	for k in 3:
		g.add_lamp(LevelGeometry.polar(3.2, TAU * k / 3.0, height * 0.5), AMBER, 60.0, 19.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(4.2, height, 4.2))
	g.pop()

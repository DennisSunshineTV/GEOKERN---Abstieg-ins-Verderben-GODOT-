extends LevelPlan
## Level 23 „Höllenschmiede“: Rüstungsschmiede im Mantel. Brücke zum Schmiedetor,
## Pressenstraße mit glühenden Blöcken, Ofentürme, Gießhalle als Arena.

const FLOOR := -13.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 11, Vector3(0, 0, 12), -20.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.8, 0.77, 0.77)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.75
	baker.lamp_limit = 0.75
	baker.min_sky = 0.42
	baker.damp = 0.55
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.115, 0.10, 0.095, 0.42)

	_bridge()
	route.tunnel(22, LevelIndustry.chamfer(10, 8.4, 2.8), 4.0, AMBER)
	route.platform(18, 16, 0)
	route.checkpoint()
	_press_line()
	route.stairs(3.8)
	route.platform(14, 16, -1)
	route.checkpoint()
	route.broken_deck(32, 2)
	var tower := route.ring(6.0, 9.6, PI * 0.5, -1.0)
	mantle.furnace(tower + Vector3.DOWN * 22.0, 6.02, 42.0, 4)
	route.deck(16)
	route.stairs(-2.85)
	route.platform(16, 16, 1)
	route.checkpoint()
	for k in 3:
		route.gap(2.1, 0.35)
		route.slab(4.4, 0.0, 16.0)
	route.gap(2.1)
	route.platform(16, 16, 1)
	var last := route.path.points.size()
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, AMBER)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 13.0, -10, -4), 0.0, Vector3(11, 26, 8), AMBER, DARK * 1.3)
	g.pop()
	route.tunnel(26, PackedVector2Array(), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_works(last)
	_finish(baker)


## Breite Brücke zum Schmiedetor (Bild 1).
func _bridge() -> void:
	route.accent = TEAL
	route.platform(16, 18, 0, 0.0, false)
	g.push(route.position, route.yaw)
	depths.mesa(Vector3(0, -0.9, 14), 13.0, 19.0, 31, route.stone, 1.3, Surface.MAGMA)
	for part: Array in [[Vector3(-11, 5, 10), Vector3(9, 16, 12)], [Vector3(12, 5, 12), Vector3(10, 17, 12)], [Vector3(0, 14, 13), Vector3(26, 8, 12)], [Vector3(0, 5, 21), Vector3(24, 16, 9)]]:
		kit.boulder(part[0] - Vector3(0, part[1].y * 0.32, 0), part[1] * 1.2, Color(0.8, 0.77, 0.77), 3)
	kit.crate_stack(Vector3(-6.6, 0, 8), 0.2)
	kit.crate_stack(Vector3(6.6, 0, 4), 1.4, false)
	g.pop()
	var from := route.position
	route.deck(38, 0.0, 9.0)
	g.push(from, route.yaw)
	for side: float in [-1.0, 1.0]:
		for k in 8:
			var z := -2.5 - k * 4.7
			g.box(Surface.ARMOR, Vector3(side * 4.7, 0.6, z), Vector3(0.9, 1.7, 1.3), 0.2, true, DARK)
			kit.light_strip(Vector3(side * 4.24, 0.75, z + 1.2), Vector3(side * 4.24, 0.75, z + 2.4), Vector3(-side, 0, 0), TEAL, 9.0, 0.3, 12.0)
		works.grate(Vector3(side * 2.4, 0, -12), Vector2(2.6, 14))
		works.grate(Vector3(side * 2.4, 0, -29), Vector2(2.6, 12))
	kit.paint_line([Vector3(0, 0, -1), Vector3(0, 0, -37)], 0.55, HAZARD)
	g.pop()
	# Das Schmiedetor mit Seitentürmen
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.0), 0.0, 14.0, 14.0, 0.62, AMBER, LIGHT, LAVA)
	for x: float in [-1.0, 1.0]:
		mantle.buttress(Vector3(x * 17.0, -20, 4.0), Vector3(x * 9.0, 27, -5.0), Vector2(8.0, 9.0), Vector2(5.0, 6.0), 0.0, LIGHT)
		g.push(Vector3(x * 14.4, 5.4, 5.2), 0.0, -0.17)
		for bar in 5:
			g.quad(Surface.GLOW, Vector3(-1.8, bar * 0.9, 0), Vector3(1.8, bar * 0.9, 0), Vector3(1.8, bar * 0.9 + 0.55, 0), Vector3(-1.8, bar * 0.9 + 0.55, 0), Color(LAVA, 1.0), 9.0)
		g.box(Surface.ARMOR, Vector3(0, 2.0, -0.6), Vector3(5.0, 6.4, 1.0), 0.3, false, DARK)
		g.add_lamp(Vector3(0, 2.0, 2.0), LAVA, 120.0, 22.0)
		g.pop()
		mantle.bastion(Vector3(x * 29.0, -20, -8), 0.0, Vector3(16, 34, 12), AMBER, DARK * 1.4)
	g.box(Surface.ARMOR, Vector3(0, 23, -4.0), Vector3(17, 9, 7), 0.6, false, DARK * 1.3)
	kit.light_strip(Vector3(-3, 21.6, -0.46), Vector3(3, 21.6, -0.46), Vector3.BACK, LAVA, 20.0, 1.4, 26.0)
	mantle.foil_pipe([Vector3(-26, -6, 16), Vector3(-26, 3, 14), Vector3(-26, 6, 6), Vector3(-26, 6, -4)], 1.8, DARK, LIGHT)
	g.pop()
	mantle.furnace(from + Vector3(-34, -20, -24), 8.5, 40.0, 4, LAVA, true, false)
	mantle.furnace(from + Vector3(36, -20, -14), 7.0, 32.0, 3, LAVA, true, false)
	works.crane(from + Vector3(-19, -20, -20), -PI * 0.5, 30.0, 15.0, 9.0)


## Laufsteg an der Pressenstraße (Bild 2).
func _press_line() -> void:
	var from := route.position
	var yaw := route.yaw
	route.accent = TEAL
	route.deck(48, 0.0, 5.0)
	g.push(from, yaw)
	g.box(Surface.PLATES, Vector3(-9.5, -2.4, -24), Vector3(12, 1.0, 50), 0.0, true)
	for k in 5:
		kit.pier(Vector3(-9.5, -20, -4 - k * 10.0), 0.0, 17.1, Vector2(5, 3), Vector2(8, 3), false, DARK * 1.2)
	mantle.conveyor(Vector3(-9.0, -1.9, -24), PI * 0.5, 48.0, 6)
	mantle.press(Vector3(-9.0, -1.9, -16), PI * 0.5, 14.0)
	mantle.press(Vector3(-9.0, -1.9, -37), PI * 0.5, 14.0)
	for z: float in [-7.0, -26.5, -46.0]:
		station.robot_arm(Vector3(-13.5, 9.0, z), Vector3(-9.6, 1.8, z + 1.0), true)
	g.box(Surface.ARMOR, Vector3(-13.5, 10.0, -26), Vector3(2.2, 1.8, 56), 0.2, false, YELLOW * 0.8)
	for z: float in [2.0, -26.0, -54.0]:
		mantle.buttress(Vector3(-16.5, -20, z), Vector3(-13.5, 9.4, z), Vector2(3, 3), Vector2(2, 2), 0.0, LIGHT, false)
	mantle.channel(Vector3(4.8, -3.4, 0), Vector3(4.8, -3.4, -46), 2.6)
	g.pop()


func _works(last: int) -> void:
	var box := mantle.enclose(route, 34.0, 68.0, Surface.MAGMA, 0.0, 8.0, Color(0.78, 0.76, 0.77), last)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	mantle.lava(area, route.base, LAVA, 200.0)
	mantle.lava_land(area, route.base, 0.55, 7.0)
	var wide := box.grow(22.0)
	var index := [0]
	_scatter(wide, 9, 19.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			mantle.furnace(spot - Vector3.UP * 2.0, 6.5, 34.0, 3, LAVA, false, false)
		elif index[0] % 3 == 1:
			mantle.bastion(spot - Vector3.UP * 2.0, yaw, Vector3(14, 36, 11), AMBER, DARK * 1.5)
		else:
			works.crane(spot, yaw + PI, 32.0, 15.0, 10.0))
	_scatter(wide, 4, 14.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		depths.mesa(spot + Vector3.UP * 24.0, 6.0, 27.0, roundi(spot.z), Color(0.8, 0.77, 0.77), 1.0, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 6.0, yaw, 5.0, 24.0))


## Gießhalle mit Glutring und Ofenturm (Bild 3).
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, LAVA)
	station.round_hall(34.6, 34.0, Vector2(9, 7), 11.0, DARK * 1.7, LAVA, Surface.ARMOR)
	mantle.arena_props(34.0, 6, TEAL)
	# Glutring im Boden
	for k in 48:
		var a := TAU * k / 48.0
		var b := TAU * (k + 1) / 48.0
		var up := Vector3.UP * 0.02
		if k % 12 != 11:
			g.quad(Surface.ENERGY, LevelGeometry.polar(14.2, b) + up, LevelGeometry.polar(15.2, b) + up, LevelGeometry.polar(15.2, a) + up, LevelGeometry.polar(14.2, a) + up, Color(LAVA, 1.0), 9.0)
		if k % 6 == 0:
			g.add_lamp(LevelGeometry.polar(14.7, a, 1.2), LAVA, 34.0, 12.0)
	mantle.furnace(Vector3(0, 0, -30.0), 6.5, 32.0, 3, LAVA, true)
	mantle.furnace(Vector3(-27.0, 0, -13.0), 4.4, 24.0, 3)
	mantle.furnace(Vector3(27.0, 0, -13.0), 4.4, 24.0, 3)
	works.hanging_load(Vector3(17, 33, 8), 17.0)
	works.hanging_load(Vector3(-15, 33, 12), 14.0)
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.66, 0.42), 420.0, 52.0)
	works.light_shaft(Vector3(0, 0, 0), 34.0, 24.0, Color(0.05, 0.035, 0.025), Color(0.16, 0.12, 0.09))
	g.pop()

extends LevelPlan
## Level 5 „Trümmertrasse“: zerstörte Bahnstrecke in einer eingestürzten Höhle. Wartungs-
## steg, Gleisbett, entgleiste Güterwagen, Betonbrücke, Stellwerk, Rangierhof als Arena.

const DAYLIGHT := Color(0.86, 0.90, 1.0)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 5, Vector3(0, 0, 16), -15.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.82, 0.80, 0.78)
	route.wall = LIGHT * 0.9
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.66
	baker.min_sky = 0.34
	baker.damp = 0.7
	baker.dress = LevelDresser.overgrown()
	baker.ground_cover = Color(0.20, 0.19, 0.165, 0.50)
	baker.wet = 1.0

	_walkway()
	route.stairs(-2.85)
	_railyard(route.plateau(15.0, 0.0))
	route.checkpoint()
	# Über entgleiste Wagen hinauf zur Brücke
	route.gap(1.6, 0.9)
	route.wagon(9.0)
	route.gap(2.0, 0.9)
	route.wagon(8.0, 0.0, LevelCrust.BLUE_PAINT)
	route.gap(1.9, 1.0)
	route.wagon(9.0)
	route.gap(2.0, 0.5)
	_climb_scenery()
	route.bridge(30.0, 1)
	_middle_station(route.platform(20, 22, 1, 0.0, false))
	route.checkpoint()
	route.bridge(34.0, 2)
	route.gap(2.1, -0.4)
	route.wagon(9.0, 0.0, LevelCrust.GREY_PAINT)
	route.gap(2.0, 0.6)
	route.rock(3.0)
	route.gap(2.0, 0.4)
	_signal_box(route.platform(22, 22, -1, 0.0, false))
	route.checkpoint()
	route.stairs(-3.8)
	route.bridge(22.0, 1)
	_depot_gate(route.platform(18, 20, 0, 0.0, false))
	route.checkpoint()
	route.tunnel(24, LevelIndustry.chamfer(9, 7.0, 2.2), 4.0, AMBER, Surface.CONCRETE)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Wartungssteg an der Betonwand mit gelben Geländern (Bildvorlage, linker Rand).
func _walkway() -> void:
	route.platform(34, 8, 0, 0.0, false)
	g.push(route.position, route.yaw)
	station.wall(Vector3(-4.6, 0, 38), Vector3(-4.6, 0, 0), 13.0, [Vector4(22, 3.4, 0, 3.4)], LIGHT * 0.8)
	g.box(Surface.CONCRETE, Vector3(-9.0, 5.2, 19), Vector3(8, 16, 38), 0.2, true, DARK * 1.2)
	g.box(Surface.STEEL, Vector3(-4.7, 1.6, 16), Vector3(0.5, 3.2, 3.2), 0.05, true, DARK * 0.5)
	kit.light_strip(Vector3(-4.12, 3.7, 14.8), Vector3(-4.12, 3.7, 17.2), Vector3.RIGHT, AMBER, 18.0, 0.22, 14.0)
	for z: float in [30.0, 24.0, 9.0, 3.0]:
		g.box(Surface.CONCRETE, Vector3(-4.0, 6.4, z), Vector3(0.9, 13.0, 1.2), 0.1, true, LIGHT * 0.7)
		kit.light_strip(Vector3(-3.5, 2.5, z), Vector3(-3.5, 3.1, z), Vector3.RIGHT, AMBER, 20.0, 0.4, 14.0)
	for k in 3:
		kit.pipe([Vector3(-3.7 + k * 0.02, 5.0 + k * 0.7, 36), Vector3(-3.7, 5.0 + k * 0.7, 1)], 0.22, DARK if k != 1 else LevelIndustry.RUST)
	g.box(Surface.CONCRETE, Vector3(-1.0, 12.6, 20), Vector3(9.0, 1.2, 30), 0.2, false, DARK * 1.2)
	for k in 6:
		kit.cable(Vector3(3.4, 12.0, 34 - k * 5.0), Vector3(-3.6, 9.0, 31 - k * 5.0), 1.5, 0.07)
	works.grate(Vector3(0.6, 0, 24), Vector2(2.6, 9))
	works.grate(Vector3(0.6, 0, 10), Vector2(2.6, 9))
	kit.crate_stack(Vector3(-2.2, 0, 27), 0.1, false)
	kit.barrier(Vector3(2.4, 0, 20), 0.2, 2.4)
	kit.paint_line([Vector3(-3.0, 0, 33), Vector3(-3.0, 0, 1)], 0.3, HAZARD)
	g.pop()


## Gleisbett im Tal, daneben umgestürzte Wagen.
func _railyard(center: Vector3) -> void:
	g.push(center, route.yaw)
	crust.railbed(Vector3(5.4, 0, 14), Vector3(5.4, 0, -14))
	kit.rubble(Vector3(-9.0, 0, -4), 2.6, 16, 1.0)
	kit.rubble(Vector3(9.5, 0, 6), 2.0, 12, 0.8)
	for p: Array in [[Vector3(-8.6, 0, 6.5), 0.9], [Vector3(10.4, 0, -5.0), 2.2], [Vector3(-10.0, 0, 1.5), 0.3]]:
		kit.boulder(p[0], Vector3(2.4, 1.9, 2.1) * (0.8 + 0.2 * sin(p[1])), route.stone)
	depths.puddle(Vector3(-2.0, 0.02, -7.5), 2.4, 1.6, 0.4, Color(0.10, 0.13, 0.16))
	works.floodlight(Vector3(-11.0, 0, 9.0), 2.3, 8.0)
	g.pop()
	g.push(center, route.yaw)
	crust.freight(Vector3(23.0, -5.0, 3.0), 0.35, 12.0, LevelCrust.RED_PAINT, 0.28, 0.12)
	crust.freight(Vector3(20.5, -7.6, -11.0), -0.2, 11.0, LevelCrust.BLUE_PAINT, 0.5)
	crust.freight(Vector3(-24.0, -7.0, -2.0), 1.2, 12.0, LevelCrust.RED_PAINT, -0.35)
	g.pop()


func _climb_scenery() -> void:
	var at := route.position
	for part: Array in [[13.0, 14.0, LevelCrust.BLUE_PAINT, 0.6], [-14.0, 24.0, LevelCrust.RED_PAINT, -0.5], [15.0, 33.0, LevelCrust.GREY_PAINT, 1.9]]:
		var spot: Vector3 = at + route.right() * part[0] - route.forward() * part[1]
		crust.freight(Vector3(spot.x, route.base + 2.0, spot.z), part[3], 11.0, part[2], part[3] * 0.4, 0.2)


## Zerstörte Bahnhofsplattform.
func _middle_station(center: Vector3) -> void:
	g.push(center, route.yaw)
	g.box(Surface.CONCRETE, Vector3(-8.6, 2.6, -2), Vector3(1.0, 5.2, 12), 0.1, true, LIGHT * 0.85)
	g.box(Surface.CONCRETE, Vector3(-7.4, 5.4, -2), Vector3(6.4, 0.5, 13), 0.1, false, LIGHT * 0.7)
	for z: float in [-7.0, -2.0, 3.0]:
		kit.light_strip(Vector3(-8.05, 3.2, z - 0.7), Vector3(-8.05, 3.2, z + 0.7), Vector3.RIGHT, AMBER, 14.0, 0.26, 13.0)
	kit.rubble(Vector3(6.8, 0, 7.0), 2.0, 14, 1.0)
	kit.crate_stack(Vector3(-5.4, 0, -7.4), 0.2)
	kit.crate_stack(Vector3(6.6, 0, -8.0), 1.7, false)
	works.wagon(Vector3(-4.2, 0, 7.6), PI * 0.5, true)
	works.grate(Vector3(0, 0, 1.5), Vector2(4.0, 8.0))
	kit.paint_line([Vector3(-2.6, 0, 9.5), Vector3(-2.6, 0, -9)], 0.3, HAZARD)
	g.pop()


## Stellwerk mit drei Weichenhebeln (die Terminals stellt das Spiel auf).
func _signal_box(center: Vector3) -> void:
	g.push(center, route.yaw)
	mantle.control_room(Vector3(15.5, -0.6, 0), -PI * 0.5, 13.0, 5.0, AMBER)
	for k in 5:
		var x := -9.6 + k * 0.7
		works.beam(Vector3(x, 0.0, -9.6), Vector3(x + 0.1, 1.5, -9.9 + (k % 2) * 0.6), 0.09, LevelCrust.RED_PAINT * 1.6)
	g.box(Surface.STEEL, Vector3(-8.2, 0.2, -9.7), Vector3(4.0, 0.4, 0.9), 0.05, true, DARK)
	crust.railbed(Vector3(-4.4, 0, 9.8), Vector3(-4.4, 0, -9.8), 3.4)
	kit.crate_stack(Vector3(8.0, 0, 8.4), 0.4)
	kit.barrier(Vector3(3.6, 0, -8.6), 0.0, 3.0)
	works.floodlight(Vector3(-9.6, 0, 9.4), 2.4, 9.0)
	g.pop()


## Zufahrt zur Kommunikationsstation.
func _depot_gate(center: Vector3) -> void:
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, -9.4), 0.0, 9.0, 7.0, 1.0, AMBER, LIGHT * 0.9)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 12.0, 5.0, -10.4), Vector3(13, 16, 3), 0.3, true, LIGHT * 0.75)
		kit.light_strip(Vector3(x * 7.2, 3.0, -8.86), Vector3(x * 7.2, 5.0, -8.86), Vector3.BACK, AMBER, 16.0, 0.4, 16.0)
		kit.bollard(Vector3(x * 8.6, 0, 3.0), 2.2)
	kit.crate_stack(Vector3(-7.0, 0, -4.4), 0.2)
	kit.crate_stack(Vector3(7.2, 0, 6.0), 1.4)
	crust.railbed(Vector3(4.6, 0, 8.6), Vector3(4.6, 0, -8.4), 3.4)
	g.pop()


## Rangierhof unter der eingestürzten Decke, hier wartet der Schienenbrecher.
func _arena() -> void:
	var center := route.arena(35.0)
	g.push(center, route.yaw)
	g.ring(Surface.CONCRETE, 0.0, 36.0, -1.4, 0.0, 0, TAU, 60, true, Color(0.72, 0.72, 0.74))
	mantle.lathe(Surface.ROCK, Vector3(0, -1.3, 0), [Vector2(30, -14), Vector2(37, -4), Vector2(37, 1.3)], 40, route.stone)
	for x: float in [-13.0, 0.0, 13.0]:
		crust.railbed(Vector3(x, 0, 31.0 - absf(x) * 0.25), Vector3(x, 0, -31.0 + absf(x) * 0.25))
	kit.paint_ring(Vector3.ZERO, 30.0, 0.3, 0, TAU, HAZARD)
	works.cavern(Vector3(0, -8.0, 0), Vector2(47, 47), 48.0, 0.34, 6.0, route.is_tunnel_from.bind(center), route.stone, 9, 3.6, 0.62)
	# Rand: Wagen, Brücken und Kisten als Begrenzung und Deckung
	for k in 14:
		var a := PI * 0.5 + TAU * (k + 0.75) / 14.5
		var p := LevelGeometry.polar(36.6, a, -0.6 if k % 3 else 0.0)
		crust.freight(p, -a + (0.12 if k % 2 else -0.16), 13.0, [LevelCrust.RED_PAINT, LevelCrust.BLUE_PAINT, LevelCrust.GREY_PAINT][k % 3], [0.0, 0.16, -0.12, 0.3][k % 4])
		g.add_box_solid(p + Vector3.UP * 5.0, Vector3(3.0, 12.0, 3.0))
	g.push(Vector3.ZERO, 0.35)
	crust.ruin_bridge(Vector3(-44, 0, 18), Vector3(-16, 0, -46), 17.0, 4)
	crust.ruin_bridge(Vector3(42, 0, -34), Vector3(46, 0, 10), 21.0, 3)
	g.pop()
	for p: Array in [[Vector3(-20, 0, 9), 0.4], [Vector3(20, 0, 7), -0.5], [Vector3(-17, 0, -17), 1.2], [Vector3(18.5, 0, -15), 2.0]]:
		kit.barrier(p[0], p[1], 5.0, 1.3)
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		works.floodlight(LevelGeometry.polar(33.0, a), atan2(-cos(a), -sin(a)), 10.0, LevelKit.WHITE)
	for p: Vector3 in [Vector3(-10, 0, -9), Vector3(12, 0, 4), Vector3(3, 0, -22)]:
		works.light_shaft(p, 40.0, 11.0, Color(0.05, 0.055, 0.06), Color(0.20, 0.21, 0.22))
	g.add_lamp(Vector3(0, 28, 0), DAYLIGHT, 620.0, 62.0)
	g.pop()


## Eingestürzte Höhle mit Tageslicht, Viadukten und Schienensträngen.
func _cavern() -> void:
	var box := mantle.enclose(route, 50.0, 52.0, Surface.ROCK, 0.36, 9.0, route.stone)
	var area := Rect2(box.position.x - 70, box.position.z - 70, box.size.x + 140, box.size.z + 140)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 1.4 * sin(x * 0.09) + 1.2 * cos(z * 0.11), 5.0, route.stone)
	var wide := box.grow(26.0)
	_scatter(wide, 5, 17.0, 34.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 19.0
		crust.ruin_bridge(spot - way, spot + way, g.random.randf_range(20.0, 30.0), 3))
	_scatter(wide, 9, 12.0, 16.0, func(spot: Vector3, yaw: float) -> void:
		crust.freight(spot + Vector3.UP * 0.6, yaw + 0.8, 12.0, [LevelCrust.RED_PAINT, LevelCrust.BLUE_PAINT, LevelCrust.GREY_PAINT][g.random.randi() % 3], g.random.randf_range(-0.5, 0.5), g.random.randf_range(-0.15, 0.15)))
	_scatter(wide, 8, 14.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 46.0, 9.0, Color(0.035, 0.038, 0.042), Color(0.17, 0.18, 0.19))
		g.add_lamp(spot + Vector3.UP * 12.0, DAYLIGHT, 170.0, 34.0))
	_scatter(wide, 10, 10.0, 11.0, func(spot: Vector3, _yaw: float) -> void:
		kit.boulder(spot, Vector3(5, 4, 5) * g.random.randf_range(0.6, 1.4), route.stone))

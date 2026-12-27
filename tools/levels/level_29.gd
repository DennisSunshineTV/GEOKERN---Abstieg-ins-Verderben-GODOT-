extends LevelPlan
## Level 29 „Thermischer Knoten“: Wärmeregulierung zwischen glühenden und blauen Rohren.
## Heiße Rostwege im Takt, Kühlmittelkanal, Pumpenhalle, Reaktorsaal als Arena.

const ICE := Color(0.32, 0.74, 1.0)
const HOT := Color(1.0, 0.44, 0.12)
const STEEL := Color(0.94, 0.92, 0.90)
const COOLANT := Color(0.08, 0.36, 0.60)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 29, Vector3(0, 0, 12), -18.0)
	route.support = LevelRoute.Support.TRESTLE
	route.stone = Color(0.66, 0.62, 0.62)
	route.stone_surface = Surface.MAGMA
	route.wall = STEEL * 0.8
	baker.lamp_scale = 1.55
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.45
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.15, 0.135, 0.12, 0.34)
	baker.wet = 0.7

	_gate_hall()
	route.checkpoint()
	_hot_way(3)
	route.platform(16, 18, 1)
	route.checkpoint()
	_cold_way(26.0)
	var core := route.ring(6.0, 9.6, PI * 0.5, 1.0)
	mantle.furnace(core + Vector3.DOWN * 18.0, 6.02, 48.0, 5, HOT)
	route.deck(14)
	_pump_hall()
	route.checkpoint()
	route.stairs(3.8)
	_hot_way(3)
	route.platform(18, 18, -1)
	route.checkpoint()
	_cold_way(28.0)
	route.stairs(-2.85)
	route.platform(16, 18, 0)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, TEAL, STEEL)
	for x: float in [-1.0, 1.0]:
		labs.coolant_tank(Vector3(x * 13.5, -8, 5), 0.0, 3.6, 18.0)
	g.pop()
	route.tunnel(22, PackedVector2Array(), 4.0, ICE)
	route.checkpoint(-2.0)
	_arena()
	_works()
	_finish(baker)


## Eingang zwischen einem heißen und einem kalten Hauptrohr (Vorlagenbild).
func _gate_hall() -> void:
	route.platform(18, 20, 0, 0.0, false)
	g.push(route.position, route.yaw)
	g.box(Surface.ARMOR, Vector3(0, 4.0, 21.0), Vector3(40, 26, 5), 0.5, true, DARK * 1.5)
	mantle.shutter(Vector3(0, 0, 18.4), PI, 9.0, 7.0, AMBER)
	kit.crate_stack(Vector3(7.8, 0, 13), 1.4)
	kit.crate_stack(Vector3(-7.8, 0, 12), 0.2, false)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 18.0, -16, 6), 0.0, Vector3(13, 34, 16), HOT if x < 0.0 else ICE, DARK * 1.5)
		kit.bollard(Vector3(x * 6.0, 0, 2.0), 2.0, HOT if x < 0.0 else ICE)
	g.pop()
	var from := route.position
	route.deck(24, 0.0, 6.0)
	g.push(from, route.yaw)
	labs.power_tube(Vector3(-13.0, 6.0, 4), Vector3(-13.0, 6.0, -48), 2.6, -18.0, HOT)
	labs.power_tube(Vector3(13.5, 5.0, 4), Vector3(13.5, 5.0, -48), 2.4, -18.0, ICE)
	labs.power_tube(Vector3(17.5, 13.0, -6), Vector3(17.5, 13.0, -54), 2.0, -INF, ICE)
	works.deck(Vector3(-18, 12.4, -14), Vector3(20, 12.4, -14), 3.2)
	g.pop()
	route.platform(16, 16, 0)


## Rostweg, der im Takt glüht.
func _hot_way(count: int) -> void:
	var from := route.position
	var length := 2.2 + count * 6.4
	route.accent = HOT
	route.trap_deck(count, 5.4, 0.8)
	route.accent = AMBER
	g.push(from, route.yaw)
	mantle.channel(Vector3(-4.6, -2.6, 0), Vector3(-4.6, -2.6, -length), 2.6)
	mantle.channel(Vector3(4.6, -2.6, 0), Vector3(4.6, -2.6, -length), 2.6)
	for k in 3:
		works.frame(LevelIndustry.chamfer(8.6, 6.8, 2.0), 0.6, 0.6 - k * length * 0.45, 0.8, DARK * 1.3)
		mantle.steam(Vector3((k - 1) * 5.0, -2.0, -length * (k + 0.5) / 3.0), 7.0, 3.6, Color(0.10, 0.07, 0.05))
	g.pop()


## Gekühlter Weg neben dem Kühlmittelkanal, darüber vereiste Leitungen.
func _cold_way(length: float) -> void:
	var from := route.position
	route.accent = ICE
	route.deck(length, 0.0, 5.0)
	route.accent = AMBER
	g.push(from, route.yaw)
	for side: float in [-1.0, 1.0]:
		var x := side * 7.4
		g.box(Surface.CONCRETE, Vector3(x, -3.4, -length * 0.5), Vector3(7.4, 1.4, length), 0.0, true, DARK * 1.6)
		for edge: float in [-1.0, 1.0]:
			g.box(Surface.CONCRETE, Vector3(x + edge * 3.6, -2.2, -length * 0.5), Vector3(0.7, 1.6, length), 0.1, true, STEEL * 0.8)
		depths.water(Rect2(x - 3.3, -length, 6.6, length), -2.1, COOLANT)
		for k in 3:
			g.add_lamp(Vector3(x, -0.8, -length * (k + 0.5) / 3.0), ICE, 44.0, 13.0)
	labs.frozen_pipe([Vector3(-10.5, 7.0, 3), Vector3(-10.5, 7.0, -length - 3)], 1.3, false)
	labs.frozen_pipe([Vector3(10.5, 9.0, 3), Vector3(10.5, 9.0, -length - 3)], 1.0, false)
	for k in 2:
		labs.coolant_tank(Vector3(14.6, -10.0, -length * (0.25 + k * 0.5)), -PI * 0.5, 3.2, 17.0, false)
	g.pop()


## Pumpenhalle mit Kolben und Wärmetauschern.
func _pump_hall() -> void:
	var center := route.platform(22, 22, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		var color := HOT if x < 0.0 else ICE
		for z: float in [-7.0, 0.0, 7.0]:
			mantle.piston(Vector3(x * 14.6, -8.0, z), 1.7, 20.0, 0.4 + 0.12 * absf(z) / 7.0)
		labs.power_tube(Vector3(x * 19.5, 2.0, 16), Vector3(x * 19.5, 2.0, -16), 2.2, -18.0, color)
		kit.console(Vector3(x * 6.6, 0, 8.6), PI, 2.2, color)
		kit.barrier(Vector3(x * 5.6, 0, -4.0), x * 0.4)
	kit.paint_ring(Vector3.ZERO, 6.6, 0.3, 0, TAU, HAZARD)
	mantle.hot_grate(Vector3(-3.4, 0, 1.0), Vector2(3.2, 5.0), HOT)
	works.grate(Vector3(3.4, 0, 1.0), Vector2(3.2, 5.0))
	g.pop()


## Reaktorsaal: links Glut, rechts Kühlmittel, hinten der große Knoten.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, AMBER, true, ICE)
	station.round_hall(34.6, 36.0, Vector2(9, 7), 11.0, DARK * 1.8, AMBER, Surface.ARMOR)
	mantle.arena_props(34.0, 5, AMBER)
	mantle.furnace(Vector3(0, 0, -29.6), 7.0, 34.0, 4, HOT, true)
	for k in 3:
		var a := PI * (0.80 + k * 0.17)
		labs.power_hub(LevelGeometry.polar(31.0, a), 2.4, 17.0, HOT)
		labs.coolant_tank(LevelGeometry.polar(31.0, PI - a), atan2(-cos(PI - a), -sin(PI - a)), 2.4, 15.0)
	labs.power_tube(Vector3(-31.0, 15.0, -8), Vector3(-7.0, 18.0, -29), 2.2, -INF, HOT)
	labs.power_tube(Vector3(31.0, 15.0, -8), Vector3(7.0, 18.0, -29), 2.2, -INF, ICE)
	works.light_shaft(Vector3.ZERO, 34.0, 24.0, Color(0.045, 0.04, 0.036), Color(0.15, 0.125, 0.105))
	g.add_lamp(Vector3(0, 25, 0), Color(1.0, 0.80, 0.62), 460.0, 54.0)
	g.pop()


func _works() -> void:
	var last := route.path.points.size() - 3
	var box := mantle.enclose(route, 32.0, 58.0, Surface.MAGMA, 0.0, 7.0, route.stone, last)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	mantle.lava(area, route.base, LAVA, 170.0)
	mantle.lava_land(area, route.base, 0.62, 6.0, Surface.MAGMA, 29)
	var index := [0]
	_scatter(box.grow(16.0), 11, 18.0, 23.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		var kind: int = index[0] % 4
		if kind == 0:
			mantle.furnace(spot - Vector3.UP * 2.0, 6.0, 40.0, 4, HOT, false, false)
		elif kind == 1:
			labs.coolant_tank(spot, yaw, 5.0, 26.0, false)
		elif kind == 2:
			mantle.bastion(spot - Vector3.UP * 2.0, yaw, Vector3(14, 38, 11), ICE, DARK * 1.6)
		else:
			labs.power_hub(spot, 4.0, 30.0, HOT, false))

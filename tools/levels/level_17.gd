extends LevelPlan
## Level 17 „Kernbus“: Energieverteilungsnetz mit riesigen Glasröhren voller Entladungen.
## Transformatorendeck, geladene Bodenfelder, Verteilerturm, Drohnendeck, Schaltstelle.

const VOLT := Color(1.0, 0.62, 0.14)
const TUBE := 2.6


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 17, Vector3(0, 0, 18), -34.0)
	route.support = LevelRoute.Support.PIER
	route.accent = VOLT
	route.rail = YELLOW * 0.8
	kit.rail = route.rail
	route.stone = Color(0.78, 0.74, 0.70)
	route.wall = DARK * 1.1
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.8
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.17, 0.15, 0.125, 0.38)
	baker.wet = 1.0

	_entry()
	route.deck(12, 0.0, 5.0)
	_transformer_deck()
	route.checkpoint()
	_tube_along(48.0, -9.0, 5.0)
	route.trap_deck(6, 5.4, 0.8)
	_distributor_deck()
	route.checkpoint()
	route.deck(16)
	var hub := route.ring(9.3, 13.6, PI * 0.5, -1.0)
	labs.power_hub(hub + Vector3.DOWN * (hub.y - route.base), 7.2, 82.0, VOLT)
	_hub_tubes(hub)
	route.stairs(2.85)
	route.broken_deck(26, 2)
	_drone_deck()
	route.checkpoint()
	_tube_along(40.0, 9.0, 4.0)
	route.trap_deck(3, 5.4, 1.0)
	for k in 2:
		route.gap(2.1, 0.3)
		route.slab(4.4, 0.0, 16.0)
	route.gap(2.1)
	_switch_deck()
	route.checkpoint()
	route.deck(10)
	route.tunnel(24, PackedVector2Array(), 4.0, VOLT)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Energieröhre neben dem nächsten Wegstück.
func _tube_along(length: float, x: float, height: float) -> void:
	labs.power_tube(route.at(x, -4.0, height), route.at(x, length, height), TUBE, route.base, VOLT)


func _entry() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	labs.power_tube(Vector3(-15.0, 5.0, 26.0), Vector3(-15.0, 5.0, -44.0), TUBE, route.base - center.y, VOLT)
	mantle.gate(Vector3(0, 0, 10.4), PI, 8.0, 6.4, 0.0, VOLT, DARK * 1.2)
	crust.container(Vector3(6.0, 0, 4.6), 0.0, DARK * 0.6, Vector3(2.4, 2.6, 5.6))
	kit.crate_stack(Vector3(5.8, 0, -6.6), 0.2, false)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 15))
	for x: float in [-1.0, 1.0]:
		kit.bollard(Vector3(x * 7.2, 0, 8.8), 1.9, VOLT)
		kit.bollard(Vector3(x * 7.2, 0, -9.0), 1.9, VOLT)
	g.pop()


func _transformer_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 1, 0.0, false)
	g.push(center, yaw)
	for z: float in [7.0, 0.0, -7.0]:
		labs.transformer(Vector3(-11.0, 0, z), PI * 0.5, VOLT)
	labs.transformer(Vector3(6.0, 0, -11.6), 0.0, VOLT)
	labs.power_hub(Vector3(-30.0, route.base - center.y, -16.0), 6.0, 70.0, VOLT, false)
	labs.power_tube(Vector3(-25.0, 9.0, -16.0), Vector3(26.0, 9.0, -20.0), TUBE, route.base - center.y, VOLT)
	kit.crate_stack(Vector3(10.6, 0, 9.8), 0.2)
	kit.barrier(Vector3(5.0, 0, 2.6), 0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.2, 14))
	kit.paint_ring(Vector3.ZERO, 6.6, 0.4, 0, TAU, HAZARD)
	crust.cable_bundle([Vector3(-8.6, 0, 8.0), Vector3(-7.4, 0, 2.0), Vector3(-7.8, 0, -4.0), Vector3(-3.0, 0, -9.8), Vector3(3.0, 0, -10.0)])
	g.pop()


## Deck mit den drei Energieverteilern.
func _distributor_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 28, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.coil(Vector3(x * 19.0, -10.0, 0), 4.0, 26.0, VOLT, 9)
		g.cylinder(Surface.ARMOR, Vector3(x * 19.0, route.base - center.y, 0), 5.4, 5.0, center.y - 10.6 - route.base, 18, false, DARK * 0.6)
		labs.transformer(Vector3(x * 11.6, 0, 9.0), -x * PI * 0.5, VOLT)
		kit.console(Vector3(x * 9.0, 0, -12.6), 0.0, 3.0, VOLT)
		kit.barrier(Vector3(x * 6.0, 0, -4.4), x * 0.5, 3.0)
	works.grate(Vector3(0, 0, 2.0), Vector2(4.4, 12))
	kit.crate_stack(Vector3(-11.8, 0, -8.0), 0.2, false)
	g.pop()


## Strahlenförmig vom Verteilerturm abgehende Röhren.
func _hub_tubes(hub: Vector3) -> void:
	for item: Array in [[0.4, 13.0, 62.0], [2.4, 18.0, 58.0], [3.6, 11.0, 64.0], [5.5, 20.0, 56.0]]:
		var way := LevelGeometry.polar(1.0, item[0])
		labs.power_tube(hub + way * 9.4 + Vector3.UP * item[1], hub + way * item[2] + Vector3.UP * (item[1] + 3.0), TUBE, -INF, VOLT)
	for k in 4:
		var way := LevelGeometry.polar(1.0, TAU * (k + 0.5) / 4.0)
		g.tube(Surface.ARMOR, [hub + way * 7.0 + Vector3.UP * 26.0, hub + way * 13.0 + Vector3.UP * 15.0], 1.2, 14, DARK * 0.7)
		mantle.lightning(hub + way * 8.0 + Vector3.UP * 9.0, hub + way * 13.0 + Vector3.UP * 15.0, VOLT, 1.4, 0.12)


## Offenes Deck, hier greifen die Verteidigungsdrohnen aus der Luft an.
func _drone_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 29, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.tesla(Vector3(x * 19.0, -8.0, 9.0), 26.0, 2.0, VOLT, false)
		g.cylinder(Surface.ARMOR, Vector3(x * 19.0, route.base - center.y, 9.0), 4.0, 3.6, center.y - 8.0 - route.base, 14, false, DARK * 0.6)
		kit.barrier(Vector3(x * 7.0, 0, 5.0), x * 0.5, 3.4)
		kit.barrier(Vector3(x * 8.6, 0, -6.6), -x * 0.4, 3.4)
		labs.transformer(Vector3(x * 12.0, 0, -1.0), -x * PI * 0.5, VOLT)
	kit.crate_stack(Vector3(11.0, 0, 11.4), 0.3)
	kit.crate_stack(Vector3(-11.6, 0, -11.4), 0.3)
	works.grate(Vector3(0, 0, 0), Vector2(5.0, 5.0))
	kit.paint_ring(Vector3.ZERO, 7.0, 0.4, 0, TAU, HAZARD)
	g.pop()


func _switch_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, -1, 0.0, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(18.6, -0.6, 2.0), -PI * 0.5, 15.0, 4.4, VOLT)
	labs.power_tube(Vector3(-32.0, 11.0, -19.0), Vector3(34.0, 11.0, -19.0), TUBE, route.base - center.y, VOLT)
	labs.transformer(Vector3(-11.0, 0, 8.0), PI * 0.5, VOLT)
	labs.transformer(Vector3(3.0, 0, -11.6), 0.0, VOLT)
	kit.console(Vector3(9.6, 0, -11.4), 0.0, 3.0, VOLT)
	kit.barrier(Vector3(4.6, 0, 3.4), 0.5, 3.0)
	kit.crate_stack(Vector3(9.8, 0, 9.8), 0.3, false)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	g.pop()


## Rundes Verteilerfeld zwischen Energieröhren: Bühne des Voltkriechers.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, VOLT, false)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(6, -34), Vector2(10, -14), Vector2(30, -3), Vector2(33.6, 0), Vector2(33.6, 1.0)], 40, DARK * 0.8)
	crust.parapet(32.4, 9.0, DARK * 0.9, VOLT)
	labs.power_hub(Vector3(0, route.base - center.y, -54.0), 9.0, 92.0, VOLT, false)
	for x: float in [-1.0, 1.0]:
		labs.power_tube(Vector3(x * 40.0, 8.0, 34.0), Vector3(x * 40.0, 8.0, -34.0), 3.2, route.base - center.y, VOLT)
		labs.power_tube(Vector3(x * 40.0, 10.0, -36.0), Vector3(x * 9.0, 16.0, -52.0), 3.2, -INF, VOLT)
		for z: float in [-14.0, 14.0]:
			mantle.tesla(Vector3(x * 49.0, route.base - center.y, z), 52.0, 2.6, VOLT, false)
	g.add_lamp(Vector3(0, 22, 0), Color(1.0, 0.78, 0.5), 420.0, 54.0)
	g.pop()


## Felshöhle, durch die weitere Leitungen laufen.
func _cavern() -> void:
	var box := mantle.enclose(route, 58.0, 78.0, Surface.ROCK, 0.0, 11.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 70, box.position.z - 70, box.size.x + 140, box.size.z + 140)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.0 * sin(x * 0.07) + 2.0 * cos(z * 0.08), 7.0, route.stone * 0.6)
	var wide := box.grow(16.0)
	_scatter(wide, 5, 24.0, 34.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 26.0
		var up := Vector3.UP * g.random.randf_range(36.0, 50.0)
		labs.power_tube(spot + up - way, spot + up + way, TUBE, route.base, VOLT))
	_scatter(wide, 4, 26.0, 40.0, func(spot: Vector3, _yaw: float) -> void:
		labs.power_hub(spot, g.random.randf_range(5.0, 7.0), g.random.randf_range(54.0, 70.0), VOLT, false))
	_scatter(wide, 8, 14.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 110.0, 16.0, Color(0.05, 0.035, 0.02), Color(0.12, 0.10, 0.08))
		g.add_lamp(spot + Vector3.UP * 30.0, Color(1.0, 0.82, 0.62), 330.0, 52.0))

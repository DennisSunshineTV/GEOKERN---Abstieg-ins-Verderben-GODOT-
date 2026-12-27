extends LevelPlan
## Level 20 „Mantelpforte“: hitzegeschützte Schleusenanlage vor dem Erdmantel.
## Hitzeschleuse, Glutstege, Schutzfelddeck, Verteidigungsanlage, Torsteuerung und das
## gespaltene Rundtor, hinter dem die Magmaströme liegen.

const GLUT := Color(1.0, 0.34, 0.08)
const DUSK := Color(0.74, 0.62, 0.60)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 20, Vector3(0, 0, 18), -27.0)
	route.support = LevelRoute.Support.PIER
	route.stone = DUSK
	route.stone_surface = Surface.MAGMA
	route.wall = DARK * 1.2
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.75
	baker.min_sky = 0.42
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.lamp_purity = 0.5
	baker.ground_cover = Color(0.13, 0.115, 0.105, 0.42)
	baker.wet = 1.0

	_airlock()
	_heat_tunnel(20.0)
	_shield_hall()
	route.checkpoint()
	route.trap_deck(4, 5.2, 0.9)
	_heat_deck()
	route.checkpoint()
	route.deck(8)
	for k in 3:
		route.gap(2.0, 0.3)
		route.rock(2.7)
	route.gap(2.0)
	route.deck(6)
	_field_deck()
	route.checkpoint()
	var bend := route.arc(21.0, -PI * 0.5)
	mantle.furnace(bend + Vector3.DOWN * (bend.y - route.base), 7.5, bend.y - route.base + 16.0, 5)
	route.trap_deck(3, 5.2, 1.0)
	_defense_deck()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.broken_deck(24, 2)
	_gate_control()
	route.checkpoint()
	route.deck(8, 0.0, 6.0)
	route.tunnel(12, PackedVector2Array(), 4.0, GLUT)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Temperaturgeschützte Schleuse mit Folienrohren.
func _airlock() -> void:
	var center := route.platform(20, 17, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.4), PI, 8.0, 6.4, 0.0, AMBER, DARK * 1.2)
	mantle.foil_pipe([Vector3(-16, 3.0, 22), Vector3(-12.0, 3.0, 14), Vector3(-12.0, 6.6, 4), Vector3(-12.0, 6.6, -12)], 1.6)
	kit.crate_stack(Vector3(6.4, 0, 4.0), 0.2)
	kit.console(Vector3(-6.6, 0, -4.0), PI * 0.5, 2.4, AMBER)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 15))
	for x: float in [-1.0, 1.0]:
		mantle.lantern(Vector3(x * 7.4, 0, 8.6), 4.0, AMBER)
		mantle.bastion(Vector3(x * 13.0, route.base - center.y, -13.0), 0.0, Vector3(10, 42, 7), AMBER, DARK * 0.9)
	g.pop()


func _heat_tunnel(length: float) -> void:
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 1.2), 0.0, 9.0, 7.6, 1.0, AMBER, DARK * 1.3)
	g.pop()
	route.tunnel(length, PackedVector2Array(), 4.0, GLUT)


func _shield_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 21.0, route.base - center.y, 4.0), 0.0, Vector3(10, 44, 16), AMBER, DARK * 0.9)
		mantle.lava_fall(Vector3(x * 20.0, route.base - center.y, -11.0), -x * PI * 0.5, 6.0, 52.0)
		mantle.lantern(Vector3(x * 12.0, 0, 12.0), 5.0, AMBER)
	mantle.foil_pipe([Vector3(-15.0, 1.4, 12.0), Vector3(-10.8, 1.4, 12.0), Vector3(-10.8, 1.4, -2.0), Vector3(-15.0, 1.4, -2.0)], 0.7)
	kit.barrier(Vector3(5.4, 0, 2.4), 0.5, 3.0)
	kit.crate_stack(Vector3(10.6, 0, -9.8), 0.2)
	mantle.hot_grate(Vector3(0, 0, 6.0), Vector2(4.4, 3.0))
	mantle.hot_grate(Vector3(0, 0, -6.0), Vector2(4.4, 3.0))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.4, 0, TAU, HAZARD)
	g.pop()


## Hier wird das Hitzeschutzmodul geprüft: Lavafälle auf beiden Seiten.
func _heat_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 29, 1, 0.0, false)
	g.push(center, yaw)
	for item: Array in [[-21.0, 7.0, PI * 0.5], [-21.0, -7.0, PI * 0.5], [-5.0, -21.0, 0.0]]:
		depths.mesa(Vector3(item[0], 26.0, item[1]) - Vector3(sin(item[2]), 0, cos(item[2])) * 7.0, 7.0, 26.0 + center.y - route.base, 500 + roundi(item[1]), DUSK, 1.05, Surface.MAGMA)
		mantle.lava_fall(Vector3(item[0], route.base - center.y, item[1]), item[2], 6.4, center.y - route.base + 25.0)
	mantle.pressure_tank(Vector3(9.0, 0, 11.4), 0.0, 6.0, 1.5, AMBER)
	kit.barrier(Vector3(-6.0, 0, 2.4), 0.6, 3.4)
	kit.barrier(Vector3(5.6, 0, -4.6), -0.4, 3.4)
	kit.console(Vector3(-11.6, 0, 0), PI * 0.5, 2.6, GLUT)
	kit.crate_stack(Vector3(-10.4, 0, 11.4), 0.2, false)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		mantle.hot_grate(LevelGeometry.polar(8.0, a), Vector2(3.6, 2.6))
	mantle.lantern(Vector3(13.0, 0, -4.4), 5.0, AMBER)
	mantle.lantern(Vector3(-13.0, 0, -13.0), 5.0, AMBER)
	g.pop()


## Deck mit den beschädigten Schutzfeldern.
func _field_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.coil(Vector3(x * 18.6, -6.0, -5.0), 2.8, 20.0, TEAL if x < 0.0 else GLUT, 8)
		g.cylinder(Surface.ARMOR, Vector3(x * 18.6, route.base - center.y, -5.0), 4.2, 3.8, center.y - 6.4 - route.base, 16, false, DARK * 0.6)
		mantle.hexagon(Vector3(x * 13.4, 4.2, 6.0), 2.2, TEAL, 0.12)
		mantle.hexagon(Vector3(x * 13.4, 7.4, 4.0), 2.0, TEAL, 0.08)
		kit.console(Vector3(x * 9.0, 0, -12.0), 0.0, 3.0, TEAL)
		kit.barrier(Vector3(x * 5.8, 0, 1.4), x * 0.5, 3.0)
		mantle.lantern(Vector3(x * 12.0, 0, 12.0), 5.0, AMBER)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 14))
	kit.crate_stack(Vector3(10.4, 0, 6.8), 0.2, false)
	g.pop()


## Mantelnahe Verteidigungsanlage.
func _defense_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 29, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 22.0, route.base - center.y, 0), 0.0, Vector3(11, 40, 22), RED, DARK * 0.8)
		for z: float in [-6.0, 6.0]:
			mantle.turret(Vector3(x * 21.0, route.base - center.y + 41.6, z), -x * PI * 0.5, 1.4)
		mantle.turret(Vector3(x * 12.0, 0, -12.0), 0.0, 1.0)
		mantle.barrier_wall(Vector3(x * 9.4, 0, -4.6), 0.0, 5.0, 2.4)
		kit.barrier(Vector3(x * 6.0, 0, 6.0), x * 0.5, 3.4)
		mantle.lantern(Vector3(x * 13.2, 0, 13.2), 5.0, RED)
	works.grate(Vector3(0, 0, 0), Vector2(4.6, 18))
	kit.paint_ring(Vector3.ZERO, 7.2, 0.4, 0, TAU, HAZARD)
	kit.crate_stack(Vector3(-11.4, 0, 9.6), 0.2, false)
	g.pop()


func _gate_control() -> void:
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.control_room(Vector3(-18.8, -0.6, 0), PI * 0.5, 16.0, 4.6, AMBER)
	mantle.giant_tube(Vector3(20.0, 1.0, 24.0), Vector3(20.0, 1.0, -26.0), 3.4, GLUT)
	for x: float in [-1.0, 1.0]:
		kit.console(Vector3(x * 8.4, 0, -11.6), 0.0, 3.0, AMBER if x < 0.0 else GLUT)
		mantle.lantern(Vector3(x * 12.2, 0, 12.2), 5.0, AMBER)
		mantle.hot_grate(Vector3(x * 8.6, 0, 0), Vector2(4.0, 3.0))
	kit.barrier(Vector3(4.6, 0, 4.6), 0.5, 3.0)
	kit.crate_stack(Vector3(-10.4, 0, 8.6), 0.2)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 16))
	g.pop()


## Bühne der Thermalsperre vor dem gespaltenen Tor (Bildvorlage).
func _arena() -> void:
	var center := route.arena(37.0)
	g.push(center, route.yaw)
	mantle.arena_floor(37.0, AMBER, true, GLUT)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(8, -27), Vector2(12, -12), Vector2(35, -3), Vector2(38.6, 0), Vector2(38.6, 1.0)], 44, DARK * 0.8)
	crust.parapet(37.4, 9.0, DARK, AMBER)
	labs.split_gate(Vector3(0, -8.0, -54.0), 0.0, 33.0, 17.0)
	_outlook()
	for x: float in [-1.0, 1.0]:
		mantle.giant_tube(Vector3(x * 52.0, 4.0, 30.0), Vector3(x * 48.0, 4.0, -46.0), 4.4, GLUT)
		depths.mesa(Vector3(x * 66.0, 40.0, -10.0), 13.0, 42.0 + center.y - route.base, 520 + int(x), DUSK, 1.2, Surface.MAGMA)
		mantle.lava_fall(Vector3(x * 52.6, route.base - center.y, -10.0), -x * PI * 0.5, 8.0, 38.0 + center.y - route.base)
	g.add_lamp(Vector3(0, 26, 0), Color(1.0, 0.62, 0.42), 520.0, 62.0)
	for k in 4:
		g.add_lamp(Vector3(0, 6.0 + k * 11.0, -47.0), GLUT, 460.0, 58.0)
	g.pop()


## Blick durch den Spalt: glühender Himmel über einer Magmalandschaft.
func _outlook() -> void:
	var glow := Color(1.0, 0.30, 0.05)
	for k in 5:
		var z := -72.0 - k * 5.0
		works.curtain(Vector3(-34, -14, z), Vector3(34, -14, z), 78.0, glow * (0.95 - k * 0.06), glow * 0.34)
	g.quad(Surface.ENERGY, Vector3(-40, -9.0, -60), Vector3(40, -9.0, -60), Vector3(40, -9.0, -100), Vector3(-40, -9.0, -100), Color(LAVA, 1.0), 9.0)
	for item: Array in [[-14.0, 3.0, -80.0, 7.0], [5.0, 7.0, -92.0, 7.0], [16.0, 0.0, -76.0, 6.0], [-4.0, -4.0, -72.0, 4.0]]:
		depths.mesa(Vector3(item[0], item[1], item[2]), item[3], item[1] + 14.0, 540 + roundi(item[0]), DUSK * 0.7, 1.7, Surface.MAGMA)


## Glühende Mantelhöhle mit Lavafeldern, Türmen und fernen Stegen.
func _cavern() -> void:
	var box := mantle.enclose(route, 52.0, 100.0, Surface.ROCK, 0.0, 12.0, Color(0.72, 0.61, 0.57), -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base)
	mantle.lava_land(area, route.base, 0.42, 9.0, Surface.MAGMA, 20)
	var wide := box.grow(18.0)
	_scatter(wide, 9, 19.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(28.0, 60.0)
		depths.mesa(spot + Vector3.UP * height, 7.5, height + 3.0, roundi(spot.x), DUSK, 1.05, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 7.6, yaw, 5.0, height))
	_scatter(wide, 6, 20.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		mantle.bastion(spot - Vector3.UP * 3.0, yaw, Vector3(11, g.random.randf_range(36.0, 56.0), 11), AMBER, DARK * 0.9, 0.82, false))
	_scatter(wide, 5, 20.0, 30.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 19.0
		var up := Vector3.UP * g.random.randf_range(30.0, 46.0)
		works.deck(spot + up - way, spot + up + way, 5.0))

extends LevelPlan
## Level 45 „Zerfallener Reaktorring“, Hauptlevel: der Wartungsring um die Maschine GEOKERN
## ist zerrissen. Bögen mit Abrisskanten, hängende Trittplatten, ein Bergungsdeck mit Kränen,
## Abstieg zum unteren Ring. Links steht die ganze Zeit die Maschine über der Glut.

const RING := 96.0
const GLOWING := Color(1.0, 0.60, 0.24)
const ROCK := Color(0.74, 0.68, 0.64)
const IRON := LevelReactor.IRON

var _center := Vector3.ZERO


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 45, Vector3(0, 0, 14), -46.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.ROCK
	route.stone = ROCK
	route.stone_surface = Surface.MAGMA
	route.wall = IRON * 0.8
	route.accent = GLOWING
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.72
	baker.min_sky = 0.52
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.15, 0.13, 0.115, 0.42)

	# Zuerst geradewegs auf die Maschine zu, dann rechts auf den Ring um sie herum.
	_lock()
	route.deck(8)
	route.checkpoint()
	route.platform(10, 10, 1, 0.0, false)
	route.support = LevelRoute.Support.NONE
	_center = route.position - route.right() * RING + Vector3.UP * 7.0
	route.debris(20.0, 20.0)
	_torn_arc(0.17, 0.0)
	_torn_arc(0.13, -0.3)
	route.support = LevelRoute.Support.ROCK
	_first_island()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_hanging_plates(4)
	route.support = LevelRoute.Support.TRESTLE
	_maintenance_island()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	_torn_arc(-0.1, -0.3)
	route.deck(4)
	route.support = LevelRoute.Support.ROCK
	_crane_deck()
	route.checkpoint()
	route.debris(20.0, 18.0)
	route.support = LevelRoute.Support.NONE
	route.stairs(-3.8)
	route.broken_deck(26, 2)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	route.support = LevelRoute.Support.TRESTLE
	_coupling_deck()
	route.checkpoint()
	route.stairs(-3.8)
	route.tunnel(20, PackedVector2Array(), 4.0, GLOWING)
	route.support = LevelRoute.Support.ROCK
	_lower_ring()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.debris(14.0, 14.0)
	route.broken_deck(26, 1)
	route.checkpoint(-2.0)
	_arena()
	_place_machine(_center, 0.9)
	_surroundings()
	_finish(baker)


## Bogen mit Abrisskante am Ende. Die Lücke dahinter muss man überspringen.
func _torn_arc(turn: float, rise: float) -> void:
	route.arc(RING, turn)
	reactor.torn_edge(route.position, route.yaw)
	route.gap(2.15, rise)
	reactor.torn_edge(route.position, route.yaw + PI)


## Schleuse, durch die Taven den äußeren Reaktorring verlässt.
func _lock() -> void:
	var center := route.platform(20, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	g.push(Vector3(0, 0, 9.6))
	mantle.gate(Vector3.ZERO, 0.0, 9.0, 7.6, 0.0, RED, IRON)
	g.box(Surface.ARMOR, Vector3(0, 8, 2.0), Vector3(26, 20, 3.0), 0.3, true, DARK * 1.2)
	g.pop()
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 14.0, -14, 9.0), 0.0, Vector3(9, 34, 8), GLOWING, IRON)
	kit.crate_stack(Vector3(6.6, 0, 5.6), 0.2)
	kit.crate(Vector3(-6.8, 0, 6.2), 0.7)
	kit.rubble(Vector3(-6.4, 0, -5.4), 2.0, 10, 0.8)
	works.grate(Vector3(0, 0, 0), Vector2(3.2, 13))
	crust.alarm(Vector3(-4.8, 0, 8.2), PI)
	crust.alarm(Vector3(4.8, 0, 8.2), PI)
	kit.floor_cable([Vector3(6, 0, 4), Vector3(4.6, 0, 0.6), Vector3(6.4, 0, -3.0), Vector3(5.2, 0, -7.6)], 0.09)
	g.pop()


## Erste Insel: Reste eines Kontrollpostens, Betontrümmer (Vorlagenbild links vorn).
func _first_island() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, yaw)
	mantle.bastion(Vector3(17.5, -18, 0), -PI * 0.5, Vector3(16, 40, 10), GLOWING, YELLOW * 0.7)
	crust.container(Vector3(8.6, 0, 5.4), 0.1, IRON * 0.5, Vector3(2.6, 2.6, 5.4))
	kit.boulder(Vector3(7.8, 0.5, -7.6), Vector3(3.6, 2.6, 3.0), ROCK * 0.8, 2)
	kit.rubble(Vector3(5.6, 0, -8.4), 2.4, 12, 1.0)
	kit.rubble(Vector3(-8.0, 0, 7.6), 1.8, 9, 0.8)
	kit.barrier(Vector3(-3.6, 0, -2.2), 0.4, 3.0)
	kit.barrier(Vector3(3.2, 0, 2.6), -0.5, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 12))
	kit.floor_cable([Vector3(9.0, 0, 2.0), Vector3(6.4, 0, 0.0), Vector3(8.0, 0, -3.0), Vector3(4.4, 0, -6.0)], 0.1)
	works.floodlight(Vector3(9.8, 0, -3.0), 1.2, 8.0, GLOWING)
	g.pop()


## Trittplatten an langen Kabeln, der Steg darüber ist weg.
func _hanging_plates(count: int) -> void:
	for k in count:
		route.slab([4.8, 4.4, 5.0, 4.6][k % 4], 0.0, 30.0)
		route.gap(2.1, [0.3, -0.35, 0.3, -0.2][k % 4])


func _maintenance_island() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 22, 0, 0.0, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(14.5, 0, 1.0), -PI * 0.5, 11.0, 3.6, GLOWING)
	g.box(Surface.ARMOR, Vector3(18.0, -7.0, 1.0), Vector3(8, 14, 13), 0.4, false, DARK)
	kit.console(Vector3(9.6, 0, -3.6), -PI * 0.5, 2.4, GLOWING)
	kit.console(Vector3(9.6, 0, 5.0), -PI * 0.5, 2.4, RED)
	kit.crate_stack(Vector3(-8.0, 0, 7.6), 0.3)
	works.beam(Vector3(-9.4, 0.3, -3.0), Vector3(-6.0, 6.4, -9.8), 0.6, YELLOW * 0.8, true)
	kit.barrier(Vector3(0.6, 0, -3.4), 0.1, 3.0)
	kit.paint_ring(Vector3.ZERO, 6.2, 0.34, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(4.4, 4.4))
	crust.alarm(Vector3(9.4, 0, -9.4), PI)
	g.pop()


## Bergungsdeck: Kräne, Schrott, Bergungsgut.
func _crane_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, yaw)
	works.crane(Vector3(17.0, -13.0, 4.0), 1.9, 32.0, 26.0, 13.0)
	works.hanging_load(Vector3(-15.0, 24.0, -4.0), 19.0)
	crust.container_stack(Vector3(8.8, 0, 7.6), 0.05, 2)
	crust.freight(Vector3(-8.4, 0, 6.4), 0.5, 6.0, YELLOW * 0.7, 0.12)
	kit.rubble(Vector3(8.0, 0, -8.0), 2.2, 12, 0.9)
	kit.barrier(Vector3(-2.4, 0, -4.0), -0.4, 3.0)
	kit.barrier(Vector3(3.6, 0, 1.0), 0.5, 3.0)
	works.beacon(Vector3(10.6, 0, -2.0))
	works.grate(Vector3(0, 0, 2.0), Vector2(3.4, 12))
	works.floodlight(Vector3(-10.4, 0, -8.4), 0.6, 8.0, GLOWING)
	g.pop()


## Verriegelungsdeck: Hier schwenkt die Verbindung zum unteren Ring ein.
func _coupling_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, -1, 0.0, false)
	g.push(center, yaw)
	# Schwenkwerk über dem linken Ausgang
	for z: float in [-15.6, -2.0]:
		mantle.piston(Vector3(-15.4, -20.0, z), 2.0, 32.0, 0.6, false)
		works.beam(Vector3(-15.4, 7.0, z), Vector3(-12.4, 10.4, z), 1.0, YELLOW, false, Surface.ARMOR)
	works.beam(Vector3(-12.4, 10.4, -16.4), Vector3(-12.4, 10.4, -1.2), 1.2, YELLOW, false, Surface.ARMOR)
	mantle.piston(Vector3(15.0, -20.0, 0.0), 2.6, 34.0, 0.5, false)
	mantle.piston(Vector3(4.0, -20.0, -16.0), 2.6, 30.0, 0.5, false)
	kit.crate_stack(Vector3(-9.4, 0, 8.8), -0.3, true)
	kit.crate_stack(Vector3(9.4, 0, 8.8), 0.3)
	crust.alarm(Vector3(8.6, 0, -10.6), PI)
	crust.alarm(Vector3(-10.8, 0, -3.6), PI * 0.5)
	kit.paint_ring(Vector3.ZERO, 7.0, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(5.0, 5.0))
	kit.barrier(Vector3(4.4, 0, -4.6), 0.4, 3.0)
	g.add_lamp(Vector3(0, 9.0, -6.0), GLOWING, 170.0, 28.0)
	g.pop()


func _lower_ring() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 23, -1, 0.0, false)
	g.push(center, yaw)
	reactor.hot_wall(Vector3(15.4, -10.0, 0), -PI * 0.5, 26.0, 30.0, LAVA)
	for x: float in [-7.0, 7.0]:
		mantle.pressure_tank(Vector3(x, -2.6, -16.2), PI * 0.5, 9.0, 2.4, GLOWING, IRON * 0.8)
	kit.pipe([Vector3(-12.0, 5.4, 12.0), Vector3(-12.6, 5.4, 4.0), Vector3(-15.0, 7.6, 1.0), Vector3(-15.0, 7.6, -14.0)], 0.6, YELLOW)
	kit.crate_stack(Vector3(8.6, 0, 8.6), 0.2)
	kit.barrier(Vector3(-3.4, 0, 1.4), 0.3, 3.0)
	kit.barrier(Vector3(3.8, 0, -3.8), -0.3, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	crust.alarm(Vector3(6.0, 0, -10.4), PI)
	g.pop()


## Bergungsplattform: acht Segmente um eine feste Mitte, siehe boss_45_ring_breaker.gd.
func _arena() -> void:
	var center := route.arena(SegmentFloor.OUTER)
	g.push(center, route.yaw)
	reactor.segment_arena(route.base - center.y, GLOWING)
	crust.parapet(SegmentFloor.OUTER + 3.8, 9.0, IRON * 0.6, GLOWING)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		# Hinten bleibt der Blick auf die Maschine frei.
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.5:
			continue
		mantle.buttress(LevelGeometry.polar(44.0, a, -26.0), LevelGeometry.polar(39.0, a, 22.0), Vector2(4.6, 6.0), Vector2(2.6, 3.6), atan2(-cos(a), -sin(a)), IRON * 0.7, false)
		works.beam(LevelGeometry.polar(41.6, a, 0.0), LevelGeometry.polar(36.6, a, -1.0), 1.2, DARK, false, Surface.ARMOR)
		if k % 2 == 0:
			works.floodlight(LevelGeometry.polar(35.2, a), atan2(-cos(a), -sin(a)), 9.0, GLOWING)
		else:
			works.hanging_load(LevelGeometry.polar(41.0, a, 34.0), 14.0 + k)
	works.crane(LevelGeometry.polar(47.0, 0.2, -20.0), 1.4, 46.0, 30.0, 12.0)
	works.crane(LevelGeometry.polar(48.0, 3.0, -20.0), -1.2, 50.0, 26.0, 16.0)
	mantle.orbit_ring(Vector3(0, 30, 0), 33.0, 0.06, 0.0, GLOWING, 30)
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.82, 0.60), 600.0, 62.0)
	g.pop()


## Glut, Felsnadeln und Reste der Ringe rund um die Maschine.
func _surroundings() -> void:
	reactor.broken_ring(_center + Vector3.UP * 26.0, 86.0, 92.0, [Vector2(-1.2, 0.1), Vector2(0.9, 2.2), Vector2(3.0, 4.3)], GLOWING)
	reactor.broken_ring(_center + Vector3.DOWN * 24.0, 84.0, 90.0, [Vector2(-0.6, 0.9), Vector2(1.7, 3.0), Vector2(3.8, 5.0)], GLOWING)
	var box := mantle.enclose(route, 34.0, 140.0, Surface.MAGMA, 0.10, 12.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base, LAVA, 300.0, 40.0)
	# Tragsäulen der Maschine
	g.push(Vector3(_center.x, route.base, _center.z))
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 15.0, 9.0, 8.0, 24, false, IRON * 0.6)
	for k in 6:
		var a := TAU * k / 6.0
		mantle.buttress(LevelGeometry.polar(26.0, a, -2.0), LevelGeometry.polar(6.0, a, 13.0), Vector2(5, 7), Vector2(3, 4), atan2(-cos(a), -sin(a)), IRON * 0.7, false)
	g.pop()
	for k in 14:
		var a := TAU * k / 14.0
		var spot := Vector3(_center.x, route.base, _center.z) + LevelGeometry.polar(44.0 + 9.0 * sin(k * 2.3), a)
		depths.mesa(spot + Vector3.UP * (9.0 + 6.0 * cos(k * 1.7)), 3.4, 16.0, k * 13, ROCK, 1.8, Surface.MAGMA)
	var wide := box.grow(10.0)
	_scatter(wide, 9, 19.0, 25.0, func(spot: Vector3, yaw: float) -> void:
		if Vector2(spot.x - _center.x, spot.z - _center.z).length() < 80.0:
			return
		var height := g.random.randf_range(46.0, 86.0)
		if g.random.randf() < 0.5:
			mantle.bastion(spot, yaw, Vector3(14, height, 12), GLOWING, IRON * 0.8, 0.6)
		else:
			depths.mesa(spot + Vector3.UP * height, 7.0, height + 3.0, roundi(spot.x), ROCK, 1.1, Surface.MAGMA)
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 7.0, yaw, 4.0, height, LAVA))

extends LevelPlan
## Level 50 „Die letzte Sekunde“: das Zentrum von GEOKERN. Zerbrochene Plattformen führen
## auf die Maschine zu, davor wartet ASTRAVORN. Hinter der Arena liegt der Steuerstand,
## an dem Taven die Maschine rettet (siehe [FinalRepair]).

const GLOWING := Color(1.0, 0.64, 0.30)
const PALE := Color(1.0, 0.86, 0.72)
const ROCK := Color(0.72, 0.68, 0.66)
const IRON := LevelReactor.IRON


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 50, Vector3(0, 0, 16), -46.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.NONE
	route.stone = ROCK
	route.stone_surface = Surface.MAGMA
	route.wall = IRON * 0.8
	route.accent = GLOWING
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.72
	baker.min_sky = 0.48
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.145, 0.135, 0.125, 0.42)
	baker.wet = 0.5

	_lock()
	route.deck(6)
	route.checkpoint()
	route.broken_deck(20, 1)
	_wreck(0, 0)
	route.checkpoint()
	for k in 4:
		route.gap(2.15, [0.3, -0.35, 0.3, -0.2][k])
		route.slab([4.8, 4.4, 4.8, 4.6][k], 0.0, 34.0)
	route.gap(2.1)
	_wreck(1, 1)
	route.checkpoint()
	route.debris(16.0, 16.0)
	route.broken_deck(20, 1)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_wreck(2, -1)
	route.checkpoint()
	route.trap_deck(2, 5.0, 0.8)
	route.stairs(-3.8)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_wreck(3, 0)
	route.checkpoint()
	route.debris(12.0, 12.0)
	route.deck(10)
	route.checkpoint(-2.0)
	_arena()
	_chamber()
	_finish(baker)


func _lock() -> void:
	var center := route.platform(20, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 9.8), 0.0, 9.0, 7.4, 0.0, RED, IRON)
	g.box(Surface.ARMOR, Vector3(0, 4, 12.2), Vector3(44, 80, 3.6), 0.3, true, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 18.0, -46.0, 5.0), 0.0, Vector3(13, 74, 12), RED, IRON)
		crust.alarm(Vector3(x * 5.0, 0, 8.4), PI)
	kit.crate_stack(Vector3(6.6, 0, 4.6), 0.2)
	kit.rubble(Vector3(-6.4, 0, -4.4), 2.0, 11, 0.9)
	works.grate(Vector3.ZERO, Vector2(3.6, 14))
	g.pop()


## Abgerissene Plattform: Trägerstümpfe und Kabel an allen Seiten, Trümmer obenauf.
func _wreck(kind: int, exit: int) -> void:
	var size: float = [24.0, 23.0, 24.0, 24.0][kind]
	var yaw := route.yaw
	var center := route.platform(size, size, exit, 0.0, false)
	var half := size * 0.5
	g.push(center, yaw)
	g.box(Surface.ARMOR, Vector3(0, -2.0, 0), Vector3(size * 0.86, 2.6, size * 0.86), 0.4, false, IRON * 0.6)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(2.0, -46.0), Vector2(2.6, -14.0), Vector2(half * 0.7, -3.2)], 16, IRON * 0.55)
	for side in 4:
		g.push(Vector3.ZERO, side * PI * 0.5)
		for k in 6:
			var x := (k / 5.0 - 0.5) * (size - 2.0)
			var from := Vector3(x, -0.9, half - 0.6)
			works.beam(from, from + Vector3(g.random.randf_range(-0.8, 0.8), -g.random.randf_range(0.4, 2.2), g.random.randf_range(1.2, 3.6)), 0.34, DARK)
			if k % 2 == 0:
				kit.cable(from, from + Vector3(0.4, -g.random.randf_range(6.0, 15.0), 0.7), 0.0, 0.08)
		g.pop()
	works.grate(Vector3.ZERO, Vector2(4.4, 4.4))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.34, 0, TAU, HAZARD)
	match kind:
		0:
			kit.boulder(Vector3(8.0, 0.6, 7.0), Vector3(3.6, 2.6, 3.0), ROCK * 0.8, 2)
			crust.container(Vector3(-8.4, 0, 6.0), 0.2, IRON * 0.6, Vector3(2.6, 2.6, 5.4))
			works.beam(Vector3(9.6, 0.2, -2.0), Vector3(6.0, 7.0, -10.4), 0.6, YELLOW * 0.8, true)
		1:
			kit.console(Vector3(-9.6, 0, 1.0), PI * 0.5, 3.0, GLOWING)
			kit.crate_stack(Vector3(-8.2, 0, 8.2), 0.3)
			kit.rubble(Vector3(-7.6, 0, -8.0), 2.2, 12, 1.0)
		2:
			mantle.pressure_tank(Vector3(8.6, 0.4, 2.0), PI * 0.5, 7.0, 1.6, GLOWING, IRON * 0.8)
			kit.boulder(Vector3(8.4, 0.5, -8.0), Vector3(3.2, 2.4, 3.4), ROCK * 0.8, 2)
			kit.crate_stack(Vector3(-8.0, 0, 8.4), 0.2)
		3:
			for x: float in [-1.0, 1.0]:
				mantle.barrier_wall(Vector3(x * 7.6, 0, 3.0), 0.0, 5.0, 2.4, GLOWING)
			kit.crate_stack(Vector3(9.0, 0, -7.6), 0.2)
			kit.rubble(Vector3(-8.0, 0, -7.6), 2.2, 11, 0.9)
	kit.barrier(Vector3(-3.0, 0, 2.6), 0.3, 3.0)
	kit.barrier(Vector3(3.0, 0, -2.4), -0.3, 3.0)
	g.pop()


## Hauptplattform vor der Maschine und der Steuerstand dahinter.
func _arena() -> void:
	var center := route.arena(SegmentFloor.OUTER)
	var depth := center.y - route.base
	g.push(center, route.yaw)
	reactor.segment_arena(-depth, GLOWING)
	reactor.rim(SegmentFloor.OUTER + 3.8, 9.0, 7.0, GLOWING, IRON * 0.6)
	for k in 10:
		var a := PI * 0.5 + TAU * (k + 0.5) / 10.0
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.8:
			continue
		mantle.buttress(LevelGeometry.polar(48.0, a, -30.0), LevelGeometry.polar(39.6, a, 24.0), Vector2(5.0, 6.6), Vector2(2.4, 3.2), atan2(-cos(a), -sin(a)), IRON * 0.7, false)
		works.beam(LevelGeometry.polar(42.0, a, -1.0), LevelGeometry.polar(37.0, a, -1.0), 1.4, DARK, false, Surface.ARMOR)
		g.add_lamp(LevelGeometry.polar(36.0, a, 10.0), GLOWING, 150.0, 28.0)
	g.add_lamp(Vector3(0, 24, 0), PALE, 620.0, 62.0)
	_control_stand()
	g.pop()
	_place_machine(center + Basis(Vector3.UP, route.yaw) * Vector3(0, 30.0, -154.0), 1.15)


func _control_stand() -> void:
	var from := SegmentFloor.OUTER + 4.0
	var to := FinalRepair.DISTANCE - FinalRepair.RADIUS
	var length := to - from + 0.6
	g.box(Surface.PLATES, Vector3(0, -0.4, -(from + to) * 0.5), Vector3(6.4, 0.8, length), 0.05, true)
	for x: float in [-1.0, 1.0]:
		kit.railing([Vector3(x * 3.0, 0, -from - 1.0), Vector3(x * 3.0, 0, -to + 0.2)], YELLOW)
		works.beam(Vector3(x * 2.6, -1.4, -from), Vector3(x * 2.6, -1.4, -to), 0.8, DARK, false, Surface.ARMOR)
	works.grate(Vector3(0, 0, -(from + to) * 0.5), Vector2(3.0, length * 0.7))
	g.push(Vector3(0, 0, -FinalRepair.DISTANCE))
	var radius := FinalRepair.RADIUS
	g.ring(Surface.PLATES, 0.0, radius + 0.6, -1.2, 0.0, 0, TAU, 40, true)
	kit.paint_ring(Vector3.ZERO, 3.4, 0.3, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(3.0, 3.0))
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(2.4, -40.0), Vector2(3.0, -16.0), Vector2(7.0, -5.0), Vector2(radius + 0.9, -1.1)], 36, IRON * 0.6)
	crust.parapet(radius, 6.4, IRON * 0.6, GLOWING, 1.1)
	# Die Mitte bleibt frei für den Blick auf die Maschine.
	for k: int in [0, 1, 3, 4]:
		var a := -PI * 0.5 + (k - 2) * 0.86
		mantle.buttress(LevelGeometry.polar(radius + 3.6, a, -14.0), LevelGeometry.polar(radius + 2.4, a, 9.0), Vector2(2.0, 2.8), Vector2(1.0, 1.4), atan2(-cos(a), -sin(a)), IRON * 0.8, false)
		var tip := LevelGeometry.polar(radius + 1.9, a, 8.0)
		kit.light_strip(tip, tip + Vector3.DOWN * 4.0, -LevelGeometry.polar(1.0, a), GLOWING, 40.0, 0.4, 20.0)
	g.add_lamp(Vector3(0, 11.0, 0), PALE, 260.0, 30.0)
	g.pop()


## Riesige Kammer um die Maschine: abgerissene Stege in allen Höhen, Nebel, tief unten Glut.
func _chamber() -> void:
	var machine := Vector3(route.path.machine.x, route.path.machine.y, route.path.machine.z)
	reactor.broken_ring(machine + Vector3.UP * 40.0, 94.0, 100.0, [Vector2(-0.4, 1.2), Vector2(2.0, 3.6), Vector2(4.4, 5.4)], GLOWING)
	reactor.broken_ring(machine + Vector3.DOWN * 44.0, 92.0, 98.0, [Vector2(-0.8, 0.8), Vector2(2.3, 4.0)], GLOWING)
	var box := mantle.enclose(route, 40.0, 172.0, Surface.MAGMA, 0.0, 13.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160)
	mantle.lava(area, route.base, Color(1.0, 0.44, 0.14), 320.0, 40.0)
	g.push(Vector3(machine.x, route.base, machine.z))
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 18.0, 10.0, 16.0, 26, false, IRON * 0.6)
	for k in 6:
		var a := TAU * k / 6.0
		mantle.buttress(LevelGeometry.polar(32.0, a, -2.0), LevelGeometry.polar(8.0, a, 24.0), Vector2(6, 8), Vector2(3, 4), atan2(-cos(a), -sin(a)), IRON * 0.7, false)
	g.pop()
	for k in range(4, route.path.points.size() - 4, 5):
		var spot := route.path.points[k]
		if spot.distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(spot + Vector3.UP * 20.0, PALE, 300.0, 44.0)
	_scatter(box.grow(14.0), 18, 26.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		if Vector2(spot.x - machine.x, spot.z - machine.z).length() < 104.0:
			return
		var height := g.random.randf_range(40.0, 78.0)
		if g.random.randf() < 0.62:
			_far_pier(Vector3(spot.x, 0, spot.z), yaw, height)
		else:
			depths.mesa(spot + Vector3.UP * height, 7.0, height + 3.0, roundi(spot.x), ROCK, 1.2, Surface.MAGMA))


## Ferner Pfeiler mit abgerissenen Decks und hängenden Kabeln (Vorlagenbild links).
func _far_pier(at: Vector3, yaw: float, height: float) -> void:
	g.push(Vector3(at.x, route.base, at.z), yaw)
	g.box(Surface.ARMOR, Vector3(0, height * 0.5, 0), Vector3(5.0, height, 6.0), 0.5, false, IRON * 0.7)
	for k in 3:
		var y := height * (0.52 + 0.2 * k)
		var reach := 9.0 + 5.0 * ((k * 7) % 3)
		var side := 1.0 if k % 2 else -1.0
		g.box(Surface.PLATES, Vector3(side * reach * 0.5, y, 0), Vector3(reach + 4.0, 1.4, 7.4), 0.2, false, IRON * 0.7)
		for z: float in [-3.4, 3.4]:
			g.tube(Surface.STEEL, [Vector3(side * 2.0, y + 1.9, z), Vector3(side * (reach + 1.6), y + 1.8, z)], 0.09, 5, YELLOW)
			kit.light_strip(Vector3(side * 3.0, y - 0.1, z * 1.1), Vector3(side * 6.0, y - 0.1, z * 1.1), Vector3(0, 0, signf(z)), RED if k == 1 else GLOWING, 60.0, 0.5, 26.0)
		for m in 5:
			var end := Vector3(side * (reach + 2.0), y, (m / 4.0 - 0.5) * 6.4)
			works.beam(end, end + Vector3(side * g.random.randf_range(1.0, 3.4), -g.random.randf_range(0.2, 2.4), 0), 0.34, DARK)
			kit.cable(end, end + Vector3(side * 0.8, -g.random.randf_range(6.0, 16.0), 0), 0.0, 0.09)
	g.pop()

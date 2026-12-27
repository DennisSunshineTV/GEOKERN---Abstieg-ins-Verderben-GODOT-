extends LevelPlan
## Level 47 „Energiefalle“: die Speicherkammer unter dem Reaktor. Eine riesige Röhre voller
## Blitze läuft neben dem schmalen Steg her, über der Glut hängen Energiekammern an Ketten.

const VOLT := Color(0.52, 0.34, 1.0)
const BLUE := Color(0.30, 0.52, 1.0)
const HEAT := Color(1.0, 0.44, 0.14)
const ROCK := Color(0.66, 0.60, 0.68)
const IRON := LevelReactor.IRON
## Der Weg ist hier schmaler als üblich.
const NARROW := 3.4


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 47, Vector3(0, 0, 16), -38.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.NONE
	route.stone = ROCK
	route.stone_surface = Surface.MAGMA
	route.wall = IRON * 0.7
	route.accent = BLUE
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.70
	baker.min_sky = 0.42
	baker.damp = 0.6
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.13, 0.12, 0.14, 0.36)
	baker.wet = 0.7

	_lock()
	route.checkpoint()
	_tube_walk()
	_chamber(24, 0, 0)
	route.checkpoint()
	route.trap_deck(3, NARROW + 0.6, 0.7)
	route.gap(2.1)
	route.deck(8, 0.0, NARROW)
	_chamber(23, 1, 1)
	route.checkpoint()
	route.stairs(-3.8)
	route.deck(8, 0.0, NARROW)
	for k in 4:
		route.gap(2.15, [0.3, -0.35, 0.3, -0.25][k])
		route.slab([4.6, 4.4, 4.8, 4.6][k], 0.0, 30.0)
	route.gap(2.1)
	_chamber(24, 0, 2)
	route.checkpoint()
	route.trap_deck(4, NARROW + 0.6, 0.55)
	route.arc(34.0, 0.7, 4.0)
	_chamber(23, 0, 3)
	route.checkpoint()
	route.stairs(3.8)
	route.broken_deck(22, 2)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	_chamber(24, 0, 4)
	route.checkpoint()
	route.deck(8, 0.0, NARROW)
	route.trap_deck(2, NARROW + 0.6, 0.9)
	route.deck(5)
	route.checkpoint(-2.0)
	_arena()
	_furnace()
	_finish(baker)


func _lock() -> void:
	var center := route.platform(20, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 9.8), 0.0, 8.4, 7.0, 0.0, VOLT, IRON)
	g.box(Surface.ARMOR, Vector3(0, 2, 12.0), Vector3(34, 60, 3.4), 0.3, true, DARK * 1.2)
	mantle.tesla(Vector3(-7.4, 0, 5.8), 7.0, 0.9, VOLT)
	mantle.tesla(Vector3(7.4, 0, 5.8), 7.0, 0.9, VOLT)
	kit.crate_stack(Vector3(6.8, 0, -4.6), 0.3)
	works.grate(Vector3.ZERO, Vector2(3.4, 14))
	kit.floor_cable([Vector3(-7.0, 0, 4.6), Vector3(-5.4, 0, 0.6), Vector3(-6.6, 0, -4.0), Vector3(-5.0, 0, -8.0)], 0.1)
	g.pop()


## Der gebogene Steg neben der Hauptröhre (Vorlagenbild).
func _tube_walk() -> void:
	g.push(route.position, route.yaw)
	labs.power_tube(Vector3(-11.0, 4.0, 14.0), Vector3(-11.0, 4.0, -44.0), 4.2, -20.0, VOLT)
	for z: float in [4.0, -13.0, -30.0]:
		mantle.bastion(Vector3(-19.5, -38.0, z), PI * 0.5, Vector3(12, 66, 8), BLUE, IRON * 0.7)
	reactor.hanging_coil(Vector3(12.0, 46.0, -20.0), 44.0, VOLT, 1.4)
	reactor.hanging_coil(Vector3(20.0, 46.0, -40.0), 42.0, BLUE, 1.4)
	mantle.lightning(Vector3(-6.4, 5.0, -8.0), Vector3(12.0, 4.0, -20.0), VOLT, 1.6, 0.18)
	mantle.lightning(Vector3(12.0, 4.0, -20.0), Vector3(20.0, 6.0, -40.0), VOLT, 1.6, 0.18)
	g.pop()
	route.deck(12, 0.0, NARROW)
	route.arc(48.0, -0.32, 4.0)
	route.gap(2.1)
	route.deck(8, 0.0, NARROW)


## Energiekammer: hängende Plattform mit Spule darunter und Spulen an den Ecken.
func _chamber(size: float, exit: int, kind: int) -> void:
	var yaw := route.yaw
	var center := route.platform(size, size - 1.0, exit, 0.0, false)
	var half := size * 0.5
	g.push(center, yaw)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -15.0), Vector2(1.6, -13.6), Vector2(1.2, -11.0), Vector2(3.6, -9.0), Vector2(3.6, -6.4), Vector2(half * 0.8, -1.8), Vector2(half * 0.9, -0.8)], 20, IRON * 0.7)
	for y: float in [-7.2, -8.4]:
		mantle.torus(Surface.GLOW, Vector3(0, y, 0), 3.7, 0.2, Color(VOLT, 1.0), 24)
	g.add_lamp(Vector3(0, -8.0, 6.0), VOLT, 170.0, 26.0)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.tube(Surface.STEEL, [Vector3(x * (half + 0.3), -0.4, z * (half + 0.3)), Vector3(x * (half - 2.0), 48.0, z * (half - 2.0))], 0.16, 6, DARK)
	var left := exit == 0
	mantle.tesla(Vector3(half - 3.0, 0, half - 3.4), 8.0, 1.0, VOLT if kind % 2 else BLUE)
	if left:
		mantle.tesla(Vector3(-half + 3.0, 0, -half + 3.4), 8.0, 1.0, BLUE if kind % 2 else VOLT)
		mantle.lightning(Vector3(half - 3.0, 8.4, half - 3.4), Vector3(-half + 3.0, 8.4, -half + 3.4), VOLT, 1.4, 0.13)
	else:
		mantle.tesla(Vector3(-half + 3.0, 0, half - 3.4), 8.0, 1.0, VOLT)
	kit.paint_ring(Vector3.ZERO, size * 0.27, 0.34, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(4.2, 4.2))
	kit.floor_cable([Vector3(half - 3.4, 0, half - 5.6), Vector3(half - 5.0, 0, 1.0), Vector3(half - 3.0, 0, -4.0)], 0.1)
	match kind:
		0:
			kit.console(Vector3(half - 2.2, 0, -3.6), -PI * 0.5, 2.8, VOLT)
			kit.crate_stack(Vector3(-half + 3.0, 0, half - 3.6), 0.2)
		1:
			kit.crate_stack(Vector3(-half + 3.0, 0, -2.0), 0.4)
			labs.power_tube(Vector3(-half - 6.0, 3.4, half + 12.0), Vector3(-half - 6.0, 3.4, -half - 16.0), 2.8, -18.0, VOLT)
		2:
			labs.transformer(Vector3(-half + 3.0, 0, half - 5.0), PI * 0.5, VOLT)
			kit.crate_stack(Vector3(half - 3.2, 0, -half + 5.0), 0.3)
		3:
			kit.console(Vector3(-half + 2.2, 0, 2.0), PI * 0.5, 2.8, VOLT)
			kit.crate_stack(Vector3(half - 3.2, 0, -4.0), 0.1)
		4:
			labs.transformer(Vector3(half - 3.0, 0, -4.0), -PI * 0.5, VOLT)
			labs.power_tube(Vector3(half + 7.0, 4.0, half + 10.0), Vector3(half + 7.0, 4.0, -half - 30.0), 3.2, -18.0, VOLT)
	kit.barrier(Vector3(-2.8, 0, -1.8), 0.3, 3.0)
	kit.barrier(Vector3(3.0, 0, 2.2), -0.3, 3.0)
	reactor.hanging_coil(Vector3(half + 10.0, 40.0, -half - 6.0), 36.0, VOLT if kind % 2 == 0 else BLUE, 1.5)
	g.pop()


## Entladungskammer mit vier Spulentürmen, siehe boss_47_volt_keeper.gd.
func _arena() -> void:
	var radius := 30.0
	var center := route.arena(radius)
	g.push(center, route.yaw)
	mantle.arena_floor(radius, BLUE, false, VOLT)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -30.0), Vector2(4.0, -27.0), Vector2(4.0, -18.0), Vector2(9.0, -14.0), Vector2(9.0, -9.0), Vector2(radius * 0.8, -3.8), Vector2(radius + 0.8, -1.1)], 44, IRON * 0.7)
	for y: float in [-10.4, -12.4]:
		mantle.torus(Surface.GLOW, Vector3(0, y, 0), 9.1, 0.32, Color(VOLT, 1.0), 40)
	crust.parapet(radius, 8.0, IRON * 0.6, VOLT)
	kit.paint_ring(Vector3.ZERO, radius * 0.56, 0.3, 0, TAU, Color(VOLT, 1.0))
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		mantle.tesla(LevelGeometry.polar(radius * 0.86, a), 7.0, 1.2, VOLT)
		g.tube(Surface.STEEL, [LevelGeometry.polar(radius + 1.0, a, -0.4), LevelGeometry.polar(radius - 4.0, a, 58.0)], 0.3, 8, DARK)
		reactor.hanging_coil(LevelGeometry.polar(radius + 10.0, a, 44.0), 34.0, BLUE if k % 2 else VOLT, 2.0)
	# Speicherring hinter der Arena
	g.push(LevelGeometry.polar(radius + 15.0, -PI * 0.5, 17.0))
	for k in 10:
		if k in [2, 7]:
			continue
		var a := TAU * (k + 0.5) / 10.0
		g.push(Vector3(cos(a), sin(a), 0) * 23.0, 0.0, 0.0, a - PI * 0.5)
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(12.6, 4.4, 4.0), 0.4, false, IRON * 0.7)
		kit.light_strip(Vector3(-3.6, -2.24, 0), Vector3(3.6, -2.24, 0), Vector3.DOWN, VOLT, 60.0, 0.7, 34.0)
		g.pop()
	mantle.emitter(Vector3(0, 0, -3.0), 7.0, VOLT)
	for k in 7:
		var a := TAU * k / 7.0 + 0.3
		mantle.lightning(Vector3(cos(a), sin(a), 0) * 5.0, Vector3(cos(a + 0.2), sin(a + 0.2), 0) * 21.0, VOLT, 2.4, 0.26)
	g.add_lamp(Vector3(0, 0, 9.0), VOLT, 520.0, 60.0)
	g.pop()
	g.add_lamp(Vector3(0, 24, 0), Color(0.86, 0.82, 1.0), 640.0, 60.0)
	g.pop()


## Glutwand und Lavasee: der warme Gegenpol zum violetten Licht.
func _furnace() -> void:
	var box := mantle.enclose(route, 46.0, 118.0, Surface.MAGMA, 0.0, 11.0, Color(0.86, 0.72, 0.70), -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base, HEAT, 340.0, 38.0)
	for k in range(4, route.path.points.size() - 4, 5):
		var spot := route.path.points[k]
		if spot.distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(spot + Vector3.UP * 20.0, Color(0.80, 0.76, 1.0), 280.0, 44.0)
	var index := [0]
	_scatter(box.grow(6.0), 16, 22.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		var kind: int = index[0] % 4
		if kind == 0:
			mantle.bastion(spot, yaw, Vector3(12, g.random.randf_range(54.0, 84.0), 10), VOLT, IRON * 0.7, 0.7)
		elif kind == 1:
			_far_chamber(Vector3(spot.x, g.random.randf_range(-8.0, 8.0), spot.z))
		elif kind == 2:
			mantle.floating_rock(Vector3(spot.x, g.random.randf_range(-12.0, 14.0), spot.z), Vector3(5, 9, 5), HEAT, Surface.MAGMA)
		else:
			var height := g.random.randf_range(50.0, 78.0)
			depths.mesa(spot + Vector3.UP * height, 7.0, height + 3.0, roundi(spot.x), ROCK, 1.1, Surface.MAGMA)
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 7.0, yaw, 4.4, height, HEAT))


## Ferne Energiekammer als Kulisse.
func _far_chamber(center: Vector3) -> void:
	g.push(center, g.random.randf() * TAU)
	g.box(Surface.PLATES, Vector3(0, -0.4, 0), Vector3(12, 0.8, 12), 0.1, false, IRON * 0.7)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, -11.0), Vector2(1.4, -9.6), Vector2(2.8, -6.0), Vector2(5.8, -0.8)], 14, IRON * 0.6)
	mantle.torus(Surface.GLOW, Vector3(0, -5.4, 0), 3.2, 0.2, Color(BLUE, 1.0), 18)
	mantle.tesla(Vector3.ZERO, 9.0, 1.3, VOLT, false)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.tube(Surface.STEEL, [Vector3(x * 5.8, 0, z * 5.8), Vector3(x * 4.6, 60.0, z * 4.6)], 0.14, 5, DARK)
	g.pop()

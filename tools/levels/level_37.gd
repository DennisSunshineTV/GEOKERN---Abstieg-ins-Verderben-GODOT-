extends LevelPlan
## Level 37 „Polarknoten“: Magnetfeldanlage mit riesigen Spulen und violetten Entladungen.
## Pendelnde Metallblöcke auf den Stegen, Rundgang um die Hauptspule, Feldgeneratoren,
## Hauptkorridor und eine runde Plattform zwischen den Polen.

const VIOLET := Color(0.66, 0.46, 0.98)
const COPPER := Color(1.15, 0.62, 0.34)
const ROCK := Color(0.45, 0.43, 0.48)
const STEEL := Color(0.62, 0.62, 0.68)
const OLD_RAIL := Color(0.62, 0.36, 0.20)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 37, Vector3(0, 0, 15), -38.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.PIER
	route.accent = TEAL
	route.rail = OLD_RAIL
	kit.rail = OLD_RAIL
	route.stone = ROCK
	route.wall = STEEL * 0.6
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.66
	baker.min_sky = 0.40
	baker.damp = 0.6
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.15, 0.14, 0.15, 0.34)
	baker.wet = 0.9

	_landing()
	route.deck(8)
	_control_station()
	route.checkpoint()
	_magnet_deck(28.0, 3)
	_scrap_deck()
	route.checkpoint()
	route.deck(6)
	var hub := route.arc(21.0, PI * 0.5, 6.0)
	_great_coil(hub, 6.4)
	route.deck(6)
	_generator_deck()
	route.checkpoint()
	route.stairs(2.85, 6.0)
	_magnet_deck(21.0, 2)
	route.support = LevelRoute.Support.NONE
	for k in 3:
		route.gap(2.1, [0.25, -0.2, 0.2][k])
		route.slab(4.6)
	route.gap(2.1)
	route.support = LevelRoute.Support.PIER
	_main_corridor()
	route.checkpoint()
	route.deck(6)
	hub = route.arc(21.0, -PI * 0.5, 6.0)
	_great_coil(hub, 6.4)
	route.deck(6)
	_exit_deck()
	route.checkpoint()
	route.tunnel(18, PackedVector2Array(), 4.0, VIOLET)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


## Spule mit Kupferwicklung und leuchtenden Lagen. Fußpunkt ist [param base].
func _winding(base: Vector3, radius: float, height: float, turns: int, color := TEAL) -> void:
	# Kleine Spulen kommen mit weniger Ecken aus, das spart viele tausend Dreiecke.
	var sides := clampi(roundi(radius * 4.6), 14, 26)
	g.push(base)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, radius * 0.72, radius * 0.72, height, 22, false, DARK * 0.7)
	for y: float in [0.0, height]:
		mantle.lathe(Surface.ARMOR, Vector3(0, y - 0.7, 0), [Vector2(0.01, 0), Vector2(radius * 1.24, 0), Vector2(radius * 1.24, 0.9), Vector2(radius * 1.04, 1.5), Vector2(0.01, 1.5)], 26, STEEL * 0.8)
	for k in turns:
		var y := 1.2 + (height - 2.4) * k / (turns - 1)
		var thick := (height - 2.4) / turns * 0.46
		if k % 4 == 3:
			mantle.torus(Surface.GLOW, Vector3(0, y, 0), radius * 0.86, thick * 0.7, Color(color, 1.0), sides)
			g.add_lamp(Vector3(0, y, radius * 1.6), color, 50.0, radius * 4.0)
			g.add_lamp(Vector3(0, y, -radius * 1.6), color, 50.0, radius * 4.0)
		else:
			mantle.torus(Surface.ARMOR, Vector3(0, y, 0), radius * 0.90, thick, COPPER, sides)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		works.beam(LevelGeometry.polar(radius * 1.12, a), LevelGeometry.polar(radius * 1.12, a, height), radius * 0.13, DARK, false, Surface.ARMOR)
	g.pop()


## Hauptspule in der Mitte eines Bogens, von Blitzen umspielt.
func _great_coil(center: Vector3, radius: float) -> void:
	var foot := route.base
	g.cylinder(Surface.CONCRETE, Vector3(center.x, foot, center.z), radius * 1.7, radius * 1.4, center.y - 5.0 - foot, 24, false, DARK * 0.7)
	_winding(Vector3(center.x, center.y - 5.0, center.z), radius, 17.0, 16)
	mantle.emitter(Vector3(center.x, center.y + 15.6, center.z), radius * 0.5, VIOLET)
	for k in 5:
		var a := TAU * k / 5.0 + 0.4
		var out := LevelGeometry.polar(radius * 1.9, a, center.y + 12.0 - (k % 3) * 5.0)
		mantle.lightning(Vector3(center.x, center.y + 15.0, center.z), Vector3(center.x, 0, center.z) + out, VIOLET, 1.5, 0.12)
	mantle.orbit_ring(center + Vector3.UP * 11.0, radius * 1.9, 0.16, 0.5, VIOLET, 18)
	g.add_lamp(center + Vector3.UP * 16.0, VIOLET, 380.0, 46.0)


## Breiter Steg, über den Metallblöcke pendeln.
func _magnet_deck(length: float, count: int) -> void:
	var from := route.position
	for k in count:
		route.magnet(length * (k + 0.5) / count + 0.6, 2.05, k * 0.37)
	route.deck(length, 0.0, 7.8)
	g.push(from, route.yaw)
	for k in count:
		var z := -length * (k + 0.5) / count - 0.6
		for x: float in [-1.0, 1.0]:
			g.box(Surface.ARMOR, Vector3(x * 5.2, 0.4, z), Vector3(1.6, 3.4, 2.6), 0.25, false, STEEL * 0.7)
			for j in 3:
				mantle.torus(Surface.ARMOR, Vector3(x * 5.2, 2.5 + j * 0.42, z), 0.62, 0.17, COPPER, 18)
			mantle.cap(Surface.GLOW, Vector3(x * 5.2, 3.6, z), 0.45, 0.4, Color(VIOLET, 1.0), 14)
			g.add_lamp(Vector3(x * 4.6, 3.2, z), VIOLET, 40.0, 12.0)
		kit.paint_line([Vector3(-3.4, 0, z + 1.3), Vector3(3.4, 0, z + 1.3)], 0.2, HAZARD)
		kit.paint_line([Vector3(-3.4, 0, z - 1.3), Vector3(3.4, 0, z - 1.3)], 0.2, HAZARD)
	g.pop()


func _landing() -> void:
	var center := route.platform(19, 17, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.15), PI, 8.0, 6.4, 0.0, VIOLET, STEEL * 0.8)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 13))
	kit.crate_stack(Vector3(6.2, 0, 6.6), 0.2)
	kit.console(Vector3(-6.8, 0, 2.0), PI * 0.5, 2.2, TEAL)
	for x: float in [-1.0, 1.0]:
		_winding(Vector3(x * 13.6, -8.0, -4.0), 2.6, 15.0, 13)
		kit.bollard(Vector3(x * 7.6, 0, -8.6), 1.9, TEAL)
	g.pop()


## Magnetische Kontrollstation.
func _control_station() -> void:
	var center := route.platform(22, 22, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.control_room(Vector3(-15.0, -0.6, 0.0), PI * 0.5, 16.0, 4.0, TEAL)
	g.box(Surface.ARMOR, Vector3(-19.0, -14.0, 0), Vector3(8, 27, 16), 0.4, false, DARK * 0.8)
	kit.console(Vector3(-8.6, 0, 4.0), PI * 0.5, 2.6, TEAL)
	kit.console(Vector3(-8.6, 0, -4.0), PI * 0.5, 2.6, VIOLET)
	_winding(Vector3(16.4, -6.0, -4.0), 3.0, 17.0, 14)
	kit.barrier(Vector3(3.8, 0, -3.6), 0.5, 3.0)
	kit.crate_stack(Vector3(8.8, 0, 8.6), 0.4)
	kit.paint_ring(Vector3.ZERO, 6.2, 0.3)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 13))
	g.pop()


## Fläche voller Metallteile, die das Feld hin und her zerrt.
func _scrap_deck() -> void:
	var back := route.position
	var yaw := route.yaw
	var center := route.platform(26, 24, 0, 0.0, false)
	for part: Array in [[-7.0, 8.6, 0.0], [7.0, 17.6, 0.5]]:
		var spot: Vector3 = back + route.right() * part[0] + route.forward() * part[1]
		route.path.magnets.append(Vector4(spot.x, spot.y, spot.z, yaw + PI * 0.5))
		route.path.magnet_motion.append(Vector2(3.4, part[2]))
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		_winding(Vector3(x * 17.6, -9.0, 0.0), 3.2, 20.0, 17)
		kit.bollard(Vector3(x * 11.0, 0, -12.0), 2.2, TEAL)
		_loose_metal(Vector3(x * 14.0, 6.0, 9.0), 5)
		_loose_metal(Vector3(x * 13.0, 9.0, -10.0), 5)
	kit.crate_stack(Vector3(-9.8, 0, -10.6), 0.3)
	kit.barrier(Vector3(-3.4, 0, -5.6), 0.3, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 8.0))
	kit.paint_ring(Vector3.ZERO, 7.8, 0.36, 0, TAU, HAZARD)
	g.pop()


## Metallfragmente, die im Feld schweben.
func _loose_metal(center: Vector3, count: int) -> void:
	for k in count:
		var spot := center + Vector3(g.random.randf_range(-3, 3), g.random.randf_range(-3, 3), g.random.randf_range(-4, 4))
		g.push(spot, g.random.randf() * TAU, g.random.randf_range(-0.8, 0.8), g.random.randf_range(-0.8, 0.8))
		match k % 3:
			0: g.box(Surface.ARMOR, Vector3.ZERO, Vector3(1.6, 1.1, 1.1), 0.1, false, STEEL * 0.8)
			1: g.box(Surface.RUST, Vector3.ZERO, Vector3(2.2, 0.16, 1.4), 0.03, false, Color(0.9, 0.8, 0.75))
			2: works.beam(Vector3(-1.4, 0, 0), Vector3(1.4, 0.2, 0), 0.32, STEEL * 0.7)
		g.pop()


## Drei Feldgeneratoren stehen im Dreieck um einen Leuchtkreis.
func _generator_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, yaw)
	for k in 3:
		var a := PI * 0.5 + TAU * (k + 0.5) / 3.0
		_winding(LevelGeometry.polar(19.6, a, -8.0), 3.4, 21.0, 17, VIOLET if k == 1 else TEAL)
		mantle.lightning(LevelGeometry.polar(18.0, a, 13.0), LevelGeometry.polar(3.0, a + 0.6, 15.0), VIOLET, 1.4, 0.12)
	mantle.orbit_ring(Vector3(0, 15.0, 0), 9.0, 0.0, 0.0, VIOLET, 20)
	g.add_lamp(Vector3(0, 13, 0), VIOLET, 260.0, 36.0)
	kit.paint_ring(Vector3.ZERO, 7.0, 0.4, 0, TAU, Color(0.45, 0.95, 0.95))
	works.grate(Vector3.ZERO, Vector2(5.0, 5.0))
	kit.crate_stack(Vector3(10.6, 0, 10.6), 0.2)
	kit.barrier(Vector3(-5.6, 0, 3.0), 0.8, 3.0)
	kit.barrier(Vector3(5.6, 0, -3.4), 0.8, 3.0)
	crust.cable_bundle([Vector3(-11.6, 0, 4.0), Vector3(-6.0, 0, 1.0), Vector3(0, 0, 3.0), Vector3(11.4, 0, -4.0)], [DARK * 0.3, Color(0.4, 0.2, 0.55)])
	g.pop()


## Hauptkorridor: Panzerbögen, zwischen denen die Entladungen überspringen.
func _main_corridor() -> void:
	var center := route.platform(32, 24, 0, 0.0, false)
	g.push(center, route.yaw)
	for k in 3:
		mantle.comb_arch(Vector3(0, 0, 11.0 - k * 11.0), 0.0, 11.4, VIOLET, STEEL * 0.8)
	for x: float in [-1.0, 1.0]:
		for z: float in [5.6, -5.6]:
			mantle.tesla(Vector3(x * 17.0, -6.0, z), 14.0, 1.4, VIOLET, false)
		kit.barrier(Vector3(x * 5.4, 0, x * 4.0), x * 0.6, 3.0)
		_loose_metal(Vector3(x * 21.0, 8.0, 0.0), 6)
	mantle.lightning(Vector3(-17.0, 8.4, 5.6), Vector3(17.0, 8.4, -5.6), VIOLET, 1.8, 0.14)
	kit.crate_stack(Vector3(-9.6, 0, -13.4), 0.2)
	works.grate(Vector3(0, 0, 6.0), Vector2(4.0, 9.0))
	works.grate(Vector3(0, 0, -7.0), Vector2(4.0, 9.0))
	kit.paint_ring(Vector3.ZERO, 7.4, 0.36, 0, TAU, HAZARD)
	g.pop()


func _exit_deck() -> void:
	var center := route.platform(24, 23, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.round_gate(Vector3(0, 0, -12.2), 0.0, 4.6, TEAL, VIOLET, STEEL * 0.8)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 18.6, -18, -9), -x * 0.4, Vector3(15, 36, 9), VIOLET, DARK * 1.2)
		kit.console(Vector3(x * 7.4, 0, -8.8), 0.0, 2.4, TEAL)
		_winding(Vector3(x * 15.0, -6.0, 6.0), 2.4, 14.0, 12)
		kit.barrier(Vector3(x * 4.8, 0, 1.0), -x * 0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.3)
	g.pop()


## Runde Plattform auf einem Pfeiler, ringsum die Pole der Anlage.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, TEAL, false, VIOLET)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(9, -34), Vector2(8, -18), Vector2(12, -8), Vector2(30, -3.4), Vector2(33.4, -0.4), Vector2(33.4, 1.1)], 44, STEEL * 0.6)
	crust.parapet(32.4, 9.0, STEEL * 0.5, TEAL)
	for k in 4:
		var a := PI * 0.5 + TAU * (k + 0.5) / 4.0
		kit.paint_ring(LevelGeometry.polar(32.0 * 0.66, a), 2.2, 0.3, 0, TAU, Color(1.0, 0.7, 0.35))
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		g.cylinder(Surface.CONCRETE, LevelGeometry.polar(45.0, a, route.base - center.y), 6.4, 5.4, center.y - 5.0 - route.base, 18, false, DARK * 0.7)
		_winding(LevelGeometry.polar(45.0, a, -5.0), 4.4, 20.0, 16, VIOLET if k % 2 else TEAL)
		mantle.lightning(LevelGeometry.polar(43.0, a, 15.0), LevelGeometry.polar(43.0, a + TAU / 8.0, 15.6), VIOLET, 2.0, 0.16)
		g.add_lamp(LevelGeometry.polar(38.0, a, 12.0), VIOLET if k % 2 else TEAL, 240.0, 34.0)
	mantle.orbit_ring(Vector3(0, 21.0, 0), 27.0, 0.0, 0.0, VIOLET, 28)
	mantle.orbit_ring(Vector3(0, 26.0, 0), 19.0, 0.12, 0.6, TEAL, 24)
	for k in 6:
		_loose_metal(LevelGeometry.polar(38.0, TAU * (k + 0.3) / 6.0, 9.0), 4)
	g.add_lamp(Vector3(0, 23, 0), Color(0.84, 0.76, 1.0), 520.0, 60.0)
	mantle.arena_props(32.0, 5, TEAL)
	g.pop()


func _cavern() -> void:
	var box := mantle.enclose(route, 30.0, 88.0, Surface.ROCK, 0.0, 8.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.4 * sin(x * 0.08) + 2.4 * cos(z * 0.07), 8.0, ROCK * 0.6)
	var index := [0]
	_scatter(box.grow(10.0), 9, 22.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 2 == 0:
			_winding(spot, 5.0, 46.0, 17, VIOLET if index[0] % 4 == 0 else TEAL)
			g.add_lamp(spot + Vector3.UP * 48.0, VIOLET, 300.0, 50.0)
		else:
			mantle.bastion(spot, yaw, Vector3(14, 50, 11), VIOLET, DARK * 1.2)
			g.add_lamp(spot + Vector3.UP * 40.0, Color(0.80, 0.72, 1.0), 300.0, 50.0))

extends LevelPlan
## Level 28 „Seismisches Feld“: riesiger Hohlraum über Magmaseen. Messplattformen an
## Türmen, Hängebrücken mit losen Platten, Parabolschüsseln, bewegter Boden in der Arena.

const STONE := Color(0.74, 0.67, 0.64)
const RUST := LevelIndustry.RUST


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 28, Vector3(0, 0, 14), -38.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = STONE
	route.stone_surface = Surface.MAGMA
	route.wall = DARK * 1.9
	route.rail = DARK * 1.6
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.3
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.15, 0.125, 0.11, 0.4)
	baker.wet = 0.55

	_station()
	_hanging_bridge(46.0, 0)
	_measure_platform(16.0, 0)
	route.checkpoint()
	_hanging_bridge(34.0, 3)
	_measure_platform(16.0, -1)
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.arc(19.0, PI * 0.5, 6.0)
	_sensor_field()
	route.checkpoint()
	_hanging_bridge(30.0, 2)
	_measure_platform(16.0, 1)
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	for k in 3:
		route.gap(2.05, [0.35, -0.2, 0.3][k])
		route.slab(4.4, 0.0, 20.0)
	route.gap(2.05)
	_central_platform()
	route.support = LevelRoute.Support.ROCK
	route.tunnel(14, PackedVector2Array(), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_void()
	_finish(baker)


## Messstation am Felshang (Vorlagenbild).
func _station() -> void:
	route.platform(20, 20, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.control_room(Vector3(-14.5, 0, 8.0), PI * 0.5, 14.0, 3.4, AMBER)
	mantle.control_room(Vector3(-15.5, 0, 8.0), PI * 0.5, 12.0, 8.6, AMBER)
	for part: Array in [[Vector3(-20, -4, 16), Vector3(16, 34, 26)], [Vector3(15, 2, 14), Vector3(11, 24, 18)], [Vector3(0, 6, 25), Vector3(34, 26, 10)], [Vector3(0, 17, 14), Vector3(34, 9, 22)]]:
		kit.boulder(part[0], part[1] * 1.2, STONE, 3)
	_dish_tower(Vector3(-13.0, -2.0, -4.0), 12.0, 4.6, 0.4)
	_sensor(Vector3(7.4, 0, 4.0))
	kit.crate_stack(Vector3(7.6, 0, 15.0), 1.4)
	kit.console(Vector3(-7.6, 0, 3.0), PI * 0.5, 2.4, AMBER)
	g.pop()


## Stahlturm mit Parabolschüssel.
func _dish_tower(foot: Vector3, height: float, radius: float, yaw := 0.0) -> void:
	g.push(foot)
	works.trestle(Vector3(0, height, 0), height + 14.0, Vector2(3.4, 3.4))
	g.box(Surface.ARMOR, Vector3(0, height * 0.55, 0), Vector3(3.0, height * 0.7, 3.0), 0.3, false, DARK * 1.4)
	for x: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(x * 1.54, height * 0.3, 0), Vector3(x * 1.54, height * 0.8, 0), Vector3(x, 0, 0), AMBER, 22.0, 0.7, 16.0)
	g.pop()
	station.dish(foot + Vector3.UP * (height + 0.2), yaw, radius)


## Erdbebenmesser auf Dreibein.
func _sensor(at: Vector3) -> void:
	g.push(at)
	for k in 3:
		var a := TAU * k / 3.0
		works.beam(Vector3(0, 1.7, 0), LevelGeometry.polar(1.0, a), 0.12, DARK)
	g.cylinder(Surface.ARMOR, Vector3(0, 1.4, 0), 0.4, 0.34, 0.9, 12, true, DARK * 1.4)
	mantle.torus(Surface.GLOW, Vector3(0, 2.0, 0), 0.42, 0.07, Color(AMBER, 1.0), 16)
	mantle.torus(Surface.GLOW, Vector3(0, 2.5, 0), 0.3, 0.06, Color(AMBER, 1.0), 16)
	g.cylinder(Surface.STEEL, Vector3(0, 2.3, 0), 0.26, 0.2, 0.7, 10, false, DARK)
	g.add_lamp(Vector3(0, 2.4, 0), AMBER, 30.0, 10.0)
	g.pop()


## Hängebrücke. [param loose] Platten in der Mitte halten nicht mehr.
func _hanging_bridge(length: float, loose: int) -> void:
	route.support = LevelRoute.Support.NONE
	var from := route.position
	var drop := -2.4
	var gaps := loose * (CrumblingPlate.SIZE + 1.7) + (1.7 if loose else 0.0)
	var piece := (length - gaps) * 0.5
	route.deck(piece, drop, 4.0)
	for k in loose:
		route.gap(1.7)
		route.crumble(CrumblingPlate.Kind.METAL)
	if loose:
		route.gap(1.7)
	route.deck(piece, -drop, 4.0)
	g.push(from, route.yaw)
	for x: float in [-1.0, 1.0]:
		for z: float in [1.2, -length - 1.2]:
			g.box(Surface.ARMOR, Vector3(x * 3.0, 2.0, z), Vector3(1.0, 7.0, 1.0), 0.12, true, RUST * 0.7)
			kit.light_strip(Vector3(x * 3.0, 3.6, z + 0.52), Vector3(x * 3.0, 5.0, z + 0.52), Vector3.BACK, AMBER, 14.0, 0.3, 14.0)
		mantle.suspension(Vector3(x * 2.5, 5.3, 1.2), Vector3(x * 2.5, 5.3, -length - 1.2), 4.6, -0.8, 0.1, 2.6)
	g.pop()


## Schwebend wirkende Messplattform mit Leuchtring, an einem Mast aufgehängt.
func _measure_platform(size: float, exit: int) -> void:
	route.support = LevelRoute.Support.NONE
	var center := route.platform(size, size, exit)
	g.push(center)
	mantle.lathe(Surface.ARMOR, Vector3(0, -0.8, 0), [Vector2(0.4, -7.0), Vector2(1.6, -5.6), Vector2(2.6, -2.4), Vector2(size * 0.44, -0.6), Vector2(size * 0.44, 0.0)], 20, DARK * 1.5)
	mantle.torus(Surface.GLOW, Vector3(0, -2.6, 0), 3.3, 0.16, Color(AMBER, 1.0), 26)
	g.add_lamp(Vector3(0, -3.6, 0), AMBER, 60.0, 16.0)
	mantle.torus(Surface.ARMOR, Vector3(0, 13.0, 0), size * 0.42, 0.34, DARK * 1.5, 30)
	mantle.torus(Surface.GLOW, Vector3(0, 12.6, 0), size * 0.42, 0.1, Color(AMBER, 1.0), 30)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var corner := Vector3(signf(cos(a)), 0, signf(sin(a))) * (size * 0.5 + 0.2)
		g.tube(Surface.STEEL, [corner + Vector3.DOWN * 0.4, LevelGeometry.polar(size * 0.42, a, 13.0), LevelGeometry.polar(1.0, a, 40.0)], 0.09, 6, DARK * 0.7)
		g.add_lamp(LevelGeometry.polar(size * 0.36, a, 11.6), AMBER, 40.0, 16.0)
	g.pop()


## Drei Messgeräte auf einem Felsrücken.
func _sensor_field() -> void:
	route.support = LevelRoute.Support.ROCK
	var center := route.plateau(12.5)
	g.push(center, route.yaw)
	for k in 5:
		var a := 0.5 + TAU * k / 5.0
		_sensor(LevelGeometry.polar(10.2, a))
	_dish_tower(Vector3(-15.0, -4.0, -6.0), 13.0, 5.0, 0.7)
	_dish_tower(Vector3(15.5, -5.0, 3.0), 10.0, 3.8, -0.9)
	kit.crate_stack(Vector3(-7.0, 0, 6.4), 0.6)
	g.pop()


## Zentrale Plattform rund um den großen Mast.
func _central_platform() -> void:
	route.support = LevelRoute.Support.PIER
	var center := route.platform(24, 26, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		mantle.control_room(Vector3(x * 15.4, 0, 1.0), -x * PI * 0.5, 14.0, 3.6, AMBER)
		_dish_tower(Vector3(x * 16.5, -3.0, -11.0), 13.0, 4.4, x * -0.5)
		_sensor(Vector3(x * 10.6, 0, 9.4))
		kit.barrier(Vector3(x * 6.0, 0, 5.0), 0.3 * x)
	kit.paint_ring(Vector3.ZERO, 8.0, 0.3, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(6, 6))
	g.pop()


## Bebenfeld: feste Mitte, sechs bewegliche Segmente (siehe [SinkingFloor]), fester Rand.
func _arena() -> void:
	var center := route.arena(SinkingFloor.OUTER)
	g.push(center, route.yaw)
	var rim := SinkingFloor.OUTER
	g.ring(Surface.PLATES, 0.0, SinkingFloor.INNER - 0.06, -1.6, 0.0, 0, TAU, 40, true)
	kit.paint_ring(Vector3.ZERO, SinkingFloor.INNER - 0.7, 0.5, 0, TAU, HAZARD)
	g.ring(Surface.PLATES, rim + 0.05, rim + 2.4, -1.6, 0.0, 0, TAU, 64, true)
	# Unter den Segmenten steht die Glut
	g.ring(Surface.STEEL, SinkingFloor.INNER - 0.2, rim + 0.2, -3.6, -3.1, 0, TAU, 56, true, DARK)
	for k in 48:
		var a := TAU * k / 48.0
		var b := TAU * (k + 1) / 48.0
		g.quad(Surface.ENERGY, LevelGeometry.polar(SinkingFloor.INNER, b, -3.05), LevelGeometry.polar(rim, b, -3.05), LevelGeometry.polar(rim, a, -3.05), LevelGeometry.polar(SinkingFloor.INNER, a, -3.05), Color(LAVA * 0.9, 1.0), 9.0)
		if k % 6 == 0:
			g.add_lamp(LevelGeometry.polar(21.0, a, 1.5), LAVA, 34.0, 13.0)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.4, 0), [Vector2(3, -30), Vector2(9, -14), Vector2(29, -3), Vector2(34.4, -0.4), Vector2(34.4, 1.4)], 44, DARK * 1.4)
	crust.parapet(rim + 2.1, 9.0, DARK * 1.6, AMBER, 1.5)
	for k in 5:
		var a := PI * 0.5 + TAU * (k + 1.0) / 6.0
		var spot := LevelGeometry.polar(rim + 7.5, a, -8.0)
		_dish_tower(spot, 20.0, 5.0, atan2(-cos(a), -sin(a)))
		kit.light_strip(LevelGeometry.polar(rim + 1.0, a + 0.2, 0.03), LevelGeometry.polar(rim + 1.0, a + 0.3, 0.03), Vector3.UP, AMBER, 9.0, 0.3, 12.0)
	# Der große Mast hängt über der Mitte
	mantle.torus(Surface.ARMOR, Vector3(0, 21.0, 0), 13.0, 0.7, DARK * 1.5, 44)
	mantle.torus(Surface.GLOW, Vector3(0, 20.2, 0), 13.0, 0.2, Color(AMBER, 1.0), 44)
	mantle.lathe(Surface.ARMOR, Vector3(0, 24.0, 0), [Vector2(0.01, -5.0), Vector2(1.4, -4.0), Vector2(3.4, 0), Vector2(3.4, 6.0), Vector2(1.8, 8.0), Vector2(1.8, 30.0)], 20, DARK * 1.4)
	for k in 6:
		works.beam(LevelGeometry.polar(3.2, TAU * k / 6.0, 27.0), LevelGeometry.polar(13.0, TAU * k / 6.0, 21.2), 0.4, DARK * 1.4)
	g.add_lamp(Vector3(0, 18, 0), Color(1.0, 0.72, 0.46), 420.0, 50.0)
	g.pop()


func _void() -> void:
	var box := mantle.enclose(route, 40.0, 84.0, Surface.MAGMA, 0.0, 12.0, STONE, -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base, LAVA, 230.0, 34.0)
	mantle.lava_land(area, route.base, 0.45, 11.0, Surface.MAGMA, 28)
	var index := [0]
	_scatter(box.grow(20.0), 13, 19.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 4 == 0:
			_dish_tower(spot + Vector3.UP * 10.0, 26.0, 5.5, yaw)
		else:
			var height := g.random.randf_range(26.0, 60.0)
			depths.mesa(spot + Vector3.UP * height, g.random.randf_range(6.5, 11.0), height + 4.0, roundi(spot.x), STONE, 1.15, Surface.MAGMA)
			if index[0] % 2 == 0:
				mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 9.5, yaw, 6.0, height))

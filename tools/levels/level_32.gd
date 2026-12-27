extends LevelPlan
## Level 32 „Schwerkraftbruch“: Gravitationsreaktor im blauen Dunst. Stege um den Reaktor,
## schwebende Plattformen zwischen Energiesäulen und Felsen, Ringarena.

const BLUE := LevelMantle.PLASMA


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 14, Vector3(0, 0, 14), -44.0)
	route.stone = Color(0.75, 0.8, 0.95)
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.7
	baker.min_sky = 0.45
	baker.damp = 0.6
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.15, 0.15, 0.155, 0.36)

	_threshold()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.deck(24)
	_reactor()
	route.deck(20)
	route.support = LevelRoute.Support.FLOAT
	route.accent = BLUE
	route.platform(16, 16, -1)
	route.checkpoint()
	var from := route.position
	for k in 6:
		route.gap(2.15, [0.4, 0.5, -0.4, 0.6, 0.4, -0.5][k])
		route.slab([5.0, 4.0, 4.4, 4.0, 5.0, 4.4][k])
	route.gap(2.1)
	route.platform(14, 14, 0)
	_columns(from, route.position)
	route.checkpoint()
	route.broken_deck(28, 2, 2.0)
	route.support = LevelRoute.Support.ROCK
	_gatehouse()
	route.support = LevelRoute.Support.FLOAT
	route.checkpoint()
	for k in 4:
		route.gap(2.2, 0.0)
		if k % 2 == 0:
			route.rock(2.8)
		else:
			route.slab(4.4)
	route.gap(2.1)
	route.platform(14, 14, 0)
	route.support = LevelRoute.Support.NONE
	route.deck(18, 0.0, 5.0)
	route.checkpoint(-3.0)
	_arena()
	_void()
	_finish(baker)


## Panzerportal links, davor der Balkon über dem Reaktor (Bild 1).
func _threshold() -> void:
	route.support = LevelRoute.Support.ROCK
	route.platform(20, 22, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 20.4), PI, 9.0, 8.0, 1.0, AMBER)
	g.push(Vector3(0, 0, 20.4), PI)
	works.tunnel(LevelIndustry.chamfer(9, 8, 2.2), 22, 5.4, 0.45, LIGHT, AMBER, Surface.ARMOR)
	g.box(Surface.PLATES, Vector3(0, -0.5, -11), Vector3(10, 1, 22.4), 0.0, true)
	g.box(Surface.ARMOR, Vector3(0, 4, -22), Vector3(11, 9, 0.8), 0.1, true, DARK)
	g.pop()
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 12.0, 9, 22.4), Vector3(12, 22, 4), 0.4, true, DARK * 1.3)
		kit.light_strip(Vector3(x * 8.2, 11, 20.36), Vector3(x * 8.2, 17, 20.36), Vector3.FORWARD, TEAL, 14.0, 0.4, 20.0)
	kit.crate_stack(Vector3(-8.0, 0, 16), 0.2)
	kit.crate_stack(Vector3(-8.2, 0, 11), 1.5, false)
	kit.bollard(Vector3(9.4, 0, 2.4))
	kit.bollard(Vector3(-9.4, 0, 2.4))
	works.grate(Vector3(2.0, 0, 11), Vector2(4, 12))
	kit.paint_line([Vector3(-3.0, 0, 19), Vector3(-3.0, 0, 1)], 0.4, HAZARD)
	g.pop()


## Ringsteg um den Reaktor mit schwebenden Riesenringen.
func _reactor() -> void:
	var center := route.ring(6.4, 10.4, -PI * 0.5)
	mantle.lift_column(center, 6.42, route.base, center.y + 48.0, BLUE, 12, 9.0)
	mantle.orbit_ring(center + Vector3.UP * 13.0, 21.0, 0.16, 0.4, BLUE, 22)
	mantle.orbit_ring(center + Vector3.UP * 20.0, 31.0, -0.12, 1.2, AMBER, 30)
	mantle.orbit_ring(center + Vector3.DOWN * 16.0, 18.0, 0.1, 0.0, BLUE, 20)
	for k in 9:
		var a := TAU * k / 9.0
		mantle.lightning(center + LevelGeometry.polar(7.0, a, 12.0 + k), center + LevelGeometry.polar(20.0, a + 0.4, 13.0 + 3.0 * sin(a)), BLUE, 1.6, 0.16)
	for k in 3:
		var a := 2.2 + k * 0.75
		mantle.outpost(center + LevelGeometry.polar(42.0, a, -3.0 + k * 4.0), 7.0, 12.0, route.base, false, AMBER if k % 2 else TEAL)


## Energiesäulen zwischen Strahlern beiderseits der Schwebeplatten (Bild 2).
func _columns(from: Vector3, to: Vector3) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP)
	for k in 4:
		var spot := from.lerp(to, (k + 0.4) / 4.0) + side * (13.0 if k % 2 == 0 else -14.0)
		mantle.emitter(spot + Vector3.DOWN * 9.0, 3.4, BLUE)
		mantle.emitter(spot + Vector3.UP * 17.0, 3.4, BLUE, true)
		mantle.energy_column(spot + Vector3.DOWN * 8.6, 1.7, 25.4, BLUE, 220.0)
		mantle.lightning(spot + Vector3.DOWN * 8.0, spot + Vector3.UP * 16.0, BLUE, 1.0, 0.16)
		mantle.buttress(spot + Vector3.DOWN * 44.0, spot + Vector3.DOWN * 10.4, Vector2(6, 6), Vector2(4, 4), k * 0.7, DARK * 1.3, false)


## Torhaus am Fels.
func _gatehouse() -> void:
	route.platform(18, 14, 0, 0.0, false)
	g.push(route.position, route.yaw)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 12.0, -10, -7), 0.0, Vector3(11, 36, 13), AMBER, LIGHT)
		kit.light_strip(Vector3(x * 6.2, 11, 0.9), Vector3(x * 6.2, 15, 0.9), Vector3.BACK, TEAL, 14.0, 0.5, 20.0)
		kit.bollard(Vector3(x * 7.8, 0, 12))
	g.box(Surface.ARMOR, Vector3(0, 14.0, -7), Vector3(15, 9, 14), 0.8, false, DARK * 1.4)
	mantle.gate(Vector3(0, 0, 0.8), 0.0, 9.0, 7.6, 1.0, AMBER)
	g.pop()
	route.tunnel(18, PackedVector2Array(), 3.0, AMBER)
	route.platform(16, 14, -1)


func _void() -> void:
	var box := mantle.enclose(route, 44.0, 96.0, Surface.ROCK, 0.25, 9.0, Color(0.62, 0.68, 0.9), -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	mantle.lava(area, route.base, Color(0.16, 0.34, 0.95), 170.0, 36.0)
	var wide := box.grow(24.0)
	_scatter(wide, 34, 9.0, 8.0, func(spot: Vector3, _yaw: float) -> void:
		var size := g.random.randf_range(1.6, 7.0)
		mantle.floating_rock(spot + Vector3.UP * g.random.randf_range(30.0, 68.0), Vector3(size, size * 1.3, size * 0.9), BLUE))
	_scatter(wide, 5, 22.0, 30.0, func(spot: Vector3, yaw: float) -> void:
		mantle.obelisk(spot, yaw, 78.0, 6.0, BLUE, false))


## Ringarena mit Leuchtpylonen und kreisenden Ringen (Bild 3).
func _arena() -> void:
	var center := route.arena(35.0)
	g.push(center, route.yaw)
	mantle.arena_floor(35.0, AMBER, false, BLUE)
	mantle.arena_props(35.0, 6, BLUE)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(6, -26), Vector2(20, -10), Vector2(36.2, -1.2), Vector2(36.2, 1.2)], 40, DARK * 1.3)
	for r: float in [6.0, 12.5, 24.5]:
		for k in 40:
			var a := TAU * k / 40.0
			var b := TAU * (k + 0.9) / 40.0
			var up := Vector3.UP * 0.02
			if k % 10 != 9:
				g.quad(Surface.GLOW, LevelGeometry.polar(r, b) + up, LevelGeometry.polar(r + 0.3, b) + up, LevelGeometry.polar(r + 0.3, a) + up, LevelGeometry.polar(r, a) + up, Color(BLUE if r != 12.5 else AMBER, 1.0), 9.0)
		for k in 6:
			g.add_lamp(LevelGeometry.polar(r, TAU * k / 6.0, 1.0), BLUE if r != 12.5 else AMBER, 16.0, 9.0)
	for k in 40:
		var a := PI * 0.5 + 0.08 + (TAU - 0.16) * k / 40.0
		var b := PI * 0.5 + 0.08 + (TAU - 0.16) * (k + 1) / 40.0
		kit.railing([LevelGeometry.polar(35.4, a), LevelGeometry.polar(35.4, b)], DARK * 1.7)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		_ring_pylon(LevelGeometry.polar(31.5, a), 17.0)
	mantle.orbit_ring(Vector3(0, 21.0, 0), 34.0, 0.08, 0.0, BLUE, 32)
	mantle.orbit_ring(Vector3(0, 30.0, 0), 25.0, -0.14, 0.7, AMBER, 26)
	for k in 6:
		var a := TAU * k / 6.0
		mantle.lightning(LevelGeometry.polar(31.5, a + 0.39, 17.0), LevelGeometry.polar(33.0, a + 0.95, 21.0), BLUE, 1.6, 0.16)
	g.add_lamp(Vector3(0, 18, 0), Color(0.6, 0.72, 1.0), 460.0, 54.0)
	mantle.energy_column(Vector3(0, 36, 0), 2.0, 40.0, BLUE)
	g.pop()


func _ring_pylon(position: Vector3, height: float) -> void:
	g.push(position)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(3.0, 0), Vector2(2.6, 2.6), Vector2(1.7, 3.4), Vector2(1.7, height - 4.0), Vector2(2.3, height - 3.0), Vector2(2.3, height), Vector2(0.01, height + 0.8)], 20, LIGHT)
	for k in 6:
		var a := TAU * k / 6.0
		works.beam(LevelGeometry.polar(1.75, a, 3.0), LevelGeometry.polar(1.75, a, height - 3.6), 0.4, DARK, false, Surface.ARMOR)
	for y: float in [height - 1.6, height * 0.45]:
		mantle.torus(Surface.GLOW, Vector3(0, y, 0), 2.45, 0.24, Color(BLUE, 1.0), 26)
	for k in 3:
		g.add_lamp(LevelGeometry.polar(4.0, TAU * k / 3.0, height * 0.75), BLUE, 70.0, 20.0)
		g.add_lamp(LevelGeometry.polar(4.0, TAU * k / 3.0, 3.0), AMBER, 14.0, 10.0)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(4.4, height, 4.4))
	g.pop()

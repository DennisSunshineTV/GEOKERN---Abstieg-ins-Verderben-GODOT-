extends LevelPlan
## Level 34 „Letzter Aufzug“: goldener Aufzugsschacht zum Kern. Der Weg umrundet die Säule
## zweimal auf verschiedenen Höhen und führt über die Felswand zur Verladehalle.

const FIRE := LevelMantle.GOLD
const INNER := 9.0
const OUTER := 15.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 16, Vector3(0, 0, 16), -52.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = Color(0.85, 0.78, 0.72)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.75
	baker.min_sky = 0.42
	baker.damp = 0.55
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.14, 0.12, 0.10, 0.40)

	_forecourt()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	route.deck(20, 1.0, 8.0)
	var shaft := route.ring(INNER, OUTER, -PI * 0.5, 1.0)
	_shaft(shaft)
	route.deck(14)
	route.support = LevelRoute.Support.ROCK
	route.platform(14, 14, -1)
	route.checkpoint()
	_rock_gate(1.0)
	route.stairs(-3.8)
	route.support = LevelRoute.Support.TRESTLE
	route.broken_deck(24, 2)
	route.support = LevelRoute.Support.ROCK
	route.platform(14, 14, -1)
	route.checkpoint()
	_rock_gate(1.0)
	route.stairs(-3.8)
	# Zurück bis vor die Säule, dann darauf zu
	var back := (route.position - shaft).dot(-route.forward()) - 14.0 + 3.2
	route.support = LevelRoute.Support.TRESTLE
	route.broken_deck(back, 1)
	route.support = LevelRoute.Support.ROCK
	route.platform(14, 14, -1)
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	var ahead := (shaft - route.position).dot(route.forward()) - OUTER + 0.1
	for k in 2:
		route.gap(2.1)
		route.slab(4.4, 0.0, 20.0)
	route.gap(2.1)
	route.deck(ahead - 2.0 * 6.5 - 2.1)
	var lower := route.ring(INNER, OUTER, -PI * 0.5, 1.0)
	mantle.torus(Surface.ARMOR, lower + Vector3.DOWN * 1.8, OUTER - 0.6, 1.3, LIGHT, 40)
	route.deck(20)
	route.support = LevelRoute.Support.ROCK
	route.platform(18, 18, 1)
	route.checkpoint()
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, AMBER)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 13.0, -14, -4), 0.0, Vector3(11, 32, 8), AMBER, DARK * 1.3)
	g.pop()
	var last := route.path.points.size()
	route.tunnel(26, PackedVector2Array(), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_walls(last, shaft)
	_finish(baker)


## Vorplatz mit den schrägen Riesenpfeilern (Bild 1).
func _forecourt() -> void:
	route.platform(24, 30, 0, 0.0, false)
	g.push(route.position, route.yaw)
	for x: float in [-1.0, 1.0]:
		kit.crate_stack(Vector3(x * 11.8, 0, 17), x * 0.3)
		kit.crate(Vector3(x * 11.6, 0, 11), x * 0.7)
		mantle.lantern(Vector3(x * 12.6, 0, 6.0), 4.6)
		mantle.lantern(Vector3(x * 6.4, 0, 1.4), 2.6)
		works.grate(Vector3(x * 3.4, 0, 12), Vector2(5, 14))
		for k in 4:
			var p := Vector3(x * 7.6, 0.03, 22.0 - k * 5.2)
			kit.light_strip(p, p + Vector3(0, 0, -2.4), Vector3.UP, FIRE, 7.0, 0.36, 10.0)
		mantle.buttress(Vector3(x * 21.0, -30, -2), Vector3(x * 13.0, 44, -22), Vector2(8, 10), Vector2(5, 7), 0.0, LIGHT)
		for k in 4:
			var a := Vector3(x * 21.0, -30, -2).lerp(Vector3(x * 13.0, 44, -22), 0.44 + k * 0.12) + Vector3(0, 0, 4.7)
			kit.light_strip(a, a + Vector3(-x * 0.65, 6.0, -1.62), Vector3(0, 0.26, 1), FIRE, 14.0, 1.3, 22.0)
	kit.boulder(Vector3(-20, -6, 16), Vector3(16, 34, 22), route.stone, 3)
	kit.boulder(Vector3(20, -6, 18), Vector3(16, 30, 22), route.stone, 3)
	mantle.gate(Vector3(0, 0, 24.4), PI, 9.0, 8.0, 0.0, AMBER)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 11.0, 7, 25.4), Vector3(10, 16, 3), 0.3, true, DARK * 1.2)
	g.pop()


## Die Säule mit dem großen Leuchtring.
func _shaft(center: Vector3) -> void:
	mantle.lift_column(center, INNER + 0.02, route.base, center.y + 60.0, FIRE, 15, 12.0)
	mantle.torus(Surface.ARMOR, center + Vector3.DOWN * 1.8, OUTER - 0.6, 1.3, LIGHT, 40)
	for y: float in [15.0, 34.0]:
		mantle.orbit_ring(center + Vector3.UP * y, 19.0, 0.0, 0.0, FIRE, 24)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		works.beam(center + LevelGeometry.polar(30.0, a, -50.0), center + LevelGeometry.polar(22.0, a, 60.0), 2.2, DARK * 1.2, false, Surface.ARMOR)
		for m in 4:
			works.beam(center + LevelGeometry.polar(27.0, a, -34.0 + m * 24.0), center + LevelGeometry.polar(27.0, a + TAU / 6.0, -34.0 + m * 24.0), 0.8, DARK)
		works.light_shaft(center + LevelGeometry.polar(17.0, a, -50.0), 110.0, 9.0, Color(FIRE * 0.30, 1.0), Color(FIRE * 0.07, 1.0))


## Seitentor in der Felswand, reine Kulisse.
func _rock_gate(side: float) -> void:
	var spot := route.position - route.forward() * 7.0 + route.right() * side * 17.0
	depths.mesa(spot + route.right() * side * 7.0 + Vector3.UP * 14.0, 11.0, 66.0, roundi(spot.x + spot.z), route.stone, 1.1, Surface.MAGMA)
	g.push(spot - route.right() * side * 4.5, route.yaw - side * PI * 0.5)
	mantle.gate(Vector3.ZERO, 0.0, 6.0, 5.4, 0.0, FIRE, LIGHT, FIRE)
	works.platform(Vector3(0, 0, 3.0), Vector2(9, 5), 0.7)
	g.pop()


func _walls(last: int, shaft: Vector3) -> void:
	var box := mantle.enclose(route, 34.0, 112.0, Surface.MAGMA, 0.2, 9.0, Color(0.85, 0.78, 0.72), last)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	mantle.lava(area, route.base, FIRE, 260.0, 34.0)
	for k in 4:
		g.add_lamp(Vector3(shaft.x, route.base + 10.0 + k * 9.0, shaft.z) + LevelGeometry.polar(20.0, k * 1.6), FIRE, 300.0, 46.0)
	_scatter(box.grow(20.0), 5, 15.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(40.0, 70.0)
		depths.mesa(spot + Vector3.UP * height, 7.0, height + 3.0, roundi(spot.x), route.stone, 1.0, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 6.9, yaw, 4.0, height, FIRE))


## Verladehalle, hinter deren Mauer der Schacht glüht (Bild 3).
func _arena() -> void:
	var center := route.arena(36.0)
	g.push(center, route.yaw)
	mantle.arena_floor(36.0, FIRE, true)
	mantle.rampart(36.4, 9.0, 11.0, LIGHT, FIRE, FIRE, 0)
	mantle.arena_props(36.0, 7, AMBER)
	var rail := PackedVector3Array()
	for k in 41:
		rail.append(LevelGeometry.polar(36.6, PI * 0.5 + 0.16 + (TAU - 0.32) * k / 40.0, 9.8))
	kit.railing(rail, YELLOW)
	for k in 12:
		var a := PI * 0.5 + TAU * (k + 0.5) / 12.0
		mantle.buttress(LevelGeometry.polar(46.0, a, -20), LevelGeometry.polar(33.0, a, 44), Vector2(4, 6), Vector2(3, 4), atan2(-cos(a), -sin(a)), DARK * 1.4, false)
		works.light_shaft(LevelGeometry.polar(44.0, a + 0.26, -14), 60.0, 16.0, Color(FIRE * 0.42, 1.0), Color(FIRE * 0.12, 1.0))
		g.add_lamp(LevelGeometry.polar(43.0, a + 0.26, 14.0), FIRE, 260.0, 40.0)
	mantle.lift_column(Vector3(0, 0, -56.0), 9.0, -20.0, 56.0, FIRE, 15, 12.0)
	g.ring(Surface.ARMOR, 13.0, 50.0, 44.0, 45.5, 0, TAU, 32, false, DARK)
	g.ring(Surface.MAGMA, 38.0, 62.0, -21.0, -18.0, 0, TAU, 32, false, route.stone)
	mantle.orbit_ring(Vector3(0, 30, 0), 26.0, 0.0, 0.0, FIRE, 28)
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.78, 0.5), 420.0, 56.0)
	for k in 5:
		mantle.steam(LevelGeometry.polar(30.0, TAU * (k + 0.2) / 5.0), 7.0, 5.0)
	g.pop()

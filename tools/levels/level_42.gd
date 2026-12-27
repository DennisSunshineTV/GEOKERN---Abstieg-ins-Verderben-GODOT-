extends LevelPlan
## Level 42 „Überladung“: Kraftwerk des Kerns kurz vor der Explosion. Tesla-Türme mit
## Leuchtringen, blaue Kristalle, Blitze, zerbrochene Brücken unter violettem Himmel.

const SPARK := Color(1.0, 0.74, 0.40)
const ICE := Color(0.22, 0.62, 1.0)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 18, Vector3(0, 0, 16), -34.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.78, 0.8, 0.9)
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.68
	baker.min_sky = 0.32
	baker.damp = 0.55
	baker.dress = LevelDresser.outpost()
	baker.ground_cover = Color(0.18, 0.165, 0.16, 0.42)
	baker.wet = 0.7

	_tunnel_mouth()
	route.checkpoint()
	route.deck(30, 2.0, 5.0)
	var first := route.ring(4.6, 8.6, PI * 0.5, -1.0)
	_tower(first, 4.62, 40.0)
	route.deck(18)
	route.platform(16, 18, 1)
	route.checkpoint()
	_consoles()
	route.stairs(3.8)
	_broken_span()
	route.platform(14, 14, 1)
	route.checkpoint()
	route.deck(16)
	var second := route.ring(6.0, 10.0, -PI * 0.5 + PI, 1.0)
	_energy_tank(second)
	for k in 4:
		route.gap(2.15, [-0.4, 0.3, -0.4, 0.2][k])
		route.slab([4.4, 5.0, 4.0, 4.6][k], 0.0, 16.0 if k % 2 else 0.0)
	route.gap(2.1)
	route.platform(16, 16, 0)
	route.checkpoint()
	route.broken_deck(26, 2)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, ICE)
	g.pop()
	route.tunnel(20, PackedVector2Array(), 4.0, ICE)
	route.checkpoint(-2.0)
	_arena()
	_storm()
	_finish(baker)


## Runder Tunnel, der ins Freie führt (Bild 1).
func _tunnel_mouth() -> void:
	route.support = LevelRoute.Support.ROCK
	route.platform(20, 18, 0, 0.0, false)
	var profile := LevelIndustry.arch(8.0, 5.0, 20)
	g.push(route.position, route.yaw)
	g.push(Vector3(0, 0, 20))
	works.tunnel(profile, 12, 4.0, 0.6, LIGHT, ICE, Surface.ARMOR)
	works.shell(profile, 1.3, 12)
	works.frame(profile, 1.6, 0.4, 1.4, DARK, Surface.ARMOR)
	g.push(Vector3(0, 0, -12), PI)
	works.frame(profile, 1.8, 0.9, 2.0, LIGHT, Surface.ARMOR)
	g.pop()
	g.pop()
	g.box(Surface.ARMOR, Vector3(0, 7, 20.6), Vector3(18, 15, 0.8), 0.1, true, DARK)
	depths.mesa(Vector3(-19, 18, 10), 9.0, 52.0, 61, route.stone, 1.2)
	kit.crate_stack(Vector3(-5.4, 0, 16.5), 0.2)
	kit.crate(Vector3(5.4, 0, 14), 0.6)
	for p: Array in [[Vector3(-11.5, 1, 4), 5.0], [Vector3(-12.0, 4, 8), 3.4], [Vector3(10.5, -2, 4), 4.0]]:
		depths.cluster(p[0], Vector3(0.2, 1, 0.1), p[1], ICE, 7)
	works.grate(Vector3(0, 0, 11), Vector2(4, 14))
	g.pop()
	route.support = LevelRoute.Support.PIER


## Tesla-Turm mit Kristallkammer im Sockel.
func _tower(center: Vector3, radius: float, height: float) -> void:
	var foot := Vector3(center.x, route.base, center.z)
	g.cylinder(Surface.ARMOR, foot, radius, radius, center.y - route.base + 1.4, 24, true, DARK * 1.3)
	g.push(center)
	for k in 6:
		var a := TAU * k / 6.0
		works.beam(LevelGeometry.polar(radius * 0.86, a, 1.4), LevelGeometry.polar(radius * 0.86, a, 9.0), 0.9, LIGHT, false, Surface.ARMOR)
	g.cylinder(Surface.PANE, Vector3(0, 1.4, 0), radius * 0.74, radius * 0.74, 7.4, 22, false, Color(ICE * 0.6, 0.16))
	depths.cluster(Vector3(0, 1.4, 0), Vector3.UP, 5.6, ICE, 6)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(radius * 0.8, 8.6), Vector2(radius * 1.15, 9.2), Vector2(radius * 1.15, 10.4), Vector2(radius * 0.5, 12.0), Vector2(radius * 0.44, height)], 24, LIGHT)
	var rings := 7
	for k in rings:
		var y := lerpf(13.0, height - 2.0, float(k) / rings)
		mantle.torus(Surface.GLOW, Vector3(0, y, 0), radius * lerpf(1.05, 0.72, float(k) / rings), 0.36, Color(SPARK, 1.0), 30)
		mantle.torus(Surface.ARMOR, Vector3(0, y + 1.5, 0), radius * lerpf(0.84, 0.6, float(k) / rings), 0.5, DARK, 24)
		if k % 2 == 0:
			for m in 3:
				g.add_lamp(LevelGeometry.polar(radius * 1.8, TAU * m / 3.0 + k, y), SPARK, 110.0, 28.0)
	mantle.cap(Surface.ARMOR, Vector3(0, height, 0), radius * 0.7, radius * 0.7, LIGHT)
	for k in 4:
		var a := g.random.randf() * TAU
		mantle.lightning(LevelGeometry.polar(radius, a, height - 6.0 * k * 0.6), LevelGeometry.polar(radius + g.random.randf_range(8.0, 15.0), a + 0.5, height - 3.0 - k * 4.0), SPARK, 1.8, 0.16)
	g.add_box_solid(Vector3(0, height * 0.5, 0), Vector3(radius * 1.4, height, radius * 1.4))
	g.pop()


func _consoles() -> void:
	g.push(route.position, route.yaw)
	kit.console(Vector3(-0.5, 0, 14.6), PI, 4.0, ICE)
	kit.crate_stack(Vector3(6.6, 0, 12.0), 1.4)
	g.pop()


## Zerborstene Betonbrücke (Bild 2).
func _broken_span() -> void:
	for k in 4:
		var before := route.position
		route.slab([7.0, 5.0, 5.6, 7.0][k], [0.0, 0.25, 0.3, -0.35][k], 0.0)
		g.push(before, route.yaw)
		kit.rubble(Vector3(1.4 if k % 2 else -1.4, 0, -0.8), 0.7, 4, 0.5)
		for m in 4:
			var x := g.random.randf_range(-2.0, 2.0)
			g.tube(Surface.STEEL, [Vector3(x, -0.3, 0.1), Vector3(x, -0.4, 0.9), Vector3(x + 0.4, -0.9, 1.3)], 0.05, 5, LevelIndustry.RUST)
		g.pop()
		route.gap(2.15 if k < 3 else 2.0)


## Energietank: Glaszylinder voller Blitze, der Ringsteg führt außen herum.
func _energy_tank(center: Vector3) -> void:
	g.cylinder(Surface.ARMOR, Vector3(center.x, route.base, center.z), 6.02, 6.02, center.y - route.base + 0.8, 28, true, DARK * 1.3)
	g.push(center)
	g.cylinder(Surface.PANE, Vector3(0, 0.8, 0), 5.6, 5.6, 9.0, 28, false, Color(ICE * 0.7, 0.2))
	g.cylinder(Surface.BEAM, Vector3(0, 0.8, 0), 4.6, 4.6, 9.0, 24, false, Color(ICE * 0.32, 0.7))
	for k in 12:
		var a := TAU * k / 12.0
		mantle.lightning(LevelGeometry.polar(4.8 * absf(sin(k * 1.7)), a, 1.0), LevelGeometry.polar(4.8 * absf(cos(k * 2.3)), a + 1.0, 9.6), ICE, 1.1, 0.12)
		works.beam(LevelGeometry.polar(5.7, a, 0.6), LevelGeometry.polar(5.7, a, 10.0), 0.3, DARK)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(5.4, 9.8), Vector2(7.0, 10.4), Vector2(7.0, 11.8), Vector2(3.0, 14.0), Vector2(0.01, 14.4)], 28, LIGHT)
	g.add_box_solid(Vector3(0, 5, 0), Vector3(8.6, 10, 8.6))
	for k in 6:
		g.add_lamp(LevelGeometry.polar(8.4, TAU * k / 6.0, 4.0), ICE, 90.0, 22.0)
	g.pop()


## Schlucht voller Türme, am Horizont die Entladung.
func _storm() -> void:
	var box := mantle.enclose(route, 56.0, 38.0, Surface.ROCK, 1.0, 14.0, Color(0.66, 0.68, 0.82), -1, true)
	var area := Rect2(box.position.x - 80, box.position.z - 80, box.size.x + 160, box.size.z + 160)
	mantle.lava(area, route.base, Color(0.20, 0.42, 0.95), 170.0, 36.0)
	mantle.lava_land(area, route.base, 0.5, 9.0, Surface.ROCK)
	var wide := box.grow(36.0)
	_scatter(wide, 9, 19.0, 27.0, func(spot: Vector3, _yaw: float) -> void:
		mantle.tesla(spot, g.random.randf_range(46.0, 66.0), 4.4, SPARK, false))
	_scatter(wide, 9, 13.0, 14.0, func(spot: Vector3, _yaw: float) -> void:
		depths.mesa(spot + Vector3.UP * 14.0, 5.0, 17.0, roundi(spot.x), route.stone, 1.5)
		depths.cluster(spot + Vector3.UP * 14.0, Vector3.UP, 9.0, ICE, 8))
	var far := route.path.arena + route.forward() * 120.0 + Vector3.UP * 10.0
	mantle.energy_column(far + Vector3.DOWN * 40.0, 7.0, 90.0, Color(1.0, 0.55, 0.35), 400.0)
	for k in 3:
		mantle.orbit_ring(far + Vector3.UP * (10.0 + k * 13.0), 24.0 + k * 8.0, 0.4 - k * 0.3, k * 1.3, SPARK, 14)
	for k in 8:
		mantle.lightning(far + Vector3.UP * (k * 5.0), far + LevelGeometry.polar(44.0, TAU * k / 8.0, 20.0 + 6.0 * sin(k * 2.0)), SPARK, 6.0, 0.7)


## Rundhalle mit acht Spulentürmen (Bild 3).
func _arena() -> void:
	var center := route.arena(35.0)
	g.push(center, route.yaw)
	mantle.arena_floor(35.0, AMBER, false, ICE)
	mantle.arena_props(35.0, 6, ICE)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(30, -34), Vector2(37, -5), Vector2(37, 1.2)], 40, DARK * 1.3)
	mantle.rampart(36.0, 7.0, 10.0, LIGHT, AMBER, ICE, 0)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		var p := LevelGeometry.polar(30.5, a)
		g.push(p)
		g.cylinder(Surface.ARMOR, Vector3.ZERO, 2.6, 2.3, 1.4, 16, true, DARK)
		depths.cluster(Vector3(0, 1.4, 0), Vector3.UP, 3.6, ICE, 5)
		for m in 5:
			works.beam(LevelGeometry.polar(2.0, TAU * m / 5.0, 1.2), LevelGeometry.polar(1.8, TAU * m / 5.0, 6.4), 0.5, LIGHT, false, Surface.ARMOR)
		mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(1.6, 6.0), Vector2(2.4, 6.4), Vector2(2.4, 7.4), Vector2(1.0, 8.2), Vector2(0.9, 20.0)], 18, LIGHT)
		for m in 6:
			mantle.torus(Surface.GLOW, Vector3(0, 9.0 + m * 1.9, 0), 2.3 - m * 0.1, 0.24, Color(SPARK, 1.0), 24)
		mantle.cap(Surface.ARMOR, Vector3(0, 20, 0), 1.6, 1.6, LIGHT, 16)
		for m in 3:
			g.add_lamp(LevelGeometry.polar(4.4, TAU * m / 3.0, 12.0), SPARK, 80.0, 24.0)
		g.add_box_solid(Vector3(0, 10, 0), Vector3(4.0, 20, 4.0))
		g.pop()
		if k % 2 == 0:
			mantle.lightning(p + Vector3.UP * 20.0, LevelGeometry.polar(30.5, a + TAU / 8.0, 20.0), SPARK, 2.0, 0.2)
	mantle.orbit_ring(Vector3(0, 23, 0), 32.0, 0.0, 0.0, ICE, 32)
	g.add_lamp(Vector3(0, 20, 0), Color(0.8, 0.82, 1.0), 420.0, 56.0)
	g.pop()

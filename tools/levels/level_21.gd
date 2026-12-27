extends LevelPlan
## Level 21 „Feuergrenze“: Grenzposten zum oberen Erdmantel. Panzertor, Wartungsgalerie mit
## isolierten Leitungen, Stege über der Lavaschlucht, Hochofenhalle.


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 9, Vector3(0, 0, 14), -26.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.8, 0.77, 0.77)
	route.stone_surface = Surface.MAGMA
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.75
	baker.min_sky = 0.42
	baker.damp = 0.5
	baker.dress = LevelDresser.ash()
	baker.ground_cover = Color(0.115, 0.10, 0.095, 0.44)

	_border_post()
	route.platform(16, 16, 1)
	route.checkpoint()
	_gallery(46.0)
	route.platform(14, 14, -1)
	route.checkpoint()
	route.broken_deck(30, 2)
	var tower := route.ring(5.0, 8.6, PI * 0.5)
	mantle.furnace(tower + Vector3.DOWN * 24.0, 5.02, 38.0, 4)
	route.stairs(2.85)
	route.deck(18)
	route.platform(16, 14, 1, 0.0)
	route.checkpoint()
	route.deck(8)
	for k in 3:
		route.gap(2.2, -0.4)
		route.slab(4.2, 0.0, 22.0)
	route.gap(2.2)
	route.accent = RED
	route.platform(18, 18, 0)
	var last := route.path.points.size()
	route.checkpoint()
	_portal(route.position, route.yaw)
	route.tunnel(30, PackedVector2Array(), 4.0, RED)
	route.checkpoint(-2.0)
	_arena()
	_canyon(last)
	_finish(baker)


## Panzertor am Fels (Bild 1).
func _border_post() -> void:
	route.accent = AMBER
	route.platform(22, 32, 0, 0.0, false)
	g.push(route.position, route.yaw)
	mantle.gate(Vector3(0, 0, -0.5), 0.0, 11.0, 9.5, 0.62, RED)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 14.5, 7, -3.0), Vector3(13, 14, 4), 0.3, true, DARK * 1.2)
		g.box(Surface.ARMOR, Vector3(x * 12.0, 13.2, -1.2), Vector3(7, 5.0, 3), 0.8, false, LevelMantle.FOIL)
		kit.light_strip(Vector3(x * 11.6, 8.8, -0.98), Vector3(x * 13.4, 9.4, -0.98), Vector3.BACK, AMBER, 12.0, 0.4, 16.0)
		kit.paint_line([Vector3(x * 5.5, 0, 21), Vector3(x * 5.5, 0, 2.5)], 0.3)
		for k in 4:
			var p := Vector3(x * 4.9, 0.03, 20.0 - k * 4.6)
			kit.light_strip(p, p + Vector3(0, 0, -1.8), Vector3.UP, RED, 6.0, 0.3, 9.0)
	mantle.foil_pipe([Vector3(-20, 3.0, 26), Vector3(-15.5, 3.0, 20), Vector3(-15.5, 8.4, 12), Vector3(-14.5, 8.4, 2), Vector3(-14.5, 8.4, -3)], 1.7)
	mantle.foil_pipe([Vector3(16, 4.0, 26), Vector3(15, 4.0, 14), Vector3(15, 6.0, 4), Vector3(15, 6.0, -3)], 1.2)
	works.grate(Vector3(0, 0, 16), Vector2(6, 18))
	kit.crate_stack(Vector3(-8.2, 0, 18), 0.2)
	kit.crate_stack(Vector3(-8.4, 0, 9), 1.7)
	mantle.lantern(Vector3(9.2, 0, 20))
	mantle.lantern(Vector3(9.2, 0, 7))
	station.shelf(Vector3(9.9, 0, 13.5), -PI * 0.5, 7.0, 2)
	mantle.steam(Vector3(-8, 0, 3.0), 9.0, 4.0)
	mantle.steam(Vector3(9.5, 0, 3.5), 7.0, 3.0)
	# Rückwand: verschlossenes Tor der Grenzstation
	mantle.gate(Vector3(0, 0, 22.6), PI, 9.0, 8.0, 0.0, AMBER, LIGHT)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.ARMOR, Vector3(x * 11.5, 6, 23.4), Vector3(10, 12, 3), 0.3, true, DARK * 1.2)
	g.pop()
	route.tunnel(26, LevelIndustry.chamfer(9, 7.4, 2.4), 4.0, RED)


## Galerie mit Tonnengewölbe an der Felswand (Bild 2).
func _gallery(length: float) -> void:
	var start := route.position
	var yaw := route.yaw
	route.deck(length, 0.0, 5.0)
	g.push(start, yaw)
	# Links die Wand mit Leitungen, rechts die offene Schlucht
	g.box(Surface.PLATES, Vector3(-5.0, -0.5, -length * 0.5), Vector3(5.0, 1.0, length), 0.0, true)
	g.box(Surface.ARMOR, Vector3(-8.0, 3.4, -length * 0.5), Vector3(1.0, 8.8, length), 0.1, true, DARK * 1.3)
	var bays := roundi(length / 5.8)
	for k in bays + 1:
		var z := -length * k / bays
		var line := PackedVector3Array()
		for m in 9:
			var a := lerpf(PI, PI * 0.16, m / 8.0)
			line.append(Vector3(-1.4 + cos(a) * 6.8, 4.2 + sin(a) * 5.2, z))
		for m in 8:
			works.beam(line[m], line[m + 1], 0.55, DARK if k % 2 else LIGHT, false, Surface.ARMOR)
		g.box(Surface.ARMOR, Vector3(-7.4, 2.0, z), Vector3(1.2, 6.0, 1.1), 0.15, true, LIGHT)
		if k == bays:
			continue
		var next := -length * (k + 1) / bays
		for m in 5:
			var shift := Vector3(0, 0, next - z)
			g.quad(Surface.ARMOR, line[m], line[m + 1], line[m + 1] + shift, line[m] + shift, LevelMantle.FOIL * 0.8 if (k + m) % 2 == 0 else DARK * 1.4)
			g.quad(Surface.ARMOR, line[m] + shift + Vector3.UP * 0.2, line[m + 1] + shift + Vector3.UP * 0.2, line[m + 1] + Vector3.UP * 0.2, line[m] + Vector3.UP * 0.2, DARK)
		var middle := (z + next) * 0.5
		kit.light_strip(line[3] + Vector3(0.1, -0.15, (next - z) * 0.35), line[3] + Vector3(0.1, -0.15, (next - z) * 0.65), Vector3(0.6, -1, 0), AMBER if k % 3 else TEAL, 13.0, 0.4, 16.0)
		if k % 3 == 0:
			kit.console(Vector3(-6.4, 0, middle), PI * 0.5, 2.2)
		elif k % 3 == 1:
			_fan(Vector3(-7.4, 4.3, middle))
		else:
			kit.crate_stack(Vector3(-5.6, 0, middle), PI * 0.5, false)
	mantle.foil_pipe([Vector3(-6.0, 6.2, -1), Vector3(-6.0, 6.2, -length * 0.45), Vector3(-6.4, 4.9, -length * 0.6), Vector3(-6.4, 4.9, -length + 1)], 1.05)
	for y: float in [1.3, 1.75]:
		kit.pipe([Vector3(-7.2, y, -1), Vector3(-7.2, y, 1 - length)], 0.16, Color(0.6, 0.12, 0.07))
	mantle.steam(Vector3(-4.5, 0, -length * 0.3), 6.0, 2.6)
	mantle.steam(Vector3(-4.5, 0, -length * 0.75), 6.0, 2.6)
	g.pop()


## Türkis leuchtender Lüfter in der Wand.
func _fan(center: Vector3) -> void:
	g.push(center, PI * 0.5)
	g.push(Vector3.ZERO, 0.0, PI * 0.5)
	mantle.torus(Surface.ARMOR, Vector3.ZERO, 1.35, 0.26, LIGHT, 8)
	mantle.torus(Surface.GLOW, Vector3(0, 0.05, 0), 1.08, 0.05, Color(TEAL, 1.0), 24)
	g.pop()
	g.quad(Surface.GLOW, Vector3(-0.95, -0.95, 0.02), Vector3(0.95, -0.95, 0.02), Vector3(0.95, 0.95, 0.02), Vector3(-0.95, 0.95, 0.02), Color(TEAL * 0.16, 1.0), 9.0)
	for k in 7:
		g.push(Vector3(0, 0, 0.12), 0.0, 0.0, TAU * k / 7.0)
		g.push(Vector3(0, 0.55, 0), 0.5)
		g.box(Surface.STEEL, Vector3.ZERO, Vector3(0.42, 0.85, 0.04), 0.0, false, DARK)
		g.pop()
		g.pop()
	g.add_lamp(Vector3(0, 0, 0.8), TEAL, 26.0, 11.0, Vector3.BACK)
	g.pop()


func _portal(position: Vector3, yaw: float) -> void:
	g.push(position, yaw)
	mantle.gate(Vector3(0, 0, 0.6), 0.0, 9.0, 7.6, 1.0, RED)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 13.0, -8, -4), 0.0, Vector3(11, 24, 8), RED, DARK * 1.3)
	g.pop()


## Lavaschlucht mit Fällen, Stützpfeilern und fernen Viadukten.
func _canyon(last: int) -> void:
	var box := mantle.enclose(route, 30.0, 66.0, Surface.MAGMA, 0.0, 9.0, Color(0.8, 0.77, 0.77), last)
	var area := Rect2(box.position.x - 40, box.position.z - 40, box.size.x + 80, box.size.z + 80)
	mantle.lava(area, route.base)
	mantle.lava_land(area, route.base, 0.42, 9.0)
	var wide := box.grow(20.0)
	_scatter(wide, 9, 15.0, 17.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(22.0, 44.0)
		depths.mesa(spot + Vector3.UP * height, 6.5, height + 3.0, roundi(spot.x), Color(0.8, 0.77, 0.77), 1.0, Surface.MAGMA)
		mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 6.4, yaw, 4.6, height))
	_scatter(wide, 6, 14.0, 20.0, func(spot: Vector3, yaw: float) -> void:
		mantle.bastion(spot - Vector3.UP * 3.0, yaw, Vector3(9, 34, 9), RED, LIGHT * 0.9))


## Hochofenhalle (Bild 3).
func _arena() -> void:
	var center := route.arena(33.0)
	g.push(center, route.yaw)
	mantle.arena_floor(33.0, LAVA)
	station.round_hall(33.6, 27.0, Vector2(9, 7), 9.0, LIGHT, RED, Surface.ARMOR)
	mantle.arena_props(33.0, 7, RED)
	# Hängender Ofen
	g.push(Vector3(0, 15.5, 0))
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(0.01, 0), Vector2(4.4, 0.2), Vector2(6.6, 1.6), Vector2(6.6, 2.6), Vector2(5.6, 2.8)], 28, DARK)
	g.cylinder(Surface.ENERGY, Vector3(0, 2.6, 0), 5.2, 5.2, 5.6, 24, false, Color(LAVA, 1.0))
	for k in 16:
		works.beam(LevelGeometry.polar(5.7, TAU * k / 16.0, 2.4), LevelGeometry.polar(5.7, TAU * k / 16.0, 9.0), 0.34, DARK)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(5.6, 8.2), Vector2(6.8, 8.6), Vector2(6.8, 10.2), Vector2(4.6, 12.5)], 28, LIGHT)
	mantle.torus(Surface.GLOW, Vector3(0, 0.6, 0), 5.4, 0.22, Color(RED, 1.0), 28)
	for k in 5:
		g.add_lamp(LevelGeometry.polar(7.5, TAU * k / 5.0, 3.0), LAVA, 240.0, 44.0)
	g.pop()
	g.add_lamp(Vector3(0, 12, 0), Color(1.0, 0.55, 0.3), 260.0, 46.0)
	for k in 6:
		mantle.steam(LevelGeometry.polar(26.0, TAU * (k + 0.2) / 6.0), 8.0, 4.0)
	g.pop()

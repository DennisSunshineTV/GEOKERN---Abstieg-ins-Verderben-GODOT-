extends LevelPlan
## Level 27 „Glasgrenze“: Höhle aus Obsidian und klarem Vulkanglas über Magmakanälen.
## Gläserne Straße, wegbrechende Platten, Spiegelwände, vergessenes Transportterminal.

const OBSIDIAN := Color(0.33, 0.32, 0.355)
const VIOLET := Color(0.72, 0.62, 0.98)
const CLEAR := Color(0.66, 0.62, 0.78)
const FRAME := Color(0.27, 0.26, 0.30)
## Licht aus dem Glas, fast weiß
const GLEAM := Color(0.90, 0.85, 1.0)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 27, Vector3(0, 0, 12), -26.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = OBSIDIAN
	route.accent = VIOLET
	route.rail = GLEAM * 0.55
	route.wall = FRAME * 1.8
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.25
	baker.lamp_purity = 0.65
	var dress := LevelDresser.ash()
	dress.shards = 1.4
	dress.scrap = 0.3
	baker.dress = dress
	baker.ground_cover = Color(0.10, 0.095, 0.11, 0.4)
	baker.wet = 0.9

	_mouth()
	_glass_road(26.0, 1.5)
	route.platform(16, 18, 0)
	route.checkpoint()
	_breaking_field(4)
	var island := route.plateau(11.0, PI * 0.5)
	_ring_of_glass(island, 11.0)
	route.checkpoint()
	route.arc(17.0, -PI * 0.5, 6.0)
	_mirror_yard()
	route.checkpoint()
	route.deck(18)
	_terminal()
	route.checkpoint()
	_breaking_field(3)
	route.platform(16, 18, 0)
	g.push(route.position, route.yaw)
	for x: float in [-1.0, 1.0]:
		_shard_wall(Vector3(x * 11.0, -3, 5), 10.0, 5)
	g.pop()
	route.tunnel(20, PackedVector2Array(), 4.0, VIOLET)
	route.checkpoint(-2.0)
	_arena()
	_cave()
	_finish(baker)


## Klare Glasspitzen, dicht an dicht.
func _shard_wall(foot: Vector3, size: float, count: int) -> void:
	for k in count:
		var lean := Vector3(g.random.randf_range(-0.35, 0.35), 1.0, g.random.randf_range(-0.35, 0.35))
		var spot := foot + Vector3(g.random.randf_range(-0.4, 0.4) * size, 0, g.random.randf_range(-0.5, 0.5) * size)
		var length := size * g.random.randf_range(0.7, 1.5)
		depths.crystal(spot, lean, length, length * g.random.randf_range(0.10, 0.17), CLEAR if k % 3 else VIOLET * 0.8, k == 0)
	g.add_lamp(foot + Vector3.UP * size * 0.7, GLEAM, 26.0 * size * 0.5, 8.0 + size)


## Ausgang aus dem Fels, davor die erste Aussicht.
func _mouth() -> void:
	var center := route.plateau(12.0)
	g.push(center, route.yaw)
	for part: Array in [[Vector3(-14, 0, 4), Vector3(11, 22, 20)], [Vector3(14, 0, 5), Vector3(11, 20, 18)], [Vector3(0, 4, 14), Vector3(28, 24, 9)], [Vector3(0, 15, 5), Vector3(32, 9, 20)]]:
		kit.boulder(part[0], part[1] * 1.2, OBSIDIAN, 3)
	_shard_wall(Vector3(-8.5, -0.5, -1), 6.0, 4)
	_shard_wall(Vector3(8.6, -0.5, 3), 5.0, 4)
	kit.crate(Vector3(4.6, 0, 6.4), 0.4)
	g.pop()


## Straße aus dunklen Glasplatten mit gläsernen Pfosten (Vorlagenbild).
func _glass_road(length: float, rise := 0.0) -> void:
	var from := route.position
	var rails := route.has_railing
	works.plain_decks = true
	route.deck(length, rise, 7.0)
	works.plain_decks = false
	route.has_railing = rails
	g.push(from, route.yaw)
	for k in floori(length / 3.2):
		var z := -1.6 - k * 3.2
		var y := rise * -z / length
		var a := g.random.randf_range(-1.2, 1.2)
		for part: Array in [[-3.36, a - 0.04, 0.22], [a + 0.04, 3.36, 0.31]]:
			g.quad(Surface.PANE, Vector3(part[0], y + 0.03, z + 1.5), Vector3(part[1], y + 0.03, z + 1.5), Vector3(part[1], y + 0.03 + rise * 0.03, z - 1.5), Vector3(part[0], y + 0.03 + rise * 0.03, z - 1.5), Color(CLEAR * part[2] * 3.0, 0.94), 9.0)
		kit.light_strip(Vector3(a, y + 0.04, z + 1.5), Vector3(a, y + 0.04 + rise * 0.03, z - 1.5), Vector3.UP, GLEAM, 1.5, 0.05, 3.0)
		if k % 2 == 0:
			for x: float in [-1.0, 1.0]:
				depths.crystal(Vector3(x * 3.9, y - 0.5, z), Vector3(x * 0.12, 1, 0), 3.0, 0.42, CLEAR)
				g.add_lamp(Vector3(x * 3.6, y + 1.4, z), GLEAM, 14.0, 7.0)
	g.pop()


## Glasplatten über dem Magma, die unter den Füßen brechen.
func _breaking_field(count: int) -> void:
	route.deck(6)
	for k in count:
		route.gap(1.9, [0.0, 0.35, -0.25, 0.2][k % 4])
		var before := route.position
		route.crumble(CrumblingPlate.Kind.GLASS)
		g.push(before, route.yaw)
		for x: float in [-1.0, 1.0]:
			depths.crystal(Vector3(x * g.random.randf_range(4.6, 6.0), -14.0, -2.0 + g.random.randf_range(-1.5, 1.5)), Vector3(-x * 0.06, 1, 0), g.random.randf_range(12.0, 18.0), 1.2, CLEAR)
		g.pop()
	route.gap(1.9)
	route.deck(6)


func _ring_of_glass(center: Vector3, radius: float) -> void:
	for k in 9:
		var a := TAU * k / 9.0 + 0.2
		var spot := center + LevelGeometry.polar(radius * 0.93, a, -0.6)
		var near := false
		for point in route.path.points:
			near = near or Vector2(point.x - spot.x, point.z - spot.z).length() < 4.0
		if not near:
			depths.cluster(spot, Vector3(cos(a) * 0.3, 1, sin(a) * 0.3), g.random.randf_range(2.6, 4.6), VIOLET, 4)


## Hof zwischen spiegelnden Wänden.
func _mirror_yard() -> void:
	var center := route.platform(20, 22, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var z := 6.6 - k * 6.6
			g.push(Vector3(x * 10.2, 0, z), -x * PI * 0.5 + x * (k - 1) * 0.16)
			g.box(Surface.ARMOR, Vector3(0, 3.4, -0.7), Vector3(5.8, 8.6, 1.0), 0.5, true, FRAME)
			g.quad(Surface.PANE, Vector3(-2.5, 0.4, 0.0), Vector3(2.5, 0.4, 0.0), Vector3(2.5, 7.2, 0.0), Vector3(-2.5, 7.2, 0.0), Color(CLEAR * 0.55, 0.5), 9.0)
			kit.light_strip(Vector3(-2.7, 0.6, 0.02), Vector3(-2.7, 6.8, 0.02), Vector3.BACK, VIOLET, 12.0, 0.12, 12.0)
			g.pop()
		_shard_wall(Vector3(x * 14.5, -3.0, -4.0), 9.0, 4)
	kit.paint_ring(Vector3.ZERO, 6.4, 0.24, 0, TAU, Color(VIOLET, 1.0))
	g.pop()


## Verlassenes Terminal einer Transportbahn, halb vom Glas verschlungen.
func _terminal() -> void:
	var center := route.platform(20, 22, 1, 0.0, false)
	g.push(center, route.yaw + PI * 0.5)
	crust.freight(Vector3(-14.4, -1.0, 2.0), 0.0, 13.0, Color(0.42, 0.40, 0.45), 0.05)
	works.track([Vector3(-14.4, -1.0, 24), Vector3(-14.4, -1.0, -26)])
	g.box(Surface.CONCRETE, Vector3(-14.4, -2.2, 0), Vector3(6.0, 2.2, 50), 0.0, true, DARK * 1.4)
	mantle.control_room(Vector3(0, 0, -10.6), 0.0, 14.0, 4.6, VIOLET)
	kit.console(Vector3(-4.0, 0, -6.4), 0.0, 2.4, AMBER)
	kit.console(Vector3(4.0, 0, -6.4), 0.0, 2.4, VIOLET)
	_shard_wall(Vector3(-11.6, -1.0, -7.0), 5.0, 5)
	_shard_wall(Vector3(14.0, -3.0, -10.5), 8.0, 4)
	kit.crate_stack(Vector3(7.6, 0, 7.4), 0.5)
	g.pop()


## Glaskathedrale: Pfeiler aus Obsidian, dazwischen Magmafälle (Vorlagenbild).
func _arena() -> void:
	var center := route.arena(33.0)
	g.push(center, route.yaw)
	mantle.arena_floor(33.0, VIOLET, false, AMBER)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(25, -24), Vector2(34.2, -0.6), Vector2(34.2, 1.2)], 40, FRAME * 1.3)
	crust.parapet(33.8, 9.0, FRAME * 1.5, VIOLET, 1.5)
	for k in 9:
		var a := PI * 0.5 + TAU * (k + 1.0) / 10.0
		var spot := LevelGeometry.polar(37.5, a, -4.0)
		if k % 3 == 1:
			depths.mesa(LevelGeometry.polar(46.0, a, 26.0), 7.0, 54.0, 270 + k, OBSIDIAN, 1.2)
			mantle.lava_fall(LevelGeometry.polar(38.6, a, -26.0), atan2(-cos(a), -sin(a)), 6.0, 52.0)
		else:
			_shard_wall(spot, 13.0, 5)
	for k in 14:
		var a := TAU * k / 14.0 + 0.1
		g.quad(Surface.PANE, LevelGeometry.polar(11.0, a - 0.16, 0.03), LevelGeometry.polar(27.0, a - 0.14, 0.03), LevelGeometry.polar(27.0, a + 0.14, 0.03), LevelGeometry.polar(11.0, a + 0.16, 0.03), Color(CLEAR * (0.16 + 0.12 * (k % 3)), 0.4), 9.0)
	works.light_shaft(Vector3.ZERO, 40.0, 24.0, Color(0.045, 0.044, 0.050), Color(0.165, 0.16, 0.18))
	g.add_lamp(Vector3(0, 24, 0), Color(0.92, 0.88, 1.0), 460.0, 54.0)
	g.pop()


func _cave() -> void:
	var box := mantle.enclose(route, 32.0, 58.0, Surface.ROCK, 0.0, 10.0, OBSIDIAN, -1, true)
	var area := Rect2(box.position.x - 50, box.position.z - 50, box.size.x + 100, box.size.z + 100)
	mantle.lava(area, route.base, LAVA, 200.0)
	mantle.lava_land(area, route.base, 0.6, 8.0, Surface.ROCK, 27)
	var index := [0]
	_scatter(box.grow(14.0), 12, 16.0, 21.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			depths.mesa(spot + Vector3.UP * 34.0, 7.5, 38.0, roundi(spot.x), OBSIDIAN, 1.15)
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 7.6, yaw, 5.0, 34.0)
		else:
			depths.mesa(spot + Vector3.UP * 12.0, 6.0, 14.0, roundi(spot.z), OBSIDIAN, 1.3)
			_shard_wall(spot + Vector3.UP * 11.6, 11.0, 6))

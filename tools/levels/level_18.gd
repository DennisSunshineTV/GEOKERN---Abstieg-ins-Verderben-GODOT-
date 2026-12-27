extends LevelPlan
## Level 18 „Gesteinslabor“: Mineralproben, Glaskammern und riesige Gesteinspressen in einer
## Kristallhöhle. Am Ende die Bohrhalle, deren Wände aus lockerem Fels bestehen.

const VIOLET := LevelDepths.VIOLET
const PALE := Color(0.80, 0.88, 1.0)
const PROBES: Array[Color] = [Color(1.0, 0.55, 0.16), Color(0.16, 0.55, 1.0), Color(1.0, 0.24, 0.14)]


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 18, Vector3(0, 0, 17), -15.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = Color(0.62, 0.60, 0.70)
	route.wall = DARK * 1.2
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.8
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.18, 0.17, 0.165, 0.42)
	baker.wet = 1.0

	_entrance()
	route.deck(12, 0.0, 5.0)
	_lab_deck()
	route.checkpoint()
	route.tunnel(16, PackedVector2Array(), 4.0, AMBER)
	_buried_chamber()
	route.checkpoint()
	for k in 3:
		route.gap(2.0, 0.35)
		route.rock(2.6)
	route.gap(2.0)
	route.deck(8)
	_press_deck()
	route.checkpoint()
	var arc := route.arc(20.0, PI * 0.5)
	_crystal_isle(arc)
	route.deck(6)
	_analysis_deck()
	route.checkpoint()
	route.stairs(2.85)
	route.broken_deck(26, 2)
	_control_deck()
	var last := route.path.points.size()
	route.checkpoint()
	route.tunnel(38, PackedVector2Array(), 4.0, AMBER)
	route.checkpoint(-2.0)
	_arena()
	_cavern(last)
	_finish(baker)


## Kristalle am Rand einer Fläche, auf einem Felssockel vom Höhlenboden herauf.
func _crystal_foot(spot: Vector3, lean: Vector3, size: float, color := VIOLET) -> void:
	var foot := g.to_world(spot).y - route.base
	if foot > 1.0:
		depths.mesa(spot, size * 0.42, foot, roundi(spot.x * 5.0 + spot.z), route.stone, 1.5)
	depths.cluster(spot, lean, size, color, 7)


func _entrance() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.4), PI, 8.0, 6.4, 0.0, AMBER, DARK * 1.2)
	_crystal_foot(Vector3(-13.0, -1.0, -2.0), Vector3(0.5, 1, 0.1), 8.0)
	_crystal_foot(Vector3(12.6, -3.0, -7.0), Vector3(-0.4, 1, 0.2), 6.0)
	kit.crate_stack(Vector3(-5.6, 0, 5.0), 0.0)
	kit.crate_stack(Vector3(6.2, 0, -7.0), 0.2, false)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 15))
	crust.post_lantern(Vector3(7.0, 0, 8.6))
	crust.post_lantern(Vector3(-7.0, 0, -8.8))
	g.pop()


## Verglaste Laborkammern auf zwei Etagen (Bildvorlage, Mitte).
func _lab_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 1, 0.0, false)
	g.push(center, yaw)
	labs.glass_lab(Vector3(-17.6, 0, 5.0), PI * 0.5, Vector3(11, 4.4, 6), 2, PALE)
	labs.glass_lab(Vector3(-17.6, 0, -8.0), PI * 0.5, Vector3(11, 4.4, 6), 1, PALE)
	labs.glass_lab(Vector3(-3.0, 0, -17.6), 0.0, Vector3(13, 4.4, 6), 2, PALE)
	for spot: Vector3 in [Vector3(-17.6, -0.6, -1.5), Vector3(-3.0, -0.6, -17.6)]:
		depths.mesa(spot, 9.0, spot.y + center.y - route.base, 401 + roundi(spot.x), route.stone, 1.3)
	station.desk(Vector3(-9.6, 0, 9.0), PI * 0.5, 2.6, TEAL)
	kit.console(Vector3(-9.8, 0, -3.0), PI * 0.5, 2.4, AMBER)
	station.cart(Vector3(6.0, 0, 8.4), 0.5)
	labs.specimen(Vector3(7.0, 17.0, -7.0), 7.0, PROBES[1], depths)
	kit.barrier(Vector3(5.4, 0, 2.0), 0.4, 3.0)
	kit.crate_stack(Vector3(10.4, 0, 9.8), 0.2, false)
	works.grate(Vector3(0, 0, 0), Vector2(4.2, 12))
	kit.paint_ring(Vector3.ZERO, 6.2, 0.4, 0, TAU, HAZARD)
	crust.post_lantern(Vector3(12.0, 0, 12.0))
	_crystal_foot(Vector3(17.0, -2.0, 8.0), Vector3(-0.5, 1, 0), 7.0)
	g.pop()


## Verschüttete Forschungskammer auf natürlichem Fels.
func _buried_chamber() -> void:
	var yaw := route.yaw
	var center := route.plateau(15.5, PI * 0.5)
	g.push(center, yaw)
	for k in 9:
		var a := TAU * (k + 0.5) / 9.0
		# Eingang (+Z) und Ausgang (-X) bleiben frei
		if sin(a) > 0.8 or cos(a) < -0.8:
			continue
		if k % 2 == 0:
			_crystal_foot(LevelGeometry.polar(17.5, a, -0.8), Vector3(-cos(a) * 0.4, 1, -sin(a) * 0.4), 6.5)
		else:
			kit.boulder(LevelGeometry.polar(14.4, a), Vector3(4.6, 4.4, 4.0), route.stone)
	kit.rubble(Vector3(7.0, 0, -6.0), 3.0, 16, 0.9)
	kit.rubble(Vector3(-5.0, 0, -8.6), 2.4, 12, 0.8)
	labs.glass_lab(Vector3(11.6, -0.2, 2.0), -PI * 0.5, Vector3(7, 3.6, 4), 1, PALE)
	g.push(Vector3(5.0, 0.4, 8.0), 0.6, 0.0, 0.5)
	kit.crate(Vector3.ZERO)
	g.pop()
	g.add_lamp(Vector3(0, 9, 0), PALE, 110.0, 28.0)
	crust.post_lantern(Vector3(-6.0, 0, 9.0))
	crust.post_lantern(Vector3(5.0, 0, -10.6))
	g.pop()


## Deck vor den drei großen Pressen (Bildvorlage, links).
func _press_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 28, 0, 0.0, false)
	g.push(center, yaw)
	for item: Array in [[-20.6, 5.0, PI * 0.5], [-20.6, -8.6, PI * 0.5], [20.6, -1.6, -PI * 0.5]]:
		labs.rock_press(Vector3(item[0], -1.0, item[1]), item[2], 21.0)
		depths.mesa(Vector3(item[0], -1.0, item[1]), 8.0, center.y - 1.0 - route.base, 421 + roundi(item[1]), route.stone, 1.3)
	works.track([Vector3(-9.0, 0.02, 14.2), Vector3(-9.4, 0.02, 4.0), Vector3(-9.4, 0.02, -6.0), Vector3(-9.0, 0.02, -14.2)])
	kit.console(Vector3(10.6, 0, 6.6), -PI * 0.5, 2.6, TEAL)
	kit.barrier(Vector3(5.6, 0, 3.0), 0.5, 3.0)
	kit.barrier(Vector3(-4.6, 0, -6.6), -0.4, 3.0)
	kit.crate_stack(Vector3(11.0, 0, -11.4), 0.3)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 16))
	crust.post_lantern(Vector3(12.8, 0, 13.0))
	crust.post_lantern(Vector3(-12.8, 0, -13.0))
	g.pop()


## Kristallinsel im Bogen des Stegs.
func _crystal_isle(center: Vector3) -> void:
	depths.mesa(center + Vector3.DOWN * 3.0, 9.0, center.y - 3.0 - route.base, 77, route.stone, 1.4)
	depths.cluster(center + Vector3.DOWN * 3.2, Vector3(0.1, 1, 0.1), 15.0, VIOLET, 9)
	for k in 5:
		var a := TAU * k / 5.0
		depths.cluster(center + LevelGeometry.polar(6.0, a, -3.2), Vector3(cos(a) * 0.5, 1, sin(a) * 0.5), 5.0, VIOLET, 5)


## Analysedeck, darüber hängen die Proben an einer Laufbrücke (Bildvorlage, rechts).
func _analysis_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 28, 0, 0.0, false)
	g.push(center, yaw)
	works.deck(Vector3(-22.0, 14.0, -9.0), Vector3(22.0, 14.0, -9.0), 3.0)
	for x: float in [-20.0, 20.0]:
		works.trestle(Vector3(x, 12.6, -9.0), center.y + 12.6 - route.base, Vector2(3, 3))
	for k in 4:
		labs.specimen(Vector3((k - 1.5) * 8.0, 12.8, -9.0), 3.4, PROBES[k % 3], depths)
	labs.glass_lab(Vector3(-18.4, 0, 6.0), PI * 0.5, Vector3(12, 4.4, 6), 2, PALE)
	depths.mesa(Vector3(-18.4, -0.6, 6.0), 9.0, center.y - 0.6 - route.base, 431, route.stone, 1.3)
	for x: float in [-1.0, 1.0]:
		kit.console(Vector3(x * 8.4, 0, 10.8), PI, 3.0, TEAL if x < 0.0 else AMBER)
		kit.barrier(Vector3(x * 6.4, 0, 1.4), x * 0.4, 3.0)
		station.robot_arm(Vector3(x * 12.0, 0, -3.0), Vector3(x * 9.2, 2.6, -4.0), x > 0.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 18))
	kit.crate_stack(Vector3(11.4, 0, 5.8), 0.2, false)
	_crystal_foot(Vector3(18.6, -2.0, 8.0), Vector3(-0.4, 1, 0.1), 8.0)
	g.pop()


func _control_deck() -> void:
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.control_room(Vector3(-18.6, -0.6, 0), PI * 0.5, 15.0, 4.4, AMBER)
	depths.mesa(Vector3(-20.0, -1.0, 0), 9.0, center.y - 1.0 - route.base, 441, route.stone, 1.3)
	labs.rock_press(Vector3(20.6, -1.0, 2.0), -PI * 0.5, 21.0)
	depths.mesa(Vector3(20.6, -1.0, 2.0), 8.0, center.y - 1.0 - route.base, 442, route.stone, 1.3)
	kit.console(Vector3(8.0, 0, -11.4), 0.0, 3.0, TEAL)
	kit.console(Vector3(-8.0, 0, -11.4), 0.0, 3.0, AMBER)
	kit.barrier(Vector3(5.0, 0, 4.0), 0.5, 3.0)
	kit.crate_stack(Vector3(-10.0, 0, 9.8), 0.2)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	crust.post_lantern(Vector3(12.0, 0, 12.0))
	crust.post_lantern(Vector3(12.0, 0, -12.0))
	g.pop()


## Bohrhalle im lockeren Fels: Bühne von Spaltzahn. Der Rand bleibt frei, dort bricht er hervor.
func _arena() -> void:
	var center := route.arena(32.0)
	var ground := center + Vector3.DOWN * 2.0
	works.cavern(ground, Vector2(35.5, 35.5), 27.0, 0.0, 3.0, func(p: Vector3) -> bool: return route.is_tunnel(p), route.stone, 181, 2.4, 1.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, AMBER, false)
	g.ring(Surface.ROCK, 32.6, 40.0, -1.2, -0.06, 0, TAU, 48, true, route.stone * 0.8)
	for k in 11:
		var a := PI * 0.5 + TAU * (k + 1.0) / 12.0
		depths.cluster(LevelGeometry.polar(33.4, a, 9.0 + 3.0 * (k % 3)), Vector3(-cos(a), 0.25, -sin(a)), 7.0 + 1.5 * (k % 3), VIOLET, 7)
	for k in 14:
		var a := PI * 0.5 + TAU * (k + 0.9) / 15.4
		kit.rubble(LevelGeometry.polar(34.0, a), 1.5, 5, 0.6)
	# Laufbrücke mit Proben hoch über der Halle
	for z: float in [-12.0, 12.0]:
		works.beam(Vector3(-34, 17.0, z), Vector3(34, 17.0, z), 1.0, DARK, false, Surface.ARMOR)
		for k in 3:
			labs.specimen(Vector3((k - 1) * 15.0, 16.6, z), 1.6, PROBES[k], depths)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		works.light_cone(LevelGeometry.polar(18.0, a, 21.0), Vector3.DOWN, 20.0, 5.0, Color(0.05, 0.05, 0.065))
		g.add_lamp(LevelGeometry.polar(18.0, a, 13.0), PALE, 190.0, 34.0)
	g.pop()


## Höhle mit Kristallen an Boden, Wänden und Säulen.
func _cavern(last: int) -> void:
	var box := mantle.enclose(route, 34.0, 54.0, Surface.ROCK, 0.0, 9.0, route.stone, last)
	var area := Rect2(box.position.x - 46, box.position.z - 46, box.size.x + 92, box.size.z + 92)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.0 * sin(x * 0.09) + 1.8 * cos(z * 0.10), 5.0, route.stone * 0.7)
	var wide := box.grow(22.0)
	_scatter(wide, 26, 11.0, 11.0, func(spot: Vector3, yaw: float) -> void:
		depths.cluster(spot, Vector3(sin(yaw) * 0.3, 1, cos(yaw) * 0.3), g.random.randf_range(5.0, 12.0), VIOLET, 7))
	_scatter(wide, 9, 17.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		var height := g.random.randf_range(22.0, 48.0)
		depths.mesa(spot + Vector3.UP * height, g.random.randf_range(4.0, 7.0), height + 3.0, roundi(spot.x * 3.0), route.stone, 1.3)
		depths.cluster(spot + Vector3(sin(yaw) * 5.6, height * 0.62, cos(yaw) * 5.6), Vector3(sin(yaw), 0.4, cos(yaw)), 6.0, VIOLET, 6))
	_scatter(wide, 7, 13.0, 20.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 80.0, 15.0, Color(0.04, 0.035, 0.05), Color(0.10, 0.095, 0.13))
		g.add_lamp(spot + Vector3.UP * 30.0, PALE, 330.0, 50.0))

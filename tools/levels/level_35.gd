extends LevelPlan
## Level 35 „Zerscherter Ring“, Hauptlevel: eingestürzter Wartungsring in einem riesigen
## Aufzugsschacht. Steckengebliebene Kabine, zerrissene Ringstege um die glühende
## Aufzugssäule, Schwerlastkran, verschüttete Abstiegsroute, unterer Ring als Arena.

const MIST := Color(0.70, 0.84, 1.0)
const EMBER := Color(1.0, 0.62, 0.28)
const ROCK := Color(0.50, 0.54, 0.58)
const STEEL := Color(0.72, 0.76, 0.80)
const RING := 30.0
## Schiene des Ringkrans, siehe boss_35_ring_crane.gd.
const RAIL := 17.0
const RAIL_HEIGHT := 13.2

var _shaft := Vector3.ZERO


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 35, Vector3(0, 0, 14), -50.0)
	route.support = LevelRoute.Support.ROCK
	route.stone = ROCK
	route.wall = STEEL * 0.7
	route.accent = AMBER
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.66
	baker.min_sky = 0.40
	baker.damp = 0.8
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.15, 0.155, 0.16, 0.32)
	baker.wet = 1.0

	_cabin()
	route.deck(6)
	_forecourt()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	_shaft = route.position - route.right() * RING
	_torn_arc(0.46, 0.0)
	_torn_arc(0.32, -0.3)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(1.9)
	route.arc(RING, 0.30)
	route.support = LevelRoute.Support.ROCK
	_wreck_deck()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	_torn_arc(0.40, -0.25)
	route.support = LevelRoute.Support.TRESTLE
	route.stairs(-3.8)
	route.deck(8)
	route.support = LevelRoute.Support.ROCK
	_crane_deck()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	for k in 3:
		route.gap(2.1, [0.3, -0.25, 0.2][k])
		route.slab(4.8, 0.0, 26.0)
	route.gap(2.1)
	route.support = LevelRoute.Support.ROCK
	_buried_ledge()
	route.checkpoint()
	route.stairs(-3.8)
	route.tunnel(22, PackedVector2Array(), 4.0, AMBER)
	route.stairs(-3.8)
	route.deck(6)
	_lower_deck()
	route.checkpoint()
	route.support = LevelRoute.Support.TRESTLE
	route.broken_deck(24, 1)
	route.checkpoint(-2.0)
	_arena()
	_column()
	_walls()
	_finish(baker)


## Bogen mit Riss am Ende: verbogene Träger und Bewehrung ragen in die Lücke.
func _torn_arc(turn: float, rise: float) -> void:
	route.arc(RING, turn)
	var from := route.position
	route.gap(2.15, rise)
	for part: Array in [[from, 0.0], [route.position, PI]]:
		g.push(part[0], route.yaw + part[1])
		for x: float in [-2.3, -0.8, 1.1, 2.5]:
			works.beam(Vector3(x, -0.7, 0.4), Vector3(x + 0.25, -1.3 - absf(x) * 0.3, -1.3), 0.18, DARK * 0.7)
		g.pop()
	# Träger vom Ring zur Schachtwand
	var out := (from - _shaft) * Vector3(1, 0, 1)
	out = out.normalized()
	for lift: float in [-1.0, -7.0]:
		works.beam(from - route.forward() * 2.0 + Vector3.DOWN * 0.9, from - route.forward() * 2.0 + out * 26.0 + Vector3.UP * lift * 2.0, 0.8, DARK, false, Surface.ARMOR)


## Die steckengebliebene Kabine des letzten Aufzugs.
func _cabin() -> void:
	route.has_railing = false
	var center := route.platform(17, 11, 0, 0.0, false)
	route.has_railing = true
	g.push(center, route.yaw)
	var tone := STEEL * 0.62
	for x: float in [-1.0, 1.0]:
		var a := Vector3(x * 5.3, 0, 8.3)
		var b := Vector3(x * 5.3, 0, -8.3)
		station.wall(a, b, 5.0, [Vector4(2.4, 4.6, 1.6, 3.9), Vector4(9.6, 4.6, 1.6, 3.9)], tone, Surface.ARMOR, 0.6)
		for z: float in [3.6, -3.6]:
			g.quad(Surface.PANE, Vector3(x * 5.3, 1.6, z + 2.3 * x), Vector3(x * 5.3, 1.6, z - 2.3 * x), Vector3(x * 5.3, 3.9, z - 2.3 * x), Vector3(x * 5.3, 3.9, z + 2.3 * x), Color(EMBER * 0.35, 0.22), 9.0)
		crust.alarm(Vector3(x * 4.7, 3.6, 7.0), PI)
		# Führungsschienen im Schacht
		for z: float in [9.4, -9.4]:
			g.box(Surface.STEEL, Vector3(x * 6.6, 8.0, z), Vector3(0.7, 90.0, 0.9), 0.05, false, DARK * 0.7)
		g.box(Surface.ARMOR, Vector3(x * 6.5, 2.0, 0), Vector3(1.2, 1.4, 14.0), 0.2, false, YELLOW * 1.1)
	station.wall(Vector3(-5.3, 0, 8.3), Vector3(5.3, 0, 8.3), 5.0, [], tone, Surface.ARMOR, 0.6)
	station.ceiling(Vector3(0, 5.0, 0), Vector2(11.4, 17.2), 8.6, MIST, 70.0)
	mantle.gate(Vector3(0, 0, -8.4), 0.0, 6.4, 4.8, 0.86, RED, tone * 1.2)
	works.grate(Vector3(0, 0, 0), Vector2(3.0, 11))
	kit.console(Vector3(-4.2, 0, 1.6), PI * 0.5, 1.8, RED)
	kit.crate_stack(Vector3(3.6, 0, 6.2), 0.2, false)
	kit.crate(Vector3(-3.6, 0, 6.6), 0.8)
	for k in 6:
		var x := -3.0 + k * 1.2
		kit.cable(Vector3(x, 6.0, 0.0), Vector3(x * 0.6, 46.0, 0.6 * sin(k)), 0.0, 0.09)
	g.pop()


## Felsvorsprung vor dem Schacht: Schleusentor im Berg, rote Lampen (Vorlagenbild links).
func _forecourt() -> void:
	var center := route.platform(20, 20, 0, 0.0, false)
	g.push(center, route.yaw)
	g.push(Vector3(16.6, 0, 1.0), -PI * 0.5)
	mantle.gate(Vector3.ZERO, 0.0, 8.0, 6.6, 0.0, RED, STEEL * 0.8)
	works.platform(Vector3(0, 0, 3.6), Vector2(11, 6.4), 0.8)
	g.pop()
	for part: Array in [[Vector3(25.0, 3, -9.0), Vector3(16, 34, 13)], [Vector3(25.0, 5, 12.0), Vector3(16, 38, 14)], [Vector3(27.0, 20, 1.0), Vector3(18, 22, 20)]]:
		kit.boulder(part[0], part[1], ROCK, 3)
	kit.pipe([Vector3(9.6, 4.4, 9.0), Vector3(16.4, 9.6, 6.0), Vector3(16.6, 9.6, -5.0), Vector3(9.8, 3.6, -9.4)], 0.45, YELLOW)
	kit.crate_stack(Vector3(7.6, 0, 7.4), 0.2)
	kit.crate(Vector3(-7.8, 0, -7.6), 0.9)
	kit.barrier(Vector3(3.0, 0, -4.4), 0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(3.2, 13))
	works.floodlight(Vector3(8.2, 0, -7.8), 0.7, 8.0, MIST)
	for z: float in [8.6, -8.6]:
		crust.alarm(Vector3(-8.8, 0, z), PI * 0.5)
	depths.puddle(Vector3(-3.6, 0.02, 3.0), 2.6, 1.5, 0.4, MIST * 0.3)
	g.pop()


## Aufgerissene Plattform, über der ein Kran im Schacht hängt.
func _wreck_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(21, 21, 0, 0.0, false)
	g.push(center, yaw)
	works.beam(Vector3(-9.0, 0.4, 6.0), Vector3(-2.4, 5.4, 9.8), 0.7, DARK * 0.8, true, Surface.ARMOR)
	works.beam(Vector3(7.4, 0.3, -8.4), Vector3(10.4, 6.6, -2.0), 0.6, DARK * 0.8, true, Surface.ARMOR)
	kit.rubble(Vector3(-7.4, 0, 6.8), 2.2, 12, 0.8)
	kit.crate_stack(Vector3(7.8, 0, 7.6), 0.4)
	kit.barrier(Vector3(-4.4, 0, -2.6), -0.5, 3.0)
	kit.barrier(Vector3(4.6, 0, 2.0), 0.6, 3.0)
	works.hanging_load(Vector3(-15.0, 26.0, 3.0), 21.0)
	works.hanging_load(Vector3(-19.0, 30.0, -8.0), 17.0)
	works.grate(Vector3(1.0, 0, -4.0), Vector2(3.0, 8))
	crust.alarm(Vector3(9.4, 0, -9.4), PI)
	depths.puddle(Vector3(2.0, 0.02, 6.0), 2.4, 1.7, 1.2, MIST * 0.3)
	g.pop()


## Krandeck: gelber Schwerlastkran mit Leitstand.
func _crane_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, -1, 0.0, false)
	g.push(center, yaw)
	works.crane(Vector3(16.6, -12.0, 5.0), 1.1, 30.0, 26.0, 12.0)
	mantle.control_room(Vector3(1.5, 0, -12.6), 0.0, 12.0, 3.6, AMBER)
	g.box(Surface.ARMOR, Vector3(1.5, -8.0, -16.5), Vector3(13, 16, 8), 0.4, false, DARK * 0.9)
	for x: float in [-3.0, 6.0]:
		kit.console(Vector3(x, 0, -10.4), 0.0, 2.4, AMBER)
	kit.crate_stack(Vector3(9.4, 0, 9.4), 0.3)
	crust.container(Vector3(-9.6, 0, 8.0), 0.12, STEEL * 0.5, Vector3(2.6, 2.6, 5.4))
	kit.paint_ring(Vector3.ZERO, 6.6, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(5.0, 5.0))
	works.beacon(Vector3(10.8, 0, -4.0))
	works.floodlight(Vector3(10.6, 0, 3.0), 1.4, 8.0, MIST)
	g.pop()


## Vorsprung, auf dem Geröll die Abstiegsroute versperrt.
func _buried_ledge() -> void:
	var yaw := route.yaw
	var center := route.platform(22, 22, 0, 0.0, false)
	g.push(center, yaw)
	for part: Array in [[Vector3(-16.0, 2, 2), Vector3(13, 26, 22)], [Vector3(16.5, 1, -3), Vector3(13, 22, 22)]]:
		kit.boulder(part[0], part[1], ROCK, 3)
	kit.rubble(Vector3(-8.0, 0, -7.4), 2.6, 14, 1.2)
	kit.rubble(Vector3(8.2, 0, -8.0), 2.4, 12, 1.1)
	kit.boulder(Vector3(8.6, 0.6, 7.8), Vector3(3.4, 2.4, 3.0), ROCK * 0.9, 2)
	works.beam(Vector3(-8.8, 0.3, 4.0), Vector3(-6.0, 6.0, 9.6), 0.6, YELLOW, true)
	crust.alarm(Vector3(-4.0, 0, -9.8), PI)
	crust.alarm(Vector3(4.0, 0, -9.8), PI)
	kit.barrier(Vector3(3.4, 0, 1.6), 0.3, 3.0)
	works.grate(Vector3(0, 0, 2.0), Vector2(3.0, 9))
	g.pop()


## Untere Wartungsebene mit Rohren und dem Zugang zum Ring des Krans.
func _lower_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 23, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		mantle.pressure_tank(Vector3(x * 16.6, -4.0, 0), 0.0, 16.0, 3.2, AMBER, STEEL * 0.8)
		kit.pipe([Vector3(x * 13.0, 5.4, 12.0), Vector3(x * 12.4, 5.4, 4.0), Vector3(x * 13.4, 7.4, -4.0), Vector3(x * 12.6, 7.4, -13.0)], 0.6, YELLOW)
		kit.crate_stack(Vector3(x * 9.4, 0, 9.0), x * 0.3, x > 0.0)
		crust.alarm(Vector3(x * 9.8, 0, -10.4), PI)
		mantle.bastion(Vector3(x * 24.0, -22, -6), -x * PI * 0.5, Vector3(22, 44, 9), AMBER, DARK * 1.2)
	station.robot_arm(Vector3(-8.0, 7.6, -9.4), Vector3(-6.2, 1.6, -5.0), true)
	kit.barrier(Vector3(4.6, 0, -1.6), -0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	kit.paint_ring(Vector3.ZERO, 6.4, 0.3, 0, TAU, HAZARD)
	g.pop()


## Unterer Wartungsring: über der Arena läuft die Schiene des Ringkrans.
func _arena() -> void:
	var center := route.arena(33.0)
	g.push(center, route.yaw)
	mantle.arena_floor(33.0, MIST, false, RED)
	kit.paint_ring(Vector3.ZERO, RAIL, 2.0, 0, TAU, HAZARD)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(7, -34), Vector2(10, -16), Vector2(30, -5), Vector2(34.4, -0.6), Vector2(34.4, 1.1)], 44, DARK * 0.8)
	crust.parapet(33.4, 9.0, STEEL * 0.55, WHITE)
	# Schiene mit Tragring und Auslegern zu den Pfeilern
	mantle.torus(Surface.STEEL, Vector3(0, RAIL_HEIGHT, 0), RAIL, 0.32, STEEL * 0.55, 80)
	mantle.torus(Surface.ARMOR, Vector3(0, RAIL_HEIGHT + 3.4, 0), RAIL + 3.4, 0.85, YELLOW * 1.2, 64)
	for k in 24:
		var a := TAU * k / 24.0
		var low := LevelGeometry.polar(RAIL + 0.5, a, RAIL_HEIGHT - 0.5)
		var out := LevelGeometry.polar(RAIL + 2.4, a, RAIL_HEIGHT - 0.7)
		works.beam(LevelGeometry.polar(RAIL, a, RAIL_HEIGHT - 0.2), low, 0.3, DARK * 0.8)
		works.beam(low, out, 0.3, DARK * 0.8)
		works.beam(out, LevelGeometry.polar(RAIL + 3.4, a, RAIL_HEIGHT + 3.2), 0.34, YELLOW)
		if k % 3 == 0:
			var spot := LevelGeometry.polar(RAIL + 3.4, a + 0.13, RAIL_HEIGHT + 2.5)
			var side := LevelGeometry.polar(0.8, a + 0.13 + PI * 0.5)
			kit.light_strip(spot - side, spot + side, Vector3.DOWN, RED if k % 2 else MIST, 34.0, 0.4, 24.0)
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		var foot := LevelGeometry.polar(41.0, a, -26.0)
		mantle.buttress(foot, LevelGeometry.polar(37.0, a, 27.0), Vector2(4.6, 6.0), Vector2(3.0, 4.0), atan2(-cos(a), -sin(a)), DARK * 1.3, false)
		works.beam(LevelGeometry.polar(37.4, a, 21.0), LevelGeometry.polar(RAIL + 3.4, a, RAIL_HEIGHT + 3.4), 1.0, YELLOW, false, Surface.ARMOR)
		works.beam(LevelGeometry.polar(38.2, a, 9.0), LevelGeometry.polar(RAIL + 8.0, a, RAIL_HEIGHT + 5.6), 0.5, DARK)
		g.add_lamp(LevelGeometry.polar(29.0, a, 8.0), MIST, 170.0, 30.0)
	# Zerrissener oberer Ring
	for part: Vector2 in [Vector2(0.3, 1.9), Vector2(2.4, 3.4), Vector2(3.9, 5.6)]:
		g.ring(Surface.PLATES, 36.0, 42.0, 27.0, 27.8, part.x, part.y, 22, false, STEEL * 0.55)
		var rail := PackedVector3Array()
		for k in 13:
			rail.append(LevelGeometry.polar(36.4, lerpf(part.x, part.y, k / 12.0), 27.8))
		kit.railing(rail, YELLOW)
	for k in 5:
		works.hanging_load(LevelGeometry.polar(37.0, 1.1 + k * 1.21, 40.0), 16.0 + k * 1.5)
	works.light_shaft(Vector3(0, 0, 0), 60.0, 26.0, Color(0.06, 0.075, 0.09), Color(0.20, 0.25, 0.30))
	g.add_lamp(Vector3(0, 26, 0), Color(0.80, 0.90, 1.0), 640.0, 64.0)
	g.add_lamp(Vector3(0, 9, -20), EMBER, 200.0, 40.0)
	mantle.arena_props(33.0, 6, AMBER)
	g.pop()


## Glühende Aufzugssäule in der Mitte des Schachts, umgeben von zerbrochenen Ringen.
func _column() -> void:
	mantle.lift_column(_shaft, 8.0, route.base, _shaft.y + 74.0, EMBER, 15, 13.0)
	g.push(_shaft)
	for part: Array in [[19.0, 0.4, 2.7], [19.0, 3.3, 5.4], [40.0, 1.0, 4.4], [40.0, 4.9, 6.2], [-17.0, 0.0, 1.8], [-17.0, 2.5, 5.2], [-33.0, 3.4, 6.1]]:
		var from: float = part[1]
		var to: float = part[2]
		g.ring(Surface.PLATES, 26.0, 32.0, part[0] - 0.8, part[0], from, to, 26, false, STEEL * 0.5)
		for edge: float in [26.0, 32.0]:
			g.ring(Surface.STEEL, edge - 0.2, edge + 0.2, part[0] - 1.3, part[0] + 0.05, from, to, 26, false, DARK * 0.8)
			var rail := PackedVector3Array()
			for k in 13:
				rail.append(LevelGeometry.polar(edge + (0.3 if edge < 30.0 else -0.3), lerpf(from, to - 0.12, k / 12.0), part[0]))
			kit.railing(rail, YELLOW)
		for k in 5:
			var a := lerpf(from, to, (k + 0.5) / 5.0)
			works.beam(LevelGeometry.polar(9.0, a, part[0] - 5.0), LevelGeometry.polar(26.4, a, part[0] - 0.9), 0.6, DARK, false, Surface.ARMOR)
			var spot := LevelGeometry.polar(29.0, a, part[0] - 0.86)
			var side := LevelGeometry.polar(1.0, a + PI * 0.5)
			kit.light_strip(spot - side, spot + side, Vector3.DOWN, MIST if k % 2 else RED, 22.0, 0.4, 22.0)
	for k in 9:
		var a := TAU * k / 9.0 + 0.2
		var top := LevelGeometry.polar(20.0 + (k % 3) * 5.0, a, 48.0)
		kit.cable(top, top + Vector3(0, -30.0 - (k % 4) * 9.0, 0), 0.0, 0.10)
	for k in 6:
		g.add_lamp(LevelGeometry.polar(22.0, TAU * k / 6.0, 6.0), MIST, 200.0, 40.0)
	g.pop()


func _walls() -> void:
	var box := mantle.enclose(route, 27.0, 118.0, Surface.ROCK, 0.24, 9.0, ROCK, -1, true)
	var wide := box.grow(12.0)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 3.0 * sin(x * 0.07) + 3.0 * cos(z * 0.08), 8.0, ROCK * 0.6)
	var index := [0]
	_scatter(wide, 9, 19.0, 26.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			works.trestle(spot + Vector3.UP * 84.0, 84.0, Vector2(4.4, 4.4), yaw, YELLOW * 0.8)
		elif index[0] % 3 == 1:
			mantle.bastion(spot, yaw, Vector3(14, 58, 11), AMBER, DARK * 1.2)
		else:
			depths.mesa(spot + Vector3.UP * 56.0, 7.0, 60.0, roundi(spot.x), ROCK, 1.15))
	_scatter(wide, 7, 12.0, 20.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 130.0, 18.0, Color(0.05, 0.062, 0.075), Color(0.16, 0.20, 0.24))
		g.add_lamp(spot + Vector3.UP * 60.0, Color(0.74, 0.86, 1.0), 420.0, 60.0))

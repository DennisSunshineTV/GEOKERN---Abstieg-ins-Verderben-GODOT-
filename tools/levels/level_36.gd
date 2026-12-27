extends LevelPlan
## Level 36 „Druckschatten“: Druckschutztunnel aus geschichteten Panzerrippen. Zwischen
## blauen Schutzfeldern hindurch, vorbei an deformierten Druckkammern, bis zum Zugang der
## magnetischen Kontrollstation.

const BLUE := Color(0.26, 0.60, 1.0)
const COLD := Color(0.78, 0.90, 1.0)
const ROCK := Color(0.44, 0.47, 0.51)
const STEEL := Color(0.74, 0.77, 0.80)
## Röhre um den Weg: Halbmesser und Höhe der Achse über dem Boden.
const RADIUS := 15.5
const AXIS := 3.6


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 36, Vector3(0, 0, 15), -36.0)
	route.support = LevelRoute.Support.NONE
	route.stone = ROCK
	route.wall = STEEL * 0.6
	route.accent = BLUE
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.66
	baker.min_sky = 0.40
	baker.damp = 0.8
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.15, 0.15, 0.155, 0.34)
	baker.wet = 1.0

	var from := route.position
	_entrance()
	route.deck(8)
	_gate_deck()
	route.checkpoint()
	_pressure_deck(38.0, [6.0, 19.0, 32.0], 1)
	_switch_deck()
	route.checkpoint()
	_pipe(from + route.forward() * -4.0, route.yaw, from.distance_to(route.position) + 8.0)
	route.support = LevelRoute.Support.PIER
	route.stairs(-2.85)
	route.broken_deck(18, 1)
	_generator_deck()
	route.checkpoint()
	route.support = LevelRoute.Support.NONE
	from = route.position
	_pressure_deck(36.0, [5.0, 18.0, 31.0], 2)
	_service_deck()
	route.checkpoint()
	_pressure_deck(28.0, [8.0, 21.0], 1)
	_pipe(from + route.forward() * 3.0, route.yaw, from.distance_to(route.position) - 4.0)
	route.support = LevelRoute.Support.PIER
	_lock_deck()
	route.tunnel(18, LevelIndustry.chamfer(8.4, 7.0, 2.4), 4.0, BLUE)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


# --- Panzerröhre ----------------------------------------------------------------

func _at_ring(angle: float, radius: float, z: float) -> Vector3:
	return Vector3(cos(angle) * radius, AXIS + sin(angle) * radius, z)


## Große Röhre von [param from] nach vorn: Haut, Rippen, Wabenfelder und Leitungen.
func _pipe(from: Vector3, yaw: float, length: float) -> void:
	g.push(from, yaw)
	var around := 28
	var fields := roundi(length / 8.0)
	var step := length / fields
	for i in around:
		var a := TAU * i / around
		var b := TAU * (i + 1) / around
		for j in fields:
			var tone := STEEL * (0.50 if (i + j) % 3 else 0.60)
			g.quad(Surface.ARMOR, _at_ring(a, RADIUS, -(j + 1) * step), _at_ring(a, RADIUS, -j * step), _at_ring(b, RADIUS, -j * step), _at_ring(b, RADIUS, -(j + 1) * step), tone)
	for j in fields + 1:
		_rib(-j * step, 0.85, RADIUS - 1.5, STEEL * 0.8)
		if j < fields:
			# Dünnere Zwischenrippen: geschichteter Panzer
			_rib(-(j + 0.32) * step, 0.35, RADIUS - 0.8, DARK * 0.8)
			_rib(-(j + 0.68) * step, 0.35, RADIUS - 0.8, DARK * 0.8)
			_panels(-(j + 0.5) * step, j)
		if j % 2 == 1:
			for k in 20:
				var a := TAU * (k + 0.1) / 20.0
				var b := TAU * (k + 0.9) / 20.0
				if sin((a + b) * 0.5) > -0.55:
					kit.light_strip(_at_ring(a, RADIUS - 1.56, -j * step), _at_ring(b, RADIUS - 1.56, -j * step), -_at_ring((a + b) * 0.5, 1.0, 0.0) + Vector3.UP * AXIS, BLUE, 16.0, 0.34, 20.0)
	for side: float in [-1.0, 1.0]:
		for part: Array in [[2.72, 0.55, YELLOW], [2.52, 0.36, DARK], [0.62 + PI, 0.7, DARK]]:
			var angle: float = part[0]
			var spot := _at_ring(angle, RADIUS - 2.4, 0.0)
			kit.pipe([Vector3(spot.x * side, spot.y, 0), Vector3(spot.x * side, spot.y, -length)], part[1], part[2])
	kit.pipe([Vector3(0, AXIS - RADIUS + 2.0, 0), Vector3(0, AXIS - RADIUS + 2.0, -length)], 1.1, STEEL * 0.5)
	# Kaltes Licht aus dem Scheitel, sonst verschwindet die Rundung im Dunkeln
	for j in roundi(length / 16.0):
		var z := -(j + 0.5) * 16.0
		kit.light_strip(Vector3(-1.6, AXIS + RADIUS - 1.7, z), Vector3(1.6, AXIS + RADIUS - 1.7, z), Vector3.DOWN, COLD, 90.0, 0.8, 34.0, j % 4 == 2)
	g.pop()


func _rib(z: float, half: float, low: float, color: Color) -> void:
	var around := 28
	for i in around:
		var a := TAU * i / around
		var b := TAU * (i + 1) / around
		g.quad(Surface.ARMOR, _at_ring(a, low, z - half), _at_ring(a, low, z + half), _at_ring(b, low, z + half), _at_ring(b, low, z - half), color)
		g.quad(Surface.ARMOR, _at_ring(a, low, z + half), _at_ring(a, RADIUS + 0.1, z + half), _at_ring(b, RADIUS + 0.1, z + half), _at_ring(b, low, z + half), color)
		g.quad(Surface.ARMOR, _at_ring(b, low, z - half), _at_ring(b, RADIUS + 0.1, z - half), _at_ring(a, RADIUS + 0.1, z - half), _at_ring(a, low, z - half), color)


## Waben in der Wand, auf jeder Seite drei übereinander. Einzelne sind ausgefallen.
func _panels(z: float, index: int) -> void:
	for side: float in [-1.0, 1.0]:
		for row in 3:
			var angle := 0.02 + row * 0.27
			var spot := _at_ring(angle, RADIUS - 0.35, z)
			spot.x *= side
			g.push(spot, -side * PI * 0.5)
			g.push(Vector3.ZERO, 0.0, angle)
			var is_dead := (index * 3 + row + int(side > 0.0)) % 5 == 2
			mantle.hexagon(Vector3.ZERO, 1.75, BLUE * (0.25 if is_dead else 1.0), 0.10 if is_dead else 0.5)
			if not is_dead and row == 1:
				g.add_lamp(Vector3(0, 0, 1.6), BLUE, 60.0, 18.0)
			g.pop()
			g.pop()


## Steg unter Druck, mit Schutzfeldern an den Stellen [param domes].
func _pressure_deck(length: float, domes: Array, breaks: int) -> void:
	route.pressure(length * 0.5, length * 0.5 - 1.0)
	for ahead: float in domes:
		route.shelter(route.at(0, ahead), 3.3)
		g.push(route.at(0, ahead), route.yaw)
		_emitters(3.3)
		g.pop()
	var from := route.position
	var part := (length - breaks * 2.2) / (breaks + 1)
	for k in breaks + 1:
		route.deck(part, 0.0, 7.4)
		if k < breaks:
			route.gap(2.2)
	g.push(from, route.yaw)
	for k in roundi(length / 9.0):
		for x: float in [-1.0, 1.0]:
			works.beam(Vector3(x * 3.4, -1.2, -4.0 - k * 9.0), Vector3(x * 11.6, -5.2, -4.0 - k * 9.0), 0.5, DARK, false, Surface.ARMOR)
	g.pop()


## Projektoren am Rand eines Schutzfelds.
func _emitters(radius: float) -> void:
	kit.paint_ring(Vector3.ZERO, radius, 0.22, 0, TAU, Color(0.35, 0.65, 1.0))
	for k in 4:
		var spot := LevelGeometry.polar(radius + 0.1, PI * 0.25 + PI * 0.5 * k)
		g.box(Surface.ARMOR, spot + Vector3.UP * 0.14, Vector3(0.44, 0.28, 0.44), 0.06, false, DARK)
		kit.light_strip(spot + Vector3(-0.12, 0.29, 0), spot + Vector3(0.12, 0.29, 0), Vector3.UP, BLUE, 5.0, 0.2, 7.0)


# --- Flächen --------------------------------------------------------------------

func _entrance() -> void:
	var center := route.platform(18, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.round_gate(Vector3(0, 0, 9.4), PI, 5.0, BLUE, AMBER, STEEL * 0.8)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 13))
	kit.crate_stack(Vector3(5.6, 0, 6.0), 0.3)
	kit.console(Vector3(-6.2, 0, -5.4), PI * 0.5, 2.0, BLUE)
	for x: float in [-1.0, 1.0]:
		kit.bollard(Vector3(x * 7.0, 0, -8.0), 1.9, BLUE)
	depths.puddle(Vector3(-2.8, 0.02, 4.0), 2.2, 1.6, 0.6, BLUE * 0.22)
	g.pop()


## Hinter der Schleuse: erste Wachen zwischen Kisten und Pumpen.
func _gate_deck() -> void:
	var center := route.platform(20, 20, 0, 0.0, false)
	g.push(center, route.yaw)
	works.grate(Vector3(0, 0, 1.0), Vector2(4.0, 12))
	kit.barrier(Vector3(-4.6, 0, 2.6), 0.5, 3.0)
	kit.barrier(Vector3(4.8, 0, -3.0), -0.4, 3.0)
	kit.crate_stack(Vector3(7.8, 0, 7.4), 0.2)
	mantle.piston(Vector3(-8.0, -1.0, -7.4), 0.9, 7.0, 0.55)
	mantle.piston(Vector3(8.0, -1.0, -7.4), 0.9, 7.0, 0.45)
	kit.paint_ring(Vector3.ZERO, 6.0, 0.3, 0, TAU, HAZARD)
	_posts(8.6)
	g.pop()


func _posts(reach: float) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			kit.bollard(Vector3(x * reach, 0, z * reach), 2.2, BLUE)


## Fläche mit vier Schutzfeldern, von denen immer nur eines hält.
func _switch_deck() -> void:
	route.pressure(12.0, 14.0)
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, route.yaw)
	for k in 4:
		var spot := LevelGeometry.polar(7.6, PI * 0.25 + PI * 0.5 * k)
		g.push(spot)
		_emitters(3.5)
		g.pop()
		route.shelter(g.to_world(spot), 3.5, true)
	works.grate(Vector3.ZERO, Vector2(4.0, 4.0))
	kit.paint_ring(Vector3.ZERO, 11.0, 0.3, 0, TAU, HAZARD)
	for x: float in [-1.0, 1.0]:
		crust.alarm(Vector3(x * 11.0, 0, 11.0), PI)
	g.pop()


## Druckkammer mit den beschädigten Schutzgeneratoren: Der Panzer ist eingedrückt.
func _generator_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(26, 26, 1, 0.0, false)
	g.push(center, yaw)
	mantle.pressure_tank(Vector3(-19.0, -1.0, 2.0), 0.0, 20.0, 4.6, BLUE, STEEL * 0.8)
	mantle.pressure_tank(Vector3(0.0, -2.0, -20.0), PI * 0.5, 20.0, 4.6, BLUE, STEEL * 0.8)
	for k in 5:
		# Verbogene Spanten einer zerdrückten Kammer
		var x := -12.0 + k * 1.6
		works.beam(Vector3(x, 0.0, -12.6), Vector3(x + 1.4 * sin(k * 1.9), 5.0, -11.6 - (k % 2)), 0.45, STEEL * 0.6, false, Surface.ARMOR)
		works.beam(Vector3(x + 1.4 * sin(k * 1.9), 5.0, -11.6 - (k % 2)), Vector3(x - 1.0, 9.0, -14.0), 0.45, STEEL * 0.6, false, Surface.ARMOR)
	mantle.coil(Vector3(10.4, 0, -10.4), 1.0, 5.0, BLUE, 6)
	mantle.coil(Vector3(-10.4, 0, 9.8), 1.0, 5.0, BLUE, 6)
	kit.barrier(Vector3(3.4, 0, 5.0), 0.3, 3.0)
	kit.crate_stack(Vector3(9.8, 0, 10.0), 0.4)
	crust.cable_bundle([Vector3(-9.6, 0, 8.8), Vector3(-5.0, 0, 3.0), Vector3(1.0, 0, 1.4), Vector3(9.0, 0, -9.0)])
	works.grate(Vector3(0, 0, 0), Vector2(6.0, 6.0))
	kit.paint_ring(Vector3.ZERO, 7.4, 0.36, 0, TAU, HAZARD)
	works.floodlight(Vector3(11.0, 0, 5.0), 1.9, 8.0, COLD)
	g.pop()


## Quartier der Wartungseinheiten.
func _service_deck() -> void:
	var center := route.platform(22, 21, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		station.robot_arm(Vector3(x * 9.4, 6.4, 2.0), Vector3(x * 6.6, 1.5, 0.5), x > 0.0)
		station.shelf(Vector3(x * 9.4, 0, 6.6), -x * PI * 0.5, 5.0, 3)
		kit.barrier(Vector3(x * 4.8, 0, -4.4), x * 0.5, 3.0)
	station.drone(Vector3(-8.0, 0, -7.6), 0.6)
	kit.crate_stack(Vector3(8.2, 0, -7.8), 0.1)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	g.pop()


## Vorraum der magnetischen Kontrollstation.
func _lock_deck() -> void:
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.round_gate(Vector3(0, 0, -12.4), 0.0, 4.8, BLUE, RED, STEEL * 0.9)
	for x: float in [-1.0, 1.0]:
		mantle.bastion(Vector3(x * 19.0, -20, -8), -x * 0.4, Vector3(15, 38, 10), BLUE, DARK * 1.3)
		mantle.coil(Vector3(x * 9.8, 0, 9.6), 1.0, 5.0, BLUE, 6)
		kit.console(Vector3(x * 7.4, 0, -9.0), 0.0, 2.4, BLUE)
		kit.barrier(Vector3(x * 5.0, 0, 1.0), x * 0.4, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	kit.paint_ring(Vector3.ZERO, 6.6, 0.36, 0, TAU, HAZARD)
	g.pop()


## Runde Druckhalle: gepanzerte Wände mit blauen Waben, darüber geschichtete Ringe.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, BLUE, false, COLD)
	var sides := 24
	var width := 2.0 * 34.0 * tan(PI / sides) + 0.1
	for k in sides:
		var a := PI * 0.5 + TAU * k / sides
		var is_gate := k == 0
		g.push(LevelGeometry.polar(34.4, a), atan2(-cos(a), -sin(a)))
		var bottom := 7.4 if is_gate else -4.0
		g.box(Surface.ARMOR, Vector3(0, (17.0 + bottom) * 0.5, 0), Vector3(width, 17.0 - bottom, 1.4), 0.2, true, STEEL * (0.52 if k % 2 else 0.62))
		g.box(Surface.ARMOR, Vector3(width * 0.5, 6.5, 0.9), Vector3(1.1, 21.0, 1.1), 0.25, false, DARK * 0.8)
		if not is_gate:
			var is_dead := k % 7 == 3
			mantle.hexagon(Vector3(0, 4.6, 0.86), 2.3, BLUE * (0.2 if is_dead else 1.0), 0.08 if is_dead else 0.45)
			mantle.hexagon(Vector3(0, 10.4, 0.86), 1.6, BLUE * (0.2 if k % 5 == 1 else 1.0), 0.08 if k % 5 == 1 else 0.45)
			if k % 2 == 0:
				g.add_lamp(Vector3(0, 5.0, 3.0), BLUE, 120.0, 24.0)
		g.pop()
	for part: Array in [[33.0, 15.6, 1.4], [30.0, 19.0, 1.2], [26.0, 22.4, 1.1], [21.0, 25.4, 1.0]]:
		mantle.torus(Surface.ARMOR, Vector3(0, part[1], 0), part[0], part[2], STEEL * 0.7, 56)
		mantle.torus(Surface.GLOW, Vector3(0, part[1] - 1.1, 0), part[0] - 1.0, 0.13, Color(BLUE, 1.0), 56)
	for k in 12:
		var a := TAU * (k + 0.5) / 12.0
		works.beam(LevelGeometry.polar(33.4, a, 15.6), LevelGeometry.polar(20.6, a, 26.0), 0.9, DARK, false, Surface.ARMOR)
	g.ring(Surface.ARMOR, 7.0, 36.0, 27.0, 28.4, 0, TAU, 36, false, DARK * 0.8)
	for k in 8:
		var a := TAU * k / 8.0
		var spot := LevelGeometry.polar(17.0, a, 26.6)
		var side := LevelGeometry.polar(1.6, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, Vector3.DOWN, COLD, 80.0, 0.9, 40.0)
	g.add_lamp(Vector3(0, 21, 0), COLD, 460.0, 56.0)
	works.light_shaft(Vector3.ZERO, 27.0, 13.0, Color(0.03, 0.05, 0.08), Color(0.12, 0.18, 0.26))
	mantle.arena_props(31.0, 5, BLUE)
	g.pop()


func _cavern() -> void:
	var box := mantle.enclose(route, 34.0, 78.0, Surface.ROCK, 0.0, 8.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 45, box.position.z - 45, box.size.x + 90, box.size.z + 90)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.4 * sin(x * 0.08) + 2.4 * cos(z * 0.07), 8.0, ROCK * 0.6)
	var index := [0]
	_scatter(box.grow(12.0), 8, 24.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 2 == 0:
			mantle.bastion(spot, yaw, Vector3(14, 44, 11), BLUE, DARK * 1.2)
		else:
			depths.mesa(spot + Vector3.UP * 42.0, 7.0, 46.0, roundi(spot.x), ROCK, 1.15)
		g.add_lamp(spot + Vector3.UP * 34.0, COLD, 260.0, 48.0))

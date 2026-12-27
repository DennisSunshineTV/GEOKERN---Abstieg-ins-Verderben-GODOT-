extends LevelPlan
## Level 38 „Die blinde Kammer“: fast dunkle Höhle mit zerstörten Sensoranlagen. Schmale
## Wartungsbrücken, runde Stollen, Leuchtmarkierungen. Hinter schwarzem Fels liegt der
## vergessene Bunker. Das nötige Licht trägt die Figur selbst, siehe LightScanner.

const PALE := Color(0.90, 0.95, 1.0)
const ROCK := Color(0.42, 0.43, 0.45)
const STEEL := Color(0.66, 0.67, 0.68)
const OLD_RAIL := Color(0.60, 0.44, 0.13)
## Höhe der Höhlendecke über dem Boden.
const CEILING := 62.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 38, Vector3(0, 0, 15), -34.0)
	route.support = LevelRoute.Support.TRESTLE
	route.accent = WHITE
	route.rail = OLD_RAIL
	kit.rail = OLD_RAIL
	route.stone = ROCK
	route.wall = STEEL * 0.5
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.68
	baker.min_sky = 0.44
	baker.damp = 0.9
	baker.dress = LevelDresser.mine()
	baker.dress.stone_tint = Color(0.62, 0.63, 0.65)
	baker.dress.drift_tint = Color(0.42, 0.42, 0.43)
	baker.ground_cover = Color(0.11, 0.115, 0.115, 0.36)
	baker.wet = 1.0

	_threshold()
	route.tunnel(16, LevelIndustry.arch(4.6, 2.4), 4.0, WHITE)
	_sensor_deck()
	route.checkpoint()
	_lamps(24.0)
	route.deck(24, -0.8, 3.4)
	route.broken_deck(18, 1)
	_gallery()
	route.checkpoint()
	route.tunnel(22, LevelIndustry.arch(4.6, 2.4), 4.0, WHITE)
	route.gap(2.1)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(2.1)
	route.deck(5)
	route.gap(2.1)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(2.0)
	_nest()
	route.checkpoint()
	var hub := route.arc(20.0, -PI * 0.5, 4.4)
	_dead_sensor(Vector3(hub.x, route.base, hub.z), hub.y + 9.0 - route.base, 0.4)
	route.stairs(3.8)
	_beacon_field()
	route.checkpoint()
	_lamps(22.0)
	route.broken_deck(22, 2)
	route.deck(5)
	_bunker_front()
	route.checkpoint()
	route.tunnel(18, LevelIndustry.chamfer(7.6, 6.2, 1.8), 4.0, RED)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


# --- Bausteine ------------------------------------------------------------------

## Kleine Leuchtmarkierungen entlang des nächsten Stegs.
func _lamps(length: float) -> void:
	g.push(route.position, route.yaw)
	for k in floori(length / 6.0):
		var side := -1.0 if k % 2 == 0 else 1.0
		var spot := Vector3(side * 2.2, 0.3, -3.0 - k * 6.0)
		g.box(Surface.STEEL, spot + Vector3(side * 0.1, 0, 0), Vector3(0.16, 0.5, 0.5), 0.04, false, DARK * 0.6)
		kit.light_strip(spot + Vector3(-side * 0.02, 0.05, -0.16), spot + Vector3(-side * 0.02, 0.05, 0.16), Vector3(-side, 0, 0), RED if k % 4 == 3 else PALE, 9.0, 0.2, 9.0)
	g.pop()


## Mastleuchte: ein einzelner heller Fleck in der Dunkelheit.
func _lone_lamp(position: Vector3, height := 3.4, color := PALE) -> void:
	works.beam(position, position + Vector3.UP * height, 0.14, DARK * 0.6)
	g.box(Surface.STEEL, position + Vector3.UP * height, Vector3(0.9, 0.16, 0.36), 0.04, false, DARK * 0.6)
	kit.light_strip(position + Vector3(-0.34, height - 0.1, 0), position + Vector3(0.34, height - 0.1, 0), Vector3.DOWN, color, 34.0, 0.24, 15.0)


## Tropfstein, hängend oder stehend.
func _tooth(tip: Vector3, length: float, radius: float, hanging := true) -> void:
	var way := 1.0 if hanging else -1.0
	var profile := PackedVector2Array([Vector2(0.04, 0), Vector2(radius * 0.22, length * 0.30), Vector2(radius * 0.40, length * 0.58), Vector2(radius * 0.72, length * 0.84), Vector2(radius * 1.3, length)])
	g.push(tip, g.random.randf() * TAU, 0.0 if hanging else PI, g.random.randf_range(-0.05, 0.05) * way)
	mantle.lathe(Surface.ROCK, Vector3.ZERO, profile, 8, ROCK * g.random.randf_range(0.8, 1.1))
	g.pop()


## Gruppe von Tropfsteinen unter der Decke über [param center].
func _teeth(center: Vector3, reach: float, count: int, low := 12.0) -> void:
	for k in count:
		var spot := LevelGeometry.polar(g.random.randf_range(0.15, 1.0) * reach, g.random.randf() * TAU)
		var length := g.random.randf_range(14.0, 30.0)
		var top := route.base + CEILING
		var tip := maxf(center.y + low, top - length)
		_tooth(Vector3(center.x + spot.x, tip, center.z + spot.z), top - tip + 3.0, g.random.randf_range(1.6, 3.4))


## Umgeknickte Sensoranlage: Mast, zerbrochene Schüssel, ein letztes rotes Licht.
func _dead_sensor(foot: Vector3, height: float, yaw: float) -> void:
	g.push(foot, yaw)
	works.trestle(Vector3(0, height, 0), height, Vector2(3.4, 3.4), 0.0, STEEL * 0.6)
	works.platform(Vector3(0, height, 0), Vector2(5, 5), 0.5)
	crust.great_dish(Vector3(0, height, 0), 0.5, 4.6, RED)
	works.beam(Vector3(1.8, height, 1.0), Vector3(4.6, height + 5.0, 2.4), 0.3, STEEL * 0.6)
	crust.alarm(Vector3(-2.0, height, 2.0), 0.0)
	g.pop()


# --- Flächen --------------------------------------------------------------------

## Schleuse vom Polarknoten: Hier fallen die Sensoren aus.
func _threshold() -> void:
	route.support = LevelRoute.Support.ROCK
	var center := route.platform(17, 15, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 8.8), PI, 7.0, 5.8, 0.0, RED, STEEL * 0.8)
	works.grate(Vector3(0, 0, 0), Vector2(3.0, 11))
	kit.crate_stack(Vector3(5.2, 0, 5.4), 0.3)
	_lone_lamp(Vector3(-5.6, 0, -4.0))
	depths.puddle(Vector3(3.0, 0.02, -3.0), 2.2, 1.6, 0.4, PALE * 0.12)
	for part: Array in [[Vector3(13.0, 4, 0), Vector3(12, 24, 20)], [Vector3(-13.0, 3, 2), Vector3(12, 22, 20)]]:
		kit.boulder(part[0], part[1], ROCK, 3)
	g.pop()


## Zerstörte Sensoranlage mit dem Schrank, in dem der Lichtscanner liegt.
func _sensor_deck() -> void:
	var center := route.platform(21, 21, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.great_dish(Vector3(-8.0, 0, -7.4), 0.7, 3.4, RED)
	crust.servers(Vector3(8.8, 0, 3.0), -PI * 0.5, 3, WHITE, true)
	kit.console(Vector3(8.6, 0, -4.0), -PI * 0.5, 2.4, WHITE)
	kit.barrier(Vector3(-3.8, 0, 3.0), 0.5, 3.0)
	works.beam(Vector3(-9.4, 0.3, 2.0), Vector3(-5.8, 4.4, 8.6), 0.4, STEEL * 0.6, true)
	kit.rubble(Vector3(-7.6, 0, 6.6), 2.0, 10, 0.7)
	crust.cable_bundle([Vector3(8.0, 0, 2.0), Vector3(2.0, 0, 3.6), Vector3(-4.0, 0, -3.0), Vector3(-7.2, 0, -6.0)])
	works.grate(Vector3(0.6, 0, 0), Vector2(3.0, 13))
	_lone_lamp(Vector3(9.2, 0, 8.4))
	_lone_lamp(Vector3(-9.2, 0, -1.0))
	g.pop()
	_dead_sensor(g.to_world(center + Vector3(17.0, route.base - center.y, -13.0)), center.y + 5.0 - route.base, 2.2)


## Galerie an der Felswand, davor geht es ins Schwarze.
func _gallery() -> void:
	route.support = LevelRoute.Support.ROCK
	var yaw := route.yaw
	var center := route.platform(22, 21, 0, 0.0, false)
	g.push(center, yaw)
	for part: Array in [[Vector3(17.0, 3, 6.0), Vector3(14, 26, 14)], [Vector3(18.0, 5, -8.0), Vector3(15, 32, 16)]]:
		kit.boulder(part[0], part[1], ROCK, 3)
	station.shelf(Vector3(9.4, 0, 0.4), -PI * 0.5, 6.0, 3)
	kit.crate_stack(Vector3(8.0, 0, 7.8), 0.3)
	kit.barrier(Vector3(3.6, 0, 1.6), 0.4, 3.0)
	kit.barrier(Vector3(-4.6, 0, -3.8), -0.5, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(3.0, 13))
	_lone_lamp(Vector3(-9.2, 0, 8.8))
	crust.alarm(Vector3(-9.4, 0, -9.4), PI * 0.5)
	depths.puddle(Vector3(-2.6, 0.02, 4.6), 2.4, 1.7, 1.0, PALE * 0.12)
	g.pop()


## Nest der Maschinen: Hier verraten sie sich nur durch Licht und Geräusch.
func _nest() -> void:
	route.support = LevelRoute.Support.ROCK
	var center := route.platform(25, 25, 0, 0.0, false)
	g.push(center, route.yaw)
	for k in 5:
		var spot: Vector3 = [Vector3(-10.4, 0, 9.0), Vector3(10.6, 0, 7.4), Vector3(-10.8, 0, -6.0), Vector3(10.2, 0, -9.6), Vector3(-7.0, 0, -11.0)][k]
		_tooth(spot + Vector3.UP * (4.4 + k * 0.6), 5.0 + k * 0.6, 1.5, false)
	kit.barrier(Vector3(4.0, 0, -2.4), 0.5, 3.0)
	kit.barrier(Vector3(-3.8, 0, 3.0), 0.3, 3.0)
	works.grate(Vector3.ZERO, Vector2(4.0, 4.0))
	crust.alarm(Vector3(11.4, 0, 0.4), -PI * 0.5)
	_lone_lamp(Vector3(-11.4, 0, 2.0))
	kit.rubble(Vector3(9.0, 0, 11.0), 1.8, 9, 0.6)
	g.pop()


## Feld mit den drei Orientierungssendern.
func _beacon_field() -> void:
	route.support = LevelRoute.Support.TRESTLE
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		crust.signal_mast(Vector3(x * 12.0, 0, -11.6), 13.0, WHITE if x > 0.0 else RED)
		crust.servers(Vector3(x * 12.2, 0, 4.0), -x * PI * 0.5, 3, WHITE, x > 0.0)
		kit.barrier(Vector3(x * 5.0, 0, x * 3.0), x * 0.5, 3.0)
	kit.crate_stack(Vector3(10.6, 0, 10.6), 0.2)
	crust.cable_bundle([Vector3(-11.0, 0, 3.0), Vector3(-5.0, 0, 0.0), Vector3(1.0, 0, 1.6), Vector3(11.0, 0, -10.0)])
	works.grate(Vector3(0, 0, -8.0), Vector2(3.4, 8.0))
	works.grate(Vector3(0, 0, 8.0), Vector2(3.4, 8.0))
	kit.paint_ring(Vector3.ZERO, 7.0, 0.3, 0, TAU, HAZARD)
	_lone_lamp(Vector3(-12.0, 0, 11.8))
	_lone_lamp(Vector3(12.0, 0, -4.0))
	g.pop()
	_dead_sensor(g.to_world(center + Vector3(-22.0, route.base - center.y, 4.0)), center.y + 3.0 - route.base, 0.9)


## Schwarze Felswand mit dem versteckten Zugang zum Bunker.
func _bunker_front() -> void:
	route.support = LevelRoute.Support.ROCK
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, route.yaw)
	for part: Array in [[Vector3(-14.0, 6, -12), Vector3(17, 36, 15)], [Vector3(14.0, 5, -12.5), Vector3(17, 34, 15)], [Vector3(0, 17.0, -17.0), Vector3(20, 18, 14)], [Vector3(-18.0, 3, 5), Vector3(12, 22, 16)]]:
		kit.boulder(part[0], part[1], ROCK * 0.72, 3)
	mantle.gate(Vector3(0, 0, -12.6), 0.0, 7.8, 6.2, 0.9, RED, STEEL * 0.8)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 6.2, 2.4, -10.8), Vector3(2.6, 4.8, 2.0), 0.2, true, DARK * 0.8)
		crust.alarm(Vector3(x * 6.2, 4.8, -9.9), 0.0)
		kit.barrier(Vector3(x * 4.8, 0, -1.0), x * 0.4, 3.0)
	kit.console(Vector3(8.0, 0, -8.4), 0.0, 2.4, RED)
	kit.crate_stack(Vector3(-9.0, 0, 8.6), 0.3)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 14))
	_lone_lamp(Vector3(10.4, 0, 9.8))
	g.pop()


## Felskessel, in dem die Schattenlinse wartet. Die Lichttürme gehören zum Boss.
func _arena() -> void:
	var center := route.arena(32.0)
	g.push(center, route.yaw)
	mantle.arena_floor(32.0, PALE, false, RED)
	crust.parapet(32.4, 9.0, STEEL * 0.4, WHITE)
	for k in 4:
		var a := PI * 0.5 + TAU * (k + 0.5) / 4.0
		kit.paint_ring(LevelGeometry.polar(32.0 * 0.56, a), 2.0, 0.3, 0, TAU, HAZARD)
	for k in 13:
		var a := PI * 0.5 + TAU * (k + 1.0) / 14.0
		var tall := 26.0 + 7.0 * sin(k * 2.3)
		kit.boulder(LevelGeometry.polar(44.0, a, tall * 0.5 - 12.0), Vector3(20, tall + 14.0, 17), ROCK * 0.8, 3)
		if k % 3 == 1:
			var spot := LevelGeometry.polar(34.6, a, -0.4)
			g.push(spot, atan2(-cos(a), -sin(a)))
			crust.great_dish(Vector3.ZERO, 0.3, 3.6, RED if k % 2 else WHITE)
			g.pop()
		elif k % 3 == 2:
			crust.alarm(LevelGeometry.polar(33.6, a, 1.0), atan2(-cos(a), -sin(a)))
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		g.push(LevelGeometry.polar(31.0, a), atan2(-cos(a), -sin(a)))
		_lone_lamp(Vector3.ZERO, 4.0, PALE if k % 3 else RED)
		g.pop()
	works.light_shaft(Vector3.ZERO, 46.0, 9.0, Color(0.012, 0.014, 0.018), Color(0.045, 0.05, 0.06))
	g.add_lamp(Vector3(0, 28, 0), PALE, 230.0, 48.0)
	mantle.arena_props(32.0, 5, WHITE)
	g.pop()
	_teeth(center, 30.0, 16, 17.0)


func _cavern() -> void:
	var box := mantle.enclose(route, 26.0, CEILING + 4.0, Surface.ROCK, 0.0, 9.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 40, box.position.z - 40, box.size.x + 80, box.size.z + 80)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.6 * sin(x * 0.09) + 2.6 * cos(z * 0.08), 8.0, ROCK * 0.6)
	var wide := box.grow(6.0)
	_scatter(wide, 26, 9.0, 15.0, func(spot: Vector3, _yaw: float) -> void:
		var length := g.random.randf_range(14.0, 34.0)
		_tooth(Vector3(spot.x, route.base + CEILING - length, spot.z), length + 3.0, g.random.randf_range(2.0, 4.4))
		if g.random.randf() < 0.6:
			var stump := g.random.randf_range(8.0, 24.0)
			_tooth(Vector3(spot.x, route.base + stump, spot.z), stump + 2.0, g.random.randf_range(2.2, 4.0), false))
	var index := [0]
	_scatter(wide, 9, 15.0, 22.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			_dead_sensor(spot, g.random.randf_range(22.0, 36.0), yaw)
		else:
			depths.mesa(spot + Vector3.UP * 40.0, 6.0, 44.0, roundi(spot.x), ROCK * 0.8, 1.2)
		g.add_lamp(spot + Vector3.UP * 42.0, PALE, 90.0, 36.0))

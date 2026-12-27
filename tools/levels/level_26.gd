extends LevelPlan
## Level 26 „Kühladern“: links das Kühlwerk mit Kupferrohren und türkisem Wasser, rechts
## die offene Glut. Kühltürme, Ventilstation, Rohrhalle mit Ringleitung als Arena.

const STONE := Color(0.80, 0.77, 0.75)
const COPPER := Color(1.25, 0.62, 0.36)
const CREAM := Color(1.12, 1.06, 0.96)
const COOLANT := Color(0.10, 0.52, 0.52)
const STEAM := Color(0.13, 0.125, 0.12)
## Muss zu PIPE_RADIUS und PIPE_HEIGHT in boss_26_steam_weaver.gd passen.
const RING_PIPE := Vector2(0.76, 8.4)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 26, Vector3(0, 0, 12), -22.0)
	route.support = LevelRoute.Support.PIER
	route.stone = STONE
	route.stone_surface = Surface.MAGMA
	route.wall = CREAM
	baker.lamp_scale = 1.6
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.7
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.16, 0.145, 0.13, 0.34)
	baker.wet = 0.75

	_plant_front()
	route.platform(16, 18, 1)
	route.checkpoint()
	route.deck(26, 2.0, 5.0)
	_steam_side(26.0)
	route.platform(18, 18, 0)
	route.checkpoint()
	var tower := route.ring(6.0, 9.6, PI * 0.5, 1.0)
	_cooling_tower(tower, 6.02, 40.0)
	route.deck(18)
	_valve_station()
	route.checkpoint()
	route.stairs(-2.85)
	for k in 3:
		route.gap(2.0, 0.3)
		route.slab(4.4)
	route.gap(2.0)
	route.platform(16, 16, 1)
	route.checkpoint()
	route.broken_deck(28, 2)
	route.platform(16, 18, 0)
	g.push(route.position, route.yaw)
	_exchanger(Vector3(-15.0, -5, 6), PI * 0.5)
	_exchanger(Vector3(15.0, -5, 6), -PI * 0.5)
	g.pop()
	route.tunnel(22, PackedVector2Array(), 4.0, TEAL)
	route.checkpoint(-2.0)
	_arena()
	_gorge()
	_finish(baker)


## Wärmetauscher: heller Block mit dunklen Lamellen, aus dem Kühlwasser stürzt.
## Blickt nach +Z, der Fuß liegt im Ursprung.
func _exchanger(position: Vector3, yaw: float, with_water := true) -> void:
	g.push(position, yaw)
	g.box(Surface.CONCRETE, Vector3(0, 7.0, -2.4), Vector3(13.0, 16.0, 5.0), 0.7, true, CREAM)
	g.box(Surface.ARMOR, Vector3(0, 7.6, 0.2), Vector3(7.4, 9.4, 0.9), 0.3, false, DARK * 0.7)
	for k in 13:
		g.tube(Surface.STEEL, [Vector3(-3.4, 3.7 + k * 0.66, 0.75), Vector3(3.4, 3.7 + k * 0.66, 0.75)], 0.2, 7, DARK * 1.3)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 4.6, 7.6, 0.5), Vector3(1.4, 12.0, 1.6), 0.4, false, CREAM * 1.05)
		kit.light_strip(Vector3(x * 4.6, 5.0, 1.34), Vector3(x * 4.6, 9.8, 1.34), Vector3.BACK, AMBER, 16.0, 0.2, 14.0)
		g.tube(Surface.ARMOR, [Vector3(x * 6.6, 17.5, -2.0), Vector3(x * 6.6, 15.5, 0.6), Vector3(x * 6.6, 2.0, 0.6), Vector3(x * 6.6, 0.4, 3.0)], 0.95, 14, COPPER)
		for y: float in [3.0, 8.0, 13.0]:
			g.tube(Surface.STEEL, [Vector3(x * 6.6, y - 0.25, 0.6), Vector3(x * 6.6, y + 0.25, 0.6)], 1.14, 14, DARK)
	if with_water:
		depths.waterfall(Vector3(3.2, 0.2, 1.4), Vector3(-3.2, 0.2, 1.4), 3.2, COOLANT * 1.2)
		g.add_lamp(Vector3(0, 1.4, 3.2), Color(0.3, 0.95, 0.9), 50.0, 13.0)
	g.pop()


## Offene Rinne mit Kühlmittel neben dem Weg, entlang -Z.
func _coolant_channel(x: float, y: float, length: float, width := 6.0) -> void:
	g.box(Surface.CONCRETE, Vector3(x, y - 1.4, -length * 0.5), Vector3(width + 1.6, 1.4, length), 0.0, true, CREAM * 0.8)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x + side * (width * 0.5 + 0.4), y - 0.2, -length * 0.5), Vector3(0.8, 1.5, length), 0.12, true, CREAM)
	depths.water(Rect2(x - width * 0.5, -length, width, length), y - 0.25, COOLANT)
	for k in maxi(1, roundi(length / 12.0)):
		g.add_lamp(Vector3(x, y + 1.0, -length * (k + 0.5) / maxi(1, roundi(length / 12.0))), Color(0.3, 0.95, 0.9), 36.0, 12.0)


## Runder Kühlturm mit glühenden Schächten.
func _cooling_tower(foot: Vector3, radius: float, height: float) -> void:
	g.push(foot)
	mantle.lathe(Surface.CONCRETE, Vector3.ZERO, [Vector2(radius, route.base - foot.y), Vector2(radius, 5.4), Vector2(radius * 1.12, 6.2), Vector2(radius * 1.12, 8.0), Vector2(radius * 0.94, 8.8), Vector2(radius * 0.94, 20.0), Vector2(radius * 1.12, 21.0), Vector2(radius * 1.12, 23.0), Vector2(radius * 0.9, 24.0), Vector2(radius * 0.84, height)], 26, CREAM)
	for k in 8:
		var a := TAU * k / 8.0
		var out := LevelGeometry.polar(radius * 0.96, a)
		kit.light_strip(out + Vector3.UP * 10.0, out + Vector3.UP * 19.0, LevelGeometry.polar(1, a), AMBER, 26.0, 0.9, 18.0)
		works.beam(LevelGeometry.polar(radius * 1.02, a + PI / 8.0, 8.4), LevelGeometry.polar(radius * 1.02, a + PI / 8.0, 21.0), 0.5, CREAM * 0.9, false, Surface.CONCRETE)
	g.add_box_solid(Vector3(0, 6, 0), Vector3(radius * 1.6, 40, radius * 1.6))
	mantle.steam(Vector3(0, height, 0), 16.0, radius * 1.4, STEAM)
	g.pop()


## Vorplatz und Weg entlang des Kühlwerks (Vorlagenbild).
func _plant_front() -> void:
	route.platform(18, 18, 0, 0.0, false)
	g.push(route.position, route.yaw)
	depths.mesa(Vector3(3, -1.0, 12), 15.0, 21.0, 26, STONE, 1.3, Surface.MAGMA)
	for x: float in [-1.0, 1.0]:
		kit.boulder(Vector3(x * 14.0, 2, 14), Vector3(12, 22, 16), STONE, 3)
	kit.boulder(Vector3(0, 12, 17), Vector3(30, 12, 16), STONE, 3)
	kit.crate_stack(Vector3(6.8, 0, 14), 1.4)
	kit.crate_stack(Vector3(-6.8, 0, 12), 0.2, false)
	g.pop()
	var from := route.position
	route.deck(44, 0.0, 7.0)
	g.push(from, route.yaw)
	_coolant_channel(-8.6, -0.6, 48.0)
	for k in 3:
		_exchanger(Vector3(-16.6, -2.2, -7.0 - k * 16.0), PI * 0.5)
	for k in 2:
		g.tube(Surface.ARMOR, [Vector3(-18.0, 16.5 + k * 3.0, 4), Vector3(-18.0, 16.5 + k * 3.0, -46)], 1.3, 16, COPPER)
	for k in 5:
		mantle.steam(Vector3(-9.0 + (k % 2) * 2.0, -0.5, -5.0 - k * 9.0), 8.0, 4.5, STEAM)
		kit.bollard(Vector3(3.3, 0, -4.0 - k * 9.0), 1.6, AMBER)
	g.pop()
	_cooling_tower(from + route.right() * -30.0 + route.forward() * 58.0 + Vector3.DOWN * 4.0, 7.0, 34.0)


func _steam_side(length: float) -> void:
	g.push(route.position, route.yaw)
	_coolant_channel(7.4, -5.0, 0.1 + length)
	g.pop()
	g.push(route.position - route.forward() * length, route.yaw)
	_exchanger(Vector3(12.0, -8.0, -13.0), -PI * 0.5)
	for k in 3:
		g.tube(Surface.ARMOR, [Vector3(-7.0, -8.0, -4.0 - k * 9.0), Vector3(-6.0, 4.4 + k * 0.5, -4.0 - k * 9.0), Vector3(0, 7.4 + k * 0.5, -4.0 - k * 9.0), Vector3(8.0, 7.4 + k * 0.5, -4.0 - k * 9.0)], 0.7, 12, COPPER)
	g.pop()


## Drei Ventile zwischen großen Verteilern.
func _valve_station() -> void:
	var center := route.platform(20, 20, -1, 0.0, false)
	g.push(center, route.yaw + PI * -0.5)
	for x: float in [-1.0, 1.0]:
		mantle.pressure_tank(Vector3(x * 15.6, -2.6, 0), PI * 0.5, 13.0, 3.0, TEAL, CREAM)
		for z: float in [-5.0, 5.0]:
			g.tube(Surface.ARMOR, [Vector3(x * 15.6, 4.0, z), Vector3(x * 15.6, 9.5, z), Vector3(x * 11.0, 11.0, z), Vector3(0, 11.0, z)], 0.8, 14, COPPER)
	kit.paint_ring(Vector3.ZERO, 6.0, 0.3, 0, TAU, HAZARD)
	works.grate(Vector3(0, 0, 0), Vector2(5, 5))
	kit.console(Vector3(-6.5, 0, -7.8), 0.0, 2.2, TEAL)
	kit.crate_stack(Vector3(7.4, 0, 7.6), 0.4)
	g.pop()


## Rohrhalle: Auf der Ringleitung läuft der Dampfweber.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, TEAL, false, AMBER)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(28, -22), Vector2(35.2, -0.6), Vector2(35.2, 1.2)], 40, CREAM * 0.8)
	crust.parapet(34.8, 9.0, CREAM, AMBER, 1.5)
	mantle.arena_props(34.0, 6, TEAL)
	var reach := 34.0 * RING_PIPE.x
	mantle.torus(Surface.ARMOR, Vector3(0, RING_PIPE.y - 0.95, 0), reach, 0.85, COPPER, 56)
	for k in 10:
		var a := TAU * k / 10.0  # Eingang und Ausgang bleiben frei
		var foot := LevelGeometry.polar(reach, a)
		g.push(foot, -a)
		g.box(Surface.CONCRETE, Vector3(0, 3.2, 0), Vector3(1.1, 6.6, 1.1), 0.16, true, CREAM)
		g.box(Surface.STEEL, Vector3(0, RING_PIPE.y - 0.95, 0), Vector3(2.2, 2.2, 0.6), 0.2, false, DARK)
		kit.light_strip(Vector3(-0.58, 2.2, 0), Vector3(-0.58, 5.0, 0), Vector3.LEFT, AMBER, 14.0, 0.3, 14.0)
		g.pop()
	for k in 5:
		var a := PI * 0.5 + TAU * (k + 1.0) / 6.0
		var spot := LevelGeometry.polar(43.0, a, -5.0)
		_exchanger(spot, atan2(-cos(a), -sin(a)), k % 2 == 0)
	for x: float in [-1.0, 1.0]:
		_cooling_tower(Vector3(x * 24.0, 0, -46.0), 6.0, 32.0)
	works.light_shaft(Vector3.ZERO, 36.0, 26.0, Color(0.045, 0.042, 0.04), Color(0.15, 0.135, 0.12))
	g.add_lamp(Vector3(0, 24, 0), Color(1.0, 0.82, 0.64), 460.0, 54.0)
	g.pop()


func _gorge() -> void:
	var box := mantle.enclose(route, 34.0, 62.0, Surface.MAGMA, 0.0, 9.0, STONE, -1, true)
	var area := Rect2(box.position.x - 50, box.position.z - 50, box.size.x + 100, box.size.z + 100)
	mantle.lava(area, route.base, LAVA, 190.0)
	mantle.lava_land(area, route.base, 0.5, 8.0, Surface.MAGMA, 26)
	var index := [0]
	_scatter(box.grow(16.0), 11, 18.0, 23.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		if index[0] % 3 == 0:
			_cooling_tower(spot + Vector3.UP * 6.0, 5.5, 26.0)
		elif index[0] % 3 == 1:
			depths.mesa(spot + Vector3.UP * 30.0, 7.0, 33.0, roundi(spot.z), STONE, 1.1, Surface.MAGMA)
			mantle.lava_fall(spot + Vector3(sin(yaw), 0, cos(yaw)) * 7.0, yaw, 5.0, 30.0)
		else:
			_exchanger(spot + Vector3.UP * 8.0, yaw, false))

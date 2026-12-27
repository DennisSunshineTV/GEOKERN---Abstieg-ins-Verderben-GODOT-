extends LevelPlan
## Level 19 „Kühlreserve“: vereiste Kühlanlage über einem Becken aus Kühlmittel.
## Kühlhalle, gefrorene Wartungsgänge, Tankdeck, Ausrüstungslager, Sicherheitsschleuse.

const ICE := LevelLabs.ICE
const FROST := Color(0.70, 0.84, 1.0)
const COOLANT := -16.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 19, Vector3(0, 0, 17), -26.0)
	route.support = LevelRoute.Support.PIER
	route.accent = ICE
	route.rail = Color(0.72, 0.84, 0.98)
	kit.rail = route.rail
	route.stone = Color(1.0, 1.08, 1.18)
	route.wall = DARK * 1.3
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.72
	baker.min_sky = 0.44
	baker.damp = 0.8
	baker.dress = LevelDresser.frost()
	baker.ground_cover = Color(0.50, 0.53, 0.56, 0.46)
	baker.wet = 1.0

	_entrance()
	labs.frozen_pipe([route.at(-9.0, -16, -12.0), route.at(-9.0, -10, 3.6), route.at(-9.0, 6, 4.0), route.at(-24, 22, 4.0)], 2.0)
	route.arc(22.0, -PI * 0.5)
	route.deck(6)
	_cooling_hall()
	route.checkpoint()
	route.traps(route.at(0, 9.0), Vector2(5.0, 4.2), 0.0)
	route.traps(route.at(0, 18.0), Vector2(5.0, 4.2), 1.2)
	_ice_tunnel(27.0)
	_ice_passages()
	route.checkpoint()
	labs.frozen_pipe([route.at(8.0, -8, 4.6), route.at(8.0, 8, 4.6), route.at(8.0, 40, 4.6)], 1.8)
	route.trap_deck(5, 5.2, 0.9)
	_tank_deck()
	route.checkpoint()
	route.stairs(-2.85)
	route.broken_deck(22, 1)
	for k in 2:
		route.gap(2.1, 0.3)
		route.slab(4.4, 0.0, 16.0)
	route.gap(2.1)
	_equipment_store()
	route.checkpoint()
	route.deck(14)
	_lock_deck()
	route.checkpoint()
	route.deck(8)
	route.tunnel(18, PackedVector2Array(), 4.0, ICE)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


func _lanterns(spots: Array[Vector3]) -> void:
	for spot in spots:
		labs.ice_lantern(spot)


## Schneeverwehungen in den Ecken einer Fläche mit halber Breite [param h].
func _corners(h: float) -> void:
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)]:
		if g.random.randf() < 0.75:
			labs.snow_heap(Vector3(corner.x * (h - 1.0), 0, corner.y * (h - 1.0)), Vector3(3.4, 0.9, 3.0))


func _entrance() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.4), PI, 8.0, 6.4, 0.0, ICE, DARK * 1.2)
	labs.icicles(Vector3(-4.6, 7.0, 7.4), Vector3(4.6, 7.0, 7.4), 18, 1.6)
	kit.crate_stack(Vector3(-5.8, 0, -4.0), 0.1)
	labs.snow_heap(Vector3(-5.8, 0, -4.6), Vector3(4.2, 1.2, 3.0))
	works.grate(Vector3(0.6, 0, 0), Vector2(3.6, 15))
	_corners(7.6)
	_lanterns([Vector3(7.2, 0, 8.6), Vector3(7.2, 0, 0.0), Vector3(-7.2, 0, -9.0), Vector3(7.2, 0, -9.0)])
	g.pop()


## Halle mit Lüftern in der Wand und ersten Tanks.
func _cooling_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, yaw)
	_fan_wall(Vector3(0, route.base - center.y, 26.0) + Vector3(-24, 0, -22), PI * 0.5)
	for z: float in [-8.0, 8.0]:
		labs.coolant_tank(Vector3(24.0, route.base - center.y, z), -PI * 0.5, 6.0, 46.0)
	labs.frozen_pipe([Vector3(18.6, 3.4, -8.0), Vector3(15.6, 3.4, -8.0), Vector3(15.6, -9.0, -8.0)], 1.3)
	kit.console(Vector3(-10.8, 0, 5.0), PI * 0.5, 2.6, ICE)
	kit.barrier(Vector3(5.4, 0, 3.0), 0.5, 3.0)
	kit.crate_stack(Vector3(-10.0, 0, -9.6), 0.2)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 14))
	_corners(13.0)
	_lanterns([Vector3(12.4, 0, 12.4), Vector3(-12.4, 0, 12.4), Vector3(12.4, 0, -12.4)])
	g.pop()


## Hohe Industriewand mit zwei Lüftern, Lichtleisten und Eis an den Simsen.
func _fan_wall(foot: Vector3, yaw: float, height := 58.0) -> void:
	g.push(foot, yaw)
	g.box(Surface.ARMOR, Vector3(0, height * 0.5, -1.5), Vector3(24, height, 3.0), 0.2, false, Color(0.42, 0.50, 0.62))
	for x: float in [-12.0, 0.0, 12.0]:
		g.box(Surface.ARMOR, Vector3(x, height * 0.5, 0.3), Vector3(1.6, height, 1.6), 0.1, false, DARK * 0.6)
	for y: float in [0.52, 0.72, 0.92]:
		g.box(Surface.ARMOR, Vector3(0, height * y, 0.6), Vector3(25, 1.0, 2.0), 0.1, false, DARK * 0.7)
		labs.icicles(Vector3(-12, height * y - 0.5, 1.5), Vector3(12, height * y - 0.5, 1.5), 26, 2.2)
		for x: float in [-6.0, 6.0]:
			kit.light_strip(Vector3(x - 2.0, height * y - 2.0, 0.1), Vector3(x + 2.0, height * y - 2.0, 0.1), Vector3.BACK, Color(0.8, 0.92, 1.0), 60.0, 0.4, 26.0)
	for x: float in [-6.0, 6.0]:
		labs.fan(Vector3(x, height * 0.62, 0.2), 0.0, 3.4)
	g.pop()


## Teils zugefrorener Wartungsgang.
func _ice_tunnel(length: float) -> void:
	g.push(route.position, route.yaw)
	for k in 5:
		var side := -1.0 if k % 2 == 0 else 1.0
		labs.snow_heap(Vector3(side * 3.6, 0, -3.0 - k * 5.0), Vector3(1.9, 1.5, 4.0))
		labs.icicles(Vector3(-2.4, 6.2, -2.0 - k * 5.4), Vector3(2.4, 6.2, -2.0 - k * 5.4), 12, 1.5)
	g.pop()
	route.tunnel(length, PackedVector2Array(), 4.0, ICE)


## Durch Eis versperrte Durchgänge zwischen gebrochenen Rohren.
func _ice_passages() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 28, -1, 0.0, false)
	g.push(center, yaw)
	labs.frozen_pipe([Vector3(-24.0, 6.0, -19.0), Vector3(-6.0, 6.0, -19.0), Vector3(12.0, 6.0, -19.0), Vector3(19.0, 6.0, -12.0), Vector3(19.0, 6.0, 20.0)], 2.2)
	_ice_block(Vector3(10.0, 0, -9.0), 4.6)
	_ice_block(Vector3(-9.6, 0, 8.4), 4.0)
	_ice_block(Vector3(11.6, 0, 6.0), 3.0)
	kit.barrier(Vector3(-5.0, 0, -4.0), 0.5, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 14))
	_corners(13.4)
	_lanterns([Vector3(12.8, 0, 12.8), Vector3(12.8, 0, -12.8), Vector3(-12.8, 0, 12.8)])
	g.pop()


## Gruppe aus Eiszacken.
func _ice_block(spot: Vector3, size: float) -> void:
	labs.snow_heap(spot, Vector3(size, size * 0.3, size))
	depths.cluster(spot, Vector3(0.1, 1, 0.1), size, ICE * 0.55, 6, true)


## Deck zwischen den großen Kühlmitteltanks.
func _tank_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(29, 29, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		for z: float in [-9.0, 8.0]:
			labs.coolant_tank(Vector3(x * 24.6, route.base - center.y, z), -x * PI * 0.5, 7.2, 50.0 + x * 5.0)
		labs.frozen_pipe([Vector3(x * 18.0, 4.0, -1.0), Vector3(x * 16.4, 4.0, -1.0), Vector3(x * 16.4, -12.0, -1.0)], 1.2)
		kit.console(Vector3(x * 9.6, 0, -13.0), 0.0, 3.0, ICE)
		kit.barrier(Vector3(x * 6.4, 0, 2.4), x * 0.5, 3.0)
	kit.pipe([Vector3(-13.0, 0.7, 12.0), Vector3(-10.6, 0.7, 12.0), Vector3(-10.6, 0.7, 7.0), Vector3(-13.6, 0.7, 7.0)], 0.3, FROST)
	works.grate(Vector3(0, 0, 0), Vector2(5.0, 16))
	kit.crate_stack(Vector3(11.4, 0, 10.8), 0.2, false)
	_corners(13.8)
	_lanterns([Vector3(-13.2, 0, 13.2), Vector3(13.2, 0, 13.2), Vector3(-13.2, 0, -13.2), Vector3(13.2, 0, -13.2)])
	g.pop()


## Geschlossenes Lager, hier liegt das Hitzeschutzmodul.
func _equipment_store() -> void:
	route.has_railing = false
	var center := route.platform(27, 27, 0, 0.0, false)
	route.has_railing = true
	g.push(center, route.yaw)
	var tone := Color(0.60, 0.70, 0.84)
	for z: float in [13.8, -13.8]:
		station.wall(Vector3(-13.9, -0.4, z), Vector3(13.9, -0.4, z), 9.4, [Vector4(10.7, 6.4, 0, 6.4)], tone, Surface.ARMOR)
	for x: float in [-13.8, 13.8]:
		station.wall(Vector3(x, -0.4, 13.8), Vector3(x, -0.4, -13.8), 9.4, [], tone, Surface.ARMOR)
	station.ceiling(Vector3(0, 9.0, 0), Vector2(27.6, 27.6), 7.0, Color(0.8, 0.92, 1.0), 74.0, 2, DARK)
	for x: float in [-1.0, 1.0]:
		station.shelf(Vector3(x * 12.4, 0, 6.6), -x * PI * 0.5, 8.0, 5)
		station.shelf(Vector3(x * 12.4, 0, -6.6), -x * PI * 0.5, 8.0, 5)
		kit.crate_stack(Vector3(x * 7.6, 0, 1.6), 1.5, x < 0.0)
		labs.icicles(Vector3(x * 13.2, 8.4, 13.0), Vector3(x * 13.2, 8.4, -13.0), 30, 1.4)
		labs.snow_heap(Vector3(x * 11.6, 0, 12.0), Vector3(3.6, 1.0, 2.6))
	mantle.pressure_tank(Vector3(6.6, 0, -11.2), 0.0, 6.0, 1.3, ICE, FROST)
	works.grate(Vector3(0, 0, 0), Vector2(3.6, 20))
	g.pop()


## Schleusensteuerung vor der Mantelpforte.
func _lock_deck() -> void:
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.control_room(Vector3(18.6, -0.6, 0), -PI * 0.5, 15.0, 4.4, ICE)
	_fan_wall(Vector3(-25.0, route.base - center.y, 0), PI * 0.5)
	kit.console(Vector3(-8.0, 0, -11.6), 0.0, 3.0, ICE)
	kit.console(Vector3(8.0, 0, -11.6), 0.0, 3.0, RED)
	kit.barrier(Vector3(5.0, 0, 3.4), 0.5, 3.0)
	kit.crate_stack(Vector3(-10.4, 0, 9.6), 0.2)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	_corners(13.0)
	_lanterns([Vector3(12.4, 0, 12.4), Vector3(-12.4, 0, -12.4), Vector3(12.4, 0, -12.4)])
	g.pop()


## Kreisrunde Pumpenbühne über dem Becken: hier wartet die Kältezange.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, ICE, false, Color(0.8, 0.92, 1.0))
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(7, -26), Vector2(10, -13), Vector2(32, -3), Vector2(35.6, 0), Vector2(35.6, 1.0)], 40, Color(0.5, 0.58, 0.7))
	crust.parapet(34.4, 9.0, Color(0.55, 0.65, 0.8), ICE)
	for k in 13:
		var a := PI * 0.5 + TAU * (k + 1.0) / 14.0
		labs.ice_lantern(LevelGeometry.polar(33.2, a))
		if k % 3 == 1:
			labs.snow_heap(LevelGeometry.polar(32.4, a + 0.2), Vector3(4.6, 0.8, 3.0))
	for k in 5:
		var a := PI * 0.5 + TAU * (k + 1.0) / 6.0
		_fan_wall(LevelGeometry.polar(56.0, a, route.base - center.y), atan2(-cos(a), -sin(a)), 64.0)
	for k in 4:
		var a := PI * 0.5 + TAU * (k + 1.5) / 6.0
		labs.coolant_tank(LevelGeometry.polar(48.0, a, route.base - center.y), atan2(-cos(a), -sin(a)), 7.4, 50.0, false)
		var b := a + 0.5
		labs.frozen_pipe([LevelGeometry.polar(54.0, b, 7.0), LevelGeometry.polar(44.0, b, 7.0), LevelGeometry.polar(41.0, b, 3.0), LevelGeometry.polar(41.0, b, -14.0)], 2.2)
	g.add_lamp(Vector3(0, 24, 0), Color(0.75, 0.88, 1.0), 460.0, 56.0)
	for k in 6:
		mantle.steam(LevelGeometry.polar(39.0, TAU * (k + 0.5) / 6.0, -12.0), 20.0, 12.0, Color(0.07, 0.11, 0.15))
	g.pop()


## Große Kühlhöhle: bereifter Fels, unten das leuchtende Kühlmittel.
func _cavern() -> void:
	var box := mantle.enclose(route, 54.0, 70.0, Surface.ROCK, 0.0, 10.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 66, box.position.z - 66, box.size.x + 132, box.size.z + 132)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.0 * sin(x * 0.07) + 2.0 * cos(z * 0.08), 9.0, route.stone * 0.6)
	depths.water(area, COOLANT, Color(0.06, 0.40, 0.62))
	var wide := box.grow(16.0)
	_scatter(wide, 5, 26.0, 34.0, func(spot: Vector3, yaw: float) -> void:
		_fan_wall(spot, yaw, 66.0))
	_scatter(wide, 6, 20.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		labs.coolant_tank(spot, yaw, g.random.randf_range(6.0, 8.0), g.random.randf_range(34.0, 48.0), false))
	_scatter(wide, 5, 20.0, 30.0, func(spot: Vector3, yaw: float) -> void:
		var way := Vector3(cos(yaw), 0, -sin(yaw)) * 20.0
		var up := Vector3.UP * g.random.randf_range(32.0, 44.0)
		labs.frozen_pipe([spot - way + Vector3.UP * 8.0, spot - way + up, spot + way + up, spot + way + Vector3.UP * 8.0], 2.2))
	_scatter(wide, 12, 12.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		mantle.steam(spot + Vector3.UP * (COOLANT - route.base), 17.0, 14.0, Color(0.06, 0.10, 0.14))
		g.add_lamp(spot + Vector3.UP * (COOLANT - route.base + 5.0), Color(0.2, 0.65, 1.0), 210.0, 32.0))
	_scatter(wide, 9, 13.0, 20.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 100.0, 16.0, Color(0.04, 0.055, 0.075), Color(0.12, 0.16, 0.21))
		g.add_lamp(spot + Vector3.UP * 34.0, Color(0.75, 0.88, 1.0), 380.0, 54.0))

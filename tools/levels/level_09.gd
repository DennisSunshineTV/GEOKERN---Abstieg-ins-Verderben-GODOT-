extends LevelPlan
## Level 9 „Tiefenexpress“: Der Weg führt über einen Panzerzug bis zur Lokomotive.
##
## Der Zug selbst steht still, damit sich die Figur auf ihm so genau steuern lässt wie
## auf festem Boden. Fahrt entsteht, weil [TrainRide] die Tunnelstücke aus
## [method build_part] an ihm vorbeizieht.

const LENGTH := 60.0
const RADIUS := 25.0
const AXIS := -2.0
## Oberkante der Brücke unter den Gleisen.
const TRACK := -5.95
const GROUND := -30.0
const COLD := Color(0.80, 0.90, 1.0)
const ROCK_TINT := Color(0.50, 0.52, 0.57)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 9, Vector3(0, 0, 18), -14.0)
	route.support = LevelRoute.Support.NONE
	_set_light(baker)

	_tail_wagon()
	route.checkpoint()
	_jump(0.4)
	route.car(20.0, 2)
	_jump()
	route.car(18.0, 3)
	_jump(-0.4)
	_drone_wagon()
	route.checkpoint()
	_jump(0.4)
	route.car(20.0, 3)
	_jump()
	route.car(16.0, 1)
	_jump(-0.4)
	_supply_wagon()
	route.checkpoint()
	_jump(0.4)
	route.car(18.0, 2)
	_jump()
	route.car(20.0, 3)
	_jump(-0.4)
	_guard_wagon()
	route.checkpoint()
	_jump(0.4)
	route.car(22.0, 2)
	_jump(-0.4)
	_arena()
	_finish(baker)


func _set_light(baker: LevelBaker) -> void:
	route.wall = DARK * 1.5
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.68
	baker.min_sky = 0.30
	baker.damp = 0.5
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.16, 0.155, 0.15, 0.36)
	baker.wet = 1.0
	baker.cover_area = Rect2i(0, 0, 1, 1)


## Lücke über der Kupplung.
func _jump(rise := 0.0) -> void:
	var from := route.position
	route.gap(2.1, rise)
	var middle := from.lerp(route.position, 0.5)
	for x: float in [-0.8, 0.8]:
		kit.cable(from + Vector3(x, -1.4, 0.1), route.position + Vector3(x, -1.4, -0.1), 0.5, 0.07)
	g.box(Surface.STEEL, middle + Vector3(0, -4.1, 0), Vector3(0.7, 0.4, 2.6), 0.05, false, DARK * 0.6)


## Letzter Wagen am Bahnsteig: Von hier startet der Zug.
func _tail_wagon() -> void:
	var center := route.platform(38, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.undercarriage(Vector3(0, -0.8, 0), Vector2(16, 38), 3.6)
	crust.container_stack(Vector3(-6.3, 0, 13.0), 0.0, 2)
	crust.container(Vector3(6.4, 0, 9.0), 0.0, LevelCrust.GREY_PAINT)
	crust.container(Vector3(-6.4, 0, -14.4), 0.0, LevelCrust.BLUE_PAINT)
	kit.crate_stack(Vector3(5.6, 0, -13.0), 1.5)
	kit.crate_stack(Vector3(6.2, 0, 15.6), 0.1, false)
	works.grate(Vector3(0, 0, 9), Vector2(3.0, 14))
	works.grate(Vector3(0, 0, -9), Vector2(3.0, 14))
	for x: float in [-2.8, 2.8]:
		kit.paint_line([Vector3(x, 0, 18.4), Vector3(x, 0, -18.4)], 0.3, HAZARD)
	g.pop()


func _drone_wagon() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.undercarriage(Vector3(0, -0.8, 0), Vector2(16, 20), 3.6)
	kit.barrier(Vector3(-4.6, 0, 4.4), 0.5, 3.0)
	kit.barrier(Vector3(4.6, 0, -3.6), 0.4, 3.0)
	kit.crate_stack(Vector3(6.2, 0, 7.8), 0.1, false)
	works.floodlight(Vector3(-7.0, 0, -8.8), 0.6, 6.0, COLD)
	works.grate(Vector3.ZERO, Vector2(3.4, 14))
	kit.paint_ring(Vector3.ZERO, 5.0, 0.3, 0, TAU, HAZARD)
	g.pop()


## Versorgungswagen mit den drei Aggregaten.
func _supply_wagon() -> void:
	var center := route.platform(24, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.undercarriage(Vector3(0, -0.8, 0), Vector2(16, 24), 3.6)
	for x: float in [-1.0, 1.0]:
		mantle.pressure_tank(Vector3(x * 6.4, 0, 8.6), 0.0, 5.0, 1.2, AMBER)
		kit.pipe([Vector3(x * 7.2, 0.5, 6.0), Vector3(x * 7.2, 0.5, -11.0)], 0.22, YELLOW * 0.7)
	crust.servers(Vector3(-6.6, 0, -9.4), PI * 0.5, 2, AMBER)
	kit.crate_stack(Vector3(6.0, 0, -9.6), 1.5, false)
	works.grate(Vector3.ZERO, Vector2(3.4, 18))
	g.pop()


func _guard_wagon() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	crust.undercarriage(Vector3(0, -0.8, 0), Vector2(16, 20), 3.6)
	kit.barrier(Vector3(4.8, 0, 3.8), -0.5, 3.0)
	kit.barrier(Vector3(-4.8, 0, 1.6), 0.3, 3.0)
	crust.container(Vector3(-6.4, 0, -6.4), 0.0, LevelCrust.RED_PAINT)
	crust.alarm(Vector3(7.4, 1.2, -9.2), -PI * 0.5)
	works.grate(Vector3.ZERO, Vector2(3.4, 14))
	kit.paint_ring(Vector3.ZERO, 5.0, 0.3, 0, TAU, HAZARD)
	g.pop()


## Drehbühne hinter der Lokomotive: Hier springt der Trassenhetzer auf.
func _arena() -> void:
	var center := route.arena(14.5)
	g.push(center, route.yaw)
	mantle.arena_floor(14.5, AMBER, false, RED)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(9.0, -3.4), Vector2(11.0, -2.6), Vector2(15.2, 0), Vector2(15.2, 0.9)], 36, DARK)
	crust.parapet(14.8, 7.0, DARK * 0.9, AMBER, 0.8)
	for z: float in [-7.0, 7.0]:
		crust.undercarriage(Vector3(0, -1.2, z), Vector2(12, 12), 3.2)
	crust.express_car(Vector3(0, 2.6, -28.0), 20.0, true)
	for x: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(x * 1.8, 0.9, -17.7), Vector3(x * 1.8, 2.2, -17.7), Vector3.BACK, AMBER, 26.0, 0.3, 18.0)
		g.add_lamp(Vector3(x * 9.0, 7.0, 0), COLD, 150.0, 26.0)
	g.pop()


# --- Tunnelstücke ------------------------------------------------------------

## Diese Stücke backt tools/bake_level.gd als eigene Szenen ohne Kollision. Jedes reicht
## von z = 0 bis z = -LENGTH und passt an jedes andere.
func get_parts() -> PackedStringArray:
	return ["station", "tunnel", "depot", "collapse"]


func build_part(id: String, geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 90 + id.length(), Vector3.ZERO, GROUND)
	_set_light(baker)
	_lining(id == "collapse")
	_viaduct()
	match id:
		"station":
			_station()
		"tunnel":
			_side_pipes()
		"depot":
			_depot()
		"collapse":
			_collapse()


## Felsröhre mit Betonrippen und Lampen. An beiden Enden ist sie glatt, damit die
## Stücke aneinander passen.
func _lining(is_broken: bool) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 9
	noise.frequency = 0.07
	var from := deg_to_rad(-52.0)
	var to := deg_to_rad(232.0)
	var around := 26
	var along := 14
	var spot := func(i: int, j: int) -> Vector3:
		var a := lerpf(from, to, float(i) / around)
		var z := -LENGTH * j / along
		var p := Vector3(cos(a), sin(a), 0) * RADIUS + Vector3(0, AXIS, z)
		var bump := noise.get_noise_3dv(p * 1.6) * (5.0 if is_broken else 2.6) * sin(PI * float(j) / along)
		return p + Vector3(cos(a), sin(a), 0) * (bump + 0.6)
	for i in around:
		for j in along:
			g.quad(Surface.ROCK, spot.call(i, j + 1), spot.call(i, j), spot.call(i + 1, j), spot.call(i + 1, j + 1), ROCK_TINT)
	for k in 5:
		if is_broken and k in [1, 3]:
			continue
		var z := -6.0 - k * 12.0
		for i in around:
			var a := lerpf(from, to, float(i) / around)
			var b := lerpf(from, to, float(i + 1) / around)
			_rib(a, b, z)
		for a: float in [0.62, PI - 0.62]:
			var p := Vector3(cos(a), sin(a), 0) * (RADIUS - 1.5) + Vector3(0, AXIS, z)
			kit.light_strip(p + Vector3(0, 0, -1.4), p + Vector3(0, 0, 1.4), Vector3(-cos(a), -sin(a), 0), COLD, 105.0, 0.55, 36.0)


## Ein Stück einer Betonrippe zwischen zwei Winkeln.
func _rib(a: float, b: float, z: float) -> void:
	var h := 0.8
	var at := func(angle: float, radius: float, depth: float) -> Vector3:
		return Vector3(cos(angle) * radius, AXIS + sin(angle) * radius, z + depth)
	var low := RADIUS - 1.4
	var high := RADIUS + 2.0
	var color := DARK * 1.05
	g.quad(Surface.CONCRETE, at.call(a, low, -h), at.call(a, low, h), at.call(b, low, h), at.call(b, low, -h), color)
	g.quad(Surface.CONCRETE, at.call(a, low, h), at.call(a, high, h), at.call(b, high, h), at.call(b, low, h), color)
	g.quad(Surface.CONCRETE, at.call(a, high, -h), at.call(a, low, -h), at.call(b, low, -h), at.call(b, high, -h), color)


## Brücke unter den Gleisen, tief darunter Dunst.
func _viaduct() -> void:
	g.box(Surface.CONCRETE, Vector3(0, TRACK - 0.6, -LENGTH * 0.5), Vector3(15.0, 1.2, LENGTH), 0.0, true, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 7.3, TRACK + 0.35, -LENGTH * 0.5), Vector3(0.5, 0.7, LENGTH), 0.0, false, DARK * 1.4)
		g.box(Surface.STEEL, Vector3(x * 0.95, TRACK + 0.1, -LENGTH * 0.5), Vector3(0.14, 0.2, LENGTH), 0.0, false, Color(1.1, 0.95, 0.85))
		for k in 6:
			var z := -5.0 - k * 10.0
			kit.light_strip(Vector3(x * 7.03, TRACK + 0.45, z - 0.6), Vector3(x * 7.03, TRACK + 0.45, z + 0.6), Vector3(-x, 0, 0), AMBER, 16.0, 0.2, 13.0)
	for k in 60:
		g.box(Surface.CONCRETE, Vector3(0, TRACK + 0.03, -0.5 - k), Vector3(3.2, 0.08, 0.34), 0.0, false, DARK * 1.1)
	for z: float in [-10.0, -30.0, -50.0]:
		g.hexahedron(Surface.CONCRETE, [Vector3(-4.5, GROUND, z + 2.0), Vector3(4.5, GROUND, z + 2.0), Vector3(4.5, GROUND, z - 2.0), Vector3(-4.5, GROUND, z - 2.0),
				Vector3(-6.4, TRACK - 1.2, z + 1.4), Vector3(6.4, TRACK - 1.2, z + 1.4), Vector3(6.4, TRACK - 1.2, z - 1.4), Vector3(-6.4, TRACK - 1.2, z - 1.4)], true, DARK * 1.1)
		for x: float in [-13.0, 13.0]:
			works.light_shaft(Vector3(x, GROUND, z), 17.0, 12.0, Color(0.05, 0.055, 0.065), Color.BLACK)
	g.quad(Surface.ROCK, Vector3(-26, GROUND, 0), Vector3(26, GROUND, 0), Vector3(26, GROUND, -LENGTH), Vector3(-26, GROUND, -LENGTH), Color(0.4, 0.42, 0.46))


func _side_pipes() -> void:
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var p := Vector3(x * (22.2 - k * 0.5), -6.0 - k * 1.5, 0)
			g.tube(Surface.STEEL, [p, p + Vector3(0, 0, -LENGTH)], 0.5 - k * 0.1, 8, [YELLOW * 0.6, DARK, LevelCrust.RED_PAINT * 0.7][k])
	for k in 3:
		crust.alarm(Vector3(-22.6, 2.0, -10.0 - k * 20.0), PI * 0.5)


## Bahnsteige beiderseits des Zuges.
func _station() -> void:
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 15.6, -1.6, -LENGTH * 0.5), Vector3(13.0, 1.6, LENGTH), 0.0, true, DARK * 1.2)
		g.box(Surface.PAINT, Vector3(x * 9.6, -0.78, -LENGTH * 0.5), Vector3(0.5, 0.02, LENGTH), 0.0, false, HAZARD)
		for k in 4:
			var z := -8.0 - k * 15.0
			g.box(Surface.CONCRETE, Vector3(x * 15.6, -16.0, z), Vector3(3.0, 28.0, 3.0), 0.0, true, DARK * 1.4)
			g.box(Surface.STEEL, Vector3(x * 13.0, 3.2, z), Vector3(0.6, 8.0, 0.6), 0.05, false, DARK)
			g.box(Surface.STEEL, Vector3(x * 15.0, 7.2, z), Vector3(9.0, 0.5, 1.0), 0.05, false, DARK)
			kit.light_strip(Vector3(x * 11.6, 6.9, z - 2.6), Vector3(x * 11.6, 6.9, z + 2.6), Vector3.DOWN, AMBER, 90.0, 0.6, 28.0)
			kit.banner(Vector3(x * 13.0, 6.2, z + 0.36), 0.0, 1.6, 4.0)
		crust.container_stack(Vector3(x * 18.4, -0.8, -14.0), 0.0, 2, false)
		crust.container_stack(Vector3(x * 18.0, -0.8, -24.0), 0.1, 3, false)
		crust.container_stack(Vector3(x * 18.4, -0.8, -44.0), -0.1, 1 if x > 0 else 3, false)
		kit.crate_stack(Vector3(x * 12.6, -0.8, -30.5), 0.3)
		kit.console(Vector3(x * 11.6, -0.8, -36.0), -x * PI * 0.5, 2.4, AMBER)


## Verladerampen in zwei Ebenen mit gelben Kränen (Bildvorlage, rechte Seite).
func _depot() -> void:
	for level: Vector3 in [Vector3(17.0, -7.5, -32.0), Vector3(19.0, 1.0, -26.0), Vector3(-18.0, -5.0, -30.0)]:
		var length := 40.0 if level.y < 0.0 else 30.0
		g.push(level)
		g.box(Surface.CONCRETE, Vector3(0, -0.6, 0), Vector3(9.0, 1.2, length), 0.0, true, DARK * 1.2)
		var inner := -signf(level.x) * 4.3
		kit.railing([Vector3(inner, 0, length * 0.5), Vector3(inner, 0, -length * 0.5)], YELLOW)
		for k in 3:
			var z := length * (0.34 - 0.34 * k)
			g.box(Surface.CONCRETE, Vector3(signf(level.x) * 1.5, (GROUND - level.y) * 0.5 - 0.6, z), Vector3(3.0, level.y - GROUND, 2.6), 0.0, true, DARK * 1.4)
			crust.container_stack(Vector3(signf(level.x) * 1.6, 0, z + 5.0), 0.1, 1 + (k + roundi(absf(level.x))) % 2, false)
			kit.light_strip(Vector3(inner - signf(inner) * 0.2, -0.6, z - 1.2), Vector3(inner - signf(inner) * 0.2, -0.6, z + 1.2), Vector3(signf(inner), 0, 0), AMBER, 60.0, 0.4, 24.0)
		g.pop()
	works.crane(Vector3(17.6, 1.0, -14.0), PI * 0.5, 9.0, 8.0, 4.0)
	works.crane(Vector3(-18.6, -5.0, -44.0), -PI * 0.5, 13.0, 8.0, 5.0)


## Eingestürzter Abschnitt: Felsnasen, geborstene Rippen, Warnlichter.
func _collapse() -> void:
	for item: Array in [[Vector3(18.5, -2.0, -18.0), 5.5], [Vector3(-19.0, 3.0, -30.0), 6.0], [Vector3(20.0, 6.0, -40.0), 5.0], [Vector3(-17.5, -8.0, -46.0), 5.0]]:
		depths.mesa(item[0], item[1], item[0].y - GROUND, roundi(item[0].x * 7.0), ROCK_TINT, 1.4)
		kit.rubble(item[0], item[1] * 0.7, 6, 0.8)
	for k in 5:
		var x := -9.0 + k * 4.6
		kit.boulder(Vector3(x * 1.5, 19.5 - absf(x) * 0.4, -16.0 - k * 7.0), Vector3(7.0, 6.0, 7.5), ROCK_TINT)
		kit.cable(Vector3(x, 21.0, -14.0 - k * 6.0), Vector3(x + 5.0, 21.0, -20.0 - k * 6.0), 6.0, 0.1)
	for z: float in [-12.0, -36.0, -52.0]:
		crust.alarm(Vector3(-22.0, -1.0, z), PI * 0.5)
		crust.alarm(Vector3(22.0, 1.0, z - 5.0), -PI * 0.5)

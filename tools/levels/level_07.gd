extends LevelPlan
## Level 7 „Schwarzes Depot“: Hochregallager über einem tiefen Förderschacht. Laderampe mit
## geschwungener Rollenbahn, Sortierhalle, Containertürme, Kranbahn mit pendelnden Lasten,
## Zellenlager, Werkstatt und Schachtsteuerung.
##
## Unter dem Weg liegt nirgends begehbarer Boden: Wer abstürzt, wird zurückgesetzt und
## bleibt nicht in der Tiefe stehen (siehe LevelTestCase.find_pits).

const DUST := Color(1.0, 0.82, 0.58)
## Innenkante der Rollenbahn neben dem Weg, quer gemessen.
const BELT_SIDE := 3.6
const BELT_WIDTH := 2.4
const BELT_HEIGHT := 1.0
const DOOR := Vector2(5.8, 5.6)
## Pfeiler, auf denen die Arme der Lastenkrake stehen (siehe boss_07_cargo_kraken.gd).
const PILLAR_RADIUS := 27.0
const PILLAR_HEIGHT := 5.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 7, Vector3(0, 0, 18), -46.0)
	route.support = LevelRoute.Support.PIER
	route.stone = Color(0.98, 0.90, 0.80)
	route.wall = LIGHT * 0.8
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.68
	baker.min_sky = 0.46
	baker.damp = 0.7
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.21, 0.185, 0.15, 0.45)
	baker.wet = 1.0

	_loading_gate()
	_belt_bend()
	_sorting_hall()
	route.checkpoint()
	# Über Containertürme hinauf zur Kranbahn
	route.gap(1.6, 0.8)
	_cargo_tower(6.4, LevelCrust.RED_PAINT)
	route.gap(1.9, 0.9)
	_cargo_tower(6.4, LevelCrust.BLUE_PAINT)
	route.gap(2.0, 0.9)
	_cargo_tower(6.4, LevelCrust.GREY_PAINT)
	route.gap(1.8, 0.5)
	_crane_lane()
	route.deck(8)
	_cell_store()
	route.checkpoint()
	# Zwei Bänder: das erste trägt mit, das zweite läuft entgegen
	route.belt(20, 2.8)
	route.gap(2.0)
	route.belt(18, -1.8)
	for k in 3:
		route.gap(2.0, 0.25)
		_hung_cargo([LevelCrust.BLUE_PAINT, LevelCrust.GREY_PAINT, LevelCrust.RED_PAINT][k])
	route.gap(1.9)
	route.deck(7)
	_workshop()
	route.checkpoint()
	route.stairs(-3.8, 5.0)
	route.broken_deck(24, 1)
	_shaft_control()
	route.checkpoint()
	route.tunnel(22, LevelIndustry.chamfer(9, 7.0, 2.2), 4.0, AMBER, Surface.CONCRETE)
	route.checkpoint(-2.0)
	_arena()
	_warehouse()
	_finish(baker)


# --- Räume --------------------------------------------------------------------

## Laderampe: geschlossenes Tor im Rücken, links die Rollenbahn der Bildvorlage.
func _loading_gate() -> void:
	var center := route.platform(30, 20, 0, 0.0, false)
	g.push(center, route.yaw)
	station.wall(Vector3(-11.0, -0.8, 14.7), Vector3(11.0, -0.8, 14.7), 17.0, [], DARK * 1.4)
	mantle.gate(Vector3(0, 0, 13.7), PI, 9.0, 7.0, 0.0, AMBER, LIGHT * 0.7)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 9.0, 4.6, 12.6), Vector3(3.0, 10.8, 4.4), 0.2, true, DARK * 1.3)
		var side := x * 7.44
		var a := Vector3(side, 2.0, 14.0)
		var b := Vector3(side, 2.0, 10.6)
		if x > 0.0:
			g.quad(Surface.PAINT, a, b, b + Vector3.UP * 3.0, a + Vector3.UP * 3.0, HAZARD)
		else:
			g.quad(Surface.PAINT, b, a, a + Vector3.UP * 3.0, b + Vector3.UP * 3.0, HAZARD)
		kit.light_strip(Vector3(side, 1.2, 11.4), Vector3(side, 1.2, 13.0), Vector3(-x, 0, 0), AMBER, 28.0, 0.4, 16.0)
	var belt := -BELT_SIDE - BELT_WIDTH * 0.5
	_standing_belt(Vector3(belt, 0, 9.6), Vector3(belt, 0, -15.0))
	crust.container(Vector3(belt, BELT_HEIGHT, 5.4), 0.0, LevelCrust.GREY_PAINT, Vector3(1.9, 1.7, 3.6))
	crust.container(Vector3(belt, BELT_HEIGHT, -7.6), 0.0, LevelCrust.RED_PAINT, Vector3(1.9, 1.7, 3.6))
	kit.crate_stack(Vector3(7.4, 0, 6.4), 1.5)
	crust.container(Vector3(7.9, 0, -2.0), 0.05, LevelCrust.BLUE_PAINT)
	crust.container(Vector3(7.9, 2.62, -2.2), -0.04, LevelCrust.RED_PAINT)
	kit.crate_stack(Vector3(7.6, 0, -10.6), 0.2)
	works.grate(Vector3(2.4, 0, 5), Vector2(3.2, 8))
	works.grate(Vector3(2.4, 0, -8), Vector2(3.2, 8))
	kit.paint_line([Vector3(-2.6, 0, 9.8), Vector3(-2.6, 0, -14.6)], 0.3, HAZARD)
	_tower_rack(Vector3(-19.4, 0, 0), PI * 0.5, 4)
	_tower_rack(Vector3(19.4, 0, -3), -PI * 0.5, 4)
	g.pop()


## Der Weg folgt der Rollenbahn im weiten Bogen.
func _belt_bend() -> void:
	var radius := 21.0
	var center := route.arc(radius, PI * 0.5, 11.0)
	g.push(center)
	_curved_belt(radius - BELT_SIDE - BELT_WIDTH * 0.5, -PI * 0.5, 0.0)
	# Außen herum die Regalwand
	for a: float in [-0.35, -1.0]:
		_tower_rack(LevelGeometry.polar(radius + 15.0, a), atan2(-cos(a), -sin(a)), 3)
	g.pop()


## Sortierhalle: Hier endet die Bahn, dahinter Containergassen.
func _sorting_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(32, 34, 1, 0.0, false)
	g.push(center, yaw)
	var belt := -BELT_SIDE - BELT_WIDTH * 0.5
	_standing_belt(Vector3(belt, 0, 16.0), Vector3(belt, 0, 9.4))
	g.box(Surface.STEEL, Vector3(belt, 2.0, 8.6), Vector3(3.6, 4.0, 1.6), 0.1, true, YELLOW * 0.8)
	g.box(Surface.STEEL, Vector3(belt, 1.75, 9.45), Vector3(2.3, 1.7, 0.12), 0.02, false, DARK * 0.3)
	kit.light_strip(Vector3(belt - 1.2, 3.3, 9.46), Vector3(belt + 1.2, 3.3, 9.46), Vector3.BACK, AMBER, 26.0, 0.3, 15.0)
	crust.container_stack(Vector3(-15.0, 0, 9.0), 0.0, 3)
	crust.container_stack(Vector3(-15.0, 0, 1.0), 0.05, 2)
	crust.container_stack(Vector3(-13.0, 0, -13.6), PI * 0.5, 3)
	crust.container_stack(Vector3(-6.0, 0, -13.8), PI * 0.5, 2)
	crust.container_stack(Vector3(15.0, 0, 9.4), 0.0, 3)
	crust.container_stack(Vector3(15.0, 0, 1.8), 0.0, 2)
	kit.crate_stack(Vector3(9.6, 0, 12.6), 0.2)
	kit.barrier(Vector3(-7.4, 0, 1.6), 0.3, 3.4)
	kit.barrier(Vector3(7.4, 0, -3.2), -0.2, 3.4)
	kit.barrier(Vector3(6.6, 0, 6.4), 0.5, 3.4)
	works.grate(Vector3(0, 0, 0), Vector2(4.4, 9))
	kit.paint_ring(Vector3.ZERO, 8.0, 0.4, 0, TAU, HAZARD)
	for x: float in [-9.0, 9.0]:
		station.gantry(Vector3(x, 15.0, 17.0), 0.0, 34.0)
		for z: float in [13.0, -13.0]:
			g.tube(Surface.STEEL, [Vector3(x, 15.6, z), Vector3(x, 46.0, z)], 0.1, 6, DARK)
	works.hanging_load(Vector3(-9.0, 14.4, -6.0), 5.0)
	works.floodlight(Vector3(-15.4, 0, 14.6), 2.4, 9.0, DUST)
	works.floodlight(Vector3(15.4, 0, -8.8), -1.3, 9.0, DUST)
	_tower_rack(Vector3(-26.0, 0, 0), PI * 0.5, 4)
	g.pop()


## Zellenlager: geschlossener Raum mit Regalgassen.
func _cell_store() -> void:
	var yaw := route.yaw
	var center := _room(28, 28, 1, 9.4)
	g.push(center, yaw)
	for z: float in [6.6, -4.2]:
		station.shelf(Vector3(-12.6, 0, z), PI * 0.5, 9.0, 4)
	station.shelf(Vector3(12.6, 0, 6.2), -PI * 0.5, 9.0, 4)
	station.shelf(Vector3(-4.8, 0, -12.6), 0.0, 9.0, 4)
	station.shelf(Vector3(-7.2, 0, 2.8), 0.0, 6.0, 2)
	station.shelf(Vector3(7.0, 0, 3.4), 0.0, 6.0, 2)
	station.shelf(Vector3(-5.4, 0, -6.4), PI * 0.5, 5.0, 2)
	station.cart(Vector3(4.6, 0, 9.6), 0.6)
	kit.crate_stack(Vector3(-10.0, 0, 11.6), 0.2)
	works.grate(Vector3(0, 0, 2), Vector2(3.4, 12))
	kit.paint_line([Vector3(-2.4, 0, 13), Vector3(-2.4, 0, -8.4), Vector3(13, 0, -8.4)], 0.3, HAZARD)
	g.pop()


## Werkstatt mit dem Reparaturmodul, Fensterfront zur Halle.
func _workshop() -> void:
	var yaw := route.yaw
	var center := _room(28, 26, -1, 9.4, true)
	g.push(center, yaw)
	station.assembly_line(Vector3(8.6, 0, 10.6), 0.0, 13.0, 2.8)
	station.robot_arm(Vector3(8.6, 8.8, 4.6), Vector3(0, -6.2, 0.6))
	station.gantry(Vector3(8.6, 8.8, 13.0), 0.0, 25.0)
	kit.console(Vector3(1.4, 0, -12.8), 0.0, 2.6, AMBER)
	kit.console(Vector3(4.4, 0, -12.8), 0.0, 2.6, TEAL)
	station.cart(Vector3(-7.0, 0, 9.4), 0.5)
	crust.container(Vector3(-11.0, 0, 6.4), 0.0, LevelCrust.RED_PAINT)
	station.shelf(Vector3(-12.0, 0, -1.6), PI * 0.5, 6.0, 3)
	kit.crate_stack(Vector3(8.4, 0, -9.6), 0.3)
	works.grate(Vector3(-1.0, 0, 1), Vector2(3.4, 10))
	kit.paint_ring(Vector3.ZERO, 5.4, 0.3, 0, TAU, HAZARD)
	g.pop()


## Steuerung des Versorgungsschachts am Hallenende.
func _shaft_control() -> void:
	var center := route.platform(26, 28, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, -12.4), 0.0, 9.0, 7.0, 1.0, AMBER, LIGHT * 0.8)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(x * 13.0, 5.0, -13.6), Vector3(15, 20, 3), 0.3, true, DARK * 1.5)
		kit.light_strip(Vector3(x * 7.4, 3.0, -12.06), Vector3(x * 7.4, 5.4, -12.06), Vector3.BACK, AMBER, 20.0, 0.4, 16.0)
		crust.container_stack(Vector3(x * 12.2, 0, 7.8), 0.0, 3)
		crust.container_stack(Vector3(x * 12.2, 0, 0.6), 0.0, 2)
		kit.barrier(Vector3(x * 6.4, 0, 3.0), x * 0.3, 3.4)
		_tower_rack(Vector3(x * 22.0, 0, 2.0), -x * PI * 0.5, 3)
	kit.crate_stack(Vector3(-10.6, 0, -8.0), 0.1)
	kit.crate_stack(Vector3(10.8, 0, -7.6), 1.2, false)
	works.grate(Vector3(0, 0, 2), Vector2(4.0, 12))
	kit.paint_line([Vector3(-2.8, 0, 12), Vector3(-2.8, 0, -11)], 0.3, HAZARD)
	kit.paint_line([Vector3(2.8, 0, 12), Vector3(2.8, 0, -11)], 0.3, HAZARD)
	works.floodlight(Vector3(-12.6, 0, 12.0), 2.5, 9.0, DUST)
	g.pop()


## Verladehof: acht Betonpfeiler für die Arme der Krake, ringsum Regalwände.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, AMBER, false)
	mantle.lathe(Surface.CONCRETE, Vector3(0, -1.2, 0), [Vector2(26.0, -34), Vector2(34.6, -9), Vector2(35.4, 0), Vector2(35.4, 1.2)], 40, DARK * 1.3)
	crust.parapet(34.2, 9.0, DARK * 1.4, AMBER, 3.2)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		g.push(LevelGeometry.polar(PILLAR_RADIUS, a), atan2(-cos(a), -sin(a)))
		g.box(Surface.CONCRETE, Vector3(0, PILLAR_HEIGHT * 0.5, 0), Vector3(3.4, PILLAR_HEIGHT, 3.4), 0.18, true, DARK * 1.5)
		g.box(Surface.CONCRETE, Vector3(0, 0.45, 0), Vector3(4.4, 0.9, 4.4), 0.14, true, DARK * 1.3)
		g.box(Surface.STEEL, Vector3(0, PILLAR_HEIGHT - 0.2, 0), Vector3(3.9, 0.5, 3.9), 0.08, false, YELLOW * 0.75)
		for x: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x * 1.45, 2.6, 1.74), Vector3(0.3, 3.8, 0.2), 0.04, false, DARK)
		kit.light_strip(Vector3(0, 1.7, 1.78), Vector3(0, 3.5, 1.78), Vector3.BACK, AMBER, 24.0, 0.5, 15.0)
		g.pop()
	# Container zwischen den Pfeilern, der Eingang (+Z) bleibt frei
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		crust.container_stack(LevelGeometry.polar(31.0, a), -a, 2 + k % 2, false)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		_tower_rack(LevelGeometry.polar(48.0, a), atan2(-cos(a), -sin(a)), 4)
	for p: Array in [[Vector3(-19, 0, 9), 0.4], [Vector3(20, 0, 8), -0.5], [Vector3(-17, 0, -13), 1.2], [Vector3(18, 0, -12), 2.0]]:
		kit.barrier(p[0], p[1], 5.0, 1.3)
	for k in 4:
		var a := TAU * k / 4.0
		g.add_lamp(LevelGeometry.polar(17.0, a, 15.0), DUST, 170.0, 34.0)
	g.add_lamp(Vector3(0, 32, 0), DUST, 420.0, 60.0)
	works.light_shaft(Vector3(4, 0, -6), 44.0, 12.0, Color(0.05, 0.04, 0.03), Color(0.24, 0.20, 0.14))
	g.pop()


## Fels ringsum, dazwischen weitere Regaltürme, die in der Tiefe verschwinden.
func _warehouse() -> void:
	var box := mantle.enclose(route, 40.0, 98.0, Surface.ROCK, 0.0, 7.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 60, box.position.z - 60, box.size.x + 120, box.size.z + 120)
	works.ground(area, func(_x: float, _z: float) -> float: return route.base, 9.0, Color(0.4, 0.38, 0.36), Surface.CONCRETE)
	var wide := box.grow(12.0)
	_scatter(wide, 8, 24.0, 32.0, func(spot: Vector3, yaw: float) -> void:
		_tower_rack(spot * Vector3(1, 0, 1), yaw, 3, 4))
	_scatter(wide, 9, 11.0, 26.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot + Vector3.UP * 12.0, 70.0, 8.0, Color(0.02, 0.017, 0.012), Color(0.22, 0.18, 0.12))
		g.add_lamp(spot + Vector3.UP * 58.0, DUST, 380.0, 52.0))


# --- Bausteine ----------------------------------------------------------------

## Geschlossener Raum mit Decke. Ein Fensterband öffnet mit [param window] die rechte Wand.
func _room(length: float, width: float, exit: int, height: float, window := false) -> Vector3:
	route.has_railing = false
	var yaw := route.yaw
	var center := route.platform(length, width, exit, 0.0, false)
	route.has_railing = true
	var h := Vector2(width, length) * 0.5 + Vector2(0.2, 0.2)
	var tone := DARK * 1.25
	var top := DOOR.y + 0.4
	g.push(center, yaw)
	var entry: Array[Vector4] = [Vector4(h.x - DOOR.x * 0.5, DOOR.x, 0, top)]
	var none: Array[Vector4] = []
	station.wall(Vector3(-h.x, -0.4, h.y), Vector3(h.x, -0.4, h.y), height + 0.4, entry, tone)
	station.wall(Vector3(-h.x, -0.4, -h.y), Vector3(h.x, -0.4, -h.y), height + 0.4, entry if exit == 0 else none, tone)
	for x: float in [-1.0, 1.0]:
		var gaps: Array[Vector4] = []
		if window and x > 0.0:
			gaps.append(Vector4(5.0, 14.0, 1.6, 7.0))
			station.glazing(Vector3(h.x, 1.2, h.y - 5.0), Vector3(h.x, 1.2, h.y - 19.0), 5.4, 2.8, 0.3, Color(0.35, 0.30, 0.22, 0.3))
		if exit == int(x):
			gaps.append(Vector4(h.y * 2.0 - 3.4 - DOOR.x * 0.5, DOOR.x, 0, top))
		station.wall(Vector3(x * h.x, -0.4, h.y), Vector3(x * h.x, -0.4, -h.y), height + 0.4, gaps, tone)
	station.ceiling(Vector3(0, height, 0), h * 2.0, 7.0, DUST, 64.0, 2, DARK)
	# Außen Stahlstützen und ein gelber Randträger
	for x: float in [-1.0, 1.0]:
		for k in 5:
			g.box(Surface.STEEL, Vector3(x * (h.x + 0.65), height * 0.5 - 0.4, h.y * (0.5 * k - 1.0)), Vector3(0.6, height + 2.0, 0.6), 0.05, false, DARK)
		g.box(Surface.STEEL, Vector3(x * (h.x + 0.6), height + 0.5, 0), Vector3(0.5, 0.6, h.y * 2.0 + 1.4), 0.05, false, YELLOW * 0.7)
		g.box(Surface.STEEL, Vector3(0, height + 0.5, x * (h.y + 0.6)), Vector3(h.x * 2.0 + 1.4, 0.6, 0.5), 0.05, false, YELLOW * 0.7)
	# Leuchtrahmen und Warnfarbe über dem Eingang
	kit.light_strip(Vector3(-1.8, DOOR.y + 0.7, h.y + 0.5), Vector3(1.8, DOOR.y + 0.7, h.y + 0.5), Vector3.BACK, AMBER, 22.0, 0.36, 16.0)
	for x: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(x * (DOOR.x * 0.5 + 0.15), DOOR.y * 0.5, h.y), Vector3(0.4, DOOR.y, 1.3), 0.05, true, YELLOW * 0.75)
	g.pop()
	return center


## Regalturm neben dem Weg. Reicht weit hinab, damit nirgends Boden in Sicht kommt.
func _tower_rack(position: Vector3, yaw: float, bays: int, levels := 5) -> void:
	var down := 11.0
	crust.rack(position + Vector3.DOWN * down, yaw, bays, levels, 5.6)
	g.push(position + Vector3.DOWN * down, yaw)
	g.box(Surface.CONCRETE, Vector3(0, -18.0, -1.2), Vector3(bays * 7.4, 36.0, 5.0), 0.0, false, DARK * 0.8)
	g.pop()


## Containerstapel auf einem Fachwerkturm, der Weg führt über das Dach.
func _cargo_tower(length: float, color: Color) -> void:
	var size := Vector3(3.6, 2.9, length)
	var center := route.at(0, length * 0.5)
	var under: Array[Color] = [color, LevelCrust.GREY_PAINT, LevelCrust.BLUE_PAINT]
	for level in 3:
		crust.container(center + Vector3.DOWN * size.y * (level + 1), route.yaw + (0.05 * sin(level * 2.3 + length) if level else 0.0), under[level], size, true, level == 0)
	var foot := center + Vector3.DOWN * size.y * 3.0
	works.trestle(foot, foot.y - route.base, Vector2(3.4, 4.6), route.yaw)
	_walk_over(length)


## Container am Kranseil, über den der Weg führt.
func _hung_cargo(color: Color) -> void:
	var length := 5.4
	var size := Vector3(3.6, 2.7, length)
	var center := route.at(0, length * 0.5)
	crust.container(center + Vector3.DOWN * size.y, route.yaw, color, size)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x * 1.66, 0.12, z * 2.5), Vector3(0.26, 0.3, 0.26), 0.03, false, YELLOW * 0.8)
			g.tube(Surface.STEEL, [Vector3(x * 1.66, 0.2, z * 2.5), Vector3(x * 0.4, 11.0, z * 0.5)], 0.05, 5, Color(0.12, 0.12, 0.13))
	g.box(Surface.STEEL, Vector3(0, 11.3, 0), Vector3(1.5, 0.8, 1.6), 0.08, false, YELLOW * 0.8)
	g.tube(Surface.STEEL, [Vector3(0, 11.6, 0), Vector3(0, 32.0, 0)], 0.09, 6, Color(0.12, 0.12, 0.13))
	g.pop()
	_walk_over(length)


func _walk_over(length: float) -> void:
	route.path.points.append(route.at(0, 0.8))
	route.position = route.at(0, length)
	route.path.points.append(route.at(0, -0.8))


## Offener Steg unter der Kranbahn. Drei Container pendeln quer darüber.
func _crane_lane() -> void:
	var length := 32.0
	var width := 6.6
	var from := route.position
	var target := route.at(0, length)
	works.deck(from, target, width, 0)
	for z: float in [5.0, 16.0, 27.0]:
		var top := route.at(0, z, -1.4)
		kit.pier(top + Vector3.DOWN * (top.y - route.base), route.yaw, top.y - route.base, Vector2(2.4, 2.0), Vector2(4.4, 3.0), false, DARK * 1.2)
	g.push(from, route.yaw)
	for k in 3:
		var z := 6.0 + k * 10.0
		var spot := route.at(0, z)
		route.path.loads.append(Vector4(spot.x, spot.y, spot.z, route.yaw))
		route.path.load_phases.append(k * 0.36)
		for side: float in [-1.6, 1.6]:
			kit.paint_line([Vector3(-width * 0.5 + 0.2, 0, -z + side), Vector3(width * 0.5 - 0.2, 0, -z + side)], 0.3, HAZARD)
		# Laufträger, an dem die Last hängt
		g.push(Vector3(-14.0, CraneLoad.ROPE + 2.2, -z), -PI * 0.5)
		station.gantry(Vector3.ZERO, 0.0, 28.0)
		for end: float in [-3.0, -25.0]:
			g.tube(Surface.STEEL, [Vector3(0, 0.6, end), Vector3(0, 30.0, end)], 0.1, 6, DARK)
		g.pop()
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(side * width * 0.5, 0.05, -length * 0.5), Vector3(0.2, 0.18, length), 0.03, true, YELLOW * 0.75)
	g.pop()
	for z: float in [1.0, 11.0, 21.0]:
		route.path.points.append(route.at(0, z))
	route.position = target
	route.path.points.append(route.at(0, -0.8))
	_tower_rack(from + route.right() * 24.0 + route.forward() * 14.0, route.yaw - PI * 0.5, 3)
	_tower_rack(from - route.right() * 24.0 + route.forward() * 14.0, route.yaw + PI * 0.5, 3)


## Rollenbahn auf Kniehöhe neben dem Weg, von [param from] nach [param to] am Boden.
func _standing_belt(from: Vector3, to: Vector3) -> void:
	var up := Vector3.UP * BELT_HEIGHT
	crust.roller_belt(from + up, to + up, BELT_WIDTH, from.y)
	# Darunter kommt niemand hindurch.
	var way := to - from
	g.add_box_solid((from + to) * 0.5 + up * 0.5, Vector3(BELT_WIDTH + 0.4 if absf(way.x) < absf(way.z) else absf(way.x), BELT_HEIGHT, absf(way.z) if absf(way.x) < absf(way.z) else BELT_WIDTH + 0.4))


## Rollenbahn im Bogen um den Ursprung.
func _curved_belt(radius: float, from: float, to: float) -> void:
	var h := BELT_WIDTH * 0.5
	var top := BELT_HEIGHT
	var parts := 18
	g.ring(Surface.STEEL, radius - h, radius + h, top - 0.48, top - 0.2, from, to, parts, false, DARK * 0.55)
	for edge: float in [radius - h - 0.1, radius + h + 0.1]:
		g.ring(Surface.STEEL, edge - 0.12, edge + 0.12, top - 0.41, top + 0.09, from, to, parts, false, YELLOW * 0.8)
	var count := roundi(radius * (to - from) / 0.42)
	for k in count:
		var a := lerpf(from, to, (k + 0.5) / count)
		g.push(LevelGeometry.polar(radius - h + 0.1, a, top - 0.12), -a, 0.0, -PI * 0.5)
		g.cylinder(Surface.STEEL, Vector3.ZERO, 0.115, 0.115, BELT_WIDTH - 0.2, 8, false, LIGHT * 0.55)
		g.pop()
	for k in 9:
		var a := lerpf(from, to, (k + 0.5) / 9.0)
		g.push(LevelGeometry.polar(radius, a), -a)
		for x: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x * h * 0.84, (top - 0.4) * 0.5, 0), Vector3(0.24, top - 0.4, 0.3), 0.04, false, DARK)
		if k % 2 == 0:
			kit.light_strip(Vector3(h + 0.26, top - 0.16, -0.5), Vector3(h + 0.26, top - 0.16, 0.5), Vector3.RIGHT, AMBER, 12.0, 0.16, 10.0)
		# Fester Kern statt vieler Einzelteile
		g.add_box_solid(Vector3(0, top * 0.5, 0), Vector3(BELT_WIDTH + 0.4, top, radius * (to - from) / 9.0 + 0.5))
		if k == 2 or k == 6:
			crust.container(Vector3(0, top, 0), 0.0, LevelCrust.BLUE_PAINT if k == 2 else LevelCrust.GREY_PAINT, Vector3(1.9, 1.7, 3.4))
		g.pop()

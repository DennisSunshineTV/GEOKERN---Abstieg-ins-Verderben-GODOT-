extends LevelPlan
## Level 8 „Sicherheitsring“: Der Weg führt in einem weiten Bogen durch eine runde
## Hochsicherheitsanlage. Vier Kontrolldecks über dem Schacht, dazwischen bewegliche
## Laserschranken, am Ende die Kammer hinter der Tresortür.

## Der Ring besteht aus Geraden und Bögen, die alle dieselbe Mitte haben.
const BEND := deg_to_rad(75.0)
const BEND_RADIUS := 22.0
const DECK := 24.0
const LINK := 5.0
const WALL := 60.0
const ROOF := 34.0
const COLD := Color(0.78, 0.86, 1.0)

var _center := Vector3.ZERO


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 8, Vector3(0, 0, 18), -36.0)
	route.support = LevelRoute.Support.PIER
	route.accent = RED
	route.rail = Color(0.17, 0.17, 0.18)
	route.wall = DARK * 1.25
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.68
	baker.min_sky = 0.30
	baker.damp = 0.8
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.15, 0.145, 0.14, 0.32)
	baker.wet = 1.0

	_lock_room()
	route.tunnel(14, PackedVector2Array(), 3.0, RED)
	route.deck(20, 0.0, 5.0)
	_first_deck()
	_link()
	_terminal_deck()
	_link()
	_data_deck()
	_link()
	_system_deck()
	route.tunnel(19, PackedVector2Array(), 3.0, RED)
	route.checkpoint(-2.0)
	_arena()
	_ring()
	_finish(baker)


## Verbindung zweier Decks: gerades Stück, Bogen, gerades Stück.
func _link() -> void:
	route.checkpoint(-1.0)
	route.deck(LINK, 0.0, 6.0)
	route.arc(BEND_RADIUS, BEND, 6.4)
	route.deck(LINK, 0.0, 6.0)


## Geschlossener Schleusenraum, in dem das Level beginnt.
func _lock_room() -> void:
	route.has_railing = false
	var center := route.platform(20, 14, 0, 0.0, false)
	route.has_railing = true
	g.push(center, route.yaw)
	var tone := DARK * 1.25
	station.wall(Vector3(-7.4, -0.4, -10.2), Vector3(7.4, -0.4, -10.2), 8.4, [Vector4(4.2, 6.4, 0, 6.4)], tone)
	station.wall(Vector3(7.4, -0.4, 10.2), Vector3(-7.4, -0.4, 10.2), 8.4, [], tone)
	for x: float in [-7.2, 7.2]:
		station.wall(Vector3(x, -0.4, 10.2), Vector3(x, -0.4, -10.2), 8.4, [], tone)
	station.ceiling(Vector3(0, 8.0, 0), Vector2(14.4, 20.4), 6.6, COLD, 60.0, 1, DARK)
	for x: float in [-1.0, 1.0]:
		for z: float in [-6.0, 0.5, 7.0]:
			g.box(Surface.CONCRETE, Vector3(x * 6.6, 3.8, z), Vector3(0.9, 7.6, 1.3), 0.12, true, DARK * 1.3)
			crust.alarm(Vector3(x * 6.05, 3.0, z), -x * PI * 0.5)
	kit.crate_stack(Vector3(-4.6, 0, 3.8), 1.6)
	kit.crate_stack(Vector3(4.8, 0, -2.8), 1.5, false)
	kit.console(Vector3(5.4, 0, 3.8), -PI * 0.5, 2.2, RED)
	works.grate(Vector3(0, 0, 0), Vector2(2.6, 13))
	kit.paint_line([Vector3(-2.2, 0, 9.6), Vector3(-2.2, 0, -9.6)], 0.3, HAZARD)
	kit.paint_line([Vector3(2.2, 0, 9.6), Vector3(2.2, 0, -9.6)], 0.3, HAZARD)
	g.pop()


## Gemeinsame Ausstattung der Ringdecks. Außen (+X) schließt ein Sims zur Wand an.
func _dress_deck(center: Vector3, yaw: float, has_ledge := true) -> void:
	g.push(center, yaw)
	works.grate(Vector3(-6.4, 0, 0), Vector2(3.0, 15))
	kit.paint_line([Vector3(-8.6, 0, 11.6), Vector3(-8.6, 0, -11.6)], 0.5, HAZARD)
	for z: float in [-9.0, 0.0, 9.0]:
		kit.light_strip(Vector3(-11.4, 0.03, z - 0.7), Vector3(-11.4, 0.03, z + 0.7), Vector3.UP, RED, 12.0, 0.24, 12.0)
	if has_ledge:
		g.box(Surface.CONCRETE, Vector3(14.0, -1.4, 0), Vector3(3.8, 2.2, 22), 0.1, true, DARK * 1.4)
	g.pop()


## Erster Sicherheitsbereich.
func _first_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(DECK, DECK, 0, 0.0, false)
	_center = center - Vector3(cos(yaw), 0, -sin(yaw)) * (BEND_RADIUS + (DECK * 0.5 + LINK) / tan(BEND * 0.5))
	_dress_deck(center, yaw)
	g.push(center, yaw)
	kit.crate_stack(Vector3(9.4, 0, 7.4), 1.5)
	kit.crate_stack(Vector3(9.6, 0, -7.6), 1.6)
	kit.barrier(Vector3(4.6, 0, 4.4), 0.5, 3.4)
	kit.barrier(Vector3(-4.4, 0, -5.6), 0.3, 3.4)
	g.pop()


## Deck mit den Kontrollterminals und einem Leitstand an der Wand.
func _terminal_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(DECK, DECK, 0, 0.0, false)
	_dress_deck(center, yaw, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(15.6, -0.6, 0), -PI * 0.5, 13.0, 3.4, RED)
	crust.servers(Vector3(-6.6, 0, -10.4), 0.0, 3, RED)
	kit.barrier(Vector3(3.6, 0, 3.4), -0.4, 3.0)
	kit.crate_stack(Vector3(9.4, 0, 9.4), 0.2, false)
	g.pop()


## Datendeck vor einer verschlossenen Tresortür.
func _data_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(DECK, DECK, 0, 0.0, false)
	_dress_deck(center, yaw)
	g.push(center, yaw)
	crust.vault(Vector3(14.9, -0.3, 0), -PI * 0.5, 7.4)
	crust.servers(Vector3(8.6, 0, 10.6), PI, 3, RED)
	crust.servers(Vector3(8.6, 0, -10.6), 0.0, 3, RED, true)
	kit.barrier(Vector3(-3.0, 0, 5.0), 0.2, 3.0)
	g.pop()


## Zentrales Sicherheitssystem, rechts öffnet sich die Tresortür zur Kammer.
func _system_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(DECK, DECK, 1, 0.0, false)
	_dress_deck(center, yaw, false)
	g.push(center, yaw)
	crust.vault(Vector3(13.4, -0.05, 3.2 - DECK * 0.5), -PI * 0.5, 5.6, 1.0)
	kit.console(Vector3(-3.0, 0, -11.0), 0.0, 3.0, RED)
	kit.console(Vector3(1.0, 0, -11.0), 0.0, 3.0, AMBER)
	kit.crate_stack(Vector3(9.2, 0, 8.8), 0.3)
	kit.barrier(Vector3(3.4, 0, 3.6), 0.6, 3.2)
	g.pop()


## Kammer der Sperrkrone.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, RED, false, AMBER)
	station.round_hall(35.0, 30.0, Vector2(9, 7), 10.0, DARK * 1.25, RED)
	for k in 7:
		var a := PI * 0.5 + TAU * (k + 1.0) / 8.0
		kit.banner(LevelGeometry.polar(32.2, a + 0.16, 22.0), atan2(-cos(a + 0.16), -sin(a + 0.16)), 3.0, 9.0)
	for a: float in [-PI * 0.5, 0.0, PI]:
		crust.vault(LevelGeometry.polar(33.6, a, -0.2), atan2(-cos(a), -sin(a)), 5.4)
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		crust.post_lantern(LevelGeometry.polar(30.8, a))
	works.light_shaft(Vector3.ZERO, 32.0, 14.0, Color(0.05, 0.05, 0.06), Color(0.20, 0.22, 0.26))
	g.add_lamp(Vector3(0, 24, 0), COLD, 260.0, 50.0)
	g.pop()


## Schachtwand mit Balkonen, roter Mittelsäule und Glaskuppel.
func _ring() -> void:
	var bottom := route.base
	g.push(_center)
	var count := 56
	var width := 2.0 * (WALL + 0.6) * tan(PI / count) + 0.06
	for k in count:
		var a := TAU * k / count
		var spot := LevelGeometry.polar(WALL + 0.6, a)
		var is_open := route.is_tunnel(_center + spot + Vector3.UP)
		g.push(spot, atan2(-cos(a), -sin(a)))
		for part: Vector2 in ([Vector2(bottom, -1.0), Vector2(9.0, ROOF)] if is_open else [Vector2(bottom, ROOF)]):
			g.box(Surface.CONCRETE, Vector3(0, (part.x + part.y) * 0.5, 0), Vector3(width, part.y - part.x, 1.2), 0.0, true, DARK * 1.05)
		if not is_open:
			var is_pillar := k % 7 == 3
			g.box(Surface.CONCRETE, Vector3(width * 0.5, (bottom + ROOF) * 0.5, 0.8), Vector3(0.7, ROOF - bottom, 0.6), 0.0, false, DARK * 1.2)
			if is_pillar:
				g.box(Surface.CONCRETE, Vector3(0, (bottom + ROOF) * 0.5, 1.6), Vector3(3.4, ROOF - bottom, 2.2), 0.2, false, DARK * 1.0)
				kit.banner(Vector3(0, 27.0, 2.9), 0.0, 2.8, 11.0)
				crust.alarm(Vector3(0, 7.2, 2.7))
			elif k % 2 == 0:
				kit.light_strip(Vector3(-1.2, 7.6, 0.64), Vector3(1.2, 7.6, 0.64), Vector3.BACK, RED, 24.0, 0.3, 22.0)
			for y: float in [12.6, 21.6, -9.4, -20.4]:
				if (k + roundi(y)) % 3 == 0:
					kit.light_strip(Vector3(-0.9, y, 0.64), Vector3(0.9, y, 0.64), Vector3.BACK, AMBER if y > 0.0 else RED, 22.0, 0.34, 20.0)
		g.pop()
	for y: float in [10.0, 19.0, -12.0, -23.0]:
		g.ring(Surface.CONCRETE, WALL - 5.0, WALL + 0.1, y - 0.9, y, 0, TAU, count, false, DARK * 0.9)
		var rail := PackedVector3Array()
		for k in count + 1:
			rail.append(LevelGeometry.polar(WALL - 4.8, TAU * k / count, y))
		kit.railing(rail, route.rail)
	_seal_entries()
	# Grund des Schachts und die rote Mittelsäule
	g.ring(Surface.PLATES, 0.0, WALL + 1.0, bottom - 1.0, bottom, 0, TAU, 40, true, DARK)
	mantle.lift_column(Vector3.ZERO, 7.0, bottom, ROOF + 2.0, RED * 0.8, 12, 11.0)
	g.ring(Surface.CONCRETE, 7.0, 12.0, -2.0, -0.6, 0, TAU, 28, true, DARK * 1.4)
	for k in 6:
		var a := TAU * k / 6.0
		works.beam(LevelGeometry.polar(11.0, a, -1.4), LevelGeometry.polar(27.0, a, -2.4), 0.9, DARK)
		works.light_shaft(LevelGeometry.polar(22.0, a, bottom), ROOF - bottom, 9.0, Color(0.035, 0.012, 0.012), Color(0.15, 0.16, 0.19))
	_dome()
	g.pop()


## Füllt die Wand neben den beiden schräg durchstoßenden Tunneln.
func _seal_entries() -> void:
	for item in route._tunnels:
		var from: Vector3 = item[0] - _center
		var length: float = item[2]
		g.push(from, item[1])
		for side: float in [-1.0, 1.0]:
			g.box(Surface.CONCRETE, Vector3(side * 9.4, (route.base + 9.6) * 0.5, -length * 0.5), Vector3(6.0, 9.6 - route.base, minf(length - 2.0, 12.0)), 0.1, true, DARK * 0.95)
		g.box(Surface.CONCRETE, Vector3(0, 9.4, -length * 0.5), Vector3(24.8, 0.8, minf(length - 2.0, 12.0)), 0.1, true, DARK * 0.95)
		g.pop()


## Kuppel aus Glasstreifen, durch die kaltes Licht fällt.
func _dome() -> void:
	g.ring(Surface.CONCRETE, 38.0, WALL + 1.4, ROOF, ROOF + 1.2, 0, TAU, 40, false, DARK * 1.4)
	var ribs := 20
	var rings: Array[Vector2] = [Vector2(38.0, ROOF + 0.6), Vector2(29.0, ROOF + 7.0), Vector2(18.0, ROOF + 11.5), Vector2(7.5, ROOF + 13.5)]
	for k in ribs:
		var a := TAU * k / ribs
		var b := TAU * (k + 1.0) / ribs
		for m in rings.size() - 1:
			var low := rings[m]
			var high := rings[m + 1]
			works.beam(LevelGeometry.polar(low.x, a, low.y), LevelGeometry.polar(high.x, a, high.y), 0.6, DARK * 0.7)
			works.beam(LevelGeometry.polar(high.x, a, high.y), LevelGeometry.polar(high.x, b, high.y), 0.4, DARK * 0.7)
			if (k * 3 + m) % 4 != 1:
				g.quad(Surface.GLOW, LevelGeometry.polar(low.x, b, low.y + 0.4), LevelGeometry.polar(low.x, a, low.y + 0.4), LevelGeometry.polar(high.x, a, high.y + 0.4), LevelGeometry.polar(high.x, b, high.y + 0.4), Color(COLD * 0.34, 1.0), 12.0)
	for k in 8:
		g.add_lamp(LevelGeometry.polar(30.0, TAU * k / 8.0, ROOF - 3.0), COLD, 300.0, 58.0)

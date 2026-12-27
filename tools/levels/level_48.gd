extends LevelPlan
## Level 48 „Befehlsarchiv“: hier liegt die Notfalldirektive. Runder Saal voller blauer
## Datensäulen, Leitpulte und roter Notbeleuchtung, dazwischen Schranken aus Licht.

const DATA := Color(0.30, 0.72, 1.0)
const ALERT := Color(1.0, 0.16, 0.10)
const WARM := Color(1.0, 0.78, 0.58)
const ROCK := Color(0.66, 0.56, 0.56)
const IRON := LevelReactor.IRON
const CEILING := 62.0


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 48, Vector3(0, 0, 16), -24.0)
	g.chunk_size = 48.0
	route.support = LevelRoute.Support.PIER
	route.stone = ROCK
	route.wall = IRON * 0.7
	route.accent = ALERT
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.68
	baker.min_sky = 0.40
	baker.damp = 0.6
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.13, 0.12, 0.12, 0.26)
	baker.wet = 1.0

	_entry()
	route.tunnel(14, LevelIndustry.chamfer(7.6, 6.0, 1.2), 3.0, ALERT)
	_desk_gallery()
	route.checkpoint()
	route.holo(5.0)
	route.arc(46.0, 0.34, 6.0)
	route.holo(4.0)
	route.deck(9, 0.0, 5.0)
	_shelf_hall()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.holo(6.0)
	route.deck(12, 0.0, 5.0)
	route.gap(2.1)
	route.deck(6, 0.0, 5.0)
	_projection_room()
	route.checkpoint()
	for k in 3:
		route.gap(2.1, [0.3, -0.3, 0.2][k])
		route.slab([4.6, 4.8, 4.6][k], 0.0, 26.0, true)
	route.gap(2.1)
	route.holo(4.0)
	route.deck(8, 0.0, 5.0)
	_directive_hall()
	route.checkpoint()
	route.holo(6.0)
	route.arc(46.0, -0.34, 6.0)
	route.stairs(3.8, 5.0)
	_guard_deck()
	route.checkpoint()
	route.tunnel(16, LevelIndustry.chamfer(7.6, 6.0, 1.2), 3.0, ALERT)
	route.checkpoint(-2.0)
	_arena()
	_hall()
	_finish(baker)


## Leitpult mit zwei großen Schirmen und einem Stuhl davor. Bedienseite +Z.
func _workstation(position: Vector3, yaw: float, width := 3.4) -> void:
	g.push(position, yaw)
	kit.console(Vector3.ZERO, 0.0, width, DATA)
	g.box(Surface.ARMOR, Vector3(0, 1.3, -1.0), Vector3(width + 0.5, 2.6, 0.7), 0.16, true, IRON * 0.7)
	for side: float in [-1.0, 1.0]:
		station.monitor(Vector3(side * width * 0.25, 1.35, -0.55), 0.0, DATA, Vector2(width * 0.44, 1.05))
		kit.light_strip(Vector3(side * (width * 0.5 + 0.16), 0.5, -0.62), Vector3(side * (width * 0.5 + 0.16), 1.7, -0.62), Vector3.BACK, ALERT, 6.0, 0.12, 10.0)
	station.desk(Vector3(0, 0, 1.0), 0.0, width * 0.8, DATA)
	g.pop()


## Lange rote Fahne von einem Ausleger.
func _flag(top: Vector3, yaw: float, length := 9.0) -> void:
	kit.banner(top, yaw, 2.6, length, LevelRuins.Sign.LONG_BANNER, Color(0.95, 0.20, 0.16))


func _entry() -> void:
	var center := route.platform(20, 18, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 9.8), 0.0, 8.4, 7.0, 0.0, ALERT, IRON)
	g.box(Surface.ARMOR, Vector3(0, 6, 12.0), Vector3(32, 40, 3.4), 0.3, true, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		reactor.data_column(Vector3(x * 13.0, -24.0, 2.0), 2.4, 50.0, DATA)
		crust.servers(Vector3(x * 7.6, 0, 4.6), -x * PI * 0.5, 3)
		crust.alarm(Vector3(x * 4.8, 0, 8.4), PI)
	works.grate(Vector3.ZERO, Vector2(3.4, 14))
	g.pop()


## Pultreihe links, Blick auf die Säulen (Vorlagenbild).
func _desk_gallery() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, yaw)
	for z: float in [-7.0, 0.0, 7.0]:
		_workstation(Vector3(-10.4, 0, z), PI * 0.5, 4.6)
	reactor.data_column(Vector3(20.0, -24.0, -6.0), 3.6, 56.0, DATA)
	reactor.data_column(Vector3(20.0, -24.0, 7.0), 3.0, 50.0, DATA)
	labs.archive_tower(Vector3(-24.0, -24.0, 0.0), 0.0, 7.0, 52.0, 1.9, false, DATA)
	crust.servers(Vector3(9.4, 0, 8.0), -PI * 0.5, 3)
	kit.barrier(Vector3(3.2, 0, 1.6), 0.2, 3.0)
	kit.barrier(Vector3(-2.4, 0, -4.4), -0.2, 3.0)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 16))
	station.papers(Vector3(-5.0, 0, 3.0), 3.0, 12)
	_flag(Vector3(-13.4, 12.0, 11.0), 0.4)
	_flag(Vector3(13.4, 12.0, -11.0), 0.3)
	for x: float in [-1.0, 1.0]:
		works.beam(Vector3(x * 13.4, -24.0, -x * -11.0), Vector3(x * 13.4, 13.0, -x * -11.0), 0.7, IRON * 0.6, false, Surface.ARMOR)
	g.pop()


func _shelf_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, yaw)
	for z: float in [-6.6, 0.0, 6.6]:
		crust.servers(Vector3(9.6, 0, z), -PI * 0.5, 4)
		crust.servers(Vector3(-9.6, 0, z), PI * 0.5, 4)
	labs.archive_tower(Vector3(23.0, -24.0, 0.0), 0.0, 6.6, 58.0, 1.9, false, DATA)
	reactor.data_column(Vector3(-19.0, -24.0, 0.0), 3.4, 54.0, DATA)
	kit.barrier(Vector3(0.0, 0, 2.0), 0.0, 3.0)
	kit.barrier(Vector3(3.6, 0, -4.0), 0.5, 3.0)
	works.grate(Vector3(0, 0, -0.5), Vector2(4.0, 15))
	station.papers(Vector3(3.0, 0, 3.0), 3.4, 14)
	labs.halo_lamp(Vector3(0, 15.0, 0), 6.0, 4, DATA, 5.0)
	g.pop()


## Projektionsraum: das Schichtmodell der Erde über dem Tisch.
func _projection_room() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, yaw)
	labs.holo_table(Vector3(8.0, 0, 0.0), 2.6, DATA)
	_hologram(Hologram.Kind.STRATA, Vector3(8.0, 4.4, 0.0), 0.0, 2.2)
	g.add_lamp(Vector3(8.0, 4.4, 0.0), DATA, 80.0, 14.0)
	for z: float in [-6.4, 6.4]:
		_workstation(Vector3(-10.4, 0, z), PI * 0.5, 4.6)
	reactor.data_column(Vector3(-20.0, -28.0, 0.0), 3.6, 60.0, DATA)
	reactor.data_column(Vector3(21.0, -28.0, -8.0), 3.0, 58.0, DATA)
	reactor.data_column(Vector3(21.0, -28.0, 8.0), 3.0, 58.0, DATA)
	kit.barrier(Vector3(-2.6, 0, 0.4), 0.2, 3.0)
	kit.crate_stack(Vector3(9.0, 0, 9.4), 0.1, false)
	works.grate(Vector3(-0.4, 0, 0), Vector2(3.4, 16))
	_flag(Vector3(13.6, 12.0, 0.0), -PI * 0.5)
	works.beam(Vector3(13.8, -20.0, 0.0), Vector3(13.8, 13.0, 0.0), 0.7, IRON * 0.6, false, Surface.ARMOR)
	g.pop()


## Direktivensaal: Hier steht der Befehl, der die Kerne überlädt.
func _directive_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(24, 24, 0, 0.0, false)
	g.push(center, yaw)
	labs.holo_table(Vector3(-8.0, 0, -1.0), 2.4, ALERT)
	_hologram(Hologram.Kind.GLOBE, Vector3(-8.0, 4.4, -1.0), 0.0, 2.0)
	g.add_lamp(Vector3(-8.0, 4.4, -1.0), ALERT, 80.0, 14.0)
	for z: float in [-6.8, 0.0, 6.8]:
		crust.servers(Vector3(10.2, 0, z), -PI * 0.5, 4)
	labs.archive_tower(Vector3(-24.0, -28.0, 4.0), 0.0, 6.6, 62.0, 1.9, false, DATA)
	reactor.data_column(Vector3(20.0, -28.0, 0.0), 3.6, 60.0, ALERT)
	kit.barrier(Vector3(2.8, 0, -2.0), -0.2, 3.0)
	kit.barrier(Vector3(-1.6, 0, 4.4), 0.3, 3.0)
	works.grate(Vector3(0.4, 0, 0), Vector2(3.4, 16))
	labs.halo_lamp(Vector3(0, 15.0, 0), 6.0, 4, ALERT, 5.0)
	station.papers(Vector3(-4.0, 0, 5.0), 3.0, 12)
	g.pop()


func _guard_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(23, 23, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		reactor.data_column(Vector3(x * 19.0, -32.0, -3.0), 3.4, 62.0, DATA)
		_flag(Vector3(x * 7.6, 11.0, -11.8), 0.0, 8.0)
		works.beam(Vector3(x * 10.6, 0.0, -11.9), Vector3(x * 10.6, 11.6, -11.9), 0.6, IRON * 0.6, false, Surface.ARMOR)
		crust.alarm(Vector3(x * 5.6, 0, -10.8), PI)
	works.beam(Vector3(-10.6, 11.4, -11.9), Vector3(10.6, 11.4, -11.9), 0.7, IRON * 0.6, false, Surface.ARMOR)
	_workstation(Vector3(-10.0, 0, 4.6), PI * 0.5, 4.2)
	crust.servers(Vector3(9.6, 0, 4.0), -PI * 0.5, 4)
	kit.barrier(Vector3(2.8, 0, 0.6), 0.2, 3.0)
	kit.barrier(Vector3(-3.0, 0, -2.4), -0.3, 3.0)
	works.grate(Vector3.ZERO, Vector2(4.0, 15))
	g.pop()


## Kernregister: runder Saal, hinten Podest und Treppe vor den großen Säulen.
func _arena() -> void:
	var radius := 27.0
	var center := route.arena(radius)
	var depth := center.y - route.base
	g.push(center, route.yaw)
	mantle.arena_floor(radius, ALERT, false, DATA)
	g.cylinder(Surface.CONCRETE, Vector3(0, -depth, 0), radius * 0.8, radius + 0.6, depth - 1.0, 44, false, ROCK * 0.7)
	crust.parapet(radius, 8.0, IRON * 0.6, ALERT)
	# Podest mit Treppe jenseits der Brüstung
	g.push(LevelGeometry.polar(radius + 1.4, -PI * 0.5))
	kit.stairs(Vector3(0, 0, -0.2), 0.0, 12.0, 4.0, 0.42, Surface.CONCRETE)
	g.box(Surface.CONCRETE, Vector3(0, -depth * 0.5 + 2.0, -18.0), Vector3(44, depth + 4.0, 18), 0.3, false, IRON * 0.6)
	g.cylinder(Surface.ARMOR, Vector3(0, 4.0, -15.0), 5.0, 4.6, 1.2, 28, false, IRON * 0.8)
	for x: float in [-1.0, 1.0]:
		for k in 2:
			mantle.obelisk(Vector3(x * (9.0 + 6.0 * k), 4.0, -14.0), 0.0, 7.0, 1.8, WARM, false)
	g.pop()
	for k in 7:
		var a := -PI * 0.5 + (k - 3) * 0.23
		var big := k == 3
		reactor.data_column(LevelGeometry.polar(radius + (30.0 if big else 26.0), a, -depth), 6.4 if big else 3.4, CEILING - 6.0, DATA, false)
	for k in 6:
		var a := PI * 0.5 + (1.0 if k % 2 else -1.0) * (0.62 + 0.42 * (k / 2))
		labs.archive_tower(LevelGeometry.polar(radius + 11.0, a, -depth), 0.0, 5.6, depth + 34.0, 1.9, false, DATA)
		_flag(LevelGeometry.polar(radius + 4.4, a, 17.0), atan2(-cos(a), -sin(a)), 11.0)
	# Rote Galerie
	g.ring(Surface.ARMOR, radius + 15.0, radius + 21.0, 14.0, 15.0, 0, TAU, 48, false, IRON * 0.6)
	for k in 24:
		var a := TAU * k / 24.0
		var p := LevelGeometry.polar(radius + 14.9, a, 14.5)
		var t := LevelGeometry.polar(1.4, a + PI * 0.5)
		kit.light_strip(p - t, p + t, -LevelGeometry.polar(1.0, a), ALERT, 60.0, 0.36, 26.0)
	labs.halo_lamp(Vector3(0, 26.0, 0), 12.0, 8, DATA, 7.0)
	mantle.orbit_ring(Vector3(0, 24, -8.0), radius * 1.08, 0.05, 0.0, ALERT, 30)
	g.add_lamp(Vector3(0, 20, 0), Color(1.0, 0.88, 0.84), 560.0, 56.0)
	g.pop()


## Rot ausgeleuchtete Halle voller Archivtürme.
func _hall() -> void:
	var box := mantle.enclose(route, 34.0, CEILING + 10.0, Surface.ROCK, 0.0, 6.0, ROCK, -1, true)
	var area := Rect2(box.position.x - 40, box.position.z - 40, box.size.x + 80, box.size.z + 80)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 1.2 * sin(x * 0.09) + 1.2 * cos(z * 0.08), 8.0, ROCK * 0.7)
	for x in range(roundi(box.position.x), roundi(box.end.x), 30):
		for z in range(roundi(box.position.z), roundi(box.end.z), 30):
			g.add_lamp(Vector3(x, route.base + 7.0, z), ALERT, 300.0, 40.0)
	for k in range(4, route.path.points.size() - 4, 5):
		var spot := route.path.points[k]
		if spot.distance_to(route.path.arena) > route.path.arena_radius + 14.0:
			g.add_lamp(spot + Vector3.UP * 18.0, WARM, 300.0, 42.0)
	var index := [0]
	_scatter(box.grow(6.0), 18, 20.0, 19.0, func(spot: Vector3, yaw: float) -> void:
		index[0] += 1
		var kind: int = index[0] % 3
		if kind == 0:
			labs.archive_tower(spot, yaw, 6.0, 48.0, 1.9, false, DATA)
		elif kind == 1:
			reactor.data_column(spot, 3.2, CEILING, ALERT if index[0] % 2 else DATA, false)
		else:
			mantle.bastion(spot, yaw, Vector3(13, 50, 10), ALERT, IRON * 0.8))

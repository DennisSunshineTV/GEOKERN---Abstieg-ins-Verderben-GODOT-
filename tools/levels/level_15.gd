extends LevelPlan
## Level 15 „Gedächtniskammer“: unterirdisches Forschungsarchiv aus runden Speichertürmen.
## Bogengang um das Erdmodell, Lesehalle, Speicherdeck, Glasplattformen, Arbeitsplätze.

const SHELF := LevelLabs.SHELF
const BRONZE := Color(0.44, 0.36, 0.26)


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 15, Vector3(0, 0, 18), -40.0)
	route.support = LevelRoute.Support.PIER
	route.accent = SHELF
	route.rail = BRONZE
	kit.rail = route.rail
	route.stone = Color(0.66, 0.68, 0.74)
	route.wall = DARK * 1.1
	baker.lamp_scale = 1.8
	baker.lamp_limit = 0.7
	baker.min_sky = 0.42
	baker.damp = 0.8
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.17, 0.165, 0.155, 0.36)
	baker.wet = 1.0

	_entrance()
	_globe_walk()
	_reading_hall()
	route.checkpoint()
	route.stairs(3.8, 5.0)
	route.deck(16)
	_storage_deck()
	route.checkpoint()
	route.broken_deck(24, 2, 0.6)
	for k in 3:
		route.gap(2.0, 0.3)
		route.slab(4.4, 0.0, 18.0, true)
	route.gap(2.0)
	_control_deck()
	route.checkpoint()
	route.arc(20.0, -PI * 0.5)
	route.deck(10)
	_workplaces()
	route.checkpoint()
	route.stairs(-2.85)
	route.deck(8)
	route.tunnel(12, PackedVector2Array(), 4.0, SHELF)
	_vault_door()
	route.checkpoint()
	route.deck(12)
	route.tunnel(16, PackedVector2Array(), 4.0, SHELF)
	route.checkpoint(-2.0)
	_arena()
	_cavern()
	_finish(baker)


func _posts(spots: Array[Vector3]) -> void:
	for spot in spots:
		kit.bollard(spot, 1.7, SHELF)


## Ankunft: Empfang mit Pulten, Blick auf den Bogengang.
func _entrance() -> void:
	var center := route.platform(20, 16, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 10.4), PI, 8.0, 6.4, 0.0, SHELF, DARK * 1.2)
	for x: float in [-1.0, 1.0]:
		station.desk(Vector3(x * 5.6, 0, 3.4), -x * PI * 0.5, 2.6, TEAL)
		works.grate(Vector3(x * 2.4, 0, -2.0), Vector2(1.8, 12))
		labs.archive_tower(Vector3(x * 20.0, route.base, 1.0), -x * PI * 0.5, 8.0, 67.0, 1.7)
	station.papers(Vector3(-4.0, 0, 1.0), 2.4, 12)
	kit.crate_stack(Vector3(6.2, 0, -7.0), 0.2, false)
	_posts([Vector3(-7.2, 0, 9.0), Vector3(7.2, 0, 9.0), Vector3(-7.2, 0, -9.2), Vector3(7.2, 0, -9.2)])
	g.pop()


## Gebogener Gang um den Tisch mit dem aufgeschnittenen Erdmodell (Bildvorlage, links).
func _globe_walk() -> void:
	route.deck(6)
	var center := route.arc(17.0, PI * 0.5, 6.0)
	g.push(center, route.yaw)
	g.cylinder(Surface.ARMOR, Vector3(0, route.base - center.y, 0), 8.0, 7.0, center.y - route.base - 0.4, 24, false, DARK * 0.5)
	mantle.lathe(Surface.ARMOR, Vector3.ZERO, [Vector2(7.0, -2.0), Vector2(9.4, -1.2), Vector2(9.4, -0.4), Vector2(0.01, -0.4)], 28, DARK * 0.7)
	labs.holo_table(Vector3(0, -0.4, 0), 5.2)
	_hologram(Hologram.Kind.GLOBE, Vector3(0, 6.6, 0), 0.0, 4.6)
	g.add_lamp(Vector3(0, 7, 0), TEAL, 160.0, 26.0)
	for k in 12:
		kit.bollard(LevelGeometry.polar(9.0, TAU * k / 12.0, -0.4), 1.5, SHELF)
	g.pop()
	route.deck(6)


## Lesehalle mit Schichtenmodell und Regalreihen.
func _reading_hall() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 26, 1, 0.0, false)
	g.push(center, yaw)
	labs.holo_table(Vector3(-8.2, 0, -7.0), 3.0)
	_hologram(Hologram.Kind.STRATA, Vector3(-8.2, 1.3, -7.0), PI * 0.5, 0.86)
	labs.archive_tower(Vector3(-24.0, route.base - center.y, 0), PI * 0.5, 10.0, 70.0, 1.8)
	labs.archive_tower(Vector3(-5.0, route.base - center.y, -26.0), 0.0, 9.0, 62.0, 1.8)
	for z: float in [3.6, 8.0]:
		station.shelf(Vector3(-10.6, 0, z), PI * 0.5, 4.0, 4)
	station.desk(Vector3(9.8, 0, 8.6), -PI * 0.5, 2.6, TEAL)
	station.desk(Vector3(9.8, 0, 4.6), -PI * 0.5, 2.6, TEAL)
	station.papers(Vector3(6.4, 0, 6.4), 3.0, 16)
	kit.crate_stack(Vector3(3.0, 0, -11.4), 1.5, false)
	works.grate(Vector3(0, 0, 1.0), Vector2(3.4, 14))
	_posts([Vector3(12.2, 0, 12.4), Vector3(-12.2, 0, 12.4), Vector3(12.2, 0, -4.6), Vector3(-2.0, 0, -12.6)])
	g.pop()


## Deck mit den beschädigten Datenspeichern.
func _storage_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 28, 0, 0.0, false)
	g.push(center, yaw)
	for x: float in [-1.0, 1.0]:
		labs.archive_tower(Vector3(x * 23.0, route.base - center.y, -3.0), -x * PI * 0.5, 8.4, 64.0 + x * 6.0, 1.8)
		crust.servers(Vector3(x * 12.4, 0, 6.8), -x * PI * 0.5, 4, SHELF, x > 0.0)
		crust.servers(Vector3(x * 12.4, 0, -6.4), -x * PI * 0.5, 3, TEAL, x < 0.0)
		kit.barrier(Vector3(x * 6.0, 0, -5.0), x * 0.5, 3.0)
	crust.cable_bundle([Vector3(-11.4, 0, 3.0), Vector3(-6.0, 0, 2.0), Vector3(0.0, 0, 4.0), Vector3(6.0, 0, 1.6), Vector3(11.4, 0, 3.4)])
	works.grate(Vector3(0, 0, -2.0), Vector2(4.0, 14))
	kit.rubble(Vector3(10.0, 0, 0.6), 1.6, 9, 0.6)
	_posts([Vector3(-13.0, 0, 12.6), Vector3(13.0, 0, 12.6), Vector3(-13.0, 0, -12.6), Vector3(13.0, 0, -12.6)])
	g.pop()


## Gläserne Kontrollplattform mit Schaltpulten rundum.
func _control_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, yaw)
	mantle.control_room(Vector3(-18.4, -0.6, 1.0), PI * 0.5, 16.0, 4.4, TEAL)
	labs.archive_tower(Vector3(25.0, route.base - center.y, 0), -PI * 0.5, 9.0, 72.0, 1.8)
	kit.console(Vector3(10.6, 0, 5.0), -PI * 0.5, 3.0, TEAL)
	kit.console(Vector3(10.6, 0, -5.0), -PI * 0.5, 3.0, SHELF)
	kit.console(Vector3(-8.0, 0, -12.0), 0.0, 3.0, TEAL)
	_glass_floor(Vector3(0, 0, 0), 5.0)
	kit.crate_stack(Vector3(-10.4, 0, 9.8), 0.3)
	_posts([Vector3(12.4, 0, 12.4), Vector3(12.4, 0, -12.4), Vector3(-12.4, 0, -12.4)])
	g.pop()


## Beleuchtete Scheibe im Boden, eingefasst von Stahl.
func _glass_floor(center: Vector3, radius: float) -> void:
	g.push(center)
	g.ring(Surface.STEEL, radius, radius + 0.35, 0.0, 0.03, 0, TAU, 36, false, DARK * 0.6)
	for k in 12:
		var a := TAU * k / 12.0
		var b := TAU * (k + 1) / 12.0
		g.quad(Surface.PANE, LevelGeometry.polar(radius * 0.3, b, 0.02), LevelGeometry.polar(radius, b, 0.02), LevelGeometry.polar(radius, a, 0.02), LevelGeometry.polar(radius * 0.3, a, 0.02), Color(TEAL * 0.5, 0.42), 9.0)
		var spot := LevelGeometry.polar(radius * 0.94, (a + b) * 0.5, 0.03)
		var along := LevelGeometry.polar(0.5, (a + b) * 0.5 + PI * 0.5)
		kit.light_strip(spot - along, spot + along, Vector3.UP, TEAL, 6.0, 0.1, 9.0)
	g.pop()


## Verlassene Arbeitsplätze, hier liegen die Baupläne.
func _workplaces() -> void:
	var yaw := route.yaw
	var center := route.platform(28, 27, 0, 0.0, false)
	g.push(center, yaw)
	labs.archive_tower(Vector3(-24.0, route.base - center.y, -2.0), PI * 0.5, 9.0, 66.0, 1.8)
	labs.archive_tower(Vector3(24.0, route.base - center.y, 4.0), -PI * 0.5, 9.0, 60.0, 1.8)
	for x: float in [-1.0, 1.0]:
		for z: float in [8.4, 0.0, -8.4]:
			station.desk(Vector3(x * 9.6, 0, z), -x * PI * 0.5, 2.8, TEAL)
			station.papers(Vector3(x * 7.4, 0, z + 1.0), 2.0, 8)
	station.shelf(Vector3(-9.0, 0, -13.0), 0.0, 6.0, 4)
	station.shelf(Vector3(9.0, 0, -13.0), 0.0, 6.0, 4)
	labs.holo_table(Vector3(12.0, 0, -5.0), 1.4)
	_hologram(Hologram.Kind.GLOBE, Vector3(12.0, 3.1, -5.0), 0.8, 1.3)
	works.grate(Vector3(0, 0, 0), Vector2(3.4, 18))
	_posts([Vector3(-12.4, 0, 13.0), Vector3(12.4, 0, 13.0)])
	g.pop()


## Vorraum des zentralen Archivbereichs mit Tresortür.
func _vault_door() -> void:
	var center := route.platform(27, 27, 0, 0.0, false)
	g.push(center, route.yaw)
	for x: float in [-1.0, 1.0]:
		labs.archive_tower(Vector3(x * 22.0, route.base - center.y, 0), -x * PI * 0.5, 8.0, 68.0, 1.7)
		crust.servers(Vector3(x * 12.0, 0, 5.0), -x * PI * 0.5, 4, SHELF)
		kit.console(Vector3(x * 8.0, 0, -11.8), 0.0, 3.0, TEAL if x < 0.0 else SHELF)
	labs.holo_table(Vector3(-8.4, 0, 9.0), 2.0)
	_hologram(Hologram.Kind.STRATA, Vector3(-8.4, 1.2, 9.0), 0.6, 0.5)
	kit.barrier(Vector3(5.0, 0, 3.6), 0.5, 3.0)
	kit.crate_stack(Vector3(9.8, 0, -4.0), 0.2, false)
	works.grate(Vector3(0, 0, 0), Vector2(4.0, 14))
	_posts([Vector3(-12.4, 0, 12.4), Vector3(12.4, 0, 12.4), Vector3(-12.4, 0, -12.4), Vector3(12.4, 0, -12.4)])
	g.pop()


## Rundes Podest im Kern des Archivs unter dem großen Lichtring: Bühne von Archivar-Null.
func _arena() -> void:
	var center := route.arena(34.0)
	g.push(center, route.yaw)
	mantle.arena_floor(34.0, SHELF, false, TEAL)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(5, -38), Vector2(8, -18), Vector2(31, -4), Vector2(35.6, 0), Vector2(35.6, 1.0)], 40, DARK * 0.7)
	crust.parapet(34.4, 9.0, DARK * 0.8, SHELF)
	labs.halo_lamp(Vector3(0, 16.5, 0), 15.0, 9)
	labs.halo_lamp(Vector3(0, 27.0, 0), 23.0, 0)
	for k in 9:
		var a := PI * 0.5 + TAU * (k + 1.0) / 10.0
		labs.archive_tower(LevelGeometry.polar(49.0, a, route.base - center.y), atan2(-cos(a), -sin(a)), 9.4, 74.0, 1.5, false)
		if k % 2 == 0:
			var spot := LevelGeometry.polar(38.6, a, -0.2)
			g.cylinder(Surface.ARMOR, spot + Vector3.DOWN * 1.2, 2.0, 2.8, 1.2, 14, false, DARK * 0.6)
			_hologram(Hologram.Kind.STRATA if k % 4 == 0 else Hologram.Kind.GLOBE, spot + Vector3.UP * (0.4 if k % 4 == 0 else 4.0), -a + PI * 0.5, 0.9 if k % 4 == 0 else 3.0)
	g.add_lamp(Vector3(0, 20, 0), SHELF, 420.0, 56.0)
	g.add_lamp(Vector3(0, 12, -20), Color(0.6, 0.75, 1.0), 260.0, 46.0)
	g.pop()


## Tiefer Felsschacht voller Speichertürme.
func _cavern() -> void:
	var box := mantle.enclose(route, 58.0, 78.0, Surface.ROCK, 0.0, 11.0, route.stone, -1, true)
	var area := Rect2(box.position.x - 70, box.position.z - 70, box.size.x + 140, box.size.z + 140)
	works.ground(area, func(x: float, z: float) -> float:
		return route.base + 2.0 * sin(x * 0.07) + 2.0 * cos(z * 0.08), 7.0, route.stone * 0.6)
	var wide := box.grow(16.0)
	_scatter(wide, 13, 21.0, 24.0, func(spot: Vector3, yaw: float) -> void:
		labs.archive_tower(spot, yaw, g.random.randf_range(7.0, 10.0), g.random.randf_range(44.0, 72.0), 1.4, false))
	_scatter(wide, 7, 14.0, 18.0, func(spot: Vector3, _yaw: float) -> void:
		works.light_shaft(spot, 110.0, 16.0, Color(0.03, 0.035, 0.045), Color(0.09, 0.105, 0.14))
		g.add_lamp(spot + Vector3.UP * 30.0, Color(0.62, 0.74, 0.95), 320.0, 52.0))

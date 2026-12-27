extends RefCounted
## Level 14 „Verbotene Zone“: die geheime Roboterfabrik rund um den Schmelzturm.
##
## Weg (Richtung -Z): Panzertor, Werkhalle mit Fertigungsstraßen, Treppe zum Laufsteg,
## hinüber zum Schmelzturm über der Glut, Treppe hinab, Tunnel, Bossarena.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const YELLOW := LevelKit.YELLOW
const HAZARD := LevelKit.HAZARD
const METAL := Color(0.86, 0.80, 0.74)
const MOLTEN := Color(1.0, 0.52, 0.12)

## Laufhöhe der Stege.
const UP := 4.2
const TOWER := Vector3(12, 0, -127)
const ARENA := Vector3(0, 0, -257)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var station: LevelStation


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 8
	kit = LevelKit.new(g)
	works = LevelIndustry.new(g, kit)
	station = LevelStation.new(g, kit, works)
	baker.cover_area = Rect2i(-55, -305, 110, 330)
	baker.lamp_scale = 1.9
	baker.lamp_limit = 0.55
	baker.min_sky = 0.45
	baker.damp = 0.55
	baker.lamp_purity = 0.75
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.155, 0.14, 0.12, 0.36)
	baker.probes = [
		[Vector3(0, 6, -2), Vector3(30, 18, 36), 2.6],
		[Vector3(0, 14, -61), Vector3(96, 46, 88), 3.0],
		[Vector3(0, 10, -127), Vector3(96, 60, 48), 7.0],
		[Vector3(0, 14, -173), Vector3(96, 46, 48), 3.0],
		[ARENA + Vector3(0, 14, 0), Vector3(78, 40, 78), 3.0],
	]
	baker.checkpoints = [
		[Vector3(-14, 0.05, -40), Vector3(-20, 0, -60)],
		[Vector3(-20, UP + 0.05, -107), Vector3(0, UP, -122)],
		[Vector3(3.2, UP + 0.05, -127), Vector3(12, UP, -140)],
		[Vector3(12, 0.05, -166), Vector3(0, 0, -190)],
		[Vector3(0, 0.05, -204), Vector3(0, 0, -230)],
	]
	_gate()
	_hall()
	_production()
	_tower()
	_route()
	_exit()
	_arena()


# --- Panzertor (Bild 1) ------------------------------------------------------

func _gate() -> void:
	var profile := LevelIndustry.chamfer(24, 13, 5)
	g.box(Surface.PLATES, Vector3(0, -0.5, 0), Vector3(28, 1, 37), 0.0, true)
	g.push(Vector3(0, 0, 16))
	works.tunnel(profile, 34.0, 8.5, 1.0, METAL, AMBER, Surface.ARMOR)
	g.pop()
	g.push(Vector3(0, 0, 16.2), PI)
	g.box(Surface.STEEL, Vector3(0, 6.5, 0), Vector3(26, 13.4, 0.8), 0.1, true, DARK)
	for k in 7:
		g.box(Surface.STEEL, Vector3(-9 + k * 3.0, 6.0, 0.5), Vector3(0.6, 12, 0.5), 0.08, false, METAL)
	g.quad(Surface.PAINT, Vector3(-10, 0.4, 0.8), Vector3(10, 0.4, 0.8), Vector3(10, 1.6, 0.8), Vector3(-10, 1.6, 0.8), HAZARD)
	g.pop()
	# Warnbalken am Übergang zur Halle, von innen lesbar
	g.box(Surface.STEEL, Vector3(0, 12.0, -15.0), Vector3(16, 1.8, 1.0), 0.15, true, DARK)
	g.quad(Surface.PAINT, Vector3(-6.6, 11.4, -14.47), Vector3(6.6, 11.4, -14.47), Vector3(6.6, 12.6, -14.47), Vector3(-6.6, 12.6, -14.47), HAZARD)
	# Schräge Panzerplatten mit Leuchten
	for side: float in [-1.0, 1.0]:
		for k in 4:
			var z := 11.0 - k * 8.0
			g.hexahedron(Surface.ARMOR, [Vector3(side * 10.6 - 1.4, 0, z + 2.6), Vector3(side * 10.6 + 1.4, 0, z + 2.6), Vector3(side * 10.6 + 1.4, 0, z - 2.6), Vector3(side * 10.6 - 1.4, 0, z - 2.6),
					Vector3(side * 11.4 - 0.6, 4.6, z + 2.0), Vector3(side * 11.4 + 0.6, 4.6, z + 2.0), Vector3(side * 11.4 + 0.6, 4.6, z - 2.0), Vector3(side * 11.4 - 0.6, 4.6, z - 2.0)], true, METAL)
			kit.light_strip(Vector3(side * 9.16, 0.7, z - 1.1), Vector3(side * 9.16, 0.7, z + 1.1), Vector3(-side, 0.12, 0), AMBER, 12.0, 0.3, 15.0)
	for k in 3:
		kit.pipe([Vector3(-10.4 + k * 0.7, 4.6, 14), Vector3(-10.6 + k * 0.7, 8.2 + k * 0.4, 14), Vector3(-9.2 + k * 0.7, 10.6 + k * 0.3, 10), Vector3(-9.2 + k * 0.7, 10.6 + k * 0.3, -14)], 0.28, LevelIndustry.RUST)
	for x: float in [-4.0, 4.0]:
		works.grate(Vector3(x, 0, -4), Vector2(1.0, 24))
	kit.paint_line([Vector3(-7.4, 0, 15), Vector3(-7.4, 0, -19)], 0.5, HAZARD)
	kit.paint_line([Vector3(7.4, 0, 15), Vector3(7.4, 0, -19)], 0.5, HAZARD)
	kit.crate_stack(Vector3(6.6, 0, 2), 1.3)
	kit.crate_stack(Vector3(-6.8, 0, -6), 1.7)
	kit.crate_stack(Vector3(6.8, 0, -13), 1.45)


# --- Werkhalle ---------------------------------------------------------------

func _hall() -> void:
	var height := 42.0
	works.platform(Vector3(0, 0, -61), Vector2(93, 86), 1.0)
	works.platform(Vector3(0, 0, -173.2), Vector2(93, 46.4), 1.0)
	for z: float in [-103.5, -150.5]:
		g.box(Surface.CONCRETE, Vector3(0, -9.6, z), Vector3(93, 17, 1.2), 0.1, true, DARK)
	station.wall(Vector3(-46, 0, -18), Vector3(46, 0, -18), height, [Vector4(34, 24, 0, 13)], METAL, Surface.ARMOR)
	station.wall(Vector3(-46, 0, -196), Vector3(46, 0, -196), height, [Vector4(41, 10, 0, 7.5)], METAL, Surface.ARMOR)
	for side: float in [-1.0, 1.0]:
		station.wall(Vector3(side * 46, -18, -18), Vector3(side * 46, -18, -196), height + 18.0, [], METAL, Surface.ARMOR)
		for k in 9:
			var z := -27.0 - k * 20.0
			var x := side * 44.6
			g.box(Surface.ARMOR, Vector3(x, 12, z), Vector3(2.4, 60, 3.6), 0.4, true, DARK)
			for y: float in [2.0, 13.0, 24.0]:
				kit.light_strip(Vector3(x - side * 1.23, y, z), Vector3(x - side * 1.23, y + 4.2, z), Vector3(-side, 0, 0), AMBER, 17.0, 0.42, 21.0)
		# Galerien in zwei Höhen
		for y: float in [11.0, 22.0]:
			works.deck(Vector3(side * 41, y, -20), Vector3(side * 41, y, -194), 4.0)
	station.ceiling(Vector3(0, height, -107), Vector2(93, 178), 16.0, Color(1.0, 0.86, 0.66), 330.0, 3)
	# Rückwand mit Strebepfeilern, Leitungen und Leuchtbändern
	for x: float in [-37.0, -23.0, -10.0, 10.0, 23.0, 37.0]:
		g.box(Surface.ARMOR, Vector3(x, 21, -194.6), Vector3(3.6, 42, 2.4), 0.4, true, DARK)
		for y: float in [3.0, 15.0, 27.0]:
			kit.light_strip(Vector3(x, y, -193.37), Vector3(x, y + 4.0, -193.37), Vector3.BACK, AMBER, 16.0, 0.42, 21.0)
	works.deck(Vector3(-39, 11, -192), Vector3(39, 11, -192), 3.4)
	works.deck(Vector3(-39, 22, -192), Vector3(39, 22, -192), 3.4)
	for y: float in [17.0, 18.6]:
		kit.pipe([Vector3(-45, y, -194), Vector3(45, y, -194)], 0.5, LevelIndustry.RUST)
	for k in 3:
		g.box(Surface.STEEL, Vector3(-16.5 + k * 16.5, 30, -195.4), Vector3(9, 6, 0.6), 0.1, false, DARK * 0.7)
		kit.light_strip(Vector3(-19.5 + k * 16.5, 32, -195.0), Vector3(-13.5 + k * 16.5, 32, -195.0), Vector3.BACK, AMBER, 20.0, 0.4, 24.0)
	# Frontwand über dem Tor
	for x: float in [-26.0, 26.0]:
		kit.light_strip(Vector3(x, 6, -18.44), Vector3(x, 12, -18.44), Vector3.FORWARD, AMBER, 17.0, 0.5, 22.0)
	# Stahljoch wie im Bild
	for z: float in [-34.0, -88.0]:
		g.box(Surface.STEEL, Vector3(-6, 12.4, z), Vector3(70, 2.2, 3.0), 0.3, true, DARK)
		works.deck(Vector3(-41, 13.6, z), Vector3(29, 13.6, z), 3.0)
		for x: float in [-37.0, -8.0, 27.0]:
			g.box(Surface.ARMOR, Vector3(x, 5.8, z), Vector3(2.6, 11.6, 2.6), 0.35, true, METAL)
			kit.light_strip(Vector3(x, 1.4, z + 1.33), Vector3(x, 4.4, z + 1.33), Vector3.BACK, AMBER, 12.0, 0.36, 16.0)


## Fertigungsstraßen, Arme, Regale (Bild 2).
func _production() -> void:
	for x: float in [2.0, 24.0]:
		station.assembly_line(Vector3(x, 0, -40), 0.0, 60.0)
		station.gantry(Vector3(x + 5.0, 10.4, -38), 0.0, 64.0)
		for k in 5:
			var z := -47.0 - k * 12.0
			station.robot_arm(Vector3(x + 5.0, 9.4, z), Vector3(-4.8, -7.2, 1.2 * sin(k * 2.0 + x)), k % 2 == 0)
			station.drone(Vector3(x, 1.22, z + 1.5 * sin(k * 2.0 + x)), PI * 0.5 + 0.2 * sin(k * 3.0), 1.1)
			kit.crate(Vector3(x, 1.22, z - 5.5), 0.1, Vector3(1.5, 0.5, 1.2))
		for z: float in [-39.0, -101.0]:
			for side: float in [-3.4, 3.4]:
				works.beam(Vector3(x + 5.0 + side * 0.3, 10.0, z), Vector3(x + 5.0 + side * 0.3, 0.0, z), 0.7, DARK, true)
	for k in 5:
		station.shelf(Vector3(-39.5, 0, -44 - k * 11.5), PI * 0.5, 9.0, 4)
	for spot: Array in [[-10, -48, 0.3], [-9, -72, 0.0], [13, -58, 0.1], [12, -86, 3.0], [-28, -30, 1.2]]:
		station.cart(Vector3(spot[0], 0, spot[1]), spot[2])
	for spot: Array in [[-30, -52, 0.4], [-29, -78, 1.4], [14, -28, 0.1], [36, -40, 1.6], [37, -66, 1.5], [-13, -96, 0.0], [34, -92, 0.2], [-34, -24, 0.0]]:
		kit.crate_stack(Vector3(spot[0], 0, spot[1]), spot[2])
	for z: float in [-26.0, -96.0]:
		kit.paint_line([Vector3(-32, 0, z), Vector3(32, 0, z)], 0.24)
	kit.paint_line([Vector3(-5, 0, -20), Vector3(-5, 0, -98)], 0.24)
	kit.paint_line([Vector3(-14, 0, -30), Vector3(-14, 0, -98)], 0.24)
	for k in 3:
		# Pfeile auf der Fahrspur
		var z := -44.0 - k * 20.0
		for side: float in [-1.0, 1.0]:
			kit.paint_line([Vector3(-9.5 + side * 1.3, 0, z + 1.2), Vector3(-9.5, 0, z)], 0.4, HAZARD)
	for spot: Vector3 in [Vector3(-9, 0, -60), Vector3(13, 0, -44), Vector3(13, 0, -74), Vector3(0, 0, -24)]:
		works.grate(spot, Vector2(3, 7))


# --- Schmelzturm -------------------------------------------------------------

func _tower() -> void:
	g.quad(Surface.ENERGY, Vector3(-47, -15.5, -103), Vector3(47, -15.5, -103), Vector3(47, -15.5, -151), Vector3(-47, -15.5, -151), MOLTEN, 9.0)
	for k in 12:
		g.add_lamp(Vector3(-38 + (k % 6) * 15, -11, -115 - (k / 6) * 24.0), MOLTEN, 210.0, 28.0)
	for spot: Array in [[-28, -122, 26], [-8, -138, 24], [32, -124, 26], [30, -142, 22]]:
		works.light_shaft(Vector3(spot[0], -15.5, spot[1]), 24.0, spot[2], Color(0.26, 0.125, 0.035), Color.BLACK, 0.64)
	station.core_column(TOWER + Vector3(0, -18, 0), 6.4, 60.0, Color(1.0, 0.62, 0.2))
	works.ring_walk(TOWER + Vector3(0, UP, 0), 6.8, 11.0, [_angle(Vector3(-18, 0, -109.4)), -PI * 0.5])
	for y: float in [14.0, 28.0]:
		g.push(TOWER)
		g.ring(Surface.STEEL, 6.4, 9.4, y - 0.8, y, 0, TAU, 32, true, DARK)
		g.pop()
		station.ring_light(TOWER + Vector3(0, y - 0.85, 0), 8.6, 0.5, AMBER, 13.0, 24, 0)
	station.ring_light(TOWER + Vector3(0, 36, 0), 20.0, 0.7, AMBER, 34.0, 40, 8)
	# Abgeknickte Zuleitungen
	for k in 4:
		var a := PI * 0.25 + k * PI * 0.5
		var hip := TOWER + LevelGeometry.polar(5.4, a, 19.0)
		var knee := TOWER + LevelGeometry.polar(16.0, a, 25.0)
		var foot := TOWER + LevelGeometry.polar(19.0, a, -16.0)
		works.beam(hip, knee, 2.0, METAL, false, Surface.ARMOR)
		works.beam(knee, foot, 2.2, METAL, true, Surface.ARMOR)
		works.beam(hip.lerp(knee, 0.2), hip.lerp(knee, 0.8), 2.5, DARK)
		for m in 4:
			var spot := knee.lerp(foot, 0.12 + m * 0.2)
			var out := LevelGeometry.polar(1.0, a)
			kit.light_strip(spot - out * 1.16 - Vector3.UP, spot - out * 1.16 + Vector3.UP, -out, AMBER, 13.0, 0.36, 17.0)
	for k in 9:
		g.add_lamp(TOWER + LevelGeometry.polar(17.0, TAU * k / 9.0, 9.0), AMBER, 60.0, 24.0)


static func _angle(from: Vector3) -> float:
	return atan2(from.z - TOWER.z, from.x - TOWER.x)


func _route() -> void:
	# Aufgang zum Laufsteg
	kit.stairs(Vector3(-20, 0, -48), 0.0, 4.0, UP, 0.34, Surface.PLATES)
	works.broken_deck(Vector3(-20, UP, -55.5), Vector3(-20, UP, -104), [0.36, 0.68])
	for z: float in [-60.0, -80.0, -98.0]:
		works.trestle(Vector3(-20, UP - 1.4, z), UP - 1.4, Vector2(3, 2))
	works.platform(Vector3(-20, UP, -107), Vector2(7, 6), 0.6)
	works.trestle(Vector3(-20, UP - 0.6, -108), UP + 17.0, Vector2(3, 3))
	kit.railing([Vector3(-22.2, UP, -104.1), Vector3(-23.4, UP, -104.1), Vector3(-23.4, UP, -109.9), Vector3(-20.4, UP, -109.9)], YELLOW, true)
	kit.railing([Vector3(-17.8, UP, -104.1), Vector3(-16.6, UP, -104.1), Vector3(-16.6, UP, -106.6)], YELLOW, true)
	kit.bollard(Vector3(-22.6, UP, -105), 2.0)
	# Hinüber zum Schmelzturm
	var from := Vector3(-18, UP, -109.4)
	var angle := _angle(from)
	var to := TOWER + LevelGeometry.polar(10.8, angle, UP)
	works.broken_deck(from, to, [0.32, 0.72])
	works.trestle(from.lerp(to, 0.52) + Vector3.DOWN * 1.4, UP + 16.0, Vector2(3, 3), LevelIndustry.yaw_to(from, to))
	# Hängende Montageplatte, dann die Treppe hinab
	works.deck(Vector3(12, UP, -137.8), Vector3(12, UP, -141.5))
	var plate := Vector3(12, UP + 0.5, -145.8)
	works.platform(plate, Vector2(4.2, 4.2), 0.5)
	for x: float in [-1.9, 1.9]:
		for z: float in [-1.9, 1.9]:
			g.tube(Surface.STEEL, [plate + Vector3(x, 0, z), plate + Vector3(0, 7, 0)], 0.05, 5, Color(0.12, 0.12, 0.13))
	g.box(Surface.STEEL, plate + Vector3(0, 7.4, 0), Vector3(1.1, 1.0, 1.1), 0.12, false, YELLOW)
	g.tube(Surface.STEEL, [plate + Vector3(0, 7.6, 0), plate + Vector3(0, 37, 0)], 0.1, 6, Color(0.12, 0.12, 0.13))
	works.deck(Vector3(12, UP, -150.1), Vector3(12, UP, -154))
	kit.stairs(Vector3(12, 0, -154.0 - 0.34 * 22), PI, 4.0, UP, 0.34, Surface.PLATES)
	# Geländer an der Glut
	kit.railing([Vector3(-45, 0, -103.7), Vector3(45, 0, -103.7)], YELLOW, true)
	kit.railing([Vector3(-45, 0, -150.3), Vector3(45, 0, -150.3)], YELLOW, true)


func _exit() -> void:
	for spot: Array in [[-16, -168, 0.2], [26, -160, 1.4], [-30, -184, 0.0], [30, -182, 1.7]]:
		kit.crate_stack(Vector3(spot[0], 0, spot[1]), spot[2])
	for k in 3:
		station.shelf(Vector3(-34 + k * 10.0, 0, -192.4), 0.0, 9.0, 4)
		station.shelf(Vector3(14 + k * 10.0, 0, -192.4), 0.0, 9.0, 4)
	station.cart(Vector3(-6, 0, -164), 0.6)
	station.drone(Vector3(20, 0, -176), 0.7, 1.4)
	station.drone(Vector3(-20, 0, -176), -0.5, 1.4)
	kit.paint_line([Vector3(12, 0, -163), Vector3(8, 0, -174), Vector3(0, 0, -182), Vector3(0, 0, -196)], 0.4, HAZARD)
	var profile := LevelIndustry.chamfer(10, 7.5, 2.2)
	g.box(Surface.PLATES, Vector3(0, -0.5, -209), Vector3(12, 1, 26.6), 0.0, true)
	g.push(Vector3(0, 0, -195.8))
	works.frame(profile, 2.6, 1.6, 2.4, METAL, Surface.ARMOR)
	works.tunnel(profile, 25.6, 5.2, 0.5, METAL, AMBER, Surface.ARMOR)
	for x: float in [-6.4, 6.4]:
		kit.light_strip(Vector3(x, 2.0, 1.63), Vector3(x, 4.6, 1.63), Vector3.BACK, AMBER, 13.0, 0.4, 16.0)
	kit.light_strip(Vector3(-2.2, 8.8, 1.63), Vector3(2.2, 8.8, 1.63), Vector3.BACK, LevelKit.RED, 14.0, 0.3, 16.0)
	g.pop()


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	g.push(ARENA)
	g.ring(Surface.PLATES, 0.0, 36.5, -1.0, 0.0, 0, TAU, 60, true)
	station.round_hall(36.0, 32.0, Vector2(10, 7.5), 11.0, METAL, AMBER, Surface.ARMOR)
	# Podest mit Treppe, Ruheplatz des Titanen
	g.push(Vector3(0, 0, -21))
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 10.5, 10.0, 3.0, 36, true, METAL)
	g.ring(Surface.STEEL, 9.4, 10.6, 2.7, 3.15, 0, TAU, 36, false, DARK)
	for k in 26:
		var a := TAU * k / 26.0
		var b := TAU * (k + 1) / 26.0
		if absf(wrapf((a + b) * 0.5 - PI * 0.5, -PI, PI)) > 0.3:
			kit.railing([LevelGeometry.polar(9.9, a, 3.1), LevelGeometry.polar(9.9, b, 3.1)])
		if k % 2 == 0:
			var spot := LevelGeometry.polar(10.35, a, 1.5)
			kit.light_strip(spot - Vector3.UP * 0.8, spot + Vector3.UP * 0.8, LevelGeometry.polar(1.0, a), AMBER, 9.0, 0.3, 12.0)
	kit.stairs(Vector3(0, 0, 9.6 + 0.34 * 16), 0.0, 4.4, 3.0, 0.34, Surface.PLATES)
	works.grate(Vector3(0, 3.0, 0), Vector2(8, 8))
	g.pop()
	kit.paint_ring(Vector3(0, 0, 6), 12.0, 0.5, 0, TAU, HAZARD)
	kit.paint_ring(Vector3.ZERO, 28.0, 0.22)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var p := LevelGeometry.polar(30.5, a, 0.03)
		var t := LevelGeometry.polar(0.9, a + PI * 0.5)
		kit.light_strip(p - t, p + t, Vector3.UP, AMBER, 7.0, 0.28, 10.0)
	works.grate(Vector3(-9, 0, 14), Vector2(5, 5))
	works.grate(Vector3(9, 0, 14), Vector2(5, 5))
	# Kran mit Panzerteil, bereitliegende Rüstungsplatten
	var hook := Vector3(17, 17, -8)
	g.tube(Surface.STEEL, [hook, hook + Vector3.UP * 15.0], 0.16, 8, Color(0.12, 0.12, 0.13))
	g.box(Surface.STEEL, hook, Vector3(1.6, 1.4, 1.6), 0.2, false, YELLOW)
	_armor(hook + Vector3(0, -6.5, 0), 0.4, 1.7)
	for x: float in [-3.0, 3.0]:
		g.tube(Surface.STEEL, [hook, hook + Vector3(x, -4.6, 0)], 0.07, 6, Color(0.12, 0.12, 0.13))
	for k in 3:
		var a := 0.15 + k * 0.17
		var spot := LevelGeometry.polar(28.5, a)
		station.cart(spot, -a)
		_armor(spot + Vector3.UP * 1.7, -a, 0.8)
	for a: float in [2.6, 3.5, 5.5]:
		kit.crate_stack(LevelGeometry.polar(28.5, a), -a + 0.4)
	works.light_shaft(Vector3(0, 0, -4), 32.0, 26.0, Color(0.05, 0.045, 0.04), Color(0.22, 0.20, 0.17))
	g.add_lamp(Vector3(0, 27, 0), Color(1.0, 0.88, 0.7), 620.0, 58.0)
	g.pop()


## Gewölbte Rüstungsplatte des Titanen.
func _armor(position: Vector3, yaw: float, scale: float) -> void:
	g.push(position, yaw)
	for k in 5:
		var angle := (k - 2) * 0.42
		g.push(Vector3(sin(angle) * 2.6, cos(angle) * 2.6 - 2.6, 0) * scale, 0.0, 0.0, -angle)
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(1.16, 0.4, 2.8 - absf(k - 2) * 0.35) * scale, 0.1, false, METAL * 1.25)
		if k == 1 or k == 3:
			kit.light_strip(Vector3(0, 0.21, -0.6) * scale, Vector3(0, 0.21, 0.6) * scale, Vector3.UP, AMBER, 5.0, 0.2 * scale, 8.0)
		g.pop()
	g.pop()

extends RefCounted
## Level 11 „Verlorene Station“: die verlassene Forschungsstation mit den Androiden.
##
## Weg (Richtung -Z): Foyer mit Büros, Gang, Labor mit Stasekapseln, Galerie,
## Kernkammer mit Stegen um den Energiekern, Gang, Bossarena.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const YELLOW := LevelKit.YELLOW
const PANEL := LevelStation.PANEL
const COLD := LevelStation.COLD

const CORE := Vector3(6, 0, -150)
## Laufhöhe ab der Galerie.
const UP := 5.0
const ARENA := Vector3(6, UP, -236)

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var station: LevelStation


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 5
	kit = LevelKit.new(g)
	works = LevelIndustry.new(g, kit)
	station = LevelStation.new(g, kit, works)
	baker.cover_area = Rect2i(-40, -280, 90, 305)
	baker.lamp_scale = 1.35
	baker.lamp_limit = 0.5
	baker.min_sky = 0.45
	baker.damp = 0.6
	baker.lamp_purity = 0.75
	baker.dress = LevelDresser.station()
	baker.ground_cover = Color(0.155, 0.16, 0.13, 0.36)
	baker.probes = [
		[Vector3(0, 5, -16), Vector3(32, 14, 64), 2.4],
		[Vector3(0, 7, -94), Vector3(52, 18, 56), 2.6],
		[Vector3(3, 4, -151), Vector3(62, 42, 58), UP + 2.4],
		[ARENA + Vector3(0, 12, 0), Vector3(74, 30, 74), UP + 2.4],
	]
	baker.checkpoints = [
		[Vector3(1, 0.05, -58), Vector3(1, 0, -80)],
		[Vector3(-18, UP + 0.05, -116), Vector3(-16, UP, -130)],
		[Vector3(-16, UP + 0.45, -150), Vector3(0, UP, -150)],
		[Vector3(6, UP + 0.05, -190), Vector3(6, UP, -210)],
	]
	_foyer()
	_offices()
	_lab()
	_core()
	_arena()


# --- Foyer (Bild 1) ----------------------------------------------------------

func _foyer() -> void:
	works.platform(Vector3(0, 0, -16), Vector2(31, 63), 1.0)
	station.wall(Vector3(-15, 0, 16), Vector3(-15, 0, -47), 11.0, [], LIGHT)
	station.wall(Vector3(15, 0, 16), Vector3(15, 0, -47), 11.0, [], LIGHT)
	station.wall(Vector3(-15, 0, 15.6), Vector3(15, 0, 15.6), 11.0, [], DARK)
	station.wall(Vector3(-15, 0, -47), Vector3(15, 0, -47), 11.0, [Vector4(12, 8, 0, 5.2)], PANEL, Surface.ARMOR)
	station.ceiling(Vector3(0, 11, -16), Vector2(31, 63), 8.0, COLD, 95.0, 2)
	# Durchbruch zur Höhle hinter dem Start
	works.cliff([Vector3(16, -1, 11), Vector3(4, -1, 13.5), Vector3(-6, -1, 12), Vector3(-16, -1, 7)], 13.0, 2.0, 3.0, Callable(), Color(0.7, 0.72, 0.76), 61)
	for spot: Array in [[-12, 6, 4.5], [-13, 1, 3.2], [10, 10, 3.6], [-7, 10, 3.0]]:
		kit.boulder(Vector3(spot[0], 0, spot[1]), Vector3(spot[2], spot[2] * 0.8, spot[2]), Color(0.7, 0.72, 0.76))
	# Gesicherter Trakt links
	station.wall(Vector3(-15, 0, -14), Vector3(-5, 0, -14), 11.0, [Vector4(1.5, 7, 0, 5)], PANEL, Surface.ARMOR)
	station.wall(Vector3(-5, 0, -14), Vector3(-5, 0, -47), 11.0, [], PANEL, Surface.ARMOR)
	station.glass_door(Vector3(-10, 0, -13.4), 0.0)
	g.push(Vector3(-10, 0, -14.4))
	works.tunnel(LevelIndustry.chamfer(6.4, 4.6, 1.3), 28.0, 5.0, 0.3, PANEL, TEAL, Surface.ARMOR)
	g.box(Surface.STEEL, Vector3(0, 2.4, -28.2), Vector3(7, 5, 0.4), 0.05, true, DARK)
	g.pop()
	kit.console(Vector3(-5.6, 0, -11.6), 0.5, 1.0, TEAL)
	# Überwachungskamera über der Tür
	g.push(Vector3(-10, 8.6, -13.1), 0.0, 0.35)
	g.box(Surface.CONCRETE, Vector3(0, 0, -0.2), Vector3(0.5, 0.5, 1.0), 0.08, false, DARK)
	g.box(Surface.ARMOR, Vector3(0, -0.1, 0.6), Vector3(1.3, 1.0, 1.1), 0.3, false, PANEL)
	g.box(Surface.STEEL, Vector3(0, -0.35, 1.05), Vector3(0.7, 0.6, 0.4), 0.15, false, DARK)
	kit.light_strip(Vector3(-0.16, -0.38, 1.27), Vector3(0.16, -0.38, 1.27), Vector3.BACK, TEAL, 6.0, 0.3, 8.0)
	g.pop()
	for z: float in [-20.0, -29.0, -38.0]:
		g.box(Surface.ARMOR, Vector3(-4.7, 5.5, z), Vector3(1.0, 11, 1.4), 0.2, true, LIGHT)
		kit.light_strip(Vector3(-4.17, 1.2, z), Vector3(-4.17, 2.8, z), Vector3.RIGHT, AMBER, 9.0, 0.2, 12.0)
	for z: float in [-4.0, -16.0, -28.0, -40.0]:
		works.grate(Vector3(1, 0, z), Vector2(1.2, 9))
	kit.paint_line([Vector3(-13, 0, -9.6), Vector3(-4, 0, -9.6), Vector3(-0.4, 0, -14), Vector3(-0.4, 0, -47)], 0.18)
	kit.crate_stack(Vector3(-7.5, 0, 3), 0.7)
	kit.crate_stack(Vector3(-11, 0, -5), 1.4)
	kit.crate_stack(Vector3(4.6, 0, -37), 1.5, false)
	station.papers(Vector3(4, 0, -12), 3.0, 14)
	station.papers(Vector3(2, 0, -31), 2.6, 9)
	# Herabgestürzte Träger versperren den Gang: Hier geht es über Kisten.
	kit.crate(Vector3(-1.8, 0, -30), 0.0, Vector3(4.6, 0.9, 1.6))
	kit.crate(Vector3(2.88, 0, -30.1), 0.0, Vector3(4.8, 0.7, 1.5), false)
	works.beam(Vector3(-4.2, 7.6, -33), Vector3(6.6, 0.4, -35), 0.8, DARK, true)
	kit.rubble(Vector3(5.4, 0, -34.4), 1.8, 10, 1.0)


func _offices() -> void:
	var x := 7.0
	g.box(Surface.CONCRETE, Vector3(x, 0.2, -22), Vector3(0.6, 0.4, 41), 0.05, true, DARK)
	g.push(Vector3(0, 0.4, 0))
	station.glazing(Vector3(x, 0, -2), Vector3(x, 0, -42), 4.5, 4.0, 0.6)
	g.pop()
	g.box(Surface.ARMOR, Vector3(11, 5.7, -22), Vector3(8.4, 1.6, 41), 0.12, true, PANEL)
	g.push(Vector3(0, 6.5, 0))
	station.glazing(Vector3(x, 0, -2), Vector3(x, 0, -42), 3.4, 3.3, 0.3)
	g.pop()
	g.box(Surface.ARMOR, Vector3(x, 10.5, -22), Vector3(0.6, 1.2, 41), 0.05, false, PANEL)
	for z: float in [-1.8, -42.2]:
		g.box(Surface.ARMOR, Vector3(11, 5.5, z), Vector3(8.4, 11, 0.6), 0.1, true, PANEL)
	for k in 5:
		var z := -6.0 - k * 7.8
		station.desk(Vector3(11.4, 0, z), -PI * 0.5 + 0.1 * sin(k * 4.0))
		station.desk(Vector3(11.4, 6.5, z - 2), -PI * 0.5)
		g.box(Surface.ARMOR, Vector3(14.2, 1.3, z - 3), Vector3(0.8, 2.6, 2.6), 0.05, false, PANEL * 0.8)
		kit.light_strip(Vector3(10.6, 4.85, z - 1.4), Vector3(10.6, 4.85, z + 1.4), Vector3.DOWN, COLD, 22.0, 0.6, 13.0, k == 1)
		kit.light_strip(Vector3(10.6, 10.0, z - 1.4), Vector3(10.6, 10.0, z + 1.4), Vector3.DOWN, COLD, 16.0, 0.5, 13.0)
		kit.light_strip(Vector3(6.66, 0.2, z - 1.0), Vector3(6.66, 0.2, z + 1.0), Vector3.LEFT, AMBER, 7.0, 0.14, 10.0)
	station.papers(Vector3(9, 0, -9), 1.6, 10)
	for z: float in [-9.0, -21.5]:
		station.planter(Vector3(5.6, 0, z))
	kit.vines(Vector3(6.7, 6.4, -4), Vector3(6.7, 6.4, -11), Vector3.LEFT, 4.6, 4.0)
	kit.vines(Vector3(6.7, 6.4, -19), Vector3(6.7, 6.4, -23), Vector3.LEFT, 3.6, 4.0)
	kit.vines(Vector3(6.6, 10.4, -12), Vector3(6.6, 10.4, -18), Vector3.LEFT, 3.0, 3.0)


# --- Labor (Bild 2) ----------------------------------------------------------

func _lab() -> void:
	var profile := LevelIndustry.chamfer(8, 5.2, 1.6)
	g.box(Surface.PLATES, Vector3(1, -0.5, -57.2), Vector3(9.6, 1, 20.6), 0.0, true)
	g.push(Vector3(1, 0, -46.6))
	works.frame(profile, 1.6, 1.2, 1.6, LIGHT, Surface.ARMOR)
	works.tunnel(profile, 20.6, 5.0, 0.4, LIGHT, AMBER, Surface.ARMOR)
	g.pop()
	works.platform(Vector3(0, 0, -94), Vector2(51, 54), 1.0)
	station.wall(Vector3(-25, 0, -67), Vector3(-25, 0, -121), 15.0, [], LIGHT, Surface.ARMOR)
	station.wall(Vector3(25, 0, -67), Vector3(25, 0, -121), 15.0, [], LIGHT, Surface.ARMOR)
	station.wall(Vector3(-25, 0, -67), Vector3(25, 0, -67), 15.0, [Vector4(22, 8, 0, 5.2)], PANEL, Surface.ARMOR)
	station.wall(Vector3(-25, 0, -121), Vector3(25, 0, -121), 15.0,
			[Vector4(6.5, 5, UP, UP + 4.6), Vector4(19, 26, 2.5, 12)], PANEL, Surface.ARMOR)
	station.ceiling(Vector3(0, 15, -94), Vector2(51, 54), 9.0, COLD, 125.0, 3)
	for side: float in [-1.0, 1.0]:
		for k in 5:
			var z := -72.0 - k * 11.0
			g.box(Surface.ARMOR, Vector3(side * 24.2, 7.5, z), Vector3(1.4, 15, 2.2), 0.25, true, PANEL)
			kit.light_strip(Vector3(side * 23.47, 2.0, z), Vector3(side * 23.47, 4.4, z), Vector3(-side, 0, 0), AMBER, 10.0, 0.24, 13.0)
	# Panoramafenster zur Kernkammer
	g.push(Vector3(7, 2.5, -120.5))
	works.frame(LevelIndustry.chamfer(24, 9, 2.0), 1.4, 0.6, 1.2, PANEL, Surface.ARMOR)
	g.box(Surface.ARMOR, Vector3(0, -0.4, 0.1), Vector3(26.8, 0.9, 1.4), 0.1, false, PANEL)
	station.glazing(Vector3(-13, 0, -0.5), Vector3(13, 0, -0.5), 9.5, 8.7, 0.9, Color(0.2, 0.62, 0.64, 0.16))
	g.pop()
	for k in 3:
		var spot := Vector3(-18, 0, -78 - k * 10.5)
		station.pod(spot, PI * 0.5 - 0.35)
		for m in 4:
			kit.cable(spot + Vector3(-0.6 + m * 0.4, 6.3, 0), spot + Vector3(-6 + m * 3.6, 14.4, -5 + m * 2.8), 1.6, 0.09)
		kit.floor_cable([spot + Vector3(1.8, 0, 1.6), spot + Vector3(5, 0, 2.8), spot + Vector3(7.6, 0, 0.4), spot + Vector3(4.6, 0, -2.4), spot + Vector3(1.6, 0, -1.8)], 0.08)
	# Arbeitsinsel in der Mitte
	for k in 3:
		station.desk(Vector3(3.2 + k * 2.9, 0, -88), 0.0, 2.9)
		station.desk(Vector3(3.2 + k * 2.9, 0, -89.1), PI, 2.9)
	kit.crate(Vector3(2.4, 0, -85.6), 0.1, Vector3(2.4, 1.2, 1.3))
	for k in 6:
		g.cylinder(Surface.PANE, Vector3(7.6 + k * 0.22, 0.9, -88.3), 0.07, 0.07, 0.34, 8, false, Color(TEAL, 0.5))
	for k in 5:
		station.desk(Vector3(9.5 + k * 3.0, 0, -118.6), 0.0, 2.9)
	for k in 4:
		station.desk(Vector3(22.4, 0, -78 - k * 6.0), -PI * 0.5, 3.0)
	station.ring_light(Vector3(6, 12.4, -90), 4.2, 0.9, COLD, 34.0, 20, 0)
	works.light_shaft(Vector3(6, 0, -90), 12.0, 9.0, Color(0.02, 0.035, 0.04), Color(0.10, 0.16, 0.18))
	for spot: Vector3 in [Vector3(-6, 0, -76), Vector3(14, 0, -98), Vector3(-6, 0, -100)]:
		works.grate(spot, Vector2(5, 3))
	kit.paint_line([Vector3(1, 0, -67), Vector3(-3, 0, -78), Vector3(-10, 0, -84), Vector3(-10, 0, -106)], 0.26, LevelKit.HAZARD)
	kit.paint_line([Vector3(-3, 0, -78), Vector3(18, 0, -78), Vector3(18, 0, -112)], 0.16)
	kit.crate_stack(Vector3(-20, 0, -70.5), 0.1)
	kit.crate_stack(Vector3(12, 0, -71), -0.2)
	kit.crate_stack(Vector3(17, 0, -94), 1.3, false)
	# Treppe und Galerie mit Bruchstelle
	kit.stairs(Vector3(4.84, 0, -115), PI * 0.5, 3.0, UP, 0.34, Surface.PLATES)
	works.platform(Vector3(-7, UP, -116.5), Vector2(6, 8), 0.5)
	works.platform(Vector3(-18.1, UP, -116.5), Vector2(11.8, 8), 0.5)
	for x: float in [-9.2, -13.0, -23.0]:
		works.trestle(Vector3(x, UP - 0.5, -113.4), UP - 0.5, Vector2(0.9, 0.9))
	kit.railing([Vector3(-4.1, UP, -112.7), Vector3(-9.9, UP, -112.7)], YELLOW, true)
	kit.railing([Vector3(-4.1, UP, -117.0), Vector3(-4.1, UP, -120.4)])
	kit.railing([Vector3(-12.3, UP, -112.7), Vector3(-23.9, UP, -112.7)], YELLOW, true)
	kit.crate_stack(Vector3(-22, UP, -118.5), 1.5, false)
	g.push(Vector3(-16, UP, -120.6))
	works.frame(LevelIndustry.chamfer(4.6, 4.4, 1.0), 0.9, 0.7, 1.0, PANEL, Surface.ARMOR)
	kit.light_strip(Vector3(-1, 5.0, 0.72), Vector3(1, 5.0, 0.72), Vector3.BACK, AMBER, 11.0, 0.24, 12.0)
	g.pop()


# --- Kernkammer --------------------------------------------------------------

func _core() -> void:
	var low := -16.0
	station.wall(Vector3(-27, low, -122.2), Vector3(33, low, -122.2), 38.0,
			[Vector4(8.5, 5, UP - low, UP - low + 4.6), Vector4(21, 26, 2.5 - low, 12 - low)], LIGHT, Surface.ARMOR)
	station.wall(Vector3(-27, low, -122), Vector3(-27, low, -180), 38.0, [], LIGHT, Surface.ARMOR)
	station.wall(Vector3(33, low, -122), Vector3(33, low, -180), 38.0, [], LIGHT, Surface.ARMOR)
	station.wall(Vector3(-27, low, -180), Vector3(33, low, -180), 38.0, [Vector4(28.5, 9, UP - low, UP - low + 6)], LIGHT, Surface.ARMOR)
	station.ceiling(Vector3(3, 22, -151), Vector2(61, 59), 12.0, COLD, 110.0, 2)
	for k in 5:
		for side: float in [-1.0, 1.0]:
			var x := 3.0 + side * 29.2
			var z := -128.0 - k * 11.5
			g.box(Surface.ARMOR, Vector3(x, 3, z), Vector3(1.8, 38, 2.6), 0.3, false, PANEL)
			for y: float in [-8.0, 4.0, 14.0]:
				kit.light_strip(Vector3(x - side * 0.93, y, z), Vector3(x - side * 0.93, y + 3.0, z), Vector3(-side, 0, 0), TEAL if y < 0.0 else AMBER, 16.0, 0.28, 18.0)
		for y: float in [-6.0, 13.0]:
			works.beam(Vector3(-26, y, -128.0 - k * 11.5), Vector3(-21, y + 3, -128.0 - k * 11.5), 0.5)
	g.quad(Surface.ENERGY, Vector3(-28, -14, -121), Vector3(34, -14, -121), Vector3(34, -14, -181), Vector3(-28, -14, -181), Color(0.10, 0.85, 0.88), 9.0)
	for k in 9:
		g.add_lamp(Vector3(-18 + (k % 3) * 21, -10, -132 - (k / 3) * 18), Color(0.15, 0.85, 0.9), 210.0, 28.0)
	for spot: Array in [[-14, -140, 22], [20, -136, 20], [22, -166, 22], [-12, -168, 20]]:
		works.light_shaft(Vector3(spot[0], -14, spot[1]), 26.0, spot[2], Color(0.03, 0.15, 0.16), Color.BLACK, 0.62)
	station.core_column(CORE + Vector3(0, low, 0), 5.2, 38.0)
	works.ring_walk(CORE + Vector3(0, UP, 0), 5.6, 10.0, [PI, -PI * 0.5])
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		works.beam(CORE + LevelGeometry.polar(9.6, a, UP - 0.5), CORE + LevelGeometry.polar(5.2, a, UP - 5.0), 0.36)
	# Weg: Steg, Absatz, zweimal springen, um den Kern herum, Aufzugplattform
	works.platform(Vector3(-16, UP, -125), Vector2(8, 5), 0.5)
	kit.railing([Vector3(-19.9, UP, -122.8), Vector3(-19.9, UP, -127.4), Vector3(-18.1, UP, -127.4)])
	kit.railing([Vector3(-12.1, UP, -122.8), Vector3(-12.1, UP, -127.4), Vector3(-13.9, UP, -127.4)])
	works.deck(Vector3(-16, UP, -127.5), Vector3(-16, UP, -136))
	works.deck(Vector3(-16, UP + 0.4, -138.2), Vector3(-16, UP + 0.4, -147))
	works.platform(Vector3(-16, UP + 0.4, -150), Vector2(6, 6), 0.5)
	kit.railing([Vector3(-18.9, UP + 0.4, -147.1), Vector3(-18.9, UP + 0.4, -152.9), Vector3(-13.1, UP + 0.4, -152.9)], YELLOW, true)
	works.trestle(Vector3(-16, UP - 0.1, -150), UP + 16.0, Vector2(3, 3))
	works.trestle(Vector3(-16, UP - 1.4, -132), UP + 14.6, Vector2(2.4, 2.4))
	works.deck(Vector3(-13, UP + 0.4, -150), Vector3(-6.2, UP, -150))
	_lift(Vector3(6, UP + 0.5, -164.3))
	works.deck(Vector3(6, UP, -168.6), Vector3(6, UP, -180))
	works.trestle(Vector3(6, UP - 1.4, -174), UP + 14.6, Vector2(2.4, 2.4))
	var profile := LevelIndustry.chamfer(8, 5.4, 1.6)
	g.box(Surface.PLATES, Vector3(6, UP - 0.5, -191), Vector3(9.6, 1, 23), 0.0, true)
	g.push(Vector3(6, UP, -179.6))
	works.frame(profile, 1.4, 0.9, 1.4, PANEL, Surface.ARMOR)
	works.tunnel(profile, 22.0, 5.4, 0.4, LIGHT, AMBER, Surface.ARMOR)
	kit.light_strip(Vector3(-1.8, 6.2, 0.92), Vector3(1.8, 6.2, 0.92), Vector3.BACK, LevelKit.RED, 13.0, 0.28, 15.0)
	g.pop()


## Stehengebliebene Aufzugplattform an vier Seilen.
func _lift(spot: Vector3) -> void:
	works.platform(spot, Vector2(4.2, 4.2), 0.5)
	for x: float in [-1.9, 1.9]:
		for z: float in [-1.9, 1.9]:
			g.tube(Surface.STEEL, [spot + Vector3(x, 0, z), spot + Vector3(x * 0.4, 16.8, z * 0.4)], 0.05, 5, Color(0.12, 0.12, 0.13))
	for side: float in [-1.0, 1.0]:
		kit.light_strip(spot + Vector3(side * 2.27, -0.25, -1.2), spot + Vector3(side * 2.27, -0.25, 1.2), Vector3(side, 0, 0), AMBER, 8.0, 0.2, 9.0)


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	g.push(ARENA)
	g.ring(Surface.PLATES, 0.0, 35.5, -1.0, 0.0, 0, TAU, 60, true)
	station.round_hall(35.0, 27.0, Vector2(8, 5.4), 9.0, PANEL, TEAL, Surface.ARMOR)
	# Flache Bühne in der Mitte
	for level: Array in [[9.5, 0.35], [7.0, 0.7]]:
		g.cylinder(Surface.ARMOR, Vector3.ZERO, level[0], level[0] - 0.25, level[1], 40, true, PANEL * 0.8)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var spot := LevelGeometry.polar(9.42, a, 0.18)
		var side := LevelGeometry.polar(1.2, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1.0, a), TEAL, 9.0, 0.16, 11.0)
	works.grate(Vector3(0, 0.7, 0), Vector2(6, 6))
	# Drei Schildgeneratoren, noch ohne Verbindung
	for a: float in [-PI * 0.5, 0.35, PI - 0.35]:
		_generator(LevelGeometry.polar(26.0, a), atan2(-cos(a), -sin(a)))
	kit.paint_ring(Vector3.ZERO, 14.0, 0.25)
	kit.paint_ring(Vector3.ZERO, 24.0, 0.18)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		g.push(LevelGeometry.polar(19.0, a), -a)
		works.grate(Vector3.ZERO, Vector2(6, 3))
		g.pop()
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var p := LevelGeometry.polar(29.5, a, 0.03)
		var t := LevelGeometry.polar(0.8, a + PI * 0.5)
		kit.light_strip(p - t, p + t, Vector3.UP, AMBER, 6.0, 0.24, 9.0)
	for a: float in [1.0, 2.2, 3.6, 5.7]:
		kit.crate_stack(LevelGeometry.polar(28.0, a), -a + 0.4)
	works.light_shaft(Vector3.ZERO, 27.0, 24.0, Color(0.03, 0.06, 0.065), Color(0.13, 0.22, 0.24))
	g.add_lamp(Vector3(0, 22, 0), COLD, 520.0, 52.0)
	g.pop()


func _generator(spot: Vector3, yaw: float) -> void:
	g.push(spot, yaw)
	g.cylinder(Surface.ARMOR, Vector3.ZERO, 1.9, 1.3, 1.4, 12, true, PANEL)
	g.box(Surface.STEEL, Vector3(0, 3.0, -0.6), Vector3(0.9, 4.4, 0.7), 0.1, true, DARK)
	g.push(Vector3(0, 6.2, 0), 0.0, 0.0, PI * 0.25)
	for corner in 4:
		g.push(Vector3.ZERO, 0.0, 0.0, corner * PI * 0.5)
		g.box(Surface.ARMOR, Vector3(0, 1.25, 0), Vector3(3.0, 0.5, 1.2), 0.12, false, PANEL)
		g.pop()
	for side: float in [-1.0, 1.0]:
		g.push(Vector3.ZERO, 0.0 if side > 0.0 else PI)
		g.quad(Surface.GLOW, Vector3(-1, -1, 0.2), Vector3(1, -1, 0.2), Vector3(1, 1, 0.2), Vector3(-1, 1, 0.2), Color(TEAL * 0.4, 1.0), 9.0)
		for m in 2:
			g.push(Vector3(0, 0, 0.24), 0.0, 0.0, m * PI * 0.5 + PI * 0.25)
			g.quad(Surface.GLOW, Vector3(-1.2, -0.06, 0), Vector3(1.2, -0.06, 0), Vector3(1.2, 0.06, 0), Vector3(-1.2, 0.06, 0), Color(TEAL, 1.0), 9.0)
			g.pop()
		g.pop()
	g.pop()
	g.add_lamp(Vector3(0, 6.2, 1.6), TEAL, 40.0, 20.0)
	g.add_lamp(Vector3(0, 6.2, -1.6), TEAL, 26.0, 16.0)
	g.pop()

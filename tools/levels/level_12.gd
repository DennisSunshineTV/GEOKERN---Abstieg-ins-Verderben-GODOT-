extends RefCounted
## Level 12 „Kristallabgrund“: Riesenhöhle voller Kristalle über einem leuchtenden Fluss.
##
## Weg: Felskanzel, Außenposten, Hängebrücke zur Turmplattform, Rampe hinab, Trittsteine
## über den Fluss, Antennenfels, natürliche Felsbrücke, Tunnel, Bossarena.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const YELLOW := LevelKit.YELLOW
const TEAL := LevelDepths.TEAL
const VIOLET := LevelDepths.VIOLET

const CAVE := Vector3(0, -26, -92)
const RADII := Vector2(64, 112)
const RIVER := -18.0
const EXIT := Vector3(0, -4, -200)
const ARENA := Vector3(0, -4, -272)
const STONE := Color(0.66, 0.66, 0.82)

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var works: LevelIndustry
var station: LevelStation
var depths: LevelDepths


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 6
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	works = LevelIndustry.new(g, kit)
	station = LevelStation.new(g, kit, works)
	depths = LevelDepths.new(g)
	baker.cover_area = Rect2i(-75, -330, 150, 360)
	baker.lamp_scale = 2.9
	baker.lamp_limit = 1.5
	baker.min_sky = 0.42
	baker.damp = 0.6
	baker.lamp_purity = 0.75
	baker.dress = LevelDresser.grotto()
	baker.ground_cover = Color(0.13, 0.145, 0.12, 0.42)
	baker.probes = [
		[Vector3(0, 6, -92), Vector3(136, 70, 232), 8.0],
		[ARENA + Vector3(0, 12, 0), Vector3(112, 40, 96), -1.4],
	]
	baker.checkpoints = [
		[Vector3(-12, 1.05, -32), Vector3(-4, 1, -44)],
		[Vector3(28, 3.05, -68), Vector3(26, 0, -90)],
		[Vector3(22, -2.75, -98), Vector3(0, -3, -110)],
		[Vector3(-22, -2.75, -124), Vector3(-12, -4, -150)],
		[Vector3(0, -3.95, -206), Vector3(0, -4, -230)],
	]
	_cave()
	_start()
	_outpost()
	_bridge()
	_crossing()
	_exit()
	_arena()


# --- Höhle -------------------------------------------------------------------

func _cave() -> void:
	var skip := func(p: Vector3) -> bool: return p.z < -192.0 and absf(p.x) < 6.5 and p.y > -7.0 and p.y < 4.5
	works.cavern(CAVE, RADII, 84.0, 0.10, 6.0, skip, STONE, 71, 3.6)
	depths.water(Rect2(-72, -212, 144, 240), RIVER, Color(0.06, 0.70, 0.74))
	for k in 24:
		g.add_lamp(Vector3(-45 + (k % 4) * 30, RIVER + 4.0, 8 - (k / 4) * 36.0), Color(0.12, 0.8, 0.75), 190.0, 27.0)
	# Tageslicht und Wasserfall hoch oben
	works.light_shaft(Vector3(6, RIVER, -112), 74.0, 30.0, Color(0.03, 0.05, 0.08), Color(0.18, 0.27, 0.36))
	g.push(Vector3(0, 61, -92))
	for k in 20:
		var a := LevelGeometry.polar(22.0, TAU * k / 20.0)
		var b := LevelGeometry.polar(22.0, TAU * (k + 1) / 20.0)
		g.triangle(Surface.GLOW, Vector3.ZERO, a, b, Color(0.42, 0.62, 0.80, 1.0))
	g.pop()
	g.add_lamp(Vector3(4, 46, -106), Color(0.6, 0.78, 1.0), 2100.0, 120.0)
	g.add_lamp(Vector3(0, 40, -30), Color(0.55, 0.6, 1.0), 1000.0, 90.0)
	depths.waterfall(Vector3(-12, RIVER, -196), Vector3(-26, RIVER, -194), 46.0, Color(0.30, 0.44, 0.48), 0.9)
	depths.waterfall(Vector3(-59, RIVER, -92), Vector3(-59, RIVER, -80), 40.0, Color(0.26, 0.44, 0.5), 0.8)
	depths.waterfall(Vector3(60, RIVER, -132), Vector3(59, RIVER, -146), 34.0, Color(0.26, 0.44, 0.5), 0.8)
	# Kulisse: Felsbögen und Säulen
	depths.arch_bridge(Vector3(-62, 12, -150), Vector3(62, 16, -166), 10.0, 7.0, 6.0, 81, STONE)
	depths.arch_bridge(Vector3(44, -10, -34), Vector3(64, -6, -60), 8.0, 3.0, 5.0, 82, STONE)
	for spot: Array in [[44, -30, -4, 9], [-48, -60, -2, 9], [46, -112, 2, 10], [-46, -156, 4, 10], [40, -172, -6, 9], [-42, 0, 5, 10], [24, -26, -13, 5], [2, -78, -13, 5], [-8, -92, -14, 4], [36, -140, -13, 5]]:
		depths.mesa(Vector3(spot[0], spot[2], spot[1]), spot[3], spot[2] + 26.0, 90 + absi(spot[1]), STONE)
	_crystals()


func _crystals() -> void:
	# An den Wänden, abwechselnd türkis und violett
	for k in 62:
		var angle := TAU * (k * 0.618034)
		var c := cos(angle)
		var s := sin(angle)
		var shape := Vector3(signf(c) * pow(absf(c), 0.55) * RADII.x, 0, signf(s) * pow(absf(s), 0.55) * RADII.y)
		var y := g.random.randf_range(4.0, 48.0)
		if shape.z < -80.0 and absf(shape.x) < 14.0 and y < 34.0:
			continue
		var inward := -Vector3(shape.x / RADII.x, 0, shape.z / RADII.y).normalized()
		depths.cluster(CAVE + shape * 0.955 + Vector3.UP * y, inward + Vector3.UP * g.random.randf_range(0.1, 1.0),
				g.random.randf_range(8.0, 16.0), TEAL if (k / 3) % 2 == 0 else VIOLET, 6)
	# Von der Decke
	for spot: Array in [[-20, 47, -8], [18, 48, -40], [-26, 49, -88], [30, 48, -128], [-6, 50, -152], [12, 44, 8]]:
		depths.cluster(Vector3(spot[0], spot[1], spot[2]), Vector3(0.1, -1, 0.1), 15.0, VIOLET if spot[0] > 0 else TEAL, 7)
	# Große Gruppen im Fluss und auf den Felsen
	for spot: Array in [[13, RIVER, -30, 16, 0], [-32, RIVER, -76, 15, 1], [40, RIVER, -88, 17, 0], [2, RIVER, -134, 13, 1], [-40, RIVER, -112, 14, 0], [28, RIVER, -156, 15, 1], [44, -4, -30, 9, 1], [-48, -2, -60, 9, 0], [46, 2, -112, 11, 1], [-46, 4, -156, 10, 0], [2, -13, -78, 6, 0], [24, -13, -26, 5, 1], [-20, RIVER, -8, 12, 1]]:
		depths.cluster(Vector3(spot[0], spot[1], spot[2]), Vector3(g.random.randf_range(-0.2, 0.2), 1, g.random.randf_range(-0.2, 0.2)), spot[3], TEAL if spot[4] == 0 else VIOLET, 8)


# --- Felskanzel und Außenposten (Bild 1) -------------------------------------

func _start() -> void:
	depths.mesa(Vector3(0, 0, 6), 15.0, 26.0, 101, STONE)
	for spot: Array in [[-11, 2, 4.5], [11, 1, 4.0], [-9, 13, 6.0], [8, 14, 6.5], [0, 17, 7.0], [13, 8, 5.0], [-13, 8, 4.0]]:
		kit.boulder(Vector3(spot[0], 0, spot[1]), Vector3(spot[2], spot[2] * 0.85, spot[2]), STONE)
	depths.cluster(Vector3(-8.5, 0, -1), Vector3(-0.3, 1, 0), 3.4, TEAL, 7, true)
	depths.cluster(Vector3(9, 0, -4), Vector3(0.4, 1, 0), 2.8, VIOLET, 7, true)
	depths.cluster(Vector3(5, 0, 11), Vector3(0, 1, -0.3), 3.6, VIOLET, 6, true)
	kit.bollard(Vector3(-5.6, 0, -4.6), 2.0)
	kit.bollard(Vector3(2.4, 0, -5.6), 2.0)
	works.broken_deck(Vector3(-2.5, 0.12, -5), Vector3(-10.8, 1.1, -24.6), [0.52])


func _outpost() -> void:
	depths.mesa(Vector3(-16, 1, -36), 14.0, 27.0, 102, STONE)
	works.platform(Vector3(-15, 1.12, -35), Vector2(14, 15), 0.5)
	station.habitat(Vector3(-23, 1, -38), PI * 0.5, Vector3(11, 4.6, 6))
	station.habitat(Vector3(-15, 1, -45.5), 0.0, Vector3(7, 3.6, 4), 2)
	station.antenna(Vector3(-8.5, 1, -28.5), 15.0)
	station.antenna(Vector3(-25, 1, -46), 10.0)
	kit.crate_stack(Vector3(-17.5, 1.12, -29.6), 0.2)
	kit.crate_stack(Vector3(-10, 1.12, -31.5), 1.4, false)
	kit.console(Vector3(-19, 1.12, -42), 0.3, 2.0, LevelKit.TEAL)
	for spot: Vector3 in [Vector3(-9, 1.1, -26.6), Vector3(-8.6, 1.1, -41.6), Vector3(-20.6, 1.1, -30)]:
		kit.bollard(spot, 2.0)
	kit.railing([Vector3(-8.1, 1.12, -30), Vector3(-8.1, 1.12, -39)], YELLOW, true)
	for side: float in [-0.6, 0.4]:
		depths.cluster(Vector3(-16 + side * 18.0, 0.8, -30 - side * 16.0), Vector3(side, 1, 0.4), 3.0, TEAL if side > 0.0 else VIOLET, 6, true)


## Hängebrücke zur Turmplattform.
func _bridge() -> void:
	var from := Vector3(-6.4, 1.15, -43)
	var to := Vector3(22.2, 3.0, -62)
	works.broken_deck(from, to, [0.32, 0.70])
	var yaw := LevelIndustry.yaw_to(from, to)
	var middle := from.lerp(to, 0.51)
	works.trestle(middle + Vector3.DOWN * 1.4, 19.0, Vector2(4.6, 2.4), yaw)
	g.push(middle, yaw)
	for side: float in [-1.0, 1.0]:
		var x := side * 2.6
		works.beam(Vector3(x, -1.5, 0), Vector3(x, 9.0, 0), 0.6, DARK, true)
		kit.light_strip(Vector3(x, 2.0, 0.32), Vector3(x, 4.0, 0.32), Vector3.BACK, AMBER, 9.0, 0.2, 12.0)
		for end: float in [-1.0, 1.0]:
			var points := PackedVector3Array()
			for k in 9:
				var t := k / 8.0
				points.append(Vector3(x, lerpf(8.8, 1.4, 1.0 - pow(1.0 - t, 2.0)), end * t * 16.4))
			g.tube(Surface.STEEL, points, 0.09, 6, Color(0.14, 0.14, 0.15))
			for k in range(1, 8):
				g.tube(Surface.STEEL, [points[k], Vector3(x * 0.8, 0.0, points[k].z)], 0.04, 5, Color(0.14, 0.14, 0.15))
	works.beam(Vector3(-2.6, 8.8, 0), Vector3(2.6, 8.8, 0), 0.5)
	g.pop()
	# Turmplattform
	works.platform(Vector3(30, 3, -67), Vector2(16, 14), 1.2)
	for x: float in [24.5, 35.5]:
		for z: float in [-62.5, -71.5]:
			works.trestle(Vector3(x, 1.8, z), 22.0, Vector2(3, 3))
	kit.railing([Vector3(22.1, 3, -64.4), Vector3(22.1, 3, -73.9), Vector3(23.6, 3, -73.9)], YELLOW, true)
	kit.railing([Vector3(28.4, 3, -73.9), Vector3(37.9, 3, -73.9), Vector3(37.9, 3, -60.1), Vector3(22.1, 3, -60.1)], YELLOW, true)
	station.habitat(Vector3(34.4, 3, -63.6), 0.0 - PI * 0.5, Vector3(6, 4, 5), 2)
	works.trestle(Vector3(47, 2, -72), 24.0, Vector2(12, 12))
	land.round_tower(Vector3(47, 2, -72), 8.0, 22.0, 3)
	station.antenna(Vector3(47, 25, -72), 12.0)
	works.deck(Vector3(38, 3, -70), Vector3(41, 3, -71), 3.0)
	kit.crate_stack(Vector3(33, 3, -71.6), 0.0)
	kit.crate_stack(Vector3(24.6, 3, -70.6), 1.5, false)
	for spot: Vector3 in [Vector3(24, 3, -73), Vector3(28.6, 3, -73)]:
		kit.bollard(spot, 2.0)


# --- Flusstal (Bild 2) -------------------------------------------------------

func _crossing() -> void:
	works.deck(Vector3(26, 3, -74), Vector3(23.6, -2.85, -90.6))
	works.trestle(Vector3(24.8, -1.4, -82), 18.0, Vector2(2.6, 2.6))
	depths.mesa(Vector3(22, -3, -98), 10.0, 23.0, 103, STONE)
	kit.bollard(Vector3(27, -3, -93), 2.0)
	kit.bollard(Vector3(17, -3, -105), 2.0)
	kit.crate_stack(Vector3(28, -3, -100), 1.2)
	depths.cluster(Vector3(21, -3, -106), Vector3(0.1, 1, -0.4), 4.6, VIOLET, 7, true)
	# Trittsteine über den Fluss
	var from := Vector3(22, -3, -98)
	var along := (Vector3(-22, -3, -124) - from).normalized()
	var side := along.cross(Vector3.UP)
	for k in 4:
		var spot := from + along * (14.1 + k * 6.66) + side * (0.8 if k % 2 == 0 else -0.8)
		spot.y = -3.0 + [-0.3, 0.3, -0.2, 0.2][k]
		depths.mesa(spot, 2.7, 17.0, 110 + k, STONE, 1.5)
		depths.cluster(spot + side * (3.2 if k % 2 == 0 else -3.2) + Vector3.DOWN * 5.0, side * (0.7 if k % 2 == 0 else -0.7) + Vector3.UP, 5.0, TEAL if k % 2 == 0 else VIOLET, 5)
	# Antennenfels mit Laternenweg
	depths.mesa(Vector3(-22, -3, -124), 13.0, 23.0, 104, STONE)
	works.platform(Vector3(-27, -2.85, -124), Vector2(9, 11), 0.5)
	station.dish(Vector3(-28.6, -2.85, -126), 2.2, 3.4)
	station.habitat(Vector3(-30.6, -2.85, -118.5), PI * 0.5, Vector3(6, 3.6, 4), 2)
	kit.crate_stack(Vector3(-24.4, -2.85, -127), 1.5, false)
	for spot: Vector3 in [Vector3(-12.5, -3, -119), Vector3(-16, -3, -127), Vector3(-21.4, -3, -133), Vector3(-15, -3, -133.6)]:
		kit.bollard(spot, 2.0)
	depths.cluster(Vector3(-27, -3, -133.5), Vector3(-0.2, 1, -0.3), 5.0, TEAL, 7, true)
	depths.arch_bridge(Vector3(-18.2, -3.0, -133.8), Vector3(-5.0, -4.0, -171), 4.6, 3.4, 2.6, 105, STONE)


func _exit() -> void:
	depths.mesa(Vector3(0, -4, -184), 17.0, 22.0, 106, STONE)
	kit.railing([Vector3(-13, -4, -174), Vector3(-9.4, -4, -171)], YELLOW, true)
	kit.crate_stack(Vector3(9, -4, -180), 0.8)
	for spot: Vector3 in [Vector3(-5.4, -4, -178), Vector3(5.4, -4, -184), Vector3(-5.4, -4, -192)]:
		kit.bollard(spot, 2.2)
	depths.cluster(Vector3(11, -4, -188), Vector3(0.2, 1, 0.1), 6.0, TEAL, 8, true)
	depths.cluster(Vector3(-11, -4, -187), Vector3(-0.2, 1, 0.1), 6.4, VIOLET, 8, true)
	var profile := LevelIndustry.chamfer(9, 7, 2.0)
	g.box(Surface.PLATES, EXIT + Vector3(0, -0.45, -11), Vector3(11, 1.0, 36), 0.0, true)
	g.push(EXIT + Vector3(0, 0, 4))
	works.frame(profile, 2.6, 1.6, 8.0, LIGHT)
	for x: float in [-6.2, 6.2]:
		kit.light_strip(Vector3(x, 2.0, 1.63), Vector3(x, 4.2, 1.63), Vector3.BACK, AMBER, 12.0, 0.4, 15.0)
	kit.light_strip(Vector3(-2, 8.3, 1.63), Vector3(2, 8.3, 1.63), Vector3.BACK, LevelKit.RED, 13.0, 0.3, 15.0)
	g.pop()
	g.push(EXIT)
	works.tunnel(profile, 30.0, 5.4, 0.5)
	g.pop()


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	var skip := func(p: Vector3) -> bool: return p.z > -238.0 and absf(p.x) < 6.5 and p.y < 4.5
	works.cavern(ARENA + Vector3.DOWN * 1.2, Vector2(53, 44), 44.0, 0.16, 5.0, skip, STONE, 72, 3.2)
	g.push(ARENA)
	g.ring(Surface.ASPHALT, 0.0, 34.0, -0.8, 0.0, 0, TAU, 56, true, Color(0.9, 0.9, 1.1))
	g.box(Surface.PLATES, Vector3(0, -0.45, 37), Vector3(11, 0.86, 12), 0.0, true)
	works.ground(Rect2(-58, -50, 116, 100), func(x: float, z: float) -> float:
		var r := Vector2(x, z).length()
		return -0.9 + smoothstep(34.0, 48.0, r) * 4.0 + sin(x * 0.7) * cos(z * 0.6) * 0.3, 2.8, STONE * 0.9)
	# Leuchtende Pfützen zwischen den Felsplatten
	for k in 17:
		var a := TAU * k * 0.618034
		var spot := LevelGeometry.polar(8.0 + 23.0 * sqrt((k + 0.5) / 17.0), a, 0.02)
		depths.puddle(spot, 1.6 + 1.5 * absf(sin(k * 2.3)), 1.5 + 0.8 * absf(cos(k * 1.7)), k * 1.1, TEAL if k % 3 != 0 else VIOLET)
	# Schwere Pylone, durch Träger verbunden
	for k in 9:
		var a := PI * 0.5 + TAU * (k + 0.5) / 9.0
		var next := PI * 0.5 + TAU * (k + 1.5) / 9.0
		g.push(LevelGeometry.polar(37.0, a), atan2(-cos(a), -sin(a)))
		g.hexahedron(Surface.STEEL, [Vector3(-3.0, -0.6, 2.6), Vector3(3.0, -0.6, 2.6), Vector3(3.0, -0.6, -2.4), Vector3(-3.0, -0.6, -2.4),
				Vector3(-1.6, 6, 1.4), Vector3(1.6, 6, 1.4), Vector3(1.6, 6, -1.4), Vector3(-1.6, 6, -1.4)], true, DARK)
		g.box(Surface.STEEL, Vector3(0, 9.6, 0), Vector3(2.8, 8.0, 2.4), 0.3, true, DARK)
		for x: float in [-0.7, 0.7]:
			kit.light_strip(Vector3(x, 6.6, 1.22), Vector3(x, 12.6, 1.22), Vector3.BACK, AMBER, 9.0, 0.22, 15.0)
		kit.light_strip(Vector3(-0.8, 1.2, 2.32), Vector3(0.8, 1.2, 2.32), Vector3.BACK, AMBER, 9.0, 0.3, 13.0)
		g.pop()
		if k != 8:
			for y: float in [8.4, 10.6]:
				works.beam(LevelGeometry.polar(37.0, a, y), LevelGeometry.polar(37.0, next, y), 0.7)
			works.beam(LevelGeometry.polar(37.0, a, 8.4), LevelGeometry.polar(37.0, next, 10.6), 0.4)
	for k in 36:
		var a := PI * 0.5 + 0.2 + (TAU - 0.4) * (k + 0.5) / 36.0
		var spot := LevelGeometry.polar(34.4, a)
		g.push(spot, atan2(-spot.x, -spot.z))
		g.add_box_solid(Vector3(0, 5.0, 0), Vector3(6.2, 10.0, 0.4))
		g.box(Surface.STEEL, Vector3(0, 0.3, 0), Vector3(5.8, 0.6, 0.7), 0.1, false, DARK)
		if k % 3 == 1:
			kit.light_strip(Vector3(-1.2, 0.35, 0.37), Vector3(1.2, 0.35, 0.37), Vector3.BACK, AMBER, 7.0, 0.2, 10.0)
		g.pop()
	for k in 24:
		var a := PI * 0.5 + 0.35 + (TAU - 0.7) * k / 23.0
		var wall := k % 2 == 0
		var spot := LevelGeometry.polar(42.0 if wall else 40.0, a, g.random.randf_range(12, 26) if wall else 0.8)
		depths.cluster(spot * Vector3(1.1, 1, 0.98), (Vector3(-cos(a), 0.2, -sin(a)) if wall else Vector3(-cos(a) * 0.3, 1, -sin(a) * 0.3)),
				g.random.randf_range(9, 15), TEAL if (k / 2) % 2 == 0 else VIOLET, 7)
	for k in 5:
		depths.cluster(LevelGeometry.polar(20.0, TAU * k / 5.0 + 0.6, 36.0), Vector3(0.1, -1, 0), 14.0, VIOLET if k % 2 == 0 else TEAL, 7)
	for a: float in [0.5, 2.7, 4.2]:
		depths.cluster(LevelGeometry.polar(27.0, a), Vector3(cos(a) * 0.3, 1, sin(a) * 0.3), 3.2, TEAL if a > 2.0 else VIOLET, 6, true)
	works.light_shaft(Vector3(0, 0, -6), 40.0, 30.0, Color(0.05, 0.04, 0.09), Color(0.14, 0.15, 0.28))
	g.add_lamp(Vector3(0, 30, 0), Color(0.66, 0.66, 1.0), 900.0, 72.0)
	g.pop()

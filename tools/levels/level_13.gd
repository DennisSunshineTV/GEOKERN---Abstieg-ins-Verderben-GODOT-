extends RefCounted
## Level 13 „Flutkammer“: Wehr, geflutete Labore und Becken unter der Mondkuppel.
##
## Weg (Richtung -Z): Steg am Wehr, Treppe, Tunnel, Stege von Glasbau zu Glasbau mit
## Hängeplattform, Treppe zum Ausgang, Tunnel, Bossarena mitten im Becken.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const YELLOW := LevelKit.YELLOW
const RUST := LevelIndustry.RUST

const WATER := -3.0
const SEA := Color(0.05, 0.62, 0.60)
const STONE := Color(0.72, 0.80, 0.82)
const FIRST := Vector3(-38, 3, -104)
const SECOND := Vector3(38, 3, -118)
const THIRD := Vector3(4, 3, -158)
const ARENA := Vector3(4, 6, -270)

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var works: LevelIndustry
var station: LevelStation
var depths: LevelDepths


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 7
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	works = LevelIndustry.new(g, kit)
	station = LevelStation.new(g, kit, works)
	depths = LevelDepths.new(g)
	baker.cover_area = Rect2i(-75, -330, 160, 365)
	baker.lamp_scale = 2.2
	baker.lamp_limit = 0.6
	baker.min_sky = 0.42
	baker.damp = 0.85
	baker.lamp_purity = 0.75
	baker.dress = LevelDresser.grotto()
	baker.ground_cover = Color(0.12, 0.14, 0.105, 0.42)
	baker.probes = [
		[Vector3(18, 12, -10), Vector3(108, 44, 92), 5.5],
		[Vector3(0, 12, -130), Vector3(136, 46, 148), 6.0],
		[ARENA + Vector3(0, 12, 0), Vector3(114, 40, 96), 8.6],
	]
	baker.checkpoints = [
		[Vector3(-14, 3.05, -50), Vector3(-14, 3, -80)],
		[Vector3(-27.4, 3.05, -106), Vector3(0, 3, -110)],
		[Vector3(27.4, 3.05, -116), Vector3(30, 3, -128)],
		[Vector3(4, 3.05, -169), Vector3(4, 3, -185)],
		[Vector3(4, 6.05, -206), Vector3(4, 6, -230)],
	]
	_weir_chamber()
	_weir()
	_tunnel()
	_basin()
	_walkways()
	_machines()
	_arena()


# --- Wehr (Bild 1) -----------------------------------------------------------

func _weir_chamber() -> void:
	var skip := func(p: Vector3) -> bool: return p.z < -38.0 and absf(p.x + 14.0) < 7.0 and p.y > 0.0 and p.y < 12.0
	works.cavern(Vector3(18, -16, -12), Vector2(54, 44), 54.0, 0.34, 4.5, skip, STONE, 73, 3.2)
	depths.water(Rect2(-40, -60, 116, 96), WATER, SEA)
	for k in 12:
		g.add_lamp(Vector3(4 + (k % 4) * 18, WATER + 3.5, 20 - (k / 4) * 22.0), Color(0.12, 0.85, 0.78), 130.0, 23.0)
	# Startsteg
	works.platform(Vector3(-14, 0, 8), Vector2(16, 20), 1.0)
	for x: float in [-20.0, -8.0]:
		for z: float in [15.0, 1.0]:
			works.trestle(Vector3(x, -1, z), 14.0, Vector2(2, 2))
	kit.railing([Vector3(-21.9, 0, 17.9), Vector3(-6.1, 0, 17.9), Vector3(-6.1, 0, -1.8)], YELLOW, true)
	kit.railing([Vector3(-21.9, 0, 17.9), Vector3(-21.9, 0, -1.8)], YELLOW, true)
	works.grate(Vector3(-14, 0, 9), Vector2(5, 7))
	works.grate(Vector3(-14, 0, 1), Vector2(5, 4))
	kit.paint_line([Vector3(-17.6, 0, 17), Vector3(-17.6, 0, -1.6)], 0.4, LevelKit.HAZARD)
	kit.crate_stack(Vector3(-19, 0, 12), 1.4)
	kit.crate_stack(Vector3(-9, 0, 14.6), 0.2, false)
	kit.console(Vector3(-20.6, 0, 4), PI * 0.5, 2.0, TEAL)
	# Überspülte Treppe zum Tor
	kit.stairs(Vector3(-14, 0, -2), 0.0, 6.0, 3.0, 0.34, Surface.CONCRETE)
	for side: float in [-1.0, 1.0]:
		depths.waterfall(Vector3(-14 + side * 7.0 + 2.4, WATER, -7.2), Vector3(-14 + side * 7.0 - 2.4, WATER, -7.2), 6.0, Color(0.24, 0.42, 0.42), 0.4)
	works.platform(Vector3(-14, 3, -14), Vector2(22, 13.2), 1.4)
	for x: float in [-23.0, -5.0]:
		works.trestle(Vector3(x, 1.6, -9), 17.0, Vector2(2, 2))
	kit.railing([Vector3(-17.4, 3, -7.6), Vector3(-24.9, 3, -7.6), Vector3(-24.9, 3, -19)], YELLOW, true)
	kit.railing([Vector3(-10.6, 3, -7.6), Vector3(-3.1, 3, -7.6), Vector3(-3.1, 3, -19)], YELLOW, true)
	kit.crate_stack(Vector3(-22, 3, -17), 0.1)
	g.push(Vector3(-40, -16, -22.2))
	station.wall(Vector3.ZERO, Vector3(38, 0, 0), 40.0, [Vector4(21.5, 9, 19, 26.4)], LIGHT, Surface.CONCRETE, 3.0)
	g.pop()
	g.push(Vector3(-14, 3, -20.6))
	works.frame(LevelIndustry.chamfer(8, 6.4, 1.9), 1.7, 1.2, 1.6, LIGHT)
	works.frame(LevelIndustry.chamfer(11, 8, 2.6), 1.0, 0.7, 1.4, DARK)
	kit.light_strip(Vector3(-1.6, 7.4, 1.23), Vector3(1.6, 7.4, 1.23), Vector3.BACK, AMBER, 16.0, 0.34, 17.0)
	for x: float in [-5.0, 5.0]:
		kit.light_strip(Vector3(x, 2.2, 1.23), Vector3(x, 3.8, 1.23), Vector3.BACK, AMBER, 12.0, 0.34, 15.0)
	g.pop()
	# Rostige Rohre
	kit.pipe([Vector3(-26, -8, -4), Vector3(-26, 7, -4), Vector3(-25.4, 9.6, -6), Vector3(-24, 11, -9), Vector3(-22, 11.6, -21)], 1.7, RUST)
	kit.pipe([Vector3(-24, 14, -17), Vector3(-8, 15, -17), Vector3(-4.6, 15, -18), Vector3(-3.6, 15, -21)], 1.3, RUST)
	for k in 9:
		var x := -22.0 + k * 2.1 + g.random.randf()
		_drip(Vector3(x, 13.2, -16 + g.random.randf() * 2.0), 10.0)
	kit.vines(Vector3(-22, 10, -20.4), Vector3(-19.6, 10, -20.4), Vector3.BACK, 4.0, 3.0)
	# Mond hinter der gesprengten Glaskuppel
	land.dome(Vector3(18, 33, -12), 20.0, 8.0, 18, 4, 0.9, 0.3)
	_moon(Vector3(26, 78, -40), 6.0)
	works.light_shaft(Vector3(24, WATER, -18), 44.0, 34.0, Color(0.02, 0.05, 0.055), Color(0.17, 0.26, 0.29))
	g.add_lamp(Vector3(20, 32, -14), Color(0.66, 0.88, 1.0), 1500.0, 88.0)


func _weir() -> void:
	var z := -37.0
	g.box(Surface.CONCRETE, Vector3(32, -6.5, z - 1.5), Vector3(74, 22, 4), 0.2, true, LIGHT)
	for k in 5:
		var x := -1.0 + k * 16.5
		g.box(Surface.CONCRETE, Vector3(x, 1.5, z + 1.5), Vector3(4.4, 34, 8), 0.3, true, LIGHT)
		g.hexahedron(Surface.CONCRETE, [Vector3(x - 2.0, -16, z + 11), Vector3(x + 2.0, -16, z + 11), Vector3(x + 2.0, -16, z + 5), Vector3(x - 2.0, -16, z + 5),
				Vector3(x - 1.4, 8, z + 6.4), Vector3(x + 1.4, 8, z + 6.4), Vector3(x + 1.4, 8, z + 5), Vector3(x - 1.4, 8, z + 5)], true, LIGHT)
		for side: float in [-0.8, 0.8]:
			works.beam(Vector3(x + side, 8, z + 5.9), Vector3(x + side, 21, z + 5.9), 0.5)
		g.box(Surface.STEEL, Vector3(x, 14.6, z + 6.0), Vector3(3.2, 1.8, 1.6), 0.2, false, DARK)
		kit.light_strip(Vector3(x, 9.4, z + 6.72), Vector3(x, 11.4, z + 6.72), Vector3.BACK, AMBER, 15.0, 0.5, 20.0)
		if k == 4:
			continue
		var middle := x + 8.25
		g.box(Surface.STEEL, Vector3(middle, 9.4, z + 0.8), Vector3(12.2, 8.0, 0.8), 0.1, true, RUST * 0.8)
		for m in 6:
			g.box(Surface.STEEL, Vector3(middle - 5.4 + m * 2.16, 9.4, z + 1.3), Vector3(0.35, 8.0, 0.4), 0.05, false, RUST * 0.6)
		g.box(Surface.CONCRETE, Vector3(middle, 16.0, z), Vector3(12.4, 5.0, 3.0), 0.2, true, LIGHT)
		kit.light_strip(Vector3(middle - 1.4, 16.2, z + 1.52), Vector3(middle + 1.4, 16.2, z + 1.52), Vector3.BACK, AMBER, 14.0, 0.36, 18.0)
		depths.waterfall(Vector3(middle + 6.0, WATER, z + 1.6), Vector3(middle - 6.0, WATER, z + 1.6), 8.6, Color(0.42, 0.66, 0.64), 1.2)
	works.deck(Vector3(-2, 18.6, z + 3.5), Vector3(68, 18.6, z + 3.5), 3.4)
	g.box(Surface.CONCRETE, Vector3(32, 24, z - 1), Vector3(76, 11, 2), 0.2, true, STONE)
	# Versunkenes Rohr mit leuchtenden Luken
	kit.pipe([Vector3(24, -3.6, -6), Vector3(44, -3.4, -10)], 2.0, DARK)
	for k in 3:
		g.add_lamp(Vector3(28 + k * 6, -1.4, -6.4 - k), TEAL, 26.0, 11.0)


## Dünner Wasserfaden.
func _drip(top: Vector3, length: float) -> void:
	var tone := Color(0.20, 0.30, 0.31, 0.0)
	for turn in 2:
		var side := Vector3.RIGHT.rotated(Vector3.UP, turn * PI * 0.5) * 0.022
		g.sheet(Surface.FALL, [top - side + Vector3.DOWN * length, top + side + Vector3.DOWN * length, top + side, top - side], [tone, tone, tone, tone], 1, 3)


func _moon(center: Vector3, radius: float) -> void:
	for k in 24:
		var a := LevelGeometry.polar(radius, TAU * k / 24.0)
		var b := LevelGeometry.polar(radius, TAU * (k + 1) / 24.0)
		g.triangle(Surface.GLOW, center, center + a, center + b, Color(0.75, 0.88, 0.95, 1.0))


# --- Tunnel ------------------------------------------------------------------

func _tunnel() -> void:
	var profile := LevelIndustry.chamfer(8, 6.4, 1.9)
	g.box(Surface.PLATES, Vector3(-14, 2.5, -41), Vector3(10, 1.0, 42), 0.0, true)
	g.push(Vector3(-14, 3, -20.8))
	works.tunnel(profile, 41.0, 5.8, 0.5, LIGHT)
	g.pop()
	for k in 3:
		works.grate(Vector3(-14, 3, -29 - k * 11.0), Vector2(2.6, 7))
		_drip(Vector3(-15.6 + k * 1.4, 9.2, -33 - k * 9.0), 6.2)
	kit.crate_stack(Vector3(-16.4, 3, -37), 1.5, false)


# --- Geflutete Labore (Bild 2) -----------------------------------------------

func _basin() -> void:
	var skip := func(p: Vector3) -> bool:
		if p.z > -76.0:
			return absf(p.x + 14.0) < 7.0 and p.y > 0.0 and p.y < 12.0
		return p.z < -186.0 and absf(p.x - 4.0) < 7.0 and p.y > 3.0 and p.y < 15.0
	works.cavern(Vector3(0, -16, -130), Vector2(66, 72), 56.0, 0.18, 5.0, skip, STONE, 74, 3.4)
	depths.water(Rect2(-72, -210, 144, 154), WATER, SEA)
	for k in 20:
		g.add_lamp(Vector3(-46 + (k % 5) * 23, WATER + 3.5, -76 - (k / 5) * 34.0), Color(0.12, 0.85, 0.78), 150.0, 25.0)
	g.push(Vector3(-14, 3, -60))
	works.frame(LevelIndustry.chamfer(8, 6.4, 1.9), 2.4, 1.0, 5.0, LIGHT)
	g.push(Vector3(0, 0, -2.0), PI)
	works.frame(LevelIndustry.chamfer(8, 6.4, 1.9), 2.4, 0.6, 4.0, LIGHT)
	g.pop()
	g.pop()
	works.light_shaft(Vector3(8, WATER, -128), 48.0, 32.0, Color(0.02, 0.05, 0.055), Color(0.15, 0.24, 0.27))
	g.add_lamp(Vector3(4, 34, -128), Color(0.62, 0.86, 1.0), 1900.0, 108.0)
	for spot: Array in [[-59, -124, -56, -138, 30], [57, -84, 60, -96, 26], [-30, -196, -42, -192, 34], [36, -194, 26, -197, 30]]:
		var a := Vector3(spot[0], WATER, spot[1])
		var b := Vector3(spot[2], WATER, spot[3])
		if (b - a).cross(Vector3.UP).dot(Vector3(0, 0, -130) - a) > 0.0:
			depths.waterfall(b, a, spot[4], Color(0.28, 0.46, 0.46), 0.9)
		else:
			depths.waterfall(a, b, spot[4], Color(0.28, 0.46, 0.46), 0.9)
	# Kleine Tore und Laufstege an den Wänden, nur Kulisse
	for spot: Array in [[-60, -100, PI * 0.5], [60, -140, -PI * 0.5], [-54, -168, PI * 0.5], [58, -104, -PI * 0.5]]:
		works.ledge(Vector3(spot[0], 7, spot[1]), spot[2], 8.0, 4.0)
	works.deck(Vector3(-56, 7, -104), Vector3(-55, 7, -164), 3.0)
	for k in 14:
		_drip(Vector3(g.random.randf_range(-40, 40), 26, g.random.randf_range(-190, -80)), 29.0)


func _walkways() -> void:
	works.platform(Vector3(-14, 3, -70), Vector2(20, 16), 1.0)
	for x: float in [-22.0, -6.0]:
		works.trestle(Vector3(x, 2, -74), 17.0, Vector2(2.4, 2.4))
	kit.railing([Vector3(-4.1, 3, -62), Vector3(-4.1, 3, -77.9), Vector3(-15.8, 3, -77.9)], YELLOW, true)
	kit.railing([Vector3(-20.8, 3, -77.9), Vector3(-23.9, 3, -77.9), Vector3(-23.9, 3, -62)], YELLOW, true)
	works.grate(Vector3(-9, 3, -70), Vector2(5, 9))
	works.grate(Vector3(-18, 3, -70), Vector2(4, 9))
	kit.crate_stack(Vector3(-7, 3, -64.6), 0.2)
	kit.bollard(Vector3(-22.6, 3, -76.6), 2.4)
	kit.bollard(Vector3(-5.4, 3, -76.6), 2.4)
	for spot: Vector3 in [FIRST, SECOND, THIRD]:
		station.pavilion(spot, 9.0, 6.0, 20.0)
	# Glasbau 1: Zugang vom Tunnel, weiter nach Osten
	var a := FIRST + _toward(FIRST, Vector3(-18, 3, -78), 12.9)
	var b := FIRST + _toward(FIRST, Vector3(-6.4, 3, -109.6), 12.9)
	works.ring_walk(FIRST, 8.8, 13.2, [_angle(FIRST, a), _angle(FIRST, b)])
	works.broken_deck(Vector3(-18.3, 3, -77.9), a, [0.5])
	# Hängeplattform am Lastenaufzug
	works.deck(b, Vector3(-6.4, 3, -109.6))
	works.platform(Vector3(-2.1, 3.5, -110.2), Vector2(4.2, 4.2), 0.5)
	for side: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.tube(Surface.STEEL, [Vector3(-2.1 + side * 1.9, 3.5, -110.2 + z * 1.9), Vector3(-2.1 + side * 1.0, 34, -110.2 + z * 1.0)], 0.07, 6, Color(0.12, 0.12, 0.13))
		kit.light_strip(Vector3(-2.1 - 1.4, 3.25, -110.2 + side * 2.27), Vector3(-2.1 + 1.4, 3.25, -110.2 + side * 2.27), Vector3(0, 0, side), AMBER, 9.0, 0.22, 10.0)
	works.trestle(Vector3(-7.5, 36, -116), 52.0, Vector2(3.4, 3.4))
	works.trestle(Vector3(3.0, 36, -116.4), 52.0, Vector2(3.4, 3.4))
	for y: float in [6.0, 12.0, 18.0]:
		kit.light_strip(Vector3(-7.5, y, -114.2), Vector3(-7.5, y + 2.4, -114.2), Vector3.BACK, AMBER, 12.0, 0.4, 16.0)
		kit.light_strip(Vector3(3.0, y, -114.6), Vector3(3.0, y + 2.4, -114.6), Vector3.BACK, AMBER, 12.0, 0.4, 16.0)
	# Glasbau 2 auf der anderen Seite
	var c := SECOND + _toward(SECOND, Vector3(2.2, 3, -110.6), 12.9)
	var d := SECOND + _toward(SECOND, THIRD, 12.9)
	works.broken_deck(Vector3(2.2, 3, -110.6), c, [0.55])
	works.ring_walk(SECOND, 8.8, 13.2, [_angle(SECOND, c), _angle(SECOND, d)])
	# Glasbau 3 vor dem Ausgang
	var e := THIRD + _toward(THIRD, SECOND, 12.9)
	works.broken_deck(d, e, [0.3, 0.7])
	works.ring_walk(THIRD, 8.8, 13.2, [_angle(THIRD, e), -PI * 0.5])
	for path: Array in [[b, Vector3(-6.4, 3, -109.6), 0.6], [Vector3(2.2, 3, -110.6), c, 0.25], [Vector3(2.2, 3, -110.6), c, 0.85], [d, e, 0.5], [Vector3(-18.3, 3, -77.9), a, 0.25]]:
		var spot: Vector3 = path[0].lerp(path[1], path[2])
		works.trestle(spot + Vector3.DOWN * 1.4, 17.0, Vector2(2.4, 2.4), LevelIndustry.yaw_to(path[0], path[1]))
	works.deck(THIRD + Vector3(0, 0, -12.9), Vector3(4, 3, -180))
	kit.stairs(Vector3(4, 3, -180), 0.0, 4.0, 3.0, 0.34, Surface.PLATES)
	works.platform(Vector3(4, 6, -193), Vector2(16, 15.2), 1.2)
	works.trestle(Vector3(4, 4.8, -190), 20.0, Vector2(6, 4))
	kit.railing([Vector3(1.8, 6, -185.6), Vector3(-3.9, 6, -185.6), Vector3(-3.9, 6, -198)], YELLOW, true)
	kit.railing([Vector3(6.2, 6, -185.6), Vector3(11.9, 6, -185.6), Vector3(11.9, 6, -198)], YELLOW, true)
	kit.crate_stack(Vector3(9, 6, -196), 0.1)
	var profile := LevelIndustry.chamfer(8, 6.4, 1.9)
	g.box(Surface.PLATES, Vector3(4, 5.5, -212.5), Vector3(10, 1.0, 26), 0.0, true)
	g.push(Vector3(4, 6, -199))
	works.frame(profile, 2.6, 1.4, 6.0, LIGHT)
	works.tunnel(profile, 27.0, 5.4, 0.5, LIGHT)
	kit.light_strip(Vector3(-1.8, 7.8, 1.43), Vector3(1.8, 7.8, 1.43), Vector3.BACK, LevelKit.RED, 13.0, 0.3, 15.0)
	g.pop()


static func _toward(from: Vector3, to: Vector3, distance: float) -> Vector3:
	return ((to - from) * Vector3(1, 0, 1)).normalized() * distance


static func _angle(center: Vector3, point: Vector3) -> float:
	return atan2(point.z - center.z, point.x - center.x)


## Versunkene Turbine und Rohre rundum.
func _machines() -> void:
	g.push(Vector3(20, -2.6, -92), 0.5)
	for part: Array in [[-9.0, 3.4, 5.0], [-3.6, 4.0, 4.0], [0.8, 3.2, 6.0], [7.2, 3.8, 3.4]]:
		g.push(Vector3(part[0], 0, 0), 0.0, 0.0, -PI * 0.5)
		g.cylinder(Surface.STEEL, Vector3.ZERO, part[1], part[1], part[2], 22, true, DARK)
		g.push(Vector3(0, 0.02, 0), 0.0, 0.0, PI)
		g.cylinder(Surface.STEEL, Vector3.ZERO, part[1], part[1] - 0.3, 0.3, 22, false, DARK)
		g.pop()
		g.ring(Surface.STEEL, part[1] - 0.2, part[1] + 0.35, 0.0, 0.7, 0, TAU, 22, false, RUST)
		g.pop()
	for k in 4:
		var x := -7.0 + k * 4.4
		kit.light_strip(Vector3(x - 0.9, 1.6, 4.05), Vector3(x + 0.9, 1.6, 4.05), Vector3.BACK, TEAL, 22.0, 0.9, 15.0)
	g.pop()
	kit.pipe([Vector3(56, -10, -78), Vector3(48, -2, -80), Vector3(46, 5, -80), Vector3(44, 8, -82), Vector3(38, 9, -86), Vector3(20, 9, -76), Vector3(6, 9, -63)], 1.8, RUST)
	kit.pipe([Vector3(30, -10, -76), Vector3(30, 1, -76), Vector3(31.4, 3.6, -76), Vector3(34, 4.4, -74), Vector3(52, 4.4, -70)], 1.4, RUST)
	kit.pipe([Vector3(-58, 16, -84), Vector3(-30, 18, -72), Vector3(-6, 18, -66), Vector3(30, 20, -68), Vector3(58, 18, -96)], 1.5, RUST)
	kit.pipe([Vector3(-36, -10, -150), Vector3(-36, 0, -150), Vector3(-34, 2, -152), Vector3(-26, 2, -160), Vector3(-24, 0, -162), Vector3(-24, -10, -162)], 1.6, RUST)
	for k in 5:
		_drip(Vector3(-24 + k * 13.0, 17.2, -69), 20.0)


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	var skip := func(p: Vector3) -> bool: return p.z > -240.0 and absf(p.x - 4.0) < 7.0 and p.y < 14.0
	works.cavern(ARENA + Vector3.DOWN * 12.0, Vector2(55, 46), 56.0, 0.34, 4.5, skip, STONE, 75, 3.2)
	g.push(ARENA)
	depths.water(Rect2(-60, -52, 120, 104), -1.5, SEA)
	g.ring(Surface.PLATES, 0.0, 31.0, -1.2, 0.0, 0, TAU, 56, true)
	g.ring(Surface.STEEL, 30.8, 31.8, -2.2, 0.12, 0, TAU, 56, false, DARK)
	g.cylinder(Surface.CONCRETE, Vector3(0, -13, 0), 24.0, 28.0, 11.8, 30, true, DARK)
	g.box(Surface.PLATES, Vector3(0, -0.45, 38), Vector3(10, 0.86, 18), 0.0, true)
	for side: float in [-1.0, 1.0]:
		kit.railing([Vector3(side * 4.9, 0, 30.8), Vector3(side * 4.9, 0, 44)], YELLOW, true)
	# Brüstung aus Rohren und Leuchten, vorn offen
	for k in 40:
		var a := PI * 0.5 + 0.17 + (TAU - 0.34) * k / 40.0
		var b := PI * 0.5 + 0.17 + (TAU - 0.34) * (k + 1) / 40.0
		g.tube(Surface.STEEL, [LevelGeometry.polar(30.6, a, 0.95), LevelGeometry.polar(30.6, b, 0.95)], 0.24, 10, RUST)
		g.push(LevelGeometry.polar(30.6, (a + b) * 0.5), atan2(-cos((a + b) * 0.5), -sin((a + b) * 0.5)))
		g.box(Surface.STEEL, Vector3(0, 0.45, 0), Vector3(1.6, 0.9, 0.7), 0.1, false, DARK)
		if k % 3 == 0:
			kit.light_strip(Vector3(-0.6, 0.5, 0.37), Vector3(0.6, 0.5, 0.37), Vector3.BACK, AMBER, 9.0, 0.26, 12.0)
		g.add_box_solid(Vector3(0, 5.0, -0.2), Vector3(5.2, 10.0, 0.5))
		g.pop()
	for r: float in [9.0, 21.0]:
		kit.paint_ring(Vector3.ZERO, r, 0.45)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		g.push(LevelGeometry.polar(15.0, a), -a)
		works.grate(Vector3.ZERO, Vector2(6, 4))
		g.pop()
		kit.paint_line([LevelGeometry.polar(9.5, a + 0.5), LevelGeometry.polar(20.9, a + 0.5)], 0.3)
	# Ringgalerie über dem Becken
	works.ring_walk(Vector3(0, 17, 0), 26.0, 30.0, [] as Array[float])
	for k in 20:
		var a := TAU * (k + 0.5) / 20.0
		var spot := LevelGeometry.polar(25.9, a, 16.8)
		var side := LevelGeometry.polar(0.9, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, -LevelGeometry.polar(1.0, a), AMBER, 13.0, 0.3, 19.0)
		if k % 2 == 0:
			works.beam(LevelGeometry.polar(29.6, a, 16.6), LevelGeometry.polar(46.0, a, 14.0) * Vector3(1.1, 1, 0.95), 0.7)
	for k in 6:
		var a := PI * 0.5 + TAU * (k + 0.5) / 6.0
		var spot := LevelGeometry.polar(39.0, a)
		kit.pipe([spot + Vector3.DOWN * 8.0, spot + Vector3.UP * 9.0, spot * 1.04 + Vector3.UP * 12.0, spot * 1.2 + Vector3.UP * 14.0], 1.7, RUST)
		g.add_lamp(LevelGeometry.polar(36.0, a, 2.5), Color(0.12, 0.85, 0.78), 130.0, 24.0)
		g.add_lamp(LevelGeometry.polar(36.0, a, 9.0), AMBER, 60.0, 20.0)
	for a: float in [0.6, 2.5, 3.8]:
		kit.crate_stack(LevelGeometry.polar(25.0, a), -a + 0.3)
	for k in 10:
		_drip(LevelGeometry.polar(25.8, TAU * k / 10.0 + 0.2, 16.4), 16.4)
	for a: float in [-0.9, -PI * 0.5, -2.3]:
		var foot := LevelGeometry.polar(41.0, a, -1.5)
		var side := LevelGeometry.polar(5.0, a + PI * 0.5)
		depths.waterfall(foot + side, foot - side, 24.0, Color(0.30, 0.48, 0.48), 0.9)
	_moon(Vector3(6, 74, -26), 7.0)
	works.light_shaft(Vector3(2, 0, -6), 42.0, 30.0, Color(0.02, 0.045, 0.05), Color(0.17, 0.26, 0.29))
	g.add_lamp(Vector3(0, 32, 0), Color(0.66, 0.88, 1.0), 1100.0, 72.0)
	g.pop()

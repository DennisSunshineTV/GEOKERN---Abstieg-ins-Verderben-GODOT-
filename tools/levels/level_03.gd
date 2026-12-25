extends RefCounted
## Level 3 „Schwarzer Schacht“: der Förderschacht mit dem blauen Licht in der Tiefe.
##
## Weg: Förderhalle am Schachtrand, über Stege und Buchten an der Wand hinab, quer über
## den Abgrund, weiter hinab, Tunnel, Bossarena auf dem Schachtgrund.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const BLUE := Color(0.52, 0.76, 0.90)

const SHAFT := Vector3(0, 0, -82)
const RADIUS := 40.0
## Abstand der Stege von der Schachtmitte.
const PATH := 33.5
const EXIT := -36.0
const ARENA := Vector3(0, EXIT, -190)
const LANTERN := Color(1.0, 0.78, 0.52)
const DEEP_BLUE := Color(0.26, 0.47, 0.60)

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var works: LevelIndustry


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 3
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	works = LevelIndustry.new(g, kit)
	baker.cover_area = Rect2i(-60, -245, 120, 265)
	baker.lamp_scale = 2.6
	baker.min_sky = 0.24
	baker.damp = 0.6
	baker.ground_cover = Color(0.15, 0.15, 0.145, 0.35)
	baker.probes = [
		[Vector3(1, 8, -18), Vector3(44, 26, 52), 2.4],
		[Vector3(0, -14, -82), Vector3(92, 70, 88), -12.0],
		[Vector3(0, EXIT + 8, -190), Vector3(100, 30, 96), EXIT + 2.6],
	]
	baker.checkpoints = [
		[_station(140.0, -4.0), _station(185.0, -9.0)],
		[_station(230.0, -14.0), _station(50.0, -20.0)],
		[_station(50.0, -20.0), _station(5.0, -25.0)],
		[_station(-45.0, -31.0), _station(-90.0, EXIT)],
		[Vector3(0, EXIT + 0.05, -124), Vector3(0, EXIT, -150)],
	]
	_hall()
	_headframe()
	_shaft()
	_descent()
	_exit()
	_arena()


static func _station(degrees: float, y: float) -> Vector3:
	return SHAFT + LevelGeometry.polar(PATH, deg_to_rad(degrees), y + 0.05)


# --- Förderhalle (Bild 1) ----------------------------------------------------

func _hall() -> void:
	works.platform(Vector3(1, 0, -19), Vector2(36, 50), 1.4)
	var skip := func(p: Vector3) -> bool: return p.z < -34.0 and absf(p.x - 1.0) < 13.0 and p.y < 19.0
	works.cavern(Vector3(1, -1, -15), Vector2(20, 25), 27.0, 0.0, 3.0, skip, Color(0.76, 0.75, 0.73), 41)
	# Großer Rahmen am Übergang zum Schacht
	g.push(Vector3(1, 0, -38))
	works.frame(LevelIndustry.chamfer(25, 17, 5), 6.0, 0.5, 4.0, DARK, Surface.STEEL)
	works.frame(LevelIndustry.chamfer(27, 18, 5.4), 2.0, 1.4, 5.6, LIGHT, Surface.STEEL)
	for side: float in [-1.0, 1.0]:
		for y: float in [3.0, 8.0]:
			kit.light_strip(Vector3(side * 14.4, y, 1.42), Vector3(side * 14.4, y + 1.8, 1.42), Vector3.BACK, AMBER, 12.0, 0.4, 15.0, y > 5.0 and side > 0.0)
	kit.light_strip(Vector3(-4, 18.9, 1.42), Vector3(4, 18.9, 1.42), Vector3.BACK, AMBER, 14.0, 0.35, 18.0)
	g.pop()
	# Leitstand links mit schwerem Türrahmen
	g.push(Vector3(-15.4, 0, -10), PI * 0.5)
	var profile := LevelIndustry.chamfer(13, 7, 2.6)
	g.box(Surface.PLATES, Vector3(0, -0.4, -6), Vector3(13, 0.8, 12), 0.0, true)
	works.frame(profile, 1.6, 1.8, 2.6, DARK, Surface.STEEL)
	works.frame(LevelIndustry.chamfer(16.2, 8.6, 3.4), 1.0, 1.1, 2.4, LIGHT, Surface.STEEL)
	works.tunnel(profile, 12.0, 4.0, 0.35, DARK, AMBER, Surface.STEEL)
	g.box(Surface.STEEL, Vector3(0, 3.6, -12.2), Vector3(14, 7.4, 0.5), 0.05, true, DARK)
	for x: float in [-3.8, 0.0, 3.8]:
		kit.console(Vector3(x, 0, -10.8), 0.0, 3.0, TEAL)
	g.quad(Surface.GLOW, Vector3(-2.6, 2.7, -11.9), Vector3(2.6, 2.7, -11.9), Vector3(2.6, 5.2, -11.9), Vector3(-2.6, 5.2, -11.9), Color(0.05, 0.30, 0.34), 9.0)
	for k in 7:
		var y := 2.95 + k * 0.3
		g.quad(Surface.GLOW, Vector3(-2.3, y, -11.88), Vector3(-2.3 + g.random.randf_range(1.0, 4.4), y, -11.88), Vector3(-2.3 + 1.0, y + 0.07, -11.88), Vector3(-2.3, y + 0.07, -11.88), TEAL, 9.0)
	g.add_lamp(Vector3(0, 4, -10.8), TEAL, 30.0, 12.0, Vector3.BACK)
	for x: float in [-7.4, 7.4]:
		kit.light_strip(Vector3(x, 2.0, 1.82), Vector3(x, 4.2, 1.82), Vector3.BACK, AMBER, 13.0, 0.4, 15.0)
	g.pop()
	# Boden mit Rosten, Leuchten und Kisten
	for spot: Vector3 in [Vector3(-4, 0, -6), Vector3(-4, 0, -22), Vector3(4, 0, -14)]:
		works.grate(spot, Vector2(2.4, 9))
	for z: float in [-6.0, -14.0, -22.0, -30.0]:
		kit.light_strip(Vector3(-1.2, 0.03, z), Vector3(0.2, 0.03, z), Vector3.UP, AMBER, 5.0, 0.24, 7.0)
	kit.paint_line([Vector3(-10, 0, -2), Vector3(-10, 0, -36)], 0.2)
	kit.crate_stack(Vector3(-11, 0, 0), 0.3)
	kit.crate_stack(Vector3(-10.5, 0, -24), 1.3)
	kit.crate_stack(Vector3(15, 0, -8), 1.5)
	kit.crate_stack(Vector3(14, 0, -20), 1.7)
	kit.pipe([Vector3(17, 1, 2), Vector3(17, 6, 2), Vector3(17.5, 6, -34)], 0.5)
	kit.pipe([Vector3(-14, 12, 4), Vector3(-15, 12, -34)], 0.7)
	for x: float in [-6.0, 8.0]:
		kit.light_strip(Vector3(x - 1.5, 15.5, -14), Vector3(x + 1.5, 15.5, -14), Vector3.DOWN, LevelKit.WHITE, 150.0, 0.5, 34.0)
		works.beam(Vector3(x, 15.8, -14), Vector3(x, 25, -14), 0.2)


## Förderturm: Seilscheiben, Seile und die Plattform des stillgelegten Aufzugs.
func _headframe() -> void:
	for x: float in [3.0, 15.0]:
		works.trestle(Vector3(x, 30, -44), 30.0, Vector2(2.6, 2.6))
		g.box(Surface.STEEL, Vector3(x, 3.0, -42.4), Vector3(1.5, 6.0, 0.6), 0.1, true, DARK)
		kit.light_strip(Vector3(x, 2.4, -42.08), Vector3(x, 4.0, -42.08), Vector3.BACK, AMBER, 9.0, 0.45, 12.0)
		works.beam(Vector3(x, 0, -34), Vector3(x, 16, -43), 0.5)
	works.platform(Vector3(9, 0, -47), Vector2(12, 7), 0.8)
	works.grate(Vector3(6, 0, -39), Vector2(4.4, 6))
	works.grate(Vector3(11.6, 0, -39), Vector2(4.4, 6))
	# Winde und Tor
	for x: float in [5.6, 12.4]:
		g.box(Surface.STEEL, Vector3(x, 1.2, -43), Vector3(3.6, 2.4, 0.5), 0.08, true, DARK)
	for x: float in [7.7, 10.3]:
		g.box(Surface.STEEL, Vector3(x, 1.7, -43), Vector3(0.6, 3.4, 1.8), 0.1, true, DARK)
	for k in 5:
		g.push(Vector3(8.0 + k * 0.42, 2.7, -43), 0.0, 0.0, -PI * 0.5)
		g.cylinder(Surface.STEEL, Vector3.ZERO, 0.95, 0.95, 0.34, 18, false, DARK * 1.2)
		g.pop()
		g.tube(Surface.STEEL, [Vector3(8.15 + k * 0.42, 3.0, -43.6), Vector3(8.15 + k * 0.42, 46, -46)], 0.08, 6, Color(0.14, 0.14, 0.15))
	for x: float in [6.0, 7.0, 11.0, 12.0]:
		g.tube(Surface.STEEL, [Vector3(x, 46, -49), Vector3(x, -66, -49)], 0.09, 6, Color(0.14, 0.14, 0.15))
	kit.railing([Vector3(3.2, 0, -50.4), Vector3(14.8, 0, -50.4)], LevelKit.YELLOW, true)
	kit.railing([Vector3(-4.6, 0, -43.8), Vector3(1.6, 0, -43.8)], LevelKit.YELLOW, true)
	kit.railing([Vector3(16.6, 0, -43.8), Vector3(18.6, 0, -43.8)])


# --- Schacht (Bild 2) --------------------------------------------------------

func _shaft() -> void:
	var skip := func(p: Vector3) -> bool:
		if p.z > -55.0:
			return p.y > -2.5 and p.y < 17.0 and absf(p.x - 1.0) < 14.0
		if p.z < -110.0:
			return p.y > EXIT - 1.0 and p.y < EXIT + 8.0 and absf(p.x) < 6.0
		return false
	works.cavern(SHAFT + Vector3.DOWN * 72.0, Vector2(RADIUS + 2.0, RADIUS + 2.0), 128.0, 0.0, 3.4, skip, Color(0.68, 0.70, 0.73), 42, 3.4, 1.0)
	g.quad(Surface.ENERGY, SHAFT + Vector3(-50, -62, 50), SHAFT + Vector3(50, -62, 50), SHAFT + Vector3(50, -62, -50), SHAFT + Vector3(-50, -62, -50), DEEP_BLUE, 9.0)
	# Lichtadern in der Wand und Schleier davor
	for k in 9:
		var a := TAU * k / 9.0 + 0.32
		var foot := SHAFT + LevelGeometry.polar(RADIUS - 2.4, a, -62)
		var side := LevelGeometry.polar(1.0, a + PI * 0.5) * g.random.randf_range(0.25, 0.6)
		var height := g.random.randf_range(60, 100)
		for part in 5:
			var low := Vector3.UP * height * part / 5.0
			var high := Vector3.UP * (height * (part + 0.35 + g.random.randf() * 0.5) / 5.0)
			g.quad(Surface.GLOW, foot + side + low, foot - side + low, foot - side + high, foot + side + high, BLUE, 9.0)
			g.add_lamp(foot + (low + high) * 0.5 - LevelGeometry.polar(2.5, a), BLUE, 36.0, 25.0)
		works.light_shaft(foot - LevelGeometry.polar(3.0, a), height * 1.1, 17.0, Color(0.045, 0.085, 0.11), Color(0.010, 0.022, 0.030), 0.45)
	for k in 7:
		g.add_lamp(SHAFT + LevelGeometry.polar(18.0, TAU * k / 7.0, -54), DEEP_BLUE, 170.0, 40.0)
	works.light_shaft(SHAFT + Vector3(0, -62, 0), 95.0, 46.0, Color(0.035, 0.075, 0.10), Color.BLACK, 0.55)
	# Stützen an der Wand
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.5 or absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.3:
			continue
		var spot := SHAFT + LevelGeometry.polar(RADIUS - 1.2, a)
		g.push(spot, atan2(SHAFT.x - spot.x, SHAFT.z - spot.z))
		for x: float in [-1.0, 1.0]:
			g.box(Surface.STEEL, Vector3(x, -8, 0), Vector3(0.6, 108, 1.0), 0.0, true, DARK)
		for m in 26:
			g.box(Surface.STEEL, Vector3(0, -60 + m * 4.1, 0.1), Vector3(1.6, 0.3, 0.5), 0.0, false, DARK)
			if m % 4 == 1:
				kit.light_strip(Vector3(-1.0, -60 + m * 4.1, 0.52), Vector3(-1.0, -58.6 + m * 4.1, 0.52), Vector3.BACK, AMBER, 8.0, 0.25, 11.0)
		g.pop()
	# Weitere Buchten und Brücken, nur Kulisse
	for s: Array in [[20, 9], [165, 11], [212, 5], [330, 3], [350, -9], [30, -36], [100, -24], [160, -30], [205, -36], [70, 6], [310, -14]]:
		var spot := SHAFT + LevelGeometry.polar(RADIUS - 1.0, deg_to_rad(s[0]), s[1])
		works.ledge(spot, atan2(SHAFT.x - spot.x, SHAFT.z - spot.z), 8.0, 3.4)
	works.deck(SHAFT + LevelGeometry.polar(38, deg_to_rad(165), 11), SHAFT + LevelGeometry.polar(38, deg_to_rad(20), 9), 3.0)
	works.deck(SHAFT + LevelGeometry.polar(38, deg_to_rad(205), -36), SHAFT + LevelGeometry.polar(38, deg_to_rad(30), -36), 3.0)
	kit.pipe([Vector3(34, 30, -70), Vector3(35, -4, -66), Vector3(31, -8, -62), Vector3(31, -50, -60)], 0.9)


# --- Abstieg -----------------------------------------------------------------

func _descent() -> void:
	# Aus der Halle links auf den ersten Steg
	works.platform(Vector3(-8, 0, -46), Vector2(6.4, 5), 0.5)
	kit.railing([Vector3(-4.9, 0, -44), Vector3(-4.9, 0, -48.4), Vector3(-9, 0, -48.4)])
	var stops: Array[Vector2] = [Vector2(140, -4), Vector2(185, -9), Vector2(230, -14)]
	var from := Vector3(-11, 0, -47)
	for k in stops.size():
		from = _next_station(from, stops[k], 1.0, k == 1)
	# Brücke über den Abgrund: zwei Bruchstellen und eine Säule in der Mitte
	var a := SHAFT + LevelGeometry.polar(PATH - 3.6, deg_to_rad(230), -14)
	var b := SHAFT + LevelGeometry.polar(PATH - 3.6, deg_to_rad(50), -20)
	var along := (b - a).normalized()
	var length := a.distance_to(b)
	works.deck(a, a + along * 18.0, 4.0)
	_lanterns(a, a + along * 18.0, 4.0)
	_lanterns(a + along * 42.2, a + along * length, 4.0)
	works.deck(a + along * 20.2, a + along * 26.0, 4.0, LevelIndustry.LEFT)
	works.deck(a + along * 34.0, a + along * 40.0, 4.0, LevelIndustry.RIGHT)
	works.deck(a + along * 42.2, a + along * length, 4.0)
	var middle := a + along * 30.0
	g.cylinder(Surface.CONCRETE, Vector3(middle.x, -64, middle.z), 5.0, 2.0, middle.y + 63.4, 18, true, DARK)
	g.cylinder(Surface.PLATES, Vector3(middle.x, middle.y - 0.6, middle.z), 2.5, 4.05, 0.5, 20, true)
	for k in 6:
		var spot := LevelGeometry.polar(4.0, TAU * k / 6.0)
		kit.light_strip(Vector3(middle.x, middle.y - 0.3, middle.z) + spot * 0.98 + Vector3.UP * 0.0, Vector3(middle.x, middle.y - 1.4, middle.z) + spot * 0.72, spot.normalized(), AMBER, 5.0, 0.25, 8.0)
	from = _open_station(Vector2(50, -20), 1.0)
	stops = [Vector2(5, -25), Vector2(-45, -31), Vector2(-90, EXIT)]
	for k in stops.size():
		from = _next_station(from, stops[k], -1.0, k == 1)


## Baut Steg und Bucht. Gibt die Stelle zurück, an der der nächste Steg beginnt.
func _next_station(from: Vector3, stop: Vector2, turn: float, broken: bool) -> Vector3:
	var angle := deg_to_rad(stop.x)
	var tangent := LevelGeometry.polar(1.0, angle + PI * 0.5) * turn
	var middle := SHAFT + LevelGeometry.polar(PATH, angle, stop.y)
	var to := middle - tangent * 4.6
	var along := (to - from).normalized()
	var length := from.distance_to(to)
	var outside := LevelIndustry.LEFT | LevelIndustry.RIGHT
	if broken:
		var half := length * 0.5
		works.deck(from, from + along * (half - 1.1), 3.8, outside)
		works.deck(from + along * (half + 1.1), to, 3.8, outside)
		_lanterns(from, from + along * (half - 1.1), 3.8)
		_lanterns(from + along * (half + 1.1), to, 3.8)
	else:
		works.deck(from, to, 3.8, outside)
		_lanterns(from, to, 3.8)
	if stop.y != EXIT:
		return _open_station(stop, turn)
	return middle


## Stegleuchten außen am Geländer, abwechselnd links und rechts.
func _lanterns(from: Vector3, to: Vector3, width: float) -> void:
	var side := Vector3(to.x - from.x, 0, to.z - from.z).normalized().cross(Vector3.UP)
	var count := maxi(1, roundi(from.distance_to(to) / 8.0))
	for k in count:
		var outward := side if k % 2 == 0 else -side
		g.push(from.lerp(to, (k + 0.5) / count) + outward * (width * 0.5 + 0.14), atan2(-outward.x, -outward.z))
		g.box(Surface.RUST, Vector3(0, 1.3, 0), Vector3(0.09, 3.8, 0.09), 0.0, false, DARK)
		g.box(Surface.STEEL, Vector3(0, 3.16, 0.45), Vector3(0.07, 0.07, 0.95), 0.0, false, DARK)
		g.box(Surface.STEEL, Vector3(0, 3.10, 0.95), Vector3(0.24, 0.09, 0.56), 0.02, false, DARK)
		kit.light_strip(Vector3(0, 3.03, 0.73), Vector3(0, 3.03, 1.17), Vector3.DOWN, LANTERN, 4.0, 0.14, 6.0)
		g.add_lamp(Vector3(0, 2.8, 0.95), LANTERN, 20.0, 13.0)
		g.pop()


func _open_station(stop: Vector2, turn: float) -> Vector3:
	var angle := deg_to_rad(stop.x)
	var wall := SHAFT + LevelGeometry.polar(RADIUS - 0.6, angle, stop.y)
	works.ledge(wall, atan2(SHAFT.x - wall.x, SHAFT.z - wall.z), 11.0, 8.6, false)
	var tangent := LevelGeometry.polar(1.0, angle + PI * 0.5) * turn
	var rim := SHAFT + LevelGeometry.polar(RADIUS - 9.1, angle, stop.y)
	if is_equal_approx(stop.x, 230) or is_equal_approx(stop.x, 50):
		# Hier zweigt die Brücke über den Abgrund ab
		kit.railing([rim - tangent * 5.3, rim - tangent * 2.2], LevelKit.YELLOW)
		kit.railing([rim + tangent * 2.2, rim + tangent * 5.3], LevelKit.YELLOW)
	else:
		kit.railing([rim - tangent * 5.3, rim + tangent * 5.3], LevelKit.YELLOW, true)
	return SHAFT + LevelGeometry.polar(PATH, angle, stop.y) + tangent * 4.6


func _exit() -> void:
	var profile := LevelIndustry.chamfer(10, 7, 2.2)
	var start := SHAFT.z - RADIUS
	works.platform(Vector3(0, EXIT, start + 5.0), Vector2(12, 9.6), 0.8)
	kit.railing([Vector3(-5.8, EXIT, start + 1.5), Vector3(-5.8, EXIT, start + 9.6), Vector3(5.8, EXIT, start + 9.6)], LevelKit.YELLOW, true)
	g.box(Surface.PLATES, Vector3(0, EXIT - 0.5, start - 13), Vector3(12, 1.0, 28), 0.0, true)
	g.push(Vector3(0, EXIT, start))
	works.frame(profile, 3.0, 1.6, 4.0, DARK, Surface.STEEL)
	works.tunnel(profile, 26.0, 5.2, 0.45, DARK, AMBER, Surface.STEEL)
	kit.light_strip(Vector3(-2.4, 8.4, 1.65), Vector3(2.4, 8.4, 1.65), Vector3.BACK, LevelKit.RED, 14.0, 0.3, 16.0)
	g.pop()
	kit.crate_stack(Vector3(-3, EXIT, start - 10), 1.4, false)


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	var skip := func(p: Vector3) -> bool: return p.z > -165.0 and absf(p.x) < 6.0 and p.y > EXIT - 1.5 and p.y < EXIT + 8.0
	works.cavern(ARENA + Vector3.DOWN * 16.0, Vector2(49, 44), 84.0, 0.0, 4.0, skip, Color(0.68, 0.70, 0.73), 43, 3.2, 0.8)
	g.push(ARENA)
	g.quad(Surface.ENERGY, Vector3(-56, -13, 52), Vector3(56, -13, 52), Vector3(56, -13, -52), Vector3(-56, -13, -52), DEEP_BLUE, 9.0)
	g.push(Vector3(0, 0, 43), PI)
	works.frame(LevelIndustry.chamfer(10, 7, 2.2), 3.0, 1.0, 4.0, DARK, Surface.STEEL)
	g.pop()
	g.box(Surface.PLATES, Vector3(0, -0.32, 39), Vector3(10, 0.6, 14), 0.0, true)
	g.ring(Surface.PLATES, 0.0, 35.0, -1.0, 0.0, 0, TAU, 60, true)
	g.ring(Surface.STEEL, 34.8, 35.6, -1.8, 0.1, 0, TAU, 60, false, DARK)
	g.cylinder(Surface.CONCRETE, Vector3(0, -14, 0), 24.0, 30.0, 13.0, 30, true, DARK)
	for r: float in [10.0, 18.0, 27.0]:
		kit.paint_ring(Vector3.ZERO, r, 0.25)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var p := LevelGeometry.polar(22.5, a, 0.03)
		var t := LevelGeometry.polar(0.9, a + PI * 0.5)
		kit.light_strip(p - t, p + t, Vector3.UP, AMBER, 7.0, 0.3, 9.0, k == 5)
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		g.push(LevelGeometry.polar(14.0, a), -a)
		works.grate(Vector3.ZERO, Vector2(3, 5))
		g.pop()
	# Geländer rundum, vorn offen
	var points := PackedVector3Array()
	for k in 45:
		points.append(LevelGeometry.polar(34.4, PI * 0.5 + 0.17 + (TAU - 0.34) * k / 44.0))
	kit.railing(points, LevelKit.YELLOW)
	for k in 44:
		var a := PI * 0.5 + 0.17 + (TAU - 0.34) * (k + 0.5) / 44.0
		var spot := LevelGeometry.polar(34.6, a)
		g.push(spot, atan2(-spot.x, -spot.z))
		g.add_box_solid(Vector3(0, 5.0, 0), Vector3(5.0, 10.0, 0.4))
		g.pop()
	_bunker()
	for k in 8:
		var a := PI * 0.5 + TAU * (k + 0.5) / 8.0
		var foot := LevelGeometry.polar(41.5, a, -13)
		var side := LevelGeometry.polar(0.45, a + PI * 0.5)
		for part in 4:
			var low := Vector3.UP * (part * 14.0)
			var high := low + Vector3.UP * g.random.randf_range(5, 12)
			g.quad(Surface.GLOW, foot + side + low, foot - side + low, foot - side + high, foot + side + high, BLUE, 9.0)
			g.add_lamp(foot + (low + high) * 0.5 - LevelGeometry.polar(2.5, a), BLUE, 36.0, 26.0)
		works.light_shaft(foot - LevelGeometry.polar(2.0, a), 60.0, 18.0, Color(0.045, 0.085, 0.11), Color(0.010, 0.022, 0.030), 0.45)
		works.trestle(LevelGeometry.polar(38.0, a + 0.3, 38), 52.0, Vector2(3, 3))
	works.light_shaft(Vector3(0, 0, -4), 66.0, 28.0, Color(0.02, 0.03, 0.04), Color(0.12, 0.17, 0.21))
	g.add_lamp(Vector3(0, 32, 0), Color(0.72, 0.84, 0.95), 1000.0, 76.0)
	# Laufsteg im Bogen über der Arena
	for k in 9:
		var a := -PI * 0.5 - 1.3 + k * 0.29
		works.deck(LevelGeometry.polar(39.5, a, 17), LevelGeometry.polar(39.5, a + 0.29, 17), 3.0, LevelIndustry.LEFT | LevelIndustry.RIGHT, 1.2, k % 2 == 0)
	for a: float in [0.4, 2.6, 4.0, 5.4]:
		kit.crate_stack(LevelGeometry.polar(29.5, a), -a + 0.4)
	g.pop()


## Runder Bunker hinter der Arena, Nest des Schachtjägers.
func _bunker() -> void:
	g.push(Vector3(0, 0, -23))
	g.cylinder(Surface.STEEL, Vector3.ZERO, 10.6, 8.6, 7.0, 30, true, DARK)
	g.ring(Surface.STEEL, 7.6, 9.6, 6.8, 7.4, 0, TAU, 30, true, LIGHT)
	var points := PackedVector3Array()
	for k in 25:
		points.append(LevelGeometry.polar(9.3, TAU * k / 24.0, 7.4))
	kit.railing(points)
	for k in 14:
		var a := PI * 0.5 + TAU * (k + 0.5) / 14.0
		var spot := LevelGeometry.polar(1.0, a)
		g.push(Vector3.ZERO, atan2(spot.x, spot.z))
		g.hexahedron(Surface.STEEL, [Vector3(-0.5, 0, 12.0), Vector3(0.5, 0, 12.0), Vector3(0.5, 0, 9.5), Vector3(-0.5, 0, 9.5),
				Vector3(-0.4, 7.2, 9.4), Vector3(0.4, 7.2, 9.4), Vector3(0.4, 7.2, 8.0), Vector3(-0.4, 7.2, 8.0)], true, DARK * 1.2)
		if k % 2 == 0:
			kit.light_strip(Vector3(-0.2, 5.4, 9.98), Vector3(0.2, 5.4, 9.98), Vector3.BACK, AMBER, 8.0, 0.4, 11.0)
		g.pop()
	g.push(Vector3(0, 0, 10.4))
	works.frame(LevelIndustry.chamfer(2.6, 3.8, 0.7), 0.6, 0.6, 1.4, LIGHT, Surface.STEEL)
	g.quad(Surface.GLOW, Vector3(-1.2, 0, 0.05), Vector3(1.2, 0, 0.05), Vector3(1.2, 3.7, 0.05), Vector3(-1.2, 3.7, 0.05), Color(1.0, 0.55, 0.15), 4.0)
	g.add_lamp(Vector3(0, 1.8, 1.4), AMBER, 60.0, 16.0, Vector3.BACK)
	g.pop()
	g.pop()

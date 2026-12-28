extends RefCounted
## Level 2 „Tiefentor“: das Bergportal über der Schlucht.
##
## Weg (Richtung -Z): Verladeplatz an der Klippe, runder Tunnel, Bohrhalle mit Stegen über
## der Glut, Seitengang, Bossarena in der Grube.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const RED := LevelKit.RED

const PORTAL := Vector3(4, 0, -60)
const HALL := Vector3(0, -30, -196)
const WHEEL := Vector3(10, 9.5, -257)
const EXIT := Vector3(-20, 0, -254)
const ARENA := Vector3(-20, 0, -330)
const GLOW := Color(1.0, 0.42, 0.1)

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var works: LevelIndustry


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 2
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	works = LevelIndustry.new(g, kit)
	baker.cover_area = Rect2i(-80, -385, 140, 410)
	baker.lamp_scale = 2.4
	baker.min_sky = 0.16
	baker.damp = 0.45
	baker.ground_cover = Color(0.20, 0.185, 0.155, 0.40)
	baker.probes = [
		[Vector3(5, 9, -24), Vector3(46, 26, 84), 2.6],
		[Vector3(4, 6, -98), Vector3(26, 18, 72), 2.6],
		[Vector3(0, 4, -196), Vector3(100, 66, 134), 5.0],
		[Vector3(-20, 9, -326), Vector3(96, 30, 96), 2.6],
	]
	baker.checkpoints = [
		[Vector3(1, 0.05, -66), Vector3(1, 0, -100)],
		[Vector3(0, 0.05, -138), Vector3(-26, 0, -160)],
		[Vector3(-28, 2.9, -186), Vector3(0, 2.9, -186)],
		[Vector3(20, 3.45, -187), Vector3(20, 0, -220)],
		[Vector3(-20, 0.05, -262), Vector3(-20, 0, -300)],
	]
	_yard()
	_gorge()
	_portal()
	_tunnel()
	_hall()
	_walkways()
	_drill()
	_arena()


# --- Verladeplatz (Bild 1) ---------------------------------------------------

func _yard() -> void:
	g.box(Surface.PLATES, Vector3(6, -1.5, -23), Vector3(40, 3, 80), 0.1, true)
	g.box(Surface.CONCRETE, Vector3(-13.6, -2.2, -23), Vector3(1.6, 5.0, 80), 0.15, true, LIGHT)
	kit.railing([Vector3(-13.4, 0.3, 14), Vector3(-13.4, 0.3, -8), Vector3(-13.4, 0.3, -30), Vector3(-13.4, 0.3, -58)], LevelKit.YELLOW, true)
	for z: float in [2.0, -14.0, -30.0, -46.0]:
		works.beacon(Vector3(-12.4, 0, z))
	# Gleise mit Zügen auf der Bergseite
	works.track([Vector3(17, 0.03, 15), Vector3(17, 0.03, -18), Vector3(14.5, 0.03, -36), Vector3(10.5, 0.03, -52), Vector3(9.5, 0.03, -70), Vector3(9.5, 0.03, -146)])
	works.track([Vector3(22.5, 0.03, 15), Vector3(22.5, 0.03, -52)])
	for z: float in [8.0, 2.2, -3.6]:
		works.wagon(Vector3(22.5, 0.05, z), 0.0)
	works.wagon(Vector3(22.5, 0.05, -22), 0.0, true)
	works.wagon(Vector3(22.5, 0.05, -28), 0.0, true)
	for z: float in [10.0, -4.0, -16.0]:
		_marker_lamp(Vector3(14.2, 0, z))
	kit.paint_line([Vector3(12.8, 0, 14), Vector3(12.8, 0, -20), Vector3(9.8, 0, -40), Vector3(6.6, 0, -54), Vector3(6.2, 0, -66)], 0.35, LevelKit.HAZARD)
	for z: float in [6.0, -10.0, -26.0, -42.0]:
		works.grate(Vector3(-4, 0, z), Vector2(3, 6))
		works.grate(Vector3(4, 0, z - 6.0), Vector2(3, 6))
	kit.crate_stack(Vector3(-9.5, 0, 6), 1.3)
	kit.crate_stack(Vector3(-9.8, 0, 1), 1.7)
	kit.crate_stack(Vector3(-8.5, 0, -24), 0.4)
	kit.crate_stack(Vector3(3.5, 0, -34), -0.5)
	kit.crate(Vector3(2, 0, -14), 0.6, Vector3(2.0, 1.1, 1.3), true, LevelKit.YELLOW)
	kit.barrier(Vector3(-3, 0, -47), 0.2)
	kit.barrier(Vector3(0.6, 0, -47.6), -0.05)
	works.crane(Vector3(-9.5, 0, -6), 0.9, 17.0, 22.0, 7.0)
	for spot: Vector3 in [Vector3(-6, 0, -52), Vector3(16, 0, -8), Vector3(16, 0, -44)]:
		kit.bollard(spot, 2.6)
	# Rückwand mit geschlossenem Tor hinter dem Start
	g.push(Vector3(4, 0, 17), PI)
	works.frame(LevelIndustry.chamfer(14, 9, 2.5), 2.0, 1.6, 3.0)
	g.box(Surface.STEEL, Vector3(0, 4.5, 0), Vector3(14, 9, 0.8), 0.1, true, DARK)
	for x: float in [-4.5, -1.5, 1.5, 4.5]:
		g.box(Surface.STEEL, Vector3(x, 4.5, 0.5), Vector3(0.5, 8.6, 0.4), 0.06, false, LevelKit.YELLOW * 0.8)
	kit.light_strip(Vector3(-3, 9.9, 1.66), Vector3(3, 9.9, 1.66), Vector3.BACK, AMBER, 14.0, 0.3, 18.0)
	g.pop()


func _marker_lamp(position: Vector3) -> void:
	g.box(Surface.STEEL, position + Vector3(0, 0.15, 0), Vector3(0.7, 0.3, 0.5), 0.05, false, DARK)
	kit.light_strip(position + Vector3(-0.22, 0.31, 0), position + Vector3(0.22, 0.31, 0), Vector3.UP, RED, 7.0, 0.24, 7.0)


## Schlucht links: Gegenwand mit Wasserfällen und einer fernen Verladestation.
func _gorge() -> void:
	works.cliff([Vector3(-13, -44, -64), Vector3(-15, -44, -20), Vector3(-13, -44, 30)], 43.0, -1.0, 3.0, Callable(), Color(0.80, 0.78, 0.74), 11, 5.0)
	works.cliff([Vector3(-66, -44, 60), Vector3(-72, -44, 10), Vector3(-66, -44, -40), Vector3(-50, -44, -75)], 46.0, 9.0, 6.0, Callable(), Color(0.80, 0.78, 0.74), 12, 4.5)
	works.ground(Rect2(-130, -110, 58, 190), func(x: float, z: float) -> float: return 0.5 + sin(x * 0.2) * 1.5 + cos(z * 0.13) * 2.0 + maxf(-90.0 - x, 0.0) * 0.8, 7.0, Color(0.80, 0.78, 0.74))
	works.ground(Rect2(-80, -90, 70, 150), func(x: float, z: float) -> float: return -41.0 + sin(x * 0.3 + z * 0.17) * 2.5, 7.0, Color(0.6, 0.65, 0.7))
	for fall: Array in [[-61.5, 14.0, 7.0], [-63.0, -14.0, 11.0], [-58.0, -48.0, 6.0]]:
		for k in 2:
			works.curtain(Vector3(fall[0] + k * 0.8, -43, fall[1] + fall[2] * 0.5), Vector3(fall[0] + k * 0.8, -43, fall[1] - fall[2] * 0.5), 46.0, Color(0.55, 0.62, 0.7), Color(0.42, 0.48, 0.55), 0.0)
	for k in 5:
		var z := 30.0 - k * 24.0
		works.curtain(Vector3(-40, -42, z + 26), Vector3(-44, -42, z - 26), 26.0, Color(0.20, 0.23, 0.27), Color.BLACK, 0.55)
	# Station am anderen Rand
	g.box(Surface.CONCRETE, Vector3(-76, 1.5, -16), Vector3(20, 5, 40), 0.3, false, DARK)
	for s: Array in [[-82, -4, 5, 13], [-84, -16, 7, 9], [-80, -28, 5, 18]]:
		land.spire(Vector3(s[0], 3, s[1]), Vector3(s[2], s[3], s[2]), PI * 0.5)
	works.crane(Vector3(-71, 4, 0), 0.4, 13.0, 16.0, 5.0)
	for k in 8:
		kit.light_strip(Vector3(-65.95, 3.0, 2.0 - k * 4.6), Vector3(-65.95, 3.0, 0.4 - k * 4.6), Vector3.RIGHT, AMBER, 9.0, 0.35, 12.0)


# --- Portal ------------------------------------------------------------------

func _portal() -> void:
	var skip := func(p: Vector3) -> bool: return Vector2(p.x - PORTAL.x, p.y - 3.5).length() < 17.0
	works.cliff([Vector3(-62, -6, -72), Vector3(-34, -6, -66), Vector3(-10, -6, -63), Vector3(18, -6, -63), Vector3(46, -6, -60)], 62.0, 12.0, 4.0, skip, Color(0.80, 0.78, 0.74), 13, 3.0)
	works.cliff([Vector3(30, -2, -78), Vector3(27, -2, -58), Vector3(28, -2, -30), Vector3(27, -2, 8), Vector3(24, -2, 22)], 44.0, 10.0, 4.0, Callable(), Color(0.80, 0.78, 0.74), 14, 3.4)
	works.cliff([Vector3(30, -2, 18), Vector3(4, -2, 19), Vector3(-16, -2, 22)], 26.0, 8.0, 3.0, Callable(), Color(0.80, 0.78, 0.74), 15, 3.4)
	g.push(PORTAL)
	works.frame(LevelIndustry.arch(11.6, 3.5, 20), 1.8, 0.6, 3.4, DARK)
	works.frame(LevelIndustry.arch(13.4, 3.5, 20), 2.6, 2.2, 5.0, LIGHT)
	works.frame(LevelIndustry.arch(16.0, 3.5, 20), 1.4, 1.2, 4.0, DARK)
	for k in 9:
		var a := PI * (k + 0.5) / 9.0
		var out := Vector3(cos(a), sin(a), 0)
		g.push(Vector3(0, 3.5, 0) + out * 15.4, 0.0, 0.0, a - PI * 0.5)
		g.box(Surface.STEEL, Vector3(0, 0, 2.0), Vector3(1.5, 4.8, 1.5), 0.15, false, DARK if k % 2 == 0 else LevelKit.YELLOW * 0.8)
		if k % 2 == 0:
			kit.light_strip(Vector3(0, -1.6, 2.76), Vector3(0, 0.6, 2.76), Vector3.BACK, AMBER, 13.0, 0.34, 16.0, k == 6)
		g.pop()
	for k in 7:
		var a := PI * (k + 1.0) / 8.0
		var p := Vector3(cos(a) * 12.5, 3.5 + sin(a) * 12.5, 0.62)
		var along := Vector3(-sin(a), cos(a), 0) * 0.8
		kit.light_strip(p - along, p + along, Vector3.BACK, AMBER, 9.0, 0.22, 12.0)
	# Schräge Pfeiler und Türme neben dem Tor
	for side: float in [-1.0, 1.0]:
		var x := side * 19.0
		g.hexahedron(Surface.CONCRETE, [Vector3(x - 3.6, 0, 7), Vector3(x + 3.6, 0, 7), Vector3(x + 3.6, 0, -4), Vector3(x - 3.6, 0, -4),
				Vector3(x - 2.2, 14, 1.5), Vector3(x + 2.2, 14, 1.5), Vector3(x + 2.2, 14, -4), Vector3(x - 2.2, 14, -4)], true, LIGHT)
		g.box(Surface.CONCRETE, Vector3(x, 19, -2), Vector3(3.6, 11, 4.4), 0.2, false)
		g.box(Surface.STEEL, Vector3(x, 25, -2), Vector3(4.6, 1.2, 5.2), 0.1, false, DARK)
		kit.light_strip(Vector3(x, 16.0, 0.24), Vector3(x, 22.0, 0.24), Vector3.BACK, AMBER, 13.0, 0.5, 18.0)
	g.pop()
	# Bauten an der Felswand links
	for s: Array in [[-22, 2, 7, 20], [-31, 8, 8, 17], [-42, 6, 6, 24]]:
		g.push(Vector3(s[0], s[1], -61))
		g.box(Surface.CONCRETE, Vector3(0, s[3] * 0.5 - 12, 0), Vector3(s[2], s[3] + 24, 7), 0.2, true, DARK)
		g.box(Surface.STEEL, Vector3(0, s[3] * 0.6, 3.6), Vector3(s[2] + 2.5, 0.5, 3.4), 0.05, false, DARK)
		kit.railing([Vector3(-s[2] * 0.5 - 1, s[3] * 0.6 + 0.25, 5.2), Vector3(s[2] * 0.5 + 1, s[3] * 0.6 + 0.25, 5.2)])
		for k in 3:
			var x: float = (k - 1) * s[2] * 0.28
			kit.light_strip(Vector3(x, s[3] * 0.72, 3.52), Vector3(x, s[3] * 0.72 + 1.6, 3.52), Vector3.BACK, AMBER, 9.0, 0.6, 14.0)
		g.pop()


func _tunnel() -> void:
	g.box(Surface.PLATES, Vector3(4, -0.5, -97), Vector3(24, 1.0, 74), 0.0, true)
	g.push(PORTAL + Vector3(0, 0, -1))
	works.tunnel(LevelIndustry.arch(11.6, 3.5, 14), 70.0, 7.0, 0.8, Color.WHITE)
	g.pop()
	for k in 6:
		kit.light_strip(Vector3(3, 14.4, -70 - k * 11.0), Vector3(5, 14.4, -70 - k * 11.0), Vector3.DOWN, Color(0.75, 0.95, 1.0), 22.0, 0.35, 19.0, k == 3)
	kit.paint_line([Vector3(6.2, 0, -66), Vector3(6.2, 0, -132)], 0.35, LevelKit.HAZARD)
	works.wagon(Vector3(9.5, 0.05, -84), 0.0)
	works.wagon(Vector3(9.5, 0.05, -90), 0.0, true)
	# Entgleister Wagen, Kisten als Weg darüber
	works.wagon(Vector3(1.5, 0.05, -106), 1.15)
	kit.crate(Vector3(-1.4, 0, -103.4), 0.2, Vector3(2.2, 1.2, 1.6))
	kit.crate(Vector3(0.6, 0, -102.8), -0.1, Vector3(1.6, 0.7, 1.3), false)
	for z: float in [-75.0, -96.0, -118.0]:
		works.grate(Vector3(0, 0, z), Vector2(3, 7))
	kit.crate_stack(Vector3(-4, 0, -80), 1.4)
	kit.crate_stack(Vector3(-3.6, 0, -122), 1.8)
	kit.console(Vector3(-5.6, 0, -92), PI * 0.5, 3.0, LevelKit.TEAL)
	kit.floor_cable([Vector3(-5, 0, -93), Vector3(-2, 0, -98), Vector3(-3, 0, -110), Vector3(2, 0, -121), Vector3(1, 0, -131)], 0.07)


# --- Bohrhalle (Bild 2) ------------------------------------------------------

func _hall() -> void:
	var skip := func(p: Vector3) -> bool:
		if p.z > -150.0:
			return Vector2(p.x - PORTAL.x, p.y - 3.5).length() < 13.0
		if p.z < -240.0:
			return absf(p.x - EXIT.x) < 6.0 and p.y > -3.0 and p.y < 8.5
		return false
	works.cavern(HALL, Vector2(50, 67), 74.0, 0.14, 4.0, skip, Color(0.78, 0.75, 0.71), 21)
	g.push(Vector3(PORTAL.x, 0, -130))
	works.frame(LevelIndustry.arch(11.6, 3.5, 16), 3.5, 0.5, 4.0, LIGHT)
	g.pop()
	g.push(Vector3(PORTAL.x, 0, -134), PI)
	works.frame(LevelIndustry.arch(11.6, 3.5, 16), 4.5, 0.6, 3.0, DARK)
	g.pop()
	# Glut in der Tiefe
	g.quad(Surface.ENERGY, Vector3(-60, -27, -120), Vector3(60, -27, -120), Vector3(60, -27, -270), Vector3(-60, -27, -270), GLOW, 9.0)
	for spot: Array in [[-10, -160, 22], [14, -172, 26], [34, -190, 20], [-12, -204, 28], [26, -206, 24], [-40, -200, 18]]:
		works.light_shaft(Vector3(spot[0], -27, spot[1]), spot[2], 22.0, Color(0.42, 0.17, 0.05), Color.BLACK, 0.68)
	for k in 26:
		var x := -44.0 + (k % 7) * 14.0
		var z := -142.0 - (k / 7) * 26.0 + sin(k * 2.3) * 7.0
		g.add_lamp(Vector3(x, -22, z), GLOW, 190.0, 27.0)
	for k in 9:
		kit.boulder(Vector3(g.random.randf_range(-40, 40), -28, g.random.randf_range(-250, -145)), Vector3(g.random.randf_range(8, 16), g.random.randf_range(5, 10), g.random.randf_range(8, 14)), Color(0.6, 0.55, 0.55))
	# Tageslicht durch die Öffnung in der Decke
	works.light_shaft(Vector3(-6, -4, -196), 48.0, 26.0, Color(0.04, 0.05, 0.06), Color(0.20, 0.235, 0.27))
	g.add_lamp(Vector3(-6, 34, -196), Color(0.7, 0.84, 1.0), 1150.0, 90.0)
	g.add_lamp(Vector3(6, 24, -232), Color(1.0, 0.75, 0.5), 420.0, 46.0)
	g.add_lamp(Vector3(-24, 13, -164), Color(1.0, 0.72, 0.45), 160.0, 30.0)
	g.add_lamp(Vector3(12, 14, -146), Color(1.0, 0.72, 0.45), 160.0, 30.0)
	# Brücken in der Höhe
	works.deck(Vector3(-48, 15, -172), Vector3(46, 18, -184), 3.6)
	works.deck(Vector3(-46, 25, -214), Vector3(48, 23, -204), 3.6)
	works.trestle(Vector3(-13, 17, -176), 44.0, Vector2(4, 3))
	works.trestle(Vector3(36, 18, -182), 45.0, Vector2(4, 3))
	works.hanging_load(Vector3(8, 38, -170), 26.0)
	works.hanging_load(Vector3(-14, 40, -222), 30.0)
	kit.pipe([Vector3(-46, 12, -140), Vector3(-44, 12, -160), Vector3(-44, 20, -164), Vector3(-44, 20, -240)], 1.0)
	for spot: Vector3 in [Vector3(-34, -14, -204), Vector3(36, -12, -168), Vector3(6, -15, -178)]:
		works.platform(spot, Vector2(12, 8))
		works.trestle(spot + Vector3.DOWN * 0.8, 13.0, Vector2(6, 4))
		kit.railing([spot + Vector3(-6, 0, 4), spot + Vector3(6, 0, 4), spot + Vector3(6, 0, -4), spot + Vector3(-6, 0, -4), spot + Vector3(-6, 0, 4)], LevelKit.YELLOW, true)
		kit.crate_stack(spot + Vector3(-2, 0, 0), 0.4)


func _walkways() -> void:
	works.platform(Vector3(4, 0, -139.5), Vector2(31, 18), 1.0)
	works.trestle(Vector3(-8, -1, -144), 26.0, Vector2(3, 3))
	works.trestle(Vector3(16, -1, -144), 26.0, Vector2(3, 3))
	kit.railing([Vector3(-6, 0, -148.2), Vector3(19.2, 0, -148.2), Vector3(19.2, 0, -133)], LevelKit.YELLOW, true)
	kit.crate_stack(Vector3(12, 0, -145), 0.2)
	kit.crate_stack(Vector3(2, 0, -146), -0.3)
	# Bogen nach links zum Leitstand
	works.deck(Vector3(-9.5, 0, -143), Vector3(-26, 0, -158), 4.2, LevelIndustry.RIGHT)
	works.platform(Vector3(-31, 0, -168), Vector2(13, 21), 0.8)
	works.trestle(Vector3(-27, -0.8, -160), 26.0, Vector2(3, 3))
	works.trestle(Vector3(-27, -0.8, -176), 26.0, Vector2(3, 3))
	kit.railing([Vector3(-24.7, 0, -162), Vector3(-24.7, 0, -178)], LevelKit.YELLOW, true)
	works.ledge(Vector3(-38, 0, -168), PI * 0.5, 15.0, 2.0, false)
	kit.console(Vector3(-34.5, 0, -161), PI * 0.5, 3.0, LevelKit.TEAL)
	kit.console(Vector3(-34.5, 0, -175), PI * 0.5, 3.0, LevelKit.TEAL)
	kit.crate_stack(Vector3(-33, 0, -165), 1.4, false)
	# Treppe und gebrochene Brücke quer durch die Halle
	kit.stairs(Vector3(-28, 0, -178), 0.0, 3.6, 2.85, 0.34, Surface.PLATES)
	works.platform(Vector3(-28, 2.85, -186.1), Vector2(6.4, 6.0), 0.6)
	works.trestle(Vector3(-28, 2.25, -186), 29.0, Vector2(3, 3))
	kit.railing([Vector3(-31, 2.85, -183.4), Vector3(-31, 2.85, -188.9), Vector3(-25, 2.85, -188.9)])
	works.deck(Vector3(-24.8, 2.85, -186), Vector3(-14, 2.85, -186), 4.0)
	works.deck(Vector3(-11.7, 3.3, -186.4), Vector3(-4.2, 3.3, -186.4), 4.0, LevelIndustry.LEFT)
	works.trestle(Vector3(-8, 2.0, -186.4), 28.0, Vector2(2.4, 3))
	# Hängende Plattform am Kran
	works.platform(Vector3(0, 3.9, -186.2), Vector2(4.2, 4.2), 0.5)
	for x: float in [-1.9, 1.9]:
		for z: float in [-1.9, 1.9]:
			g.tube(Surface.STEEL, [Vector3(x, 3.9, -186.2 + z), Vector3(0, 9.5, -186.2)], 0.05, 5, Color(0.12, 0.12, 0.13))
	g.box(Surface.STEEL, Vector3(0, 9.9, -186.2), Vector3(1.1, 1.1, 1.1), 0.12, false, LevelKit.YELLOW)
	g.tube(Surface.STEEL, [Vector3(0, 10, -186.2), Vector3(0, 42, -186.2)], 0.09, 6, Color(0.12, 0.12, 0.13))
	works.deck(Vector3(4.3, 3.4, -186), Vector3(17, 3.4, -186), 4.0)
	works.trestle(Vector3(11, 2.0, -186), 28.0, Vector2(2.4, 3))
	works.platform(Vector3(20.2, 3.4, -187), Vector2(6.6, 8.0), 0.6)
	works.trestle(Vector3(20, 2.8, -187), 29.0, Vector2(3, 3))
	kit.railing([Vector3(17.2, 3.4, -183.2), Vector3(23.3, 3.4, -183.2), Vector3(23.3, 3.4, -190.8)])
	kit.crate(Vector3(22, 3.4, -185), 0.3)
	works.deck(Vector3(20, 3.4, -191), Vector3(20, 3.4, -197.5), 4.0)
	works.deck(Vector3(20, 3.4, -199.8), Vector3(20, 3.4, -208), 4.0)
	works.trestle(Vector3(20, 2.0, -203), 28.0, Vector2(2.4, 3))
	kit.stairs(Vector3(20, 0, -208.0 - 0.34 * 18), PI, 4.0, 3.4, 0.34, Surface.PLATES)


## Großer Vorplatz mit Bohrkopf hinter dem Zaun.
func _drill() -> void:
	works.platform(Vector3(3, 0, -234), Vector2(60, 41), 1.4)
	for x: float in [-22.0, -6.0, 10.0, 26.0]:
		works.trestle(Vector3(x, -1.4, -218), 25.6, Vector2(4, 4))
		works.trestle(Vector3(x, -1.4, -242), 25.6, Vector2(4, 4))
	kit.railing([Vector3(17.6, 0, -213.8), Vector3(-26.8, 0, -213.8), Vector3(-26.8, 0, -252)], LevelKit.YELLOW, true)
	kit.railing([Vector3(22.4, 0, -213.8), Vector3(32.8, 0, -213.8), Vector3(32.8, 0, -252)], LevelKit.YELLOW, true)
	g.push(Vector3(WHEEL.x, 0, WHEEL.z - 1.0))
	works.frame(LevelIndustry.arch(15.6, WHEEL.y, 24), 2.4, 2.0, 5.0, LIGHT)
	works.frame(LevelIndustry.arch(18.0, WHEEL.y, 24), 1.6, 1.0, 4.0, DARK)
	works.frame(LevelIndustry.arch(19.6, WHEEL.y, 24), 2.6, 2.6, 5.0, LIGHT)
	for k in 9:
		var a := PI * (k + 0.5) / 9.0
		var p := Vector3(cos(a) * 16.8, WHEEL.y + sin(a) * 16.8, 2.03)
		var along := Vector3(-sin(a), cos(a), 0) * 0.9
		kit.light_strip(p - along, p + along, Vector3.BACK, AMBER, 13.0, 0.35, 16.0, k == 5)
	g.pop()
	works.cutter_wheel(WHEEL, 14.6, 10)
	# Zaun
	for k in 7:
		var x := -8.0 + k * 6.0
		g.box(Surface.CONCRETE, Vector3(x, 2.4, -247), Vector3(1.3, 4.8, 1.5), 0.15, true, LIGHT)
		kit.light_strip(Vector3(x, 0.9, -246.22), Vector3(x, 2.3, -246.22), Vector3.BACK, AMBER, 7.0, 0.3, 9.0, k == 2)
		if k == 6:
			continue
		for turn: float in [0.0, PI]:
			g.push(Vector3(x + 3.0, 0, -247), turn)
			g.quad(Surface.GRATE, Vector3(-2.35, 0.5, 0.05), Vector3(2.35, 0.5, 0.05), Vector3(2.35, 3.9, 0.05), Vector3(-2.35, 3.9, 0.05), DARK)
			g.quad(Surface.PAINT, Vector3(-2.35, 0.1, 0.1), Vector3(2.35, 0.1, 0.1), Vector3(2.35, 0.5, 0.1), Vector3(-2.35, 0.5, 0.1), LevelKit.HAZARD)
			g.pop()
		for y: float in [0.3, 4.0]:
			g.box(Surface.STEEL, Vector3(x + 3.0, y, -247), Vector3(4.7, 0.3, 0.16), 0.03, false, LevelKit.YELLOW)
		g.add_box_solid(Vector3(x + 3.0, 2.1, -247), Vector3(4.7, 4.2, 0.3))
	kit.crate_stack(Vector3(6, 0, -238), 0.3)
	kit.crate_stack(Vector3(-4, 0, -226), -0.4)
	kit.crate_stack(Vector3(27, 0, -232), 1.2)
	kit.crate_stack(Vector3(-22, 0, -222), 0.9)
	kit.barrier(Vector3(12, 0, -226), 0.4)
	kit.barrier(Vector3(-12, 0, -236), -0.3)
	kit.paint_line([Vector3(20, 0, -216), Vector3(14, 0, -230), Vector3(-6, 0, -240), Vector3(-20, 0, -248), Vector3(-20, 0, -288)], 0.35, LevelKit.HAZARD)
	works.floodlight(Vector3(29, 0, -217), -2.4, 10.0)
	works.floodlight(Vector3(-24, 0, -217), 2.6, 10.0)
	# Seitengang zur Arena
	var profile := LevelIndustry.chamfer(10, 7.5, 2.2)
	g.box(Surface.PLATES, EXIT + Vector3(0, -0.5, -19), Vector3(12, 1.0, 39), 0.0, true)
	g.push(EXIT + Vector3(0, 0, -2))
	works.frame(profile, 3.0, 1.4, 4.0, LIGHT)
	works.tunnel(profile, 34.0, 5.6, 0.5)
	kit.light_strip(Vector3(-2.5, 9.0, 1.45), Vector3(2.5, 9.0, 1.45), Vector3.BACK, RED, 14.0, 0.3, 16.0)
	g.pop()


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	var skip := func(p: Vector3) -> bool: return p.z > -300.0 and absf(p.x - ARENA.x) < 6.0 and p.y < 8.5
	works.cavern(ARENA + Vector3.DOWN * 0.6, Vector2(48, 44), 42.0, 0.3, 4.0, skip, Color(0.76, 0.74, 0.70), 31)
	g.push(ARENA + Vector3(0, 0, 42.0), PI)
	works.frame(LevelIndustry.chamfer(10, 7.5, 2.2), 3.0, 1.5, 4.5, LIGHT)
	g.pop()
	g.push(ARENA)
	g.ring(Surface.PLATES, 0.0, 34.0, -0.6, 0.0, 0, TAU, 60, true)
	g.box(Surface.PLATES, Vector3(0, -0.32, 36), Vector3(12, 0.6, 12), 0.0, true)
	works.ground(Rect2(-54, -50, 108, 100), func(x: float, z: float) -> float:
		var r := Vector2(x, z).length()
		# Im Eingang bleibt das Gelände unter dem Boden, sonst ragt es in den Seitengang.
		var rise := smoothstep(6.0, 12.0, absf(x)) if z > 0.0 else 1.0
		return -0.75 + smoothstep(34.0, 50.0, r) * 3.0 * rise + sin(x * 0.7) * cos(z * 0.6) * 0.3 * smoothstep(33.0, 36.0, r), 3.0, Color(0.6, 0.6, 0.65))
	kit.paint_ring(Vector3.ZERO, 12.0, 0.4, 0, TAU, LevelKit.HAZARD)
	kit.paint_ring(Vector3.ZERO, 27.0, 0.3)
	for k in 4:
		var a := PI * 0.25 + k * PI * 0.5
		kit.paint_line([LevelGeometry.polar(13.0, a), LevelGeometry.polar(26.6, a)], 0.5, LevelKit.HAZARD)
	works.grate(Vector3(0, 0, 0), Vector2(8, 8))
	# Leitwände am Rand, vorn bleibt der Eingang frei
	for k in 22:
		var a := PI * 0.5 + TAU * (k + 0.5) / 22.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.25:
			continue
		var spot := LevelGeometry.polar(33.0, a)
		kit.barrier(spot, atan2(-spot.x, -spot.z), 8.6, 1.5)
		if k % 3 == 1:
			works.beacon(LevelGeometry.polar(31.6, a))
	# Unsichtbare Verlängerung: Niemand soll aus dem Bosskampf klettern.
	for k in 44:
		var a := PI * 0.5 + TAU * (k + 0.5) / 44.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.2:
			continue
		var spot := LevelGeometry.polar(33.6, a)
		g.push(spot, atan2(-spot.x, -spot.z))
		g.add_box_solid(Vector3(0, 5.0, 0), Vector3(5.0, 10.0, 0.4))
		g.pop()
	for k in 5:
		var a := PI * 0.5 + TAU * (k + 0.5) / 5.0
		var spot := LevelGeometry.polar(37.0, a)
		works.floodlight(spot, atan2(-spot.x, -spot.z), 12.0)
	works.deck(Vector3(-46, 17, -14), Vector3(46, 19, -26), 4.0)
	works.trestle(Vector3(-24, 17.4, -17), 18.0, Vector2(4, 3))
	works.trestle(Vector3(26, 18.2, -23), 19.0, Vector2(4, 3))
	works.deck(Vector3(-44, 12, 12), Vector3(-30, 13, -30), 3.2)
	works.deck(Vector3(44, 13, 14), Vector3(34, 12, -26), 3.2)
	# Abraum im Hintergrund
	for k in 12:
		kit.boulder(Vector3(10 + g.random.randf_range(0, 24), 0.5, -34 - g.random.randf_range(0, 7)), Vector3(g.random.randf_range(4, 8), g.random.randf_range(3, 7), g.random.randf_range(4, 7)), Color(0.55, 0.55, 0.6))
	for k in 4:
		var a := 0.5 + k * PI * 0.5
		if k % 2 == 0:
			kit.crate_stack(LevelGeometry.polar(22.0, a), a)
		else:
			kit.barrier(LevelGeometry.polar(20.0, a), -a + PI * 0.5, 4.0, 1.3)
	works.light_shaft(Vector3(4, 0, -6), 40.0, 26.0, Color(0.03, 0.035, 0.04), Color(0.18, 0.21, 0.24))
	g.add_lamp(Vector3(0, 30, 0), Color(0.65, 0.8, 1.0), 800.0, 66.0)
	g.pop()

extends RefCounted
## Level 4 „Unter der Welt“: der Tagebau in der Riesenhöhle.
##
## Weg (Richtung -Z): Ladeplatz mit Kippern, Bahntunnel, Laufsteg über der Grube, Brücke,
## Terrassen hinab zur Grubensohle, Gang, Bossarena.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const YELLOW := LevelKit.YELLOW

const PORTAL := Vector3(7, 0, -62)
const PIT := Vector3(0, -9, -186)
const EXIT := Vector3(0, -9, -254)
const ARENA := Vector3(0, -9, -334)
const STONE := Color(0.95, 0.88, 0.82)

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var works: LevelIndustry
var _noise := FastNoiseLite.new()


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 4
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	works = LevelIndustry.new(g, kit)
	_noise.seed = 4
	_noise.frequency = 0.09
	baker.cover_area = Rect2i(-70, -390, 140, 420)
	baker.lamp_scale = 3.6
	baker.min_sky = 0.45
	baker.damp = 0.8
	baker.lamp_purity = 0.75
	baker.dress = LevelDresser.mine()
	baker.ground_cover = Color(0.22, 0.195, 0.16, 0.45)
	baker.probes = [
		[Vector3(0, 10, -24), Vector3(82, 30, 90), 2.8],
		[Vector3(7, 4, -88), Vector3(22, 14, 54), 2.6],
		[Vector3(0, 8, -186), Vector3(120, 52, 154), 5.0],
		[Vector3(0, 2, -330), Vector3(104, 32, 100), -6.0],
	]
	baker.checkpoints = [
		[Vector3(4, 0.05, -68), Vector3(4, 0, -100)],
		[Vector3(4, 0.05, -115), Vector3(-26, 0, -126)],
		[Vector3(-30, 0.1, -157), Vector3(0, 0, -160)],
		[Vector3(34, 0.1, -160), Vector3(34, 0, -190)],
		[Vector3(0, -8.95, -232), Vector3(0, -9, -260)],
	]
	_yard()
	_conveyor()
	_portal()
	_pit()
	_walkway()
	_digger()
	_exit()
	_arena()


func _bumps(x: float, z: float) -> float:
	return _noise.get_noise_2d(x, z) + _noise.get_noise_2d(x * 3.1, z * 3.1) * 0.4


# --- Ladeplatz (Bild 1) ------------------------------------------------------

static func _rail_x(z: float) -> float:
	return 7.0 - 5.0 * exp(-pow((z + 20.0) / 22.0, 2.0))


func _yard() -> void:
	var skip := func(p: Vector3) -> bool: return p.z < -50.0 and absf(p.x - PORTAL.x) < 11.0 and p.y < 14.0
	works.cavern(Vector3(0, -1.2, -24), Vector2(37, 43), 38.0, 0.3, 5.0, skip, STONE, 51)
	works.ground(Rect2(-44, -72, 88, 96), func(x: float, z: float) -> float:
		var away := smoothstep(2.6, 8.0, absf(x - _rail_x(z)))
		return _bumps(x, z) * 0.45 * away + smoothstep(24.0, 38.0, absf(x)) * 3.0, 2.0, STONE * 0.85)
	var rails := PackedVector3Array()
	for k in 14:
		var z := 16.0 - k * 6.4
		rails.append(Vector3(_rail_x(z), 0.05, z))
	rails.append_array([Vector3(7, 0.05, -90), Vector3(7, 0.05, -120)])
	works.track(rails)
	# Plattenweg neben dem Gleis
	for k in 12:
		var z := 8.0 - k * 6.0
		var a := Vector3(_rail_x(z) + 3.4, 0.0, z)
		var b := Vector3(_rail_x(z - 5.7) + 3.4, 0.0, z - 5.7)
		g.push((a + b) * 0.5, LevelIndustry.yaw_to(a, b))
		g.box(Surface.PLATES, Vector3(0, -0.06, 0), Vector3(2.6, 0.3, 5.6), 0.03, true)
		works.grate(Vector3(0, 0.09, 0), Vector2(1.5, 4.4))
		g.pop()
	works.dump_truck(Vector3(-13, 0.1, -10), 0.75)
	works.dump_truck(Vector3(-15, 0.1, -36), 1.0)
	works.dump_truck(Vector3(24, 0.3, -24), -0.4)
	works.wagon(Vector3(7, 0.05, -76), 0.0, true, DARK)
	for spot: Array in [[-9, 6, 4.5], [-13, 1, 3.4], [-19, -20, 5.0], [17, 4, 4.0], [18, -9, 3.2], [-7, -48, 3.0], [-22, -46, 6.0], [27, -44, 6.0], [-24, 4, 6.0], [21, -58, 4.0]]:
		kit.boulder(Vector3(spot[0], 0, spot[1]), Vector3(spot[2], spot[2] * 0.75, spot[2] * 0.9), STONE)
	for k in 40:
		var x := g.random.randf_range(-24, 26)
		var z := g.random.randf_range(-56, 12)
		if absf(x - _rail_x(z) - 1.5) > 4.5:
			kit.boulder(Vector3(x, 0, z), Vector3.ONE * g.random.randf_range(0.4, 1.3), STONE, 1)
	kit.crate_stack(Vector3(15, 0, -40), 1.2)
	kit.crate_stack(Vector3(16, 0, -46), 1.8)
	kit.crate_stack(Vector3(13, 0, -2), 0.4)
	for spot: Array in [[13.4, -36.5], [14.3, -36.2], [13.8, -35.4]]:
		g.cylinder(Surface.STEEL, Vector3(spot[0], 0, spot[1]), 0.42, 0.42, 1.1, 14, true, YELLOW)
	kit.railing([Vector3(12, 0.1, -48), Vector3(12, 0.1, -58)], YELLOW, true)
	for spot: Vector3 in [Vector3(-3, 0, 2), Vector3(-6, 0, -26), Vector3(12, 0, -20), Vector3(-2, 0, -54)]:
		kit.bollard(spot, 2.4)
	works.floodlight(Vector3(-24, 0.5, -26), 1.2, 11.0)
	works.floodlight(Vector3(22, 0.5, 6), -2.6, 11.0)
	for k in 4:
		kit.pipe([Vector3(31 - k * 0.3, 7 + k * 1.7, 8), Vector3(29 - k * 0.4, 7.5 + k * 1.7, -30), Vector3(26 - k, 8 + k * 1.7, -58)], 0.7 - k * 0.12)
	# Licht von oben
	works.light_shaft(Vector3(-13, 0, -26), 36.0, 28.0, Color(0.035, 0.045, 0.055), Color(0.20, 0.25, 0.29))
	g.add_lamp(Vector3(-8, 29, -26), Color(0.62, 0.8, 1.0), 950.0, 72.0)
	# Verschütteter Zugang hinter dem Start
	kit.rubble(Vector3(5, 0, 15), 7.0, 30, 2.4)
	for k in 5:
		kit.boulder(Vector3(-2 + k * 4, 0, 17), Vector3(6, 6, 5), STONE)


## Förderband auf Stützen, beladen mit Erz.
func _conveyor() -> void:
	var a := Vector3(-33, 13, 2)
	var b := Vector3(-6, 9.5, -60)
	var length := a.distance_to(b)
	g.push(a, LevelIndustry.yaw_to(a, b), asin((b.y - a.y) / length))
	g.box(Surface.STEEL, Vector3(0, 0, -length * 0.5), Vector3(2.6, 0.3, length), 0.03, true, DARK)
	for side: float in [-1.0, 1.0]:
		var x := side * 1.5
		works.beam(Vector3(x, 0.5, 0), Vector3(x, 0.5, -length), 0.24, LevelIndustry.RUST)
		works.beam(Vector3(x, -1.6, 0), Vector3(x, -1.6, -length), 0.24, LevelIndustry.RUST)
		var fields := roundi(length / 2.8)
		for k in fields:
			var up := k % 2 == 0
			works.beam(Vector3(x, 0.5 if up else -1.6, -length * k / fields), Vector3(x, -1.6 if up else 0.5, -length * (k + 1) / fields), 0.16, LevelIndustry.RUST)
		for k in 6:
			var z := -length * (k + 0.5) / 6.0
			kit.light_strip(Vector3(x + side * 0.14, 0.1, z - 0.8), Vector3(x + side * 0.14, 0.1, z + 0.8), Vector3(side, 0, 0), AMBER, 14.0, 0.3, 17.0, k == 3)
	for k in 46:
		var size := g.random.randf_range(0.8, 1.7)
		g.rock(Vector3(g.random.randf_range(-0.7, 0.7), 0.4, -length * (k + 0.5) / 46.0), Vector3(size, size * 0.8, size), 60 + k % 9, false, Color(0.5, 0.5, 0.54))
	g.pop()
	for t: float in [0.18, 0.5, 0.84]:
		var top := a.lerp(b, t) + Vector3.DOWN * 1.6
		works.trestle(top, top.y, Vector2(4.4, 2.4), LevelIndustry.yaw_to(a, b), LevelIndustry.RUST)


func _portal() -> void:
	g.push(PORTAL)
	var profile := LevelIndustry.chamfer(14, 9.5, 3.2)
	works.frame(profile, 1.2, 1.0, 3.0, DARK)
	works.frame(LevelIndustry.chamfer(16.4, 10.7, 3.7), 2.4, 2.4, 5.0, LIGHT)
	works.frame(LevelIndustry.chamfer(21.2, 13.1, 4.7), 2.6, 1.2, 4.5, Color.WHITE)
	g.box(Surface.CONCRETE, Vector3(0, 17.0, -1.5), Vector3(19, 3.4, 4), 0.2, true)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(side * 14.6, 6, -1.0), Vector3(3.4, 12, 5), 0.2, true)
		for y: float in [3.0, 6.6]:
			kit.light_strip(Vector3(side * 9.4, y, 2.43), Vector3(side * 9.4, y + 1.5, 2.43), Vector3.BACK, AMBER, 13.0, 0.5, 16.0, side < 0.0 and y < 4.0)
		kit.light_strip(Vector3(side * 5.2 - 0.9, 12.0, 2.43), Vector3(side * 5.2 + 0.9, 12.0, 2.43), Vector3.BACK, AMBER, 15.0, 0.4, 18.0)
	kit.light_strip(Vector3(-2, 10.1, 1.05), Vector3(2, 10.1, 1.05), Vector3.BACK, AMBER, 13.0, 0.3, 15.0)
	g.box(Surface.ASPHALT, Vector3(0, -0.5, -25), Vector3(18, 1.0, 54), 0.0, true)
	works.tunnel(profile, 50.0, 6.2, 0.7)
	g.pop()
	kit.crate_stack(Vector3(2.2, 0, -84), 1.5)
	kit.crate_stack(Vector3(12, 0, -98), 1.7)
	kit.barrier(Vector3(4, 0, -94), 0.3)
	works.wagon(Vector3(7, 0.05, -104), 0.0, false, LevelIndustry.RUST)
	kit.paint_line([Vector3(3.6, 0, -62), Vector3(3.6, 0, -112)], 0.2)


# --- Grube (Bild 2) ----------------------------------------------------------

## Höhe der Grube: Sims am Eingang und links, Sohle in der Mitte, Terrassen rechts.
func _pit_height(x: float, z: float) -> float:
	var rough := _bumps(x, z)
	var sill := smoothstep(-129.0, -125.5, z + rough * 1.4)
	var left := smoothstep(-22.0, -25.0, x + rough * 1.6) * smoothstep(-170.0, -166.0, z + rough * 2.0)
	var far_left := smoothstep(-34.0, -37.0, x + rough * 2.0)
	var first := smoothstep(20.0, 22.6, x + rough * 1.6)
	var second := smoothstep(28.5, 31.0, x + rough * 1.6)
	var third := smoothstep(41.0, 44.5, x + rough * 1.6)
	var height := -9.0 + 4.5 * first + 4.5 * second + 6.0 * third
	height = maxf(height, -9.0 + 9.0 * maxf(sill, left))
	height = maxf(height, -9.0 + 5.0 * far_left)
	return height + rough * 0.35


func _pit() -> void:
	var skip := func(p: Vector3) -> bool:
		if p.z > -140.0:
			return absf(p.x - PORTAL.x) < 11.0 and p.y > -3.0 and p.y < 13.0
		if p.z < -236.0:
			return absf(p.x) < 6.5 and p.y < -0.5
		return false
	works.cavern(PIT + Vector3.DOWN * 1.5, Vector2(58, 75), 66.0, 0.2, 5.0, skip, STONE, 52, 3.4)
	works.ground(Rect2(-62, -262, 124, 152), _pit_height, 2.0, STONE * 0.9)
	g.push(Vector3(PORTAL.x, 0, -112), PI)
	works.frame(LevelIndustry.chamfer(14, 9.5, 3.2), 5.0, 1.5, 4.0, LIGHT)
	g.pop()
	works.light_shaft(Vector3(-8, -9, -190), 62.0, 40.0, Color(0.03, 0.04, 0.05), Color(0.17, 0.21, 0.25))
	works.light_shaft(Vector3(18, -9, -220), 60.0, 28.0, Color(0.02, 0.03, 0.035), Color(0.13, 0.165, 0.20))
	g.add_lamp(Vector3(-4, 40, -186), Color(0.62, 0.8, 1.0), 2000.0, 115.0)
	g.add_lamp(Vector3(20, 30, -226), Color(0.62, 0.8, 1.0), 950.0, 90.0)
	# Gleise und Züge auf der Sohle
	works.track([Vector3(-16, -8.9, -140), Vector3(-9, -8.9, -165), Vector3(-7, -8.9, -190), Vector3(-10, -8.9, -222), Vector3(-16, -8.9, -246)])
	works.track([Vector3(-20, -8.9, -140), Vector3(-13.5, -8.9, -165), Vector3(-11.5, -8.9, -190), Vector3(-15, -8.9, -222), Vector3(-22, -8.9, -246)])
	works.wagon(Vector3(-7.2, -8.9, -184), 0.02, true)
	works.wagon(Vector3(-7.0, -8.9, -190), 0.0, true)
	works.wagon(Vector3(-12.6, -8.9, -204), 0.08, true)
	for spot: Array in [[4, -178, 0.4], [10, -200, 1.2], [-20, -190, 0.9], [6, -222, 2.0]]:
		kit.crate_stack(Vector3(spot[0], -9, spot[1]), spot[2])
	for spot: Array in [[12, -210, 5], [16, -180, 4], [-22, -214, 6], [-18, -150, 5], [10, -150, 4.5], [18, -236, 6], [-26, -238, 7], [48, -150, 7], [50, -230, 8]]:
		kit.boulder(Vector3(spot[0], _pit_height(spot[0], spot[1]), spot[1]), Vector3(spot[2], spot[2] * 0.8, spot[2]), STONE)
	for k in 50:
		var x := g.random.randf_range(-20, 44)
		var z := g.random.randf_range(-246, -134)
		kit.boulder(Vector3(x, _pit_height(x, z), z), Vector3.ONE * g.random.randf_range(0.5, 1.6), STONE, 1)
	for k in 9:
		kit.bollard(Vector3(-2.5 if k % 2 == 0 else 4.5, -9, -172 - k * 8.6), 2.4)
	for spot: Array in [[24, -148], [24, -176], [25, -206], [34, -214], [35, -238], [46, -196]]:
		kit.bollard(Vector3(spot[0], _pit_height(spot[0], spot[1]), spot[1]), 2.4)
	for spot: Array in [[15, -190, 3.4], [25, -230, 3.0]]:
		g.push(Vector3(spot[0], _pit_height(spot[0], spot[1]) - 0.1, spot[1]), 0.4)
		kit.facade(Vector3(0, 0, 0), -PI * 0.5, 8, spot[2], 3, 1, 0.7)
		g.box(Surface.STEEL, Vector3(2.0, spot[2] + 0.1, 0), Vector3(5, 0.3, 9), 0.05, true, YELLOW)
		g.box(Surface.STEEL, Vector3(2.4, spot[2] * 0.5, 0), Vector3(3.2, spot[2], 8), 0.05, true, DARK)
		g.pop()
	works.floodlight(Vector3(4, -9, -147), PI, 13.0)
	works.floodlight(Vector3(16, -9, -244), 0.2, 13.0)
	works.floodlight(Vector3(40.5, 0, -174), -1.9, 10.0)
	# Aufzugsturm mit türkisem Schacht
	var tower := Vector3(-27, -9, -206)
	works.trestle(tower + Vector3.UP * 48, 48.0, Vector2(6, 6))
	for k in 4:
		g.push(tower, k * PI * 0.5)
		for m in 5:
			g.quad(Surface.GLOW, Vector3(-0.7, 4 + m * 9.0, 2.3), Vector3(0.7, 4 + m * 9.0, 2.3), Vector3(0.7, 10 + m * 9.0, 2.3), Vector3(-0.7, 10 + m * 9.0, 2.3), Color(0.10, 0.42, 0.44), 9.0)
		g.pop()
	for m in 4:
		var y := 6.0 + m * 11.0
		works.platform(tower + Vector3.UP * y, Vector2(11, 11), 0.5)
		g.add_lamp(tower + Vector3(5, y - 3.0, 0), LevelKit.TEAL, 40.0, 16.0)
		var rim: Array[Vector3] = [Vector3(-5.4, y, 5.4), Vector3(5.4, y, 5.4), Vector3(5.4, y, -5.4), Vector3(-5.4, y, -5.4), Vector3(-5.4, y, 5.4)]
		var rail := PackedVector3Array()
		for p in rim:
			rail.append(tower + p)
		kit.railing(rail, YELLOW, true)
	works.deck(tower + Vector3(5.5, 28, 0), Vector3(50, 16, -224), 3.2)
	works.deck(tower + Vector3(-5.5, 17, 0), Vector3(-56, 8, -196), 3.2)
	for k in 3:
		kit.cable(Vector3(-54, 34 + k, -150 - k * 4), Vector3(54, 30 + k, -170 - k * 10), 4.0, 0.08)


func _walkway() -> void:
	# Plattenweg vom Tunnel nach links über den Sims
	g.box(Surface.PLATES, Vector3(7, 0.0, -117), Vector3(18, 0.5, 14), 0.04, true)
	kit.railing([Vector3(-1.8, 0.25, -123.8), Vector3(15.8, 0.25, -123.8), Vector3(15.8, 0.25, -114)], YELLOW, true)
	works.deck(Vector3(-1.5, 0.3, -118.5), Vector3(-25, 0.3, -127), 4.2, LevelIndustry.LEFT, 0.0)
	works.deck(Vector3(-26.8, 0.3, -125.5), Vector3(-30, 0.3, -144), 4.2, LevelIndustry.LEFT, 0.0)
	works.deck(Vector3(-30, 0.3, -144), Vector3(-30, 0.3, -157.6), 4.2, LevelIndustry.RIGHT, 0.0)
	# Hier zweigt die Brücke ab, deshalb nur am Ende ein Geländer
	works.deck(Vector3(-30, 0.3, -157.6), Vector3(-30, 0.3, -163), 4.2, 0, 0.0)
	kit.railing([Vector3(-32, 0.3, -162.8), Vector3(-28, 0.3, -162.8)], YELLOW, true)
	kit.crate_stack(Vector3(12, 0.25, -120), 0.2)
	# Schutzdach am Fels
	for z: float in [-134.0, -140.0]:
		works.beam(Vector3(-34, 0, z), Vector3(-34, 6, z), 0.5)
		works.beam(Vector3(-24.6, 0, z), Vector3(-24.6, 6, z), 0.5)
		works.beam(Vector3(-35, 6, z), Vector3(-24, 6, z), 0.6, LevelIndustry.RUST)
		kit.light_strip(Vector3(-29.8, 5.68, z), Vector3(-28.2, 5.68, z), Vector3.DOWN, AMBER, 14.0, 0.3, 14.0)
	# Brücke über die Grube mit zwei Bruchstellen
	works.deck(Vector3(-27.9, 0.3, -160), Vector3(-10, 0.3, -160), 4.2)
	works.deck(Vector3(-7.7, 0.7, -160.4), Vector3(4, 0.7, -160.4), 4.2, LevelIndustry.LEFT)
	works.deck(Vector3(6.3, 0.3, -160), Vector3(31, 0.3, -160), 4.2)
	for x: float in [-14.0, -1.8, 14.0]:
		works.trestle(Vector3(x, -1.1, -160.2), 8.2, Vector2(3.4, 3.4))
	works.platform(Vector3(34.4, 0.3, -160), Vector2(7, 9), 0.6)
	kit.railing([Vector3(31, 0.3, -155.6), Vector3(37.8, 0.3, -155.6), Vector3(37.8, 0.3, -164.4)], YELLOW, true)
	works.deck(Vector3(34.4, 0.3, -164.5), Vector3(33.5, 0.3, -181), 4.0, LevelIndustry.LEFT, 0.0)
	kit.crate_stack(Vector3(36, 0.3, -157.5), 0.0, false)


## Schaufelradbagger auf den Terrassen.
func _digger() -> void:
	works.bucket_wheel(Vector3(20, 13, -205), -PI * 0.5, 7.5, 27.0)
	var base := Vector3(47, _pit_height(44, -205) - 0.6, -205)
	g.push(base)
	for z: float in [-5.0, 5.0]:
		g.box(Surface.STEEL, Vector3(0, 1.3, z), Vector3(13, 2.6, 3), 0.5, true, DARK)
		for k in 9:
			g.box(Surface.STEEL, Vector3(-5.8 + k * 1.45, 2.65, z), Vector3(0.9, 0.22, 3.3), 0.04, false, DARK * 0.8)
	g.box(Surface.STEEL, Vector3(0, 4.0, 0), Vector3(9, 2.6, 11), 0.2, true, YELLOW)
	g.box(Surface.STEEL, Vector3(0, 8.5, 0), Vector3(8, 6.4, 8), 0.25, true, YELLOW)
	g.box(Surface.GLASS, Vector3(-4.05, 9.5, 2), Vector3(0.2, 1.6, 3.4), 0.0, false, Color(0.7, 0.8, 0.85))
	works.beam(Vector3(0, 11, 0), Vector3(2, 23, 0), 0.7, YELLOW)
	for z: float in [-1.6, 1.6]:
		g.tube(Surface.STEEL, [Vector3(2, 23, 0), Vector3(-21, 12, z)], 0.09, 6, Color(0.12, 0.12, 0.13))
	kit.railing([Vector3(-4.4, 5.3, 5.4), Vector3(4.4, 5.3, 5.4)], YELLOW, true)
	for y: float in [6.4, 11.4]:
		kit.light_strip(Vector3(-4.03, y, -3), Vector3(-4.03, y, 0), Vector3.LEFT, AMBER, 15.0, 0.4, 18.0)
	g.pop()


func _exit() -> void:
	var profile := LevelIndustry.chamfer(11, 8, 2.4)
	g.box(Surface.ASPHALT, EXIT + Vector3(0, -0.5, -18), Vector3(13, 1.0, 44), 0.0, true)
	g.push(EXIT)
	works.frame(profile, 3.4, 2.0, 7.0, LIGHT)
	works.tunnel(profile, 38.0, 5.4, 0.6)
	for side: float in [-1.0, 1.0]:
		kit.light_strip(Vector3(side * 7.2, 3.0, 2.03), Vector3(side * 7.2, 4.6, 2.03), Vector3.BACK, AMBER, 13.0, 0.45, 16.0)
	kit.light_strip(Vector3(-2.6, 9.6, 2.03), Vector3(2.6, 9.6, 2.03), Vector3.BACK, LevelKit.RED, 14.0, 0.3, 16.0)
	g.pop()
	kit.rubble(EXIT + Vector3(-7, 0, 9), 3.4, 14, 1.4)
	kit.crate_stack(EXIT + Vector3(3, 0, -14), 1.5, false)


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	var skip := func(p: Vector3) -> bool: return p.z > -304.0 and absf(p.x) < 6.5 and p.y < -0.5
	works.cavern(ARENA + Vector3.DOWN * 1.5, Vector2(50, 45), 44.0, 0.24, 5.0, skip, STONE, 53)
	g.push(ARENA + Vector3(0, 0, 42.5), PI)
	works.frame(LevelIndustry.chamfer(11, 8, 2.4), 3.4, 1.5, 4.5, LIGHT)
	g.pop()
	g.push(ARENA)
	works.ground(Rect2(-56, -52, 112, 102), func(x: float, z: float) -> float:
		var r := Vector2(x, z).length()
		var outside := smoothstep(29.0, 34.0, r)
		var gate := smoothstep(8.0, 5.0, absf(x)) * smoothstep(20.0, 26.0, z)
		return lerpf(-0.7, maxf(_bumps(x, z) * 0.7 + smoothstep(36.0, 50.0, r) * 4.0, -0.3) * (1.0 - gate) - 0.06, outside), 2.4, STONE * 0.85)
	g.ring(Surface.PLATES, 0.0, 31.0, -0.6, 0.0, 0, TAU, 56, true)
	g.box(Surface.ASPHALT, Vector3(0, -0.52, 38), Vector3(11, 1.0, 16), 0.0, true)
	for r: float in [9.0, 20.0]:
		kit.paint_ring(Vector3.ZERO, r, 0.7, 0.0, PI * 0.8, LevelKit.HAZARD)
		kit.paint_ring(Vector3.ZERO, r, 0.35, PI, TAU)
	g.push(Vector3.ZERO, PI * 0.25)
	for spot: Vector3 in [Vector3(14, 0, 0), Vector3(-14, 0, 0), Vector3(0, 0, 14), Vector3(0, 0, -14)]:
		works.grate(spot, Vector2(5, 5))
	g.pop()
	# Geländer mit Laternen, vorn offen
	for k in 40:
		var a := PI * 0.5 + 0.2 + (TAU - 0.4) * k / 40.0
		var b := PI * 0.5 + 0.2 + (TAU - 0.4) * (k + 1) / 40.0
		if k % 13 != 6:
			kit.railing([LevelGeometry.polar(31.6, a, -0.05), LevelGeometry.polar(31.6, b, -0.05)])
		if k % 5 == 0:
			kit.bollard(LevelGeometry.polar(31.6, a), 2.6)
		var spot := LevelGeometry.polar(32.2, (a + b) * 0.5)
		g.push(spot, atan2(-spot.x, -spot.z))
		g.add_box_solid(Vector3(0, 5.0, 0), Vector3(5.4, 10.0, 0.4))
		g.pop()
	for k in 5:
		var a := PI * 0.5 + TAU * (k + 0.5) / 5.0
		var spot := LevelGeometry.polar(37.5, a)
		works.floodlight(spot, atan2(-spot.x, -spot.z), 11.0)
	for k in 26:
		var a := g.random.randf() * TAU
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.35:
			continue
		var size := g.random.randf_range(2.0, 7.0)
		kit.boulder(LevelGeometry.polar(g.random.randf_range(35.5, 44), a), Vector3(size, size * 0.8, size), STONE)
	for k in 14:
		var a := g.random.randf() * TAU
		var size := g.random.randf_range(0.5, 1.4)
		kit.boulder(LevelGeometry.polar(g.random.randf_range(23, 29), a), Vector3(size, size * 0.8, size), STONE, 1)
	# Laufstege an der Wand
	for k in 12:
		var a := PI * 0.5 + 0.5 + k * 0.45
		works.deck(LevelGeometry.polar(42.0, a, 13), LevelGeometry.polar(42.0, a + 0.45, 13), 3.0, LevelIndustry.LEFT | LevelIndustry.RIGHT, 1.2, k % 2 == 0)
		if k % 3 == 0:
			works.trestle(LevelGeometry.polar(42.0, a, 12), 13.0, Vector2(2.4, 2.4), -a)
	works.light_shaft(Vector3(-6, 0, -8), 42.0, 28.0, Color(0.03, 0.04, 0.05), Color(0.18, 0.22, 0.26))
	g.add_lamp(Vector3(0, 32, 0), Color(0.62, 0.8, 1.0), 950.0, 74.0)
	g.pop()

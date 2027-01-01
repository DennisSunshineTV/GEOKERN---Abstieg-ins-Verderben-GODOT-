extends RefCounted
## Level 1 „Nullpunkt“: die verlassene Forschungsanlage am Abend nach dem Regen.
##
## Weg (immer Richtung -Z): Vorplatz mit eingestürzter Brücke, Eingangshalle, Rotunde
## mit Hologramm, über die Galerie auf die zerbrochenen Stege im Hof, Tor, Bossarena.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER

const HALL := Vector3(0, 0, -146)
const HALL_RADIUS := 27.0
const GALLERY := 4.2
const ARENA := Vector3(0, 0, -322)
const ARENA_RADIUS := 34.0

var g: LevelGeometry
var kit: LevelKit
var land: LevelLandmarks
var ruins: LevelRuins
var nature: LevelNature


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 1
	kit = LevelKit.new(g)
	land = LevelLandmarks.new(g, kit)
	ruins = LevelRuins.new(g, kit)
	nature = kit.nature
	baker.wet = 0.84
	baker.damp = 0.12
	baker.min_sky = 0.10
	baker.lamp_scale = 1.5
	baker.ground_cover = Color(0.255, 0.24, 0.14, 0.55)
	baker.cover_area = Rect2i(-70, -390, 140, 420)
	baker.probes = [
		[Vector3(0, 9, -40), Vector3(62, 24, 116), 2.2],
		[Vector3(0, 3, -106), Vector3(16, 8, 30), 2.0],
		[Vector3(0, 7, -146), Vector3(58, 16, 58), 2.4],
		[Vector3(0, 9, -220), Vector3(48, 24, 96), 5.5],
		[Vector3(0, 9, -324), Vector3(92, 26, 92), 2.4],
	]
	baker.checkpoints = [
		[Vector3(0, 0.05, -95), Vector3(0, 0, -122)],
		[Vector3(0, GALLERY + 0.05, -171), Vector3(0, 0, -190)],
		[Vector3(0, 0.05, -268), Vector3(0, 0, -300)],
	]
	_ground()
	_forecourt()
	_lobby()
	_rotunda()
	_courtyard()
	_gate()
	_arena()
	_enclosure()
	_skyline()
	_wilderness()


func _ground() -> void:
	g.quad(Surface.SOIL, Vector3(-60, 0, 30), Vector3(60, 0, 30), Vector3(60, 0, -92), Vector3(-60, 0, -92))
	g.quad(Surface.SOIL, Vector3(-60, 0, -172), Vector3(60, 0, -172), Vector3(60, 0, -272), Vector3(-60, 0, -272))
	# Was von der Straße übrig ist, läuft als unregelmäßiges Band über den Platz.
	for k in 26:
		var z := 14.0 - k * 4.2
		var a := Vector2(_road_x(z), z)
		var b := Vector2(_road_x(z - 4.2), z - 4.2)
		var left := 7.2 + sin(k * 1.7) * 1.1
		var left_next := 7.2 + sin((k + 1) * 1.7) * 1.1
		var right := 7.6 + sin(k * 2.3 + 1.0) * 1.2
		var right_next := 7.6 + sin((k + 1) * 2.3 + 1.0) * 1.2
		g.quad(Surface.ASPHALT, Vector3(a.x - left, 0, a.y), Vector3(a.x + right, 0, a.y), Vector3(b.x + right_next, 0, maxf(b.y, -92.0)), Vector3(b.x - left_next, 0, maxf(b.y, -92.0)))
	g.quad(Surface.ASPHALT, Vector3(-7.5, 0, -172), Vector3(8.0, 0, -172), Vector3(7.0, 0, -272), Vector3(-7.0, 0, -272))
	for z: float in [-31.0, -222.0]:
		g.add_box_solid(Vector3(0, -0.5, z), Vector3(120, 1, 122 if z > -100.0 else 100))
	# Schutt und Fels verdecken den Rand der Anlage
	for k in 70:
		var side := -1.0 if k % 2 == 0 else 1.0
		var z := 22.0 - k * 4.3
		if z < -96.0 and z > -170.0 or z < -262.0:
			continue
		kit.boulder(Vector3(side * g.random.randf_range(37, 50), 0, z), Vector3(g.random.randf_range(5, 11), g.random.randf_range(3, 9), g.random.randf_range(5, 10)), Color(0.80, 0.77, 0.72))


# --- Vorplatz (Bild 1) -------------------------------------------------------

func _forecourt() -> void:
	# Eingestürzter Zugangstunnel hinter dem Startpunkt
	g.box(Surface.CONCRETE, Vector3(-9, 4, 15), Vector3(4, 8, 6), 0.15)
	g.box(Surface.CONCRETE, Vector3(9, 4, 15), Vector3(4, 8, 6), 0.15)
	g.box(Surface.CONCRETE, Vector3(0, 7.4, 15), Vector3(22, 2.2, 6.5), 0.15, true, LIGHT)
	g.box(Surface.CONCRETE, Vector3(0, 3.2, 17.2), Vector3(15, 6.6, 1), 0.0, true, Color(0.3, 0.3, 0.32))
	kit.rubble(Vector3(0, 0, 14.5), 6.0, 34, 2.6)
	g.push(Vector3(-2, 2.6, 13.6), 0.3, 0.7, 0.2)
	g.box(Surface.CONCRETE, Vector3.ZERO, Vector3(6, 0.6, 5), 0.08)
	g.pop()
	kit.light_strip(Vector3(-5.5, 6.25, 12.2), Vector3(-2.5, 6.25, 12.2), Vector3.DOWN, AMBER, 9.0, 0.14, 11.0, true)
	g.quad(Surface.PAINT, Vector3(-10.9, 0.9, 11.988), Vector3(-7.1, 0.9, 11.988), Vector3(-7.1, 2.2, 11.988), Vector3(-10.9, 2.2, 11.988), LevelKit.HAZARD)

	_street()
	_west_building()
	_skybridge()
	_main_building()

	# Ostseite: Leitwände, Kisten und Mauer zum Abgrund
	kit.barrier(Vector3(10.5, 0, -3), 0.5)
	kit.barrier(Vector3(13.2, 0, -5.2), 0.75)
	kit.crate_stack(Vector3(14.5, 0, -8.5), -0.3)
	kit.crate_stack(Vector3(20.5, 0, -30), 0.4)
	kit.crate_stack(Vector3(-9, 0, -70), 0.2)
	kit.barrier(Vector3(7, 0, -36), -0.4)
	kit.barrier(Vector3(3.4, 0, -35.2), -0.05)
	kit.barrier(Vector3(-7.5, 0, -54), 0.3)
	kit.barrier(Vector3(12, 0, -72), 1.2)
	kit.barrier(Vector3(16, 0, -70), 0.1)
	for k in 13:
		var z := 6.0 - k * 7.6
		g.box(Surface.CONCRETE, Vector3(30, 2.0, z - 3.6), Vector3(0.9, 4.0, 7.2), 0.08, true)
		g.box(Surface.CONCRETE, Vector3(30, 2.4, z), Vector3(1.5, 4.8, 1.0), 0.1, true, LIGHT)
		if k % 2 == 0:
			kit.light_strip(Vector3(29.5, 3.0, z - 4.6), Vector3(29.5, 3.0, z - 3.0), Vector3.LEFT, AMBER, 8.0, 0.14, 11.0, k == 4)
	for spot: Array in [[Vector3(-7.5, 0, 3), 3.0], [Vector3(-8.5, 0, -2.5), 2.6], [Vector3(-9.5, 0, 6), 3.2], [Vector3(24, 0, -14), 2.6], [Vector3(25, 0, -58), 3.4], [Vector3(-24, 0, -64), 3.0]]:
		kit.boulder(spot[0], Vector3(spot[1], spot[1] * 0.75, spot[1] * 0.9))
		kit.grass(spot[0] + Vector3(spot[1] * 0.55, 0, spot[1] * 0.35), 0.9, 34)
		kit.grass(spot[0] + Vector3(-spot[1] * 0.4, 0, spot[1] * 0.6), 0.7, 24)
	for k in 26:
		var x := g.random.randf_range(-9, 28)
		var z := g.random.randf_range(-86, 4)
		if absf(x - _road_x(z)) > 3.5:
			kit.rubble(Vector3(x, 0, z), g.random.randf_range(0.8, 2.2), 5, 0.35)
			kit.grass(Vector3(x + 0.8, 0, z + 0.6), 0.6, 14)


static func _road_x(z: float) -> float:
	return sin(z * 0.045) * 4.5 + 1.0


func _street() -> void:
	var left := PackedVector3Array()
	var right := PackedVector3Array()
	for k in 48:
		var z := 9.0 - k * 2.1
		var x := _road_x(z)
		left.append(Vector3(x - 0.17, 0, z))
		right.append(Vector3(x + 0.17, 0, z))
		if k % 2 == 0 and k < 46:
			var next := Vector3(_road_x(z - 4.0), 0, z - 4.0)
			var middle := (Vector3(x, 0, z) + next) * 0.5 + Vector3(4.2, 0, 0)
			g.push(middle, atan2(-(next.x - x), 4.0))
			if g.random.randf() < 0.8:
				g.box(Surface.CONCRETE, Vector3(0, 0.07, 0), Vector3(0.34, 0.16, 4.1), 0.03, true, LIGHT)
			g.pop()
	kit.paint_line(left)
	kit.paint_line(right)
	# Eingelassene Gitterroste mit Licht darunter
	for z: float in [-22.0, -48.0, -80.0]:
		_floor_grate(Vector3(_road_x(z) - 3.2, 0, z), Vector2(2, 3))


func _floor_grate(center: Vector3, size: Vector2) -> void:
	var h := size * 0.5
	var y := 0.02
	g.quad(Surface.GRATE, center + Vector3(-h.x, y, h.y), center + Vector3(h.x, y, h.y), center + Vector3(h.x, y, -h.y), center + Vector3(-h.x, y, -h.y))
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, center + Vector3(side * h.x, 0.02, 0), Vector3(0.12, 0.05, size.y + 0.12), 0.01, false, LevelKit.YELLOW)
		g.box(Surface.STEEL, center + Vector3(0, 0.02, side * h.y), Vector3(size.x, 0.05, 0.12), 0.01, false, LevelKit.YELLOW)


## Vorgelagertes Gebäude links mit Vordach, Ranken und Licht.
func _west_building() -> void:
	kit.facade(Vector3(-13, 0, -13), PI * 0.5, 24, 5.4, 5, 1, 0.2)
	g.box(Surface.CONCRETE, Vector3(-14.2, 6.0, -13), Vector3(8.5, 1.3, 26), 0.12, true, LIGHT)
	kit.facade(Vector3(-15.2, 6.6, -13), PI * 0.5, 24, 5.0, 6, 1, 0.0)
	g.box(Surface.CONCRETE, Vector3(-18, 11.9, -13), Vector3(9, 0.9, 27), 0.12, true)
	for z: float in [-1.6, -9.0, -17.0, -24.6]:
		kit.pier(Vector3(-10.6, 0, z), PI * 0.5, 5.4, Vector2(1.3, 1.1), Vector2(1.5, 1.9), z > -3.0)
	for z: float in [-5.2, -13.0, -20.8]:
		kit.light_strip(Vector3(-11.6, 5.33, z - 1.5), Vector3(-11.6, 5.33, z + 1.5), Vector3.DOWN, AMBER, 11.0, 0.16, 11.0, z == -13.0)
	kit.vines(Vector3(-9.95, 6.6, -1), Vector3(-9.95, 6.6, -8), Vector3.RIGHT, 3.6, 4.0)
	kit.vines(Vector3(-9.95, 6.6, -17), Vector3(-9.95, 6.6, -21), Vector3.RIGHT, 2.6, 4.0)
	kit.vines(Vector3(-13.5, 12.2, -8), Vector3(-13.5, 12.2, -22), Vector3.RIGHT, 3.0, 2.0)
	kit.rubble(Vector3(-9, 0, -29), 4.5, 22, 1.6)
	kit.pipe([Vector3(-13.9, 12.5, -2), Vector3(-13.9, 12.5, -24)], 0.22)
	# Zurückgesetzter Riegel bis zum Hauptgebäude
	kit.facade(Vector3(-26, 0, -56), PI * 0.5, 58, 13, 10, 3, 0.04, 0.9)
	g.box(Surface.CONCRETE, Vector3(-27.5, 13.5, -56), Vector3(5, 1.2, 60), 0.15, false, LIGHT)
	kit.vines(Vector3(-25, 13.2, -40), Vector3(-25, 13.2, -52), Vector3.RIGHT, 5.0, 2.0)
	kit.rubble(Vector3(-21, 0, -48), 5, 26, 1.8)


## Verglaste Brücke quer über den Platz, in der Mitte gebrochen.
func _skybridge() -> void:
	var start := Vector3(-27, 8.6, -46)
	var end := Vector3(37, 10.2, -60)
	var yaw := atan2(-(end.z - start.z), end.x - start.x)
	kit.pier(Vector3(-13, 0, -49.1), yaw, 8.2, Vector2(2.0, 1.8), Vector2(3.4, 4.0))
	kit.pier(Vector3(17, 0, -55.6), yaw, 9.0, Vector2(2.2, 1.8), Vector2(4.6, 4.0))
	kit.pier(Vector3(33, 0, -59.2), yaw, 9.4, Vector2(2.2, 1.8), Vector2(4.0, 4.0))
	g.push(start, yaw)
	_bridge_span(0.0, 27.0, 0.0, true)
	g.pop()
	g.push(start, yaw, 0.0)
	_bridge_span(37.0, 66.0, 1.4, false)
	# Abgerissenes Zwischenstück hängt schräg am Rest
	g.push(Vector3(27.0, -0.2, 0), 0.0, 0.0, -0.33)
	g.box(Surface.CONCRETE, Vector3(2.4, -0.4, 0), Vector3(4.8, 0.5, 4.2), 0.06, true)
	for side: float in [-1.0, 1.0]:
		g.tube(Surface.STEEL, [Vector3(0, 3.0, side * 2.0), Vector3(3.6, 2.9, side * 2.1), Vector3(5.6, 2.1, side * 2.3)], 0.09, 6, DARK)
		g.tube(Surface.STEEL, [Vector3(3.6, 2.9, side * 2.1), Vector3(4.4, -0.2, side * 2.0)], 0.07, 6, DARK)
	g.pop()
	for k in 9:
		var z := g.random.randf_range(-2.0, 2.0)
		if k < 5:
			kit.cable(Vector3(g.random.randf_range(25, 31), -0.6, z), Vector3(g.random.randf_range(37, 40), 0.4, z * 0.5), g.random.randf_range(1.2, 2.8), 0.045)
		else:
			var x := g.random.randf_range(36.5, 38.5)
			g.tube(Surface.STEEL, [Vector3(x, 0.6, z), Vector3(x - 0.3, -1.4, z), Vector3(x + 0.1, -g.random.randf_range(2.4, 4.4), z)], 0.04, 5, Color(0.12, 0.12, 0.13))
	g.pop()
	kit.rubble(Vector3(5.5, 0, -52.5), 5.2, 46, 2.0)
	kit.vines(Vector3(12, 9.6, -52.0), Vector3(20, 9.8, -53.8), Vector3(0.2, 0, 1), 4.2, 3.0)


func _bridge_span(from: float, to: float, rise: float, glazed: bool) -> void:
	var length := to - from
	var middle := (from + to) * 0.5
	g.box(Surface.CONCRETE, Vector3(middle, rise * 0.5, 0), Vector3(length, 1.0, 4.4), 0.1, true)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(middle, rise * 0.5 + 0.7, side * 2.2), Vector3(length, 0.8, 0.35), 0.06, false, LIGHT)
		if not glazed:
			continue
		var count := roundi(length / 2.6)
		for k in count + 1:
			var x := lerpf(from, to, float(k) / count)
			g.tube(Surface.STEEL, [Vector3(x, 1.0, side * 2.1), Vector3(x, 3.4, side * 1.9)], 0.09, 6, DARK)
			if k < count and g.random.randf() < 0.65:
				var next := x + length / count
				var a := Vector3(x + 0.1, 1.1, side * 2.08)
				var b := Vector3(next - 0.1, 1.1, side * 2.08)
				var c := Vector3(next - 0.1, 3.3, side * 1.92)
				var d := Vector3(x + 0.1, 3.3, side * 1.92)
				g.quad(Surface.GLASS, a, b, c, d, Color.WHITE, 9.0)
				g.quad(Surface.GLASS, b, a, d, c, Color.WHITE, 9.0)
	if glazed:
		g.box(Surface.CONCRETE, Vector3(middle - 1.5, 3.6, 0), Vector3(length - 3, 0.35, 4.6), 0.08, false, LIGHT)
		kit.light_strip(Vector3(from + 4, 3.38, 0), Vector3(from + 10, 3.38, 0), Vector3.DOWN, AMBER, 5.0, 0.12, 9.0, true)


func _main_building() -> void:
	var z := -92.0
	for side: float in [-1.0, 1.0]:
		kit.facade(Vector3(side * 21.5, 0, z), 0.0, 29, 6.0, 6, 1, 0.22, 0.9)
		kit.facade(Vector3(side * 21.5, 6.8, z - 1.6), 0.0, 29, 7.0, 7, 2, 0.05, 0.9)
		g.box(Surface.CONCRETE, Vector3(side * 21.5, 6.4, z + 0.6), Vector3(29, 0.9, 4.4), 0.12, true, LIGHT)
		kit.pier(Vector3(side * 8.4, 0, z + 1.4), 0.0 if side > 0.0 else PI, 6.0, Vector2(2.6, 2.6), Vector2(3.6, 4.0))
		for k in 3:
			var x := side * (11.5 + k * 8.5)
			kit.light_strip(Vector3(x - 1.4, 5.93, z + 1.6), Vector3(x + 1.4, 5.93, z + 1.6), Vector3.DOWN, AMBER, 10.0, 0.16, 11.0, k == 1)
	g.box(Surface.CONCRETE, Vector3(0, 7.0, z + 0.9), Vector3(20, 2.0, 5.2), 0.2, true, LIGHT)
	g.box(Surface.CONCRETE, Vector3(0, 10.9, z - 2.4), Vector3(14, 6.0, 1.2), 0.15, true)
	g.box(Surface.CONCRETE, Vector3(0, 14.3, z - 3), Vector3(74, 1.2, 5), 0.2, false, LIGHT)
	for x: float in [-3.4, 0.0, 3.4]:
		kit.light_strip(Vector3(x - 1.3, 5.95, z + 2.2), Vector3(x + 1.3, 5.95, z + 2.2), Vector3.DOWN, AMBER, 14.0, 0.2, 13.0)
	kit.light_strip(Vector3(-6.5, 7.1, z + 3.52), Vector3(6.5, 7.1, z + 3.52), Vector3.BACK, AMBER, 6.0, 0.16, 12.0)
	kit.vines(Vector3(-20, 6.7, z + 2.85), Vector3(-11, 6.7, z + 2.85), Vector3.BACK, 2.6, 3.0)


# --- Eingangshalle -----------------------------------------------------------

func _lobby() -> void:
	var near := -92.0
	var far := HALL.z + HALL_RADIUS - 0.6
	var length := near - far
	var middle := (near + far) * 0.5
	g.quad(Surface.PLATES, Vector3(-7, 0, near + 3), Vector3(7, 0, near + 3), Vector3(7, 0, far), Vector3(-7, 0, far))
	g.add_box_solid(Vector3(0, -0.5, middle), Vector3(16, 1, length + 8))
	g.box(Surface.CONCRETE, Vector3(0, 5.6, middle), Vector3(16, 0.8, length), 0.05, true, DARK)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(side * 7.5, 2.6, middle), Vector3(1.0, 5.4, length), 0.05, true)
		for k in 5:
			var z := near - 2.0 - k * (length - 3.0) / 4.0
			var p := PackedVector3Array()
			for x: float in [7.0 * side, 6.1 * side]:
				p.append(Vector3(x, 0, z))
			# Schräge Rippen gliedern den Gang
			var inner_low := minf(p[0].x, p[1].x)
			var outer_low := maxf(p[0].x, p[1].x)
			var shift := -0.9 * side
			g.hexahedron(Surface.CONCRETE, [Vector3(inner_low, 0, z + 0.45), Vector3(outer_low, 0, z + 0.45), Vector3(outer_low, 0, z - 0.45), Vector3(inner_low, 0, z - 0.45),
					Vector3(inner_low + minf(shift, 0), 5.2, z + 0.45), Vector3(outer_low + maxf(shift, 0), 5.2, z + 0.45), Vector3(outer_low + maxf(shift, 0), 5.2, z - 0.45), Vector3(inner_low + minf(shift, 0), 5.2, z - 0.45)], true, LIGHT)
			if k < 4:
				kit.light_strip(Vector3(side * 6.98, 2.7, z - 1.6), Vector3(side * 6.98, 2.7, z - 3.8), Vector3(-side, 0, 0), AMBER, 6.0, 0.14, 9.0, k == 2 and side > 0)
		kit.pipe([Vector3(side * 6.4, 4.9, near - 1), Vector3(side * 6.4, 4.9, far)], 0.2)
	for k in 4:
		var z := near - 5.0 - k * 6.4
		kit.light_strip(Vector3(-1.6, 5.18, z), Vector3(1.6, 5.18, z), Vector3.DOWN, LevelKit.WHITE, 7.0, 0.2, 9.0, k == 1)
	kit.crate_stack(Vector3(-4.6, 0, -99), 0.1)
	kit.crate(Vector3(5.0, 0, -104), 0.5)
	kit.console(Vector3(-5.6, 0, -110), PI * 0.5, 2.6)
	kit.crate(Vector3(4.8, 0, -113.6), -0.2, Vector3(1.9, 1.1, 1.2))
	kit.floor_cable([Vector3(-6, 0, -96), Vector3(-2, 0, -101), Vector3(-3, 0, -108), Vector3(1.5, 0, -115), Vector3(0.4, 0, -122)])
	kit.paint_line([Vector3(-2.2, 0, near + 2), Vector3(-2.2, 0, far)], 0.12)
	kit.paint_line([Vector3(2.2, 0, near + 2), Vector3(2.2, 0, far)], 0.12)
	_floor_grate(Vector3(0, 0, -106), Vector2(2, 6))


# --- Rotunde (Bild 2) --------------------------------------------------------

func _rotunda() -> void:
	g.push(HALL)
	var wall := HALL_RADIUS
	g.ring(Surface.PLATES, 0.0, wall + 1.0, -0.5, 0.0, 0, TAU, 48, true)
	# Außenwand mit Eingang vorn (+Z) und Ausgang hinten auf Galeriehöhe
	var door := 0.21
	for part: Array in [[PI * 0.5 + door, PI * 1.5 - 0.12], [PI * 1.5 + 0.12, PI * 2.5 - door]]:
		g.ring(Surface.CONCRETE, wall, wall + 1.2, 0.0, 6.4, part[0], part[1], 22, true)
	# Reicht bis unter den Galerieboden, sonst bleibt darüber ein Spalt zum Vorraum offen.
	g.ring(Surface.CONCRETE, wall, wall + 1.2, GALLERY - 0.4, 6.4, PI * 0.5 - door, PI * 0.5 + door, 4, true, LIGHT)
	g.ring(Surface.CONCRETE, wall, wall + 1.2, 0.0, GALLERY - 0.02, PI * 1.5 - 0.12, PI * 1.5 + 0.12, 3, true)
	g.ring(Surface.CONCRETE, wall, wall + 1.2, 11.2, 12.6, 0, TAU, 48, true)
	var columns := 16
	for k in columns:
		var a := TAU * (k + 0.5) / columns
		var spot := LevelGeometry.polar(wall + 0.5, a)
		var yaw := atan2(-spot.x, -spot.z)
		g.push(spot, yaw)
		g.box(Surface.CONCRETE, Vector3(0, 8.8, 0), Vector3(1.6, 4.8, 1.7), 0.1, true, LIGHT)
		g.pop()
		var next := TAU * (k + 1.0) / columns
		if absf(next - PI * 1.5) > 0.1:
			_tall_window(LevelGeometry.polar(wall + 0.4, next), next, 8.6, 4.8)
		# Säulen tragen Galerie und Dachkranz
		var column := LevelGeometry.polar(20.6, a)
		g.push(column, atan2(-column.x, -column.z))
		g.box(Surface.CONCRETE, Vector3(0, 6.0, 0), Vector3(1.3, 12.0, 1.5), 0.12, true)
		g.box(Surface.CONCRETE, Vector3(0, 0.3, 0), Vector3(1.8, 0.6, 2.0), 0.1, true, LIGHT)
		if k % 2 == 0:
			kit.light_strip(Vector3(0, 1.4, 0.76), Vector3(0, 3.0, 0.76), Vector3.BACK, AMBER, 8.0, 0.12, 10.0, k == 6)
		g.pop()
		kit.light_strip(LevelGeometry.polar(23.4, next - 0.07, GALLERY - 0.42), LevelGeometry.polar(23.4, next + 0.07, GALLERY - 0.42), Vector3.DOWN, AMBER, 9.0, 0.16, 9.0, k == 11)

	# Galerie mit einer Lücke für die Treppe
	var gap := 0.115
	var stair := PI * 0.14
	g.ring(Surface.PLATES, 21.2, wall + 0.1, GALLERY - 0.4, GALLERY, 0, TAU, 48, true)
	g.ring(Surface.CONCRETE, 20.5, 21.25, GALLERY - 0.9, GALLERY + 0.02, 0, TAU, 48, true, LIGHT)
	var points := PackedVector3Array()
	var posts := roundi((TAU - gap * 2.0) * 20.0 / 3.2)
	for k in posts + 1:
		points.append(LevelGeometry.polar(20.75, lerpf(stair + gap, stair + TAU - gap, float(k) / posts), GALLERY))
	kit.railing(points, DARK, false)
	var run := 0.34
	var foot := LevelGeometry.polar(20.5 - roundi(GALLERY / 0.19) * run, stair)
	kit.stairs(foot, atan2(-foot.x, -foot.z), 3.6, GALLERY, run)

	# Dachkranz mit offener Mitte, darüber die zerbrochene Kuppel
	g.ring(Surface.CONCRETE, 18.4, wall + 1.2, 12.4, 13.4, 0, TAU, 48, true, DARK)
	g.ring(Surface.CONCRETE, 17.6, 18.8, 12.0, 14.2, 0, TAU, 48, true, LIGHT)
	for k in 8:
		var a := TAU * (k + 0.25) / 8.0
		kit.light_strip(LevelGeometry.polar(23.0, a - 0.06, 12.38), LevelGeometry.polar(23.0, a + 0.06, 12.38), Vector3.DOWN, AMBER, 14.0, 0.2, 14.0)
	land.dome(Vector3(0, 14.0, 0), 18.2, 9.5, 22, 5, 0.6)
	for k in 5:
		var a := 0.7 + k * 1.31
		kit.vines(LevelGeometry.polar(17.5, a, 12.6), LevelGeometry.polar(17.5, a + 0.12, 12.6), -LevelGeometry.polar(1, a), 4.0, 5.0)

	_hologram_table()
	kit.paint_ring(Vector3.ZERO, 8.6, 0.22)
	kit.paint_ring(Vector3.ZERO, 13.6, 0.22, 0.3, 2.6)
	kit.paint_ring(Vector3.ZERO, 13.6, 0.22, 3.5, 5.6)

	# Arbeitsplätze, Kisten und Trümmer
	# Freie Plätze zwischen Eingang, Treppen und dem abgestürzten Kuppelteil. Weiter außen
	# würden die Pulte in den Säulen stecken.
	for a: float in [1.92, 2.12, 1.2, 3.5, 4.1, 5.3, 5.9]:
		var spot := LevelGeometry.polar(18.2, a)
		kit.console(spot, atan2(-spot.x, -spot.z), 3.0, AMBER, a != 4.1)
	kit.crate_stack(Vector3(8.7, 0, 12.4), 0.7)
	kit.crate_stack(Vector3(-14.5, 0, -6.5), 2.2)
	kit.crate(Vector3(-6, 0, 12.4), 0.3)
	kit.crate(Vector3(5.5, 0, -13.2), -0.5, Vector3(2.0, 1.2, 1.3))
	kit.rubble(Vector3(9.5, 0, -9.0), 4.0, 26, 1.3)
	kit.rubble(Vector3(-9.5, 0, -4.5), 2.6, 14, 0.8)
	kit.floor_cable([Vector3(-4, 0, 23), Vector3(-7, 0, 15), Vector3(-10, 0, 9), Vector3(-6, 0, 5)])
	kit.floor_cable([Vector3(3, 0, 20), Vector3(6, 0, 12), Vector3(12, 0, 10), Vector3(9, 0, 3), Vector3(5, 0, 1)], 0.07)
	kit.floor_cable([Vector3(-5, 0, -2), Vector3(-9, 0, -9), Vector3(-3, 0, -16), Vector3(-6, 0, -20)])
	for k in 30:
		_paper(LevelGeometry.polar(g.random.randf_range(9, 19), g.random.randf() * TAU))
	g.pop()


func _tall_window(position: Vector3, angle: float, bottom_center: float, height: float) -> void:
	g.push(position, atan2(-cos(angle), -sin(angle)))
	for side: float in [-1.0, 1.0]:
		g.push(Vector3.ZERO, 0.0 if side > 0.0 else PI)
		for k in 6:
			var a := -3.9 + k * 1.3
			if g.random.randf() < 0.62:
				g.quad(Surface.GLASS, Vector3(a, bottom_center - height * 0.5, 0.0), Vector3(a + 1.25, bottom_center - height * 0.5, 0.0),
						Vector3(a + 1.25, bottom_center + height * g.random.randf_range(-0.2, 0.5), 0.0), Vector3(a, bottom_center + height * g.random.randf_range(-0.2, 0.5), 0.0), Color(1.0, 1.0, 1.0), 9.0)
		g.pop()
	for k in 7:
		g.box(Surface.STEEL, Vector3(-3.9 + k * 1.3, bottom_center, 0), Vector3(0.09, height, 0.12), 0.0, false, DARK)
	g.box(Surface.STEEL, Vector3(0, bottom_center + 0.4, 0), Vector3(8.0, 0.1, 0.12), 0.0, false, DARK)
	g.add_box_solid(Vector3(0, bottom_center, 0), Vector3(8.0, height, 0.2))
	g.pop()


func _hologram_table() -> void:
	g.cylinder(Surface.CONCRETE, Vector3.ZERO, 6.4, 6.2, 0.22, 32, true, LIGHT)
	g.ring(Surface.STEEL, 3.2, 4.7, 0.2, 1.25, 0, TAU, 24, true, DARK)
	g.ring(Surface.STEEL, 3.0, 5.1, 1.2, 1.36, 0, TAU, 24, true, DARK * 1.4)
	g.cylinder(Surface.GLASS, Vector3(0, 0.2, 0), 3.1, 3.1, 0.9, 24, true, Color(0.5, 0.7, 0.8))
	for k in 12:
		var a := TAU * k / 12.0
		var spot := LevelGeometry.polar(4.72, a)
		g.push(spot, atan2(spot.x, spot.z))
		g.box(Surface.STEEL, Vector3(0, 0.66, 0.03), Vector3(0.3, 1.0, 0.2), 0.04, false, DARK * 1.3)
		kit.light_strip(Vector3(0.45, 0.82, 0.02), Vector3(1.6, 0.82, 0.02), Vector3.BACK, AMBER, 5.0, 0.12, 7.0)
		if k % 2 == 0:
			g.push(Vector3(0, 1.36, -0.75), PI if k % 4 == 0 else 0.0, 0.0)
			g.box(Surface.STEEL, Vector3(0, 0.32, 0), Vector3(1.1, 0.62, 0.08), 0.02, false, DARK)
			g.screen(Vector3(-0.48, 0.07, 0.054), Vector3(0.48, 0.07, 0.054), Vector3(0.48, 0.57, 0.054), Vector3(-0.48, 0.57, 0.054), AMBER)
			# Die Rückseite ist ein zweiter, ausgefallener Schirm.
			g.screen(Vector3(0.48, 0.07, -0.054), Vector3(-0.48, 0.07, -0.054), Vector3(-0.48, 0.57, -0.054), Vector3(0.48, 0.57, -0.054), AMBER, false)
			g.pop()
		g.pop()
	g.add_lamp(Vector3(0, 3.6, 0), AMBER, 40.0, 17.0)


func _paper(position: Vector3) -> void:
	g.push(position + Vector3.UP * 0.015, g.random.randf() * TAU)
	g.quad(Surface.PAINT, Vector3(-0.15, 0, 0.21), Vector3(0.15, 0, 0.21), Vector3(0.15, 0, -0.21), Vector3(-0.15, 0, -0.21), Color(0.75, 0.74, 0.7, 1.0))
	g.pop()


# --- Hof mit zerbrochenen Stegen ---------------------------------------------

func _courtyard() -> void:
	var start := HALL.z - HALL_RADIUS
	# Seitenmauern
	for side: float in [-1.0, 1.0]:
		for k in 11:
			var z := start - 5.0 - k * 8.0
			g.box(Surface.CONCRETE, Vector3(side * 24, 5, z - 4), Vector3(1.6, 10, 8), 0.08, true)
			kit.pier(Vector3(side * 23.0, 0, z), PI * 0.5 * side, 10.6, Vector2(1.6, 1.6), Vector2(1.6, 2.4), false, LIGHT)
			if k % 2 == 1:
				kit.light_strip(Vector3(side * 23.18, 5.6, z - 5.2), Vector3(side * 23.18, 5.6, z - 2.8), Vector3(-side, 0, 0), AMBER, 11.0, 0.16, 13.0, k == 5)
			elif k % 4 == 0:
				kit.vines(Vector3(side * 23.1, 10, z - 1.5), Vector3(side * 23.1, 10, z - 6.5), Vector3(-side, 0, 0), 5.5, 2.5)
		kit.facade(Vector3(side * 13.5, 0, start - 1.5), PI, 20, 11, 4, 2, 0.3, 0.8)

	# Der Steg führt auf Galeriehöhe hinaus und ist mehrfach gebrochen. Lücken bis
	# 2,6 m und Stufen bis 1 m sind mit dem normalen Sprung gut zu schaffen.
	_catwalk(Vector3(0, GALLERY, start + 1.2), 11.0, 4.0, true)
	var y := GALLERY
	var z := start - 9.8
	var slabs: Array[Array] = [
		[0.6, 5.0, 0.0, 0.05], [-1.8, 5.0, 0.6, -0.12], [-4.2, 4.6, 0.7, 0.08], [-3.2, 6.0, -0.5, 0.0],
		[-0.6, 5.0, 0.8, 0.08], [1.8, 5.0, 0.6, -0.08], [3.2, 6.5, -0.9, 0.05], [1.4, 5.0, -0.7, -0.06],
	]
	for slab in slabs:
		z -= 2.3
		y += slab[2]
		_broken_slab(Vector3(slab[0], y, z), slab[1], slab[3])
		z -= slab[1]
	z -= 2.2
	_catwalk(Vector3(0, y - 0.3, z), 12.0, 4.0, false)
	var landing := z - 12.0
	kit.stairs(Vector3(0, 0, landing - 0.32 * roundi((y - 0.3) / 0.19)), PI, 4.0, y - 0.3)

	# Wer abstürzt, kommt über die Treppe an der Seite zurück auf den Steg.
	kit.stairs(Vector3(-13.2, 0, start - 4.2), -PI * 0.5, 3.0, GALLERY)
	g.box(Surface.PLATES, Vector3(-3.6, GALLERY - 0.2, start - 4.2), Vector3(4.8, 0.4, 3.2), 0.05, true)
	_floor_grate(Vector3(-9, 0, start - 20), Vector2(2, 6))
	_floor_grate(Vector3(10, 0, start - 44), Vector2(2, 6))
	kit.crate_stack(Vector3(12, 0, start - 14), 0.4)
	kit.crate_stack(Vector3(-15, 0, start - 34), 1.4)
	kit.crate_stack(Vector3(15.5, 0, start - 52), -0.6)
	kit.crate_stack(Vector3(-13, 0, start - 66), 0.2)
	kit.barrier(Vector3(9, 0, start - 26), 0.3)
	kit.barrier(Vector3(-9, 0, start - 50), -0.5)
	for k in 9:
		var spot := Vector3(g.random.randf_range(-19, 19), 0, start - 8 - k * 8.0)
		kit.rubble(spot, g.random.randf_range(2.0, 4.0), 14, 1.1)
		kit.grass(spot + Vector3(1.5, 0, 1.5), 1.2, 26)
	for k in 5:
		kit.bollard(Vector3(-6.5 if k % 2 == 0 else 7.5, 0, start - 14 - k * 14.0))
	kit.pipe([Vector3(-22.6, 1.0, start - 3), Vector3(-22.6, 1.0, start - 40), Vector3(-22.6, 4.0, start - 42), Vector3(-22.6, 4.0, start - 86)], 0.45)


func _catwalk(front: Vector3, length: float, width: float, near: bool) -> void:
	g.push(front)
	g.box(Surface.PLATES, Vector3(0, -0.2, -length * 0.5), Vector3(width, 0.4, length), 0.05, true)
	for side: float in [-1.0, 1.0]:
		g.box(Surface.STEEL, Vector3(side * width * 0.5, -0.32, -length * 0.5), Vector3(0.24, 0.7, length), 0.05, false, DARK)
		var x := side * (width * 0.5 - 0.1)
		if near and side < 0.0:
			# Lücke für die Treppe aus dem Hof
			kit.railing([Vector3(x, 0, -7.2), Vector3(x, 0, -length + 0.3)], LevelKit.YELLOW, true)
		else:
			kit.railing([Vector3(x, 0, -2.4 if near else -0.4), Vector3(x, 0, -length + 0.3)], LevelKit.YELLOW, true)
	for z: float in [-length * 0.3, -length * 0.85]:
		kit.pier(Vector3(0, -front.y, z), 0.0, front.y - 0.4, Vector2(1.4, 1.2), Vector2(3.0, 1.4), false)
	g.pop()


func _broken_slab(front: Vector3, length: float, yaw: float) -> void:
	g.push(front, yaw)
	g.box(Surface.CONCRETE, Vector3(0, -0.3, -length * 0.5), Vector3(4.0, 0.6, length), 0.08, true, LIGHT)
	kit.pier(Vector3(0, -front.y, -length * 0.5), 0.0, front.y - 0.6, Vector2(1.3, 1.1), Vector2(2.6, 1.8), true)
	for end: float in [0.0, -length]:
		var out := 1.0 if end == 0.0 else -1.0
		for k in 7:
			var x := g.random.randf_range(-1.8, 1.8)
			var bend := Vector3(g.random.randf_range(-0.2, 0.2), g.random.randf_range(-0.5, 0.2), out * g.random.randf_range(0.3, 0.7))
			g.tube(Surface.STEEL, [Vector3(x, -0.3, end), Vector3(x, -0.3, end) + bend * 0.5, Vector3(x, -0.35, end) + bend + Vector3(0, -0.12, 0)], 0.022, 4, Color(0.45, 0.28, 0.17))
	var side := 1.0 if yaw >= 0.0 else -1.0
	kit.light_strip(Vector3(side * 2.01, -0.25, -length * 0.3), Vector3(side * 2.01, -0.25, -length * 0.7), Vector3(side, 0, 0), AMBER, 5.0, 0.12, 8.0)
	g.quad(Surface.PAINT, Vector3(-1.9, 0.012, -0.12), Vector3(1.9, 0.012, -0.12), Vector3(1.9, 0.012, -0.5), Vector3(-1.9, 0.012, -0.5), LevelKit.HAZARD)
	g.quad(Surface.PAINT, Vector3(-1.9, 0.012, -length + 0.5), Vector3(1.9, 0.012, -length + 0.5), Vector3(1.9, 0.012, -length + 0.12), Vector3(-1.9, 0.012, -length + 0.12), LevelKit.HAZARD)
	g.pop()


# --- Tor zur Arena -----------------------------------------------------------

func _gate() -> void:
	var near := -268.0
	var far := ARENA.z + ARENA_RADIUS + 2.0
	var length := near - far
	var middle := (near + far) * 0.5
	g.quad(Surface.PLATES, Vector3(-6, 0.005, near + 2), Vector3(6, 0.005, near + 2), Vector3(6, 0.005, far - 4), Vector3(-6, 0.005, far - 4))
	g.add_box_solid(Vector3(0, -0.5, middle - 6), Vector3(60, 1, length + 24))
	for side: float in [-1.0, 1.0]:
		g.box(Surface.CONCRETE, Vector3(side * 15.6, 5.5, middle), Vector3(18, 11, length), 0.2, true)
		kit.pier(Vector3(side * 8.6, 0, near + 1.2), 0.0, 9.0, Vector2(4.2, 3.0), Vector2(3.0, 2.4), true, LIGHT)
		for k in 4:
			var z := near - 1.8 - k * (length - 3.6) / 3.0
			g.hexahedron(Surface.STEEL, _rib(side, z, 6.6, 5.0, 7.2), true, DARK)
			kit.light_strip(Vector3(side * 5.46, 1.0, z + 0.62), Vector3(side * 5.46, 3.4, z + 0.62), Vector3(0, 0, 1), AMBER, 5.0, 0.14, 9.0)
			if k < 3:
				kit.light_strip(Vector3(side * 6.58, 3.0, z - 1.6), Vector3(side * 6.58, 3.0, z - 3.4), Vector3(-side, 0, 0), AMBER, 7.0, 0.16, 10.0)
	g.box(Surface.CONCRETE, Vector3(0, 8.4, middle), Vector3(14, 2.6, length), 0.1, true, DARK)
	g.box(Surface.CONCRETE, Vector3(0, 10.0, near + 1.0), Vector3(24, 2.8, 3.4), 0.25, true, LIGHT)
	g.quad(Surface.PAINT, Vector3(-6.4, 8.9, near + 2.72), Vector3(6.4, 8.9, near + 2.72), Vector3(6.4, 9.9, near + 2.72), Vector3(-6.4, 9.9, near + 2.72), LevelKit.HAZARD)
	kit.light_strip(Vector3(-4, 10.6, near + 2.72), Vector3(4, 10.6, near + 2.72), Vector3.BACK, AMBER, 9.0, 0.2, 14.0)
	kit.crate(Vector3(-4.2, 0, near - 6), 0.1)
	kit.floor_cable([Vector3(4.6, 0, near), Vector3(3.2, 0, near - 6), Vector3(4.4, 0, near - 12), Vector3(3.0, 0, far)])


static func _rib(side: float, z: float, wall: float, inner: float, height: float) -> PackedVector3Array:
	var low_in := side * (inner + 0.5)
	var low_out := side * wall
	var high_in := side * (inner - 0.9)
	var a := minf(low_in, low_out)
	var b := maxf(low_in, low_out)
	var c := minf(high_in, low_out)
	var d := maxf(high_in, low_out)
	return PackedVector3Array([Vector3(a, 0, z + 0.6), Vector3(b, 0, z + 0.6), Vector3(b, 0, z - 0.6), Vector3(a, 0, z - 0.6),
			Vector3(c, height, z + 0.6), Vector3(d, height, z + 0.6), Vector3(d, height, z - 0.6), Vector3(c, height, z - 0.6)])


# --- Bossarena (Bild 3) ------------------------------------------------------

func _arena() -> void:
	g.push(ARENA)
	g.ring(Surface.PLATES, 0.0, ARENA_RADIUS + 3.0, -0.6, 0.0, 0, TAU, 60, true)
	g.ring(Surface.ASPHALT, ARENA_RADIUS + 3.0, 62.0, -0.7, -0.05, 0, TAU, 48, true)
	# Podest des Stahlwächters
	g.ring(Surface.CONCRETE, 0.0, 9.6, 0.0, 0.32, 0, TAU, 40, true, LIGHT)
	g.ring(Surface.STEEL, 0.0, 8.2, 0.3, 0.64, 0, TAU, 40, true, DARK)
	g.ring(Surface.PLATES, 0.0, 6.4, 0.6, 0.94, 0, TAU, 40, true)
	for k in 12:
		var a := TAU * k / 12.0
		var spot := LevelGeometry.polar(8.21, a)
		g.push(spot, atan2(spot.x, spot.z))
		kit.light_strip(Vector3(-0.9, 0.48, -0.02), Vector3(0.9, 0.48, -0.02), Vector3.BACK, AMBER, 7.0, 0.14, 9.0)
		g.box(Surface.STEEL, Vector3(2.1, 0.4, 0.3), Vector3(0.7, 0.5, 1.6), 0.08, false, DARK * 1.2)
		g.pop()
	kit.paint_ring(Vector3.ZERO, 13.0, 0.3)
	kit.paint_ring(Vector3.ZERO, 24.0, 0.3)
	for k in 4:
		var a := PI * 0.25 + k * PI * 0.5
		kit.paint_line([LevelGeometry.polar(13.6, a), LevelGeometry.polar(23.8, a)], 0.24)

	# Ringmauer mit Öffnung am Tor (+Z), dahinter das Viadukt
	var opening := 0.2
	g.ring(Surface.CONCRETE, ARENA_RADIUS, ARENA_RADIUS + 1.2, 0.0, 2.6, PI * 0.5 + opening, PI * 2.5 - opening, 56, true)
	g.ring(Surface.STEEL, ARENA_RADIUS - 0.12, ARENA_RADIUS + 1.35, 2.6, 2.85, PI * 0.5 + opening, PI * 2.5 - opening, 56, false, DARK)
	# Unsichtbare Verlängerung: Niemand soll aus dem Bosskampf klettern.
	for k in 56:
		var a := lerpf(PI * 0.5 + opening, PI * 2.5 - opening, (k + 0.5) / 56.0)
		var spot := LevelGeometry.polar(ARENA_RADIUS + 0.7, a)
		g.push(spot, atan2(-spot.x, -spot.z))
		g.add_box_solid(Vector3(0, 6.0, 0), Vector3(4.0, 6.6, 0.4))
		if k % 4 == 1:
			kit.light_strip(Vector3(-0.8, 1.7, 0.72), Vector3(0.8, 1.7, 0.72), Vector3.BACK, AMBER, 7.0, 0.14, 10.0, k == 21)
		if k % 4 == 3:
			g.box(Surface.CONCRETE, Vector3(0, 1.5, 0.7), Vector3(1.4, 3.0, 0.8), 0.12, true, LIGHT)
		g.pop()
	land.viaduct(Vector3.ZERO, 40.0, 46.0, 11.0, PI * 0.5 + 0.42, PI * 2.5 - 0.42, 14)

	for k in 8:
		kit.bollard(LevelGeometry.polar(27.5, PI * 0.125 + k * PI * 0.25), 2.6)
	for k in 6:
		var a := k * TAU / 6.0
		var spot := LevelGeometry.polar(20.0 + (k % 2) * 5.0, a)
		if k % 2 == 0:
			kit.crate_stack(spot, a)
		else:
			kit.barrier(spot, -a + PI * 0.5, 4.0, 1.3)
	for a: float in [2.5, 3.6, 5.2, 6.0]:
		kit.rubble(LevelGeometry.polar(30.5, a), 2.6, 16, 1.2)
	g.pop()


# --- Umfassung ---------------------------------------------------------------

## Schließt das Gelände. Niemand soll hinter die Kulisse oder an den Rand des Bodens kommen.
func _enclosure() -> void:
	# Beiderseits des eingestürzten Tunnels bis an Gebäude und Ostmauer
	_wall([Vector3(-13.6, 0, -0.6), Vector3(-13.6, 0, 14.5), Vector3(-10.8, 0, 14.5)])
	_wall([Vector3(10.8, 0, 14.5), Vector3(30, 0, 14.5), Vector3(30, 0, 5.8)])
	# Zwischen den Gebäuden links
	_wall([Vector3(-13.6, 0, -26.4), Vector3(-27.2, 0, -26.4)])
	_wall([Vector3(-26.8, 0, -84.6), Vector3(-26.8, 0, -93.2)])
	# Über die Ostmauer führt auch von Kisten und Autos aus kein Weg.
	g.add_barrier(Vector3(30, 10, -43.2), Vector3(0.4, 12, 100))
	for side: float in [-1.0, 1.0]:
		# Unter den Fenstern des Hauptgebäudes endet der Boden.
		g.add_barrier(Vector3(side * 21.5, 3, -92.5), Vector3(29, 6, 0.9))
		# Ecken des Hofs
		g.box(Surface.CONCRETE, Vector3(side * 24, 5, -175.2), Vector3(1.6, 10, 5.6), 0.08, true)
		g.box(Surface.CONCRETE, Vector3(side * 24, 5, -267.2), Vector3(1.6, 10, 2.4), 0.08, true)
		# Vom Tor bis an die Ringmauer der Arena
		g.box(Surface.CONCRETE, Vector3(side * 8.1, 2.4, -287.2), Vector3(2.4, 4.8, 2.8), 0.1, true, LIGHT)
		g.add_barrier(Vector3(side * 8.1, 7.2, -287.2), Vector3(2.4, 4.8, 2.8))


## Mauer wie an der Ostseite entlang der Punkte. Darüber sperrt sie unsichtbar weiter.
func _wall(points: PackedVector3Array) -> void:
	for k in points.size() - 1:
		var way := points[k + 1] - points[k]
		var length := way.length()
		g.push((points[k] + points[k + 1]) * 0.5, atan2(way.x, way.z))
		g.box(Surface.CONCRETE, Vector3(0, 2.0, 0), Vector3(0.9, 4.0, length), 0.08, true)
		g.add_barrier(Vector3(0, 10, 0), Vector3(0.4, 12, length))
		var count := maxi(roundi(length / 7.0), 1)
		for i in range(0 if k == 0 else 1, count + 1):
			g.box(Surface.CONCRETE, Vector3(0, 2.4, length * (float(i) / count - 0.5)), Vector3(1.5, 4.8, 1.0), 0.1, true, LIGHT)
		g.pop()


# --- Kulisse -----------------------------------------------------------------

func _skyline() -> void:
	land.round_tower(Vector3(-24, 0, -128), 13.0, 29.0)
	land.radome(Vector3(84, 26, -96), 11.0)
	# Hochhausruinen: x, z, Breite, Höhe, Tiefe, Zerstörung. Nach rechts vorn bleibt eine
	# Lücke, dort steht die Sonne.
	var index := 0
	for s: Array in [[-50, -20, 22, 46, 20, 0.7], [-56, -78, 24, 62, 22, 0.55], [-44, -122, 18, 50, 18, 0.8], [-78, -150, 24, 74, 22, 0.45],
			[82, -36, 24, 58, 22, 0.6], [78, -148, 22, 66, 20, 0.7], [70, -212, 20, 52, 18, 0.5],
			[-48, -204, 20, 60, 18, 0.6], [-56, -262, 22, 48, 20, 0.85],
			[-66, -338, 22, 58, 20, 0.6], [-44, -392, 24, 66, 20, 0.5], [-8, -412, 20, 50, 18, 0.8], [66, -396, 24, 72, 22, 0.55], [78, -318, 22, 54, 20, 0.75]]:
		index += 1
		ruins.tower(Vector3(s[0], 0, s[1]), g.random.randf_range(-0.25, 0.25), Vector3(s[2], s[3], s[4]), s[5], index)
	# Eingestürzte Hochstraße an der Ostseite
	ruins.overpass([Vector3(78, 11.5, 34), Vector3(58, 11.5, -2), Vector3(47, 11.5, -44), Vector3(46, 12, -96), Vector3(49, 12, -160), Vector3(47, 12.5, -226), Vector3(62, 13, -284)], 9.5, [3, 11, 17])


# --- Was die Natur zurückgeholt hat ------------------------------------------

func _wilderness() -> void:
	# Autowracks am Straßenrand. Der Weg in der Mitte bleibt frei.
	for c: Array in [[-7.6, -6.5, 0.35, 0], [9.6, 2.5, 2.7, 1], [12.4, -14.5, -0.5, 2], [-8.2, -36.5, 2.2, 3], [16.5, -24.0, 1.2, 4], [11.5, -45.0, 0.2, 0],
			[-12.5, -76.0, 1.9, 1], [21.0, -64.0, -0.9, 2], [13.0, -84.0, 1.4, 3], [-20.0, -82.0, 0.6, 4]]:
		ruins.car(Vector3(c[0], 0, c[1]), c[2], c[3], int(c[3]) == 4)
	for c: Array in [[-16.0, -192.0, 0.5, 2], [17.0, -214.0, 2.4, 0], [-15.5, -238.0, 1.2, 1]]:
		ruins.car(Vector3(c[0], 0, c[1]), c[2], c[3])
	for z: float in [-10.0, -40.0, -68.0]:
		ruins.lamp_post(Vector3(_road_x(z) + 9.6, 0, z), -PI * 0.5, 7.5, 0.05 + 0.10 * absf(sin(z)))
	# Schilder und Banner erzählen, was hier geschah.
	ruins.signpost(LevelRuins.Sign.RESTRICTED, Vector3(7.2, 0, -5.5), -0.25, 2.4, 1.5)
	ruins.signpost(LevelRuins.Sign.EVACUATION, Vector3(-6.0, 0, -29.0), 0.35, 2.0, 1.4)
	ruins.signpost(LevelRuins.Sign.TO_GATE, Vector3(9.0, 0, -60.0), -0.3, 2.6, 1.7)
	ruins.decal(LevelRuins.Sign.GEOKERN, Vector3(0, 10.9, -93.78), 0.0, 9.5)
	ruins.decal(LevelRuins.Sign.TURN_BACK, Vector3(-6.98, 2.9, -101.6), PI * 0.5, 2.6)
	ruins.decal(LevelRuins.Sign.RADIATION, Vector3(-9, 4.6, 12.0), PI, 1.8)
	kit.banner(Vector3(-24.6, 12.6, -34.0), PI * 0.5, 7.5, 7.5, LevelRuins.Sign.CORE_BANNER)
	kit.banner(Vector3(-13.3, 11.6, -4.0), PI * 0.5, 4.2, 4.2, LevelRuins.Sign.CORE_BANNER)
	kit.banner(Vector3(19.5, 13.5, -93.4), 0.0, 3.0, 9.0)
	# Bäume und Büsche
	for t: Array in [[-10.8, 5.5, 7.5, false], [15.5, -2.0, 8.5, false], [22.5, -17.0, 9.5, true], [-11.5, -32.5, 7.0, false], [24.0, -41.0, 9.0, false],
			[17.0, -74.0, 8.0, true], [-18.0, -66.0, 9.0, false], [26.0, -78.0, 7.0, false], [-18.5, -184.0, 8.5, false], [16.5, -196.0, 7.5, true], [18.0, -236.0, 9.0, false], [-17.0, -250.0, 8.0, false]]:
		nature.tree(Vector3(t[0], 0, t[1]), t[2], t[3])
	nature.bough(Vector3(-9.4, 6.8, 6.0), Vector3(-3.2, 5.6, 2.0), 1.5)
	var road := func(x: float, z: float) -> float:
		if z < -91.0:
			return smoothstep(4.5, 10.0, absf(x)) * (1.0 - smoothstep(20.5, 23.0, absf(x)))
		var away := absf(x - _road_x(z))
		return smoothstep(3.4, 9.5, away) * float(x > -12.0 or z < -27.0) * float(x < 29.0) * float(x > -25.0)
	nature.meadow(Rect2(-25, -91, 54, 104), 5200, road)
	nature.meadow(Rect2(-23, -262, 46, 86), 3000, road)
	for k in 46:
		var x := nature.random.randf_range(-24.0, 28.0)
		var z := nature.random.randf_range(-88.0, 8.0) if k < 30 else nature.random.randf_range(-258.0, -178.0)
		if road.call(x, z) > 0.75 and nature.random.randf() < 0.9:
			nature.bush(Vector3(x, 0, z), nature.random.randf_range(1.2, 2.6), k % 6 == 0)
	for k in 70:
		var z := nature.random.randf_range(-90.0, 10.0)
		nature.carpet(Vector3(_road_x(z) + nature.random.randf_range(-7.0, 7.0), 0, z), nature.random.randf_range(1.2, 2.2), LevelNature.Plant.LITTER if k % 3 else LevelNature.Plant.CREEPER)
	# Efeu an Mauern, Pfeilern und Fassaden
	nature.ivy(Vector3(-25.9, 0, -30), Vector3(-25.9, 0, -84), 12.0, Vector3.RIGHT, 0.75)
	nature.ivy(Vector3(-10.0, 5.4, -0.5), Vector3(-10.0, 5.4, -25.5), 1.4, Vector3.RIGHT, 0.7)
	nature.ivy(Vector3(29.5, 0, -88), Vector3(29.5, 0, 8), 4.6, Vector3.LEFT, 0.95)
	nature.ivy(Vector3(9.2, 0, -91.9), Vector3(35, 0, -91.9), 7.0, Vector3.BACK, 0.42)
	nature.ivy(Vector3(-35, 0, -91.9), Vector3(-9.2, 0, -91.9), 7.0, Vector3.BACK, 0.42)
	nature.ivy(Vector3(-11, 0, 11.95), Vector3(-7, 0, 11.95), 7.5, Vector3.FORWARD, 0.8)
	nature.ivy(Vector3(7, 0, 11.95), Vector3(11, 0, 11.95), 7.5, Vector3.FORWARD, 0.8)
	for side: float in [-1.0, 1.0]:
		nature.ivy(Vector3(side * 23.15, 0, -176), Vector3(side * 23.15, 0, -264), 9.5, Vector3(-side, 0, 0), 0.7)
		nature.hang(Vector3(side * 23.1, 10, -178), Vector3(side * 23.1, 10, -262), Vector3(-side, 0, 0), 4.5, 0.4)
	for p: Array in [[-13.0, -49.1, 2.4], [17.0, -55.6, 2.8], [33.0, -59.2, 2.6]]:
		nature.ivy(Vector3(p[0] - p[2] * 0.5, 0, p[1] + 1.25), Vector3(p[0] + p[2] * 0.5, 0, p[1] + 1.0), 9.0, Vector3.BACK, 0.9)
	nature.hang(Vector3(-26, 8.6, -43.8), Vector3(0, 9.2, -49.4), Vector3(0.2, 0, 1), 4.2, 0.8)
	nature.hang(Vector3(9.5, 9.7, -51.4), Vector3(36, 10.2, -57.4), Vector3(0.2, 0, 1), 5.0, 0.9)
	nature.hang(Vector3(-9, 6.0, -89.0), Vector3(9, 6.0, -89.0), Vector3.BACK, 1.8, 0.6)
	# Umfassungsmauern
	nature.ivy(Vector3(-13.1, 0, 14), Vector3(-13.1, 0, 0), 4.6, Vector3.RIGHT, 0.85)
	nature.ivy(Vector3(29.5, 0, 6), Vector3(29.5, 0, 14), 4.6, Vector3.LEFT, 0.9)
	nature.ivy(Vector3(11.5, 0, 14.0), Vector3(29.5, 0, 14.0), 4.6, Vector3.FORWARD, 0.85)
	nature.ivy(Vector3(-26.5, 0, -26.9), Vector3(-14, 0, -26.9), 4.6, Vector3.FORWARD, 0.8)
	nature.ivy(Vector3(-26.3, 0, -85), Vector3(-26.3, 0, -92), 4.6, Vector3.RIGHT, 0.85)

extends LevelPlan
## Level 40 „Kernabstieg“, Hauptlevel: die gepanzerte Abstiegskapsel. Fünf Decks liegen im
## Fünfeck um die Kommandobühne, verbunden durch gebogene Laufgänge.
##
## Die Kapsel steht still, damit sich die Figur auf ihr so genau steuern lässt wie auf
## festem Boden. Fahrt entsteht, weil [CapsuleRide] die Schachtstücke aus
## [method build_part] an ihr vorbeizieht.

## Halbmesser des Schachts und Höhe eines Schachtstücks, siehe CapsuleRide.
const SHAFT := 92.0
const HEIGHT := 56.0
## Abstand der Laufgänge von der Mitte der Kapsel.
const WALK := 46.0
const ARENA := 29.0
const AROUND := 60
const COLD := Color(0.80, 0.90, 1.0)
const EMBER := Color(1.0, 0.50, 0.16)
const HULL := Color(0.72, 0.70, 0.66)
const ROCK := Color(0.50, 0.44, 0.40)
const CORNER := TAU / 5.0

var _heart := Vector3.ZERO


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 40, Vector3(0, 0, 16), -24.0)
	route.support = LevelRoute.Support.NONE
	_set_light(baker)

	_docking_bridge()
	route.deck(4)
	_power_deck()
	route.checkpoint()
	# Laufgang 1: Hängeplatte über dem offenen Schacht
	route.arc(24.75, CORNER * 0.5)
	route.gap(2.1, 0.25)
	route.slab(4.6)
	route.gap(2.1, -0.25)
	route.arc(24.75, CORNER * 0.5)
	_transport_deck()
	route.checkpoint()
	# Laufgang 2: zweimal gerissen
	route.arc(28.7, CORNER / 3.0)
	route.gap(2.1)
	route.arc(28.7, CORNER / 3.0)
	route.gap(2.1)
	route.arc(28.7, CORNER / 3.0)
	_drone_deck()
	route.checkpoint()
	# Laufgang 3: lose Platte
	route.arc(25.25, CORNER * 0.5)
	route.gap(2.1)
	route.crumble(CrumblingPlate.Kind.METAL)
	route.gap(2.1)
	route.arc(25.25, CORNER * 0.5)
	_shield_deck()
	route.checkpoint()
	# Laufgang 4 führt auf das Andockdeck. Das liegt etwas zurück, damit sein Ausgang
	# genau auf die Mitte der Kapsel zeigt.
	route.deck(6.8, 0.0, 6.0)
	route.arc(20.4, CORNER * 0.5)
	route.deck(3, 0.0, 6.0)
	route.arc(20.4, CORNER * 0.5)
	_arrival_deck()
	route.checkpoint()
	route.deck(WALK - 6.0 - ARENA, 0.0, 6.0)
	route.checkpoint(-2.0)
	_arena()
	_hull()
	_finish(baker)


func _set_light(baker: LevelBaker) -> void:
	route.accent = AMBER
	route.wall = HULL * 0.7
	baker.lamp_scale = 1.7
	baker.lamp_limit = 0.68
	baker.min_sky = 0.40
	baker.damp = 0.5
	baker.dress = LevelDresser.station()
	baker.dress.stones = 0.2
	baker.dress.drifts = 0.15
	baker.dress.shards = 0.4
	baker.ground_cover = Color(0.155, 0.15, 0.145, 0.32)
	baker.wet = 0.8
	baker.cover_area = Rect2i(0, 0, 1, 1)


# --- Decks ----------------------------------------------------------------------

## Schleuse am Schachtrand, durch die Taven an Bord geht.
func _docking_bridge() -> void:
	var center := route.platform(14, 14, 0, 0.0, false)
	g.push(center, route.yaw)
	mantle.gate(Vector3(0, 0, 6.6), PI, 7.6, 6.2, 0.0, AMBER, HULL)
	works.grate(Vector3(0, 0, -1.0), Vector2(3.0, 10))
	kit.crate_stack(Vector3(5.0, 0, 2.6), 0.2)
	kit.console(Vector3(-5.2, 0, 0.6), PI * 0.5, 2.0, AMBER)
	crust.alarm(Vector3(-5.6, 0, -5.6), PI)
	crust.alarm(Vector3(5.6, 0, -5.6), PI)
	g.box(Surface.ARMOR, Vector3(0, -3.0, 1.0), Vector3(9, 4.6, 9), 0.8, false, HULL * 0.7)
	g.pop()


## Außenwand eines Decks: Panzerkörper mit erleuchteten Fenstern, darüber Träger zur
## Seilkrone. [param side]: 1 = rechts vom Weg.
func _outer_wall(half: float, side := 1.0, lamp := AMBER) -> void:
	g.push(Vector3(side * half, 0, 0), -side * PI * 0.5)
	g.box(Surface.ARMOR, Vector3(0, 0.6, -2.4), Vector3(17.0, 7.6, 4.2), 0.7, true, HULL * 0.85)
	g.box(Surface.ARMOR, Vector3(0, -7.0, -2.0), Vector3(14.0, 8.4, 3.6), 1.0, false, HULL * 0.6)
	g.box(Surface.ARMOR, Vector3(0, 4.9, -2.6), Vector3(18.2, 1.2, 5.0), 0.3, false, YELLOW * 1.1)
	for k in 4:
		var x := -6.0 + k * 4.0
		g.box(Surface.STEEL, Vector3(x, 2.5, -0.28), Vector3(2.9, 1.9, 0.2), 0.08, false, DARK * 0.5)
		g.quad(Surface.GLOW, Vector3(x - 1.25, 1.75, -0.16), Vector3(x + 1.25, 1.75, -0.16), Vector3(x + 1.25, 3.25, -0.16), Vector3(x - 1.25, 3.25, -0.16), Color(lamp * (0.05 if k == 2 else 0.30), 1.0), 9.0)
		if k != 2:
			g.add_lamp(Vector3(x, 2.5, 0.6), lamp, 34.0, 11.0, Vector3.BACK)
	kit.pipe([Vector3(-8.0, 0.5, 0.1), Vector3(8.0, 0.5, 0.1)], 0.2, YELLOW * 0.8)
	g.pop()


## Drei leere Energiekupplungen.
func _power_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(20, 20, 1, 0.0, false)
	g.push(center, yaw)
	_outer_wall(10.0, -1.0)
	for part: Array in [[Vector3(-7.6, 0, 6.8), PI * 0.75], [Vector3(7.8, 0, 7.6), -PI * 0.75]]:
		labs.power_hub(part[0], 1.5, 4.6, AMBER)
	kit.barrier(Vector3(-2.6, 0, -4.4), 0.2, 3.0)
	kit.crate_stack(Vector3(-7.4, 0, -7.4), 0.3)
	crust.cable_bundle([Vector3(-6.6, 0, 5.6), Vector3(-2.0, 0, 1.0), Vector3(3.0, 0, 2.6), Vector3(7.0, 0, 6.6)])
	works.grate(Vector3(0, 0, 1.0), Vector2(3.4, 12))
	kit.paint_ring(Vector3.ZERO, 6.2, 0.3, 0, TAU, HAZARD)
	g.pop()


## Fahrstand der Kapsel.
func _transport_deck() -> void:
	var center := route.platform(20, 18, 0, 3.0, false)
	g.push(center, route.yaw)
	_outer_wall(9.0, 1.0, COLD)
	kit.console(Vector3(-0.6, 0, -7.4), 0.0, 3.0, AMBER)
	kit.console(Vector3(3.6, 0, -7.4), 0.0, 3.0, COLD)
	crust.servers(Vector3(7.4, 0, 3.0), -PI * 0.5, 4, AMBER)
	kit.barrier(Vector3(-4.0, 0, 3.4), 0.4, 3.0)
	works.grate(Vector3(-3.0, 0, 0), Vector2(3.0, 14))
	works.floodlight(Vector3(7.6, 0, 8.4), 2.4, 6.0, COLD)
	g.pop()


## Offenes Außendeck: Hier greifen die Drohnen an.
func _drone_deck() -> void:
	var center := route.platform(20, 20, 0, 3.0, false)
	g.push(center, route.yaw)
	for z: float in [6.6, -6.6]:
		mantle.pressure_tank(Vector3(12.4, -0.6, z), 0.0, 8.0, 1.9, AMBER, HULL * 0.9)
	kit.barrier(Vector3(4.0, 0, 2.6), 0.5, 3.0)
	kit.barrier(Vector3(-4.4, 0, -3.0), -0.4, 3.0)
	kit.crate_stack(Vector3(8.0, 0, 8.2), 0.2)
	kit.crate_stack(Vector3(-8.0, 0, 8.0), 1.4, false)
	kit.paint_ring(Vector3.ZERO, 7.4, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(5.0, 5.0))
	crust.alarm(Vector3(8.8, 0, -8.8), PI)
	works.floodlight(Vector3(-8.6, 0, -8.4), 0.6, 6.0, COLD)
	g.pop()


## Schildraum mit den beschädigten Schutzsystemen.
func _shield_deck() -> void:
	var center := route.platform(20, 20, 0, 3.0, false)
	g.push(center, route.yaw)
	_outer_wall(10.0, 1.0, RED)
	mantle.coil(Vector3(7.8, 0, 7.4), 0.9, 4.6, COLD, 6)
	mantle.coil(Vector3(7.8, 0, -7.4), 0.9, 4.6, COLD, 6)
	mantle.coil(Vector3(-7.8, 0, 7.6), 0.9, 4.6, COLD, 6)
	kit.barrier(Vector3(3.0, 0, -1.6), 0.3, 3.0)
	kit.rubble(Vector3(-7.4, 0, -7.6), 1.6, 9, 0.5)
	crust.cable_bundle([Vector3(7.0, 0, 6.4), Vector3(1.0, 0, 3.0), Vector3(-3.0, 0, 5.4), Vector3(-7.0, 0, 6.8)])
	works.grate(Vector3(-2.0, 0, -1.0), Vector2(3.0, 14))
	g.pop()


## Andockdeck mit der Steuerung für die Ankunft.
func _arrival_deck() -> void:
	var yaw := route.yaw
	var center := route.platform(20, 20, -1, 4.0, false)
	g.push(center, yaw)
	_outer_wall(10.0, 1.0)
	kit.console(Vector3(1.6, 0, -8.4), 0.0, 3.0, AMBER)
	kit.console(Vector3(5.8, 0, -8.4), 0.0, 3.0, COLD)
	kit.barrier(Vector3(-3.4, 0, -0.4), 0.9, 3.0)
	kit.crate_stack(Vector3(7.6, 0, 8.0), 0.2)
	kit.paint_ring(Vector3.ZERO, 6.6, 0.36, 0, TAU, HAZARD)
	works.grate(Vector3.ZERO, Vector2(4.0, 4.0))
	crust.alarm(Vector3(8.6, 0, -8.6), PI)
	g.pop()


## Kommandobühne im Herzen der Kapsel. Die Schutzmodule gehören zum Boss.
func _arena() -> void:
	_heart = route.arena(ARENA)
	g.push(_heart, route.yaw)
	mantle.arena_floor(ARENA, AMBER, false, COLD)
	crust.parapet(ARENA + 0.4, 9.0, HULL * 0.6, AMBER)
	for k in 4:
		var a := PI * 0.5 + TAU * (k + 0.5) / 4.0
		kit.paint_ring(LevelGeometry.polar(ARENA - 3.8, a), 2.2, 0.3, 0, TAU, HAZARD)
	for k in 8:
		g.add_lamp(LevelGeometry.polar(20.0, TAU * k / 8.0, 11.0), COLD if k % 2 else AMBER, 130.0, 28.0)
	g.pop()


## Panzerkörper unter der Bühne, Ausleger zu den Decks und die Seilkrone darüber.
func _hull() -> void:
	g.push(_heart)
	mantle.lathe(Surface.ARMOR, Vector3(0, -1.2, 0), [Vector2(0.01, -34), Vector2(9, -33), Vector2(15, -27), Vector2(20, -15), Vector2(27, -7), Vector2(30.6, -1.0), Vector2(30.6, 1.0)], 24, HULL * 0.7)
	for band: Vector2 in [Vector2(28.6, -5.8), Vector2(20.8, -15.4), Vector2(15.4, -27.6)]:
		mantle.torus(Surface.ARMOR, Vector3(0, band.y, 0), band.x, 0.7, YELLOW, 40)
	for k in 12:
		var a := TAU * k / 12.0
		var spot := LevelGeometry.polar(24.6, a, -11.6)
		var side := LevelGeometry.polar(1.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, LevelGeometry.polar(1.0, a), COLD if k % 3 else AMBER, 60.0, 1.0, 30.0)
	for k in 6:
		mantle.emitter(LevelGeometry.polar(11.0, TAU * k / 6.0, -35.0), 3.0, EMBER, true)
	# Krone, an der die ganze Kapsel hängt
	mantle.lathe(Surface.ARMOR, Vector3(0, 34.0, 0), [Vector2(0.01, -1.0), Vector2(15, -1.0), Vector2(20, 1.0), Vector2(20, 4.0), Vector2(12, 8.0), Vector2(7, 14.0), Vector2(5, 15.0), Vector2(5, 110.0)], 16, HULL * 0.7)
	mantle.torus(Surface.ARMOR, Vector3(0, 36.4, 0), 20.4, 1.1, YELLOW, 32)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var spot := LevelGeometry.polar(12.0, a, 32.9)
		var side := LevelGeometry.polar(1.8, a + PI * 0.5)
		kit.light_strip(spot - side, spot + side, Vector3.DOWN, COLD if k % 2 else WHITE, 130.0, 1.0, 46.0)
	g.add_lamp(Vector3(0, 31, 0), Color(0.90, 0.94, 1.0), 560.0, 64.0)
	works.light_shaft(Vector3.ZERO, 33.0, 13.0, Color(0.03, 0.028, 0.026), Color(0.15, 0.14, 0.13))
	for k in 5:
		var a := PI * 0.5 - CORNER * k
		var shift := 6.8 if k == 0 else 3.5
		var far := WALK + shift
		for x: float in [-1.0, 1.0]:
			var side := LevelGeometry.polar(7.0 * x, a + PI * 0.5)
			works.beam(LevelGeometry.polar(26.0, a, -4.6) + side * 0.8, LevelGeometry.polar(far, a, -1.8) + side, 1.1, HULL * 0.6, false, Surface.ARMOR)
			works.beam(LevelGeometry.polar(18.0, a, -19.0) + side * 0.5, LevelGeometry.polar(far, a, -2.2) + side, 0.8, YELLOW * 0.8, false, Surface.ARMOR)
			var foot := LevelGeometry.polar(far + 13.4, a, 4.6) + side
			if k == 0:
				foot = LevelGeometry.polar(far, a, -1.2) + LevelGeometry.polar(11.4 * x, a + PI * 0.5)
			works.beam(foot, LevelGeometry.polar(19.6, a, 36.0) + side * 0.6, 0.8, DARK, false, Surface.ARMOR)
			g.tube(Surface.STEEL, [foot + Vector3(0.6, 0, 0.6), LevelGeometry.polar(5.0, a, 76.0) + side * 0.2], 0.16, 6, DARK * 0.5)
		# Bremsklauen, die an den Führungsschienen des Schachts laufen
		var claw := PI * 0.5 - CORNER * (k + 0.5)
		works.beam(LevelGeometry.polar(21.0, claw, -17.0), LevelGeometry.polar(SHAFT - 8.0, claw, -10.0), 1.6, HULL * 0.6, false, Surface.ARMOR)
		works.beam(LevelGeometry.polar(26.0, claw, -8.0), LevelGeometry.polar(SHAFT - 18.0, claw, -9.4), 0.9, YELLOW * 0.8, false, Surface.ARMOR)
		g.push(LevelGeometry.polar(SHAFT - 8.0, claw, -10.0), atan2(cos(claw), sin(claw)))
		g.box(Surface.ARMOR, Vector3.ZERO, Vector3(6.0, 9.0, 4.0), 0.6, false, HULL * 0.8)
		g.box(Surface.ARMOR, Vector3(0, 0, 1.6), Vector3(3.0, 10.4, 2.6), 0.3, false, YELLOW)
		kit.light_strip(Vector3(-1.6, 3.4, -2.06), Vector3(1.6, 3.4, -2.06), Vector3.FORWARD, EMBER, 70.0, 0.5, 26.0)
		g.pop()
	g.pop()


# --- Schachtstücke --------------------------------------------------------------

## Diese Stücke backt tools/bake_level.gd als eigene Szenen ohne Kollision. Ein
## Schachtstück reicht von y = 0 bis y = -HEIGHT, die Mitte des Schachts liegt bei x = z = 0.
func get_parts() -> PackedStringArray:
	return ["wall", "gallery", "pipes", "dock", "core"]


func build_part(id: String, geometry: LevelGeometry, baker: LevelBaker) -> void:
	_setup(geometry, 100 + id.length(), Vector3.ZERO, -HEIGHT)
	_set_light(baker)
	# Der Schacht ist weit weg, große Flächen brauchen dort keine feine Unterteilung.
	g.coarseness = 3.0
	match id:
		"wall":
			_lining(4.0)
			_rails()
		"gallery":
			_lining(3.0)
			_rails()
			_gallery()
		"pipes":
			_lining(5.0)
			_rails()
			_pipes()
		"dock":
			_dock()
		"core":
			_core()


## Felswand mit Betonringen. Oben und unten ist sie glatt, damit die Stücke passen.
func _lining(roughness: float) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 40
	noise.frequency = 0.035
	var rows := 8
	var spot := func(i: int, j: int) -> Vector3:
		var a := TAU * (i % AROUND) / AROUND
		var p := LevelGeometry.polar(SHAFT, a, -HEIGHT * j / rows)
		return p + LevelGeometry.polar(1.5 + (noise.get_noise_3dv(p * 1.5) + 0.35) * roughness * 2.0 * sin(PI * float(j) / rows), a)
	for i in AROUND:
		for j in rows:
			g.quad(Surface.ROCK, spot.call(i, j), spot.call(i, j + 1), spot.call(i + 1, j + 1), spot.call(i + 1, j), ROCK)
	for y: float in [-6.0, -34.0]:
		_ring_wall(SHAFT - 1.6, SHAFT + 4.0, y, 3.4, HULL * 0.75)
		for k in 20:
			var a := TAU * (k + 0.5) / 20.0
			var spot_low := LevelGeometry.polar(SHAFT - 1.7, a, y - 1.7)
			var side := LevelGeometry.polar(2.4, a + PI * 0.5)
			kit.light_strip(spot_low - side, spot_low + side, LevelGeometry.polar(-1.0, a), EMBER if k % 4 else COLD, 170.0, 1.0, 44.0)


## Umlaufender Betonring.
func _ring_wall(inner: float, outer: float, top: float, height: float, color: Color) -> void:
	for i in AROUND:
		var a := TAU * i / AROUND
		var b := TAU * (i + 1) / AROUND
		var low := top - height
		g.quad(Surface.CONCRETE, LevelGeometry.polar(inner, a, top), LevelGeometry.polar(inner, a, low), LevelGeometry.polar(inner, b, low), LevelGeometry.polar(inner, b, top), color)
		g.quad(Surface.CONCRETE, LevelGeometry.polar(inner, b, top), LevelGeometry.polar(outer, b, top), LevelGeometry.polar(outer, a, top), LevelGeometry.polar(inner, a, top), color)
		g.quad(Surface.CONCRETE, LevelGeometry.polar(inner, a, low), LevelGeometry.polar(outer, a, low), LevelGeometry.polar(outer, b, low), LevelGeometry.polar(inner, b, low), color * 0.8)


## Führungsschienen: je eine zwischen zwei Decks und eine dahinter.
func _rails() -> void:
	for k in 10:
		var a := PI * 0.5 - CORNER * 0.5 * k
		var is_main := k % 2 == 1
		g.push(LevelGeometry.polar(SHAFT - (3.0 if is_main else 1.0), a), atan2(-cos(a), -sin(a)))
		g.box(Surface.ARMOR, Vector3(0, -HEIGHT * 0.5, 0), Vector3(7.0 if is_main else 4.0, HEIGHT, 3.4), 0.0, false, HULL * (0.62 if is_main else 0.5))
		if is_main:
			g.box(Surface.STEEL, Vector3(0, -HEIGHT * 0.5, 2.2), Vector3(1.6, HEIGHT, 1.2), 0.0, false, YELLOW * 0.8)
			for j in 4:
				kit.light_strip(Vector3(-2.6, -9.0 - j * 14.0, 1.76), Vector3(-2.6, -5.0 - j * 14.0, 1.76), Vector3.BACK, EMBER, 60.0, 0.5, 26.0)
				kit.light_strip(Vector3(2.6, -9.0 - j * 14.0, 1.76), Vector3(2.6, -5.0 - j * 14.0, 1.76), Vector3.BACK, EMBER, 60.0, 0.5, 26.0)
		g.pop()


## Verlassene Stationen in der Schachtwand.
func _gallery() -> void:
	for k in 5:
		var a := PI * 0.5 - CORNER * (k + 0.24)
		var yaw := atan2(-cos(a), -sin(a))
		works.ledge(LevelGeometry.polar(SHAFT - 1.0, a, -24.0 - (k % 2) * 6.0), yaw, 22.0, 9.0)
		var b := a - CORNER * 0.5
		mantle.shutter(LevelGeometry.polar(SHAFT - 1.4, b, -52.0), atan2(-cos(b), -sin(b)), 14.0, 11.0, EMBER)


## Leitungsbündel und ein gebrochener Kabelbaum.
func _pipes() -> void:
	for k in 5:
		var a := PI * 0.5 - CORNER * (k + 0.26)
		for j in 3:
			var spot := LevelGeometry.polar(SHAFT - 3.4 - (j % 2) * 1.2, a + j * 0.045)
			g.tube(Surface.STEEL, [spot, spot + Vector3.DOWN * HEIGHT], 1.5 - j * 0.3, 10, [HULL * 0.6, YELLOW * 0.7, DARK * 0.6][j])
			for y: float in [-14.0, -42.0]:
				g.tube(Surface.STEEL, [spot + Vector3.UP * (y + 0.5), spot + Vector3.UP * (y - 0.5)], 2.0 - j * 0.3, 10, DARK * 0.8)
		var b := PI * 0.5 - CORNER * (k + 0.74)
		for j in 3:
			var top := LevelGeometry.polar(SHAFT - 2.0, b + j * 0.05, -4.0 - j * 3.0)
			kit.cable(top, LevelGeometry.polar(SHAFT - 2.0, b + 0.2 + j * 0.05, -10.0 - j * 6.0), 12.0 + j * 4.0, 0.3)


## Ringförmige Plattform für Einstieg und Ankunft. Der Boden liegt auf Höhe der Decks.
func _dock() -> void:
	g.coarseness = 2.0
	_ring_wall(80.0, SHAFT + 5.0, -0.1, 3.0, HULL * 0.85)
	var rail := PackedVector3Array()
	for k in AROUND + 1:
		rail.append(LevelGeometry.polar(80.5, TAU * k / AROUND, -0.1))
	for k in 5:
		# Lücke im Geländer an jeder Brücke
		kit.railing(rail.slice(k * 12 + 5, k * 12 + 14) if k < 4 else rail.slice(53, 61), YELLOW)
	kit.railing(rail.slice(0, 2), YELLOW)
	for k in 5:
		var a := PI * 0.5 - CORNER * k
		var yaw := atan2(-cos(a), -sin(a))
		g.push(LevelGeometry.polar(SHAFT, a, -0.1), yaw)
		mantle.gate(Vector3.ZERO, 0.0, 11.0, 8.6, 0.0 if k else 0.4, EMBER, HULL)
		for x: float in [-1.0, 1.0]:
			mantle.bastion(Vector3(x * 15.0, 0, -1.0), 0.0, Vector3(13, 17, 6), EMBER, HULL * 0.8)
			works.floodlight(Vector3(x * 8.6, 0, 7.0), -x * 0.3, 9.0, COLD)
			crust.container(Vector3(x * 16.0, 0, 5.4), x * 0.2, LevelCrust.GREY_PAINT if x > 0.0 else LevelCrust.RED_PAINT, Vector3(2.8, 2.8, 6.6), false, false)
			crust.alarm(Vector3(x * 6.8, 0, 10.4), 0.0)
		g.pop()
		var b := a - CORNER * 0.5
		works.crane(LevelGeometry.polar(86.0, b + 0.16, -0.1), atan2(-cos(b), -sin(b)), 20.0, 16.0, 7.0)
		g.add_lamp(LevelGeometry.polar(80.0, b, 12.0), COLD, 420.0, 50.0)


## Die ersten glühenden Strukturen von GEOKERN tief unten im Schacht.
func _core() -> void:
	mantle.lathe(Surface.GLOW, Vector3.ZERO, [Vector2(15, -4), Vector2(15, 0), Vector2(11, 7), Vector2(5, 10.5), Vector2(0.01, 11.5)], 32, Color(Color(1.0, 0.62, 0.26) * 0.8, 1.0))
	for part: Vector3 in [Vector3(22, 2, 0.9), Vector3(36, -3, 1.1), Vector3(52, -8, 1.3), Vector3(70, -14, 1.5)]:
		mantle.torus(Surface.GLOW, Vector3(0, part.y, 0), part.x, part.z, Color(EMBER, 1.0), 60)
		_ring_wall(part.x + 1.6, part.x + 9.0, part.y + 0.8, 5.0, DARK * 0.7)
		for k in 6:
			g.add_lamp(LevelGeometry.polar(part.x + 3.0, TAU * k / 6.0, part.y + 6.0), EMBER, 420.0, 40.0)
	for k in 10:
		var a := TAU * k / 10.0
		works.beam(LevelGeometry.polar(15.0, a, 0.0), LevelGeometry.polar(82.0, a, -14.0), 2.6, HULL * 0.5, false, Surface.ARMOR)
		mantle.bastion(LevelGeometry.polar(64.0, a + 0.3, -20.0), atan2(-cos(a + 0.3), -sin(a + 0.3)), Vector3(9, 26, 9), EMBER, DARK)
	# Glut dahinter: nach außen dunkler, weit über den Schacht hinaus, damit kein Rand bleibt
	var glow := 0.34
	for part: Vector2 in [Vector2(0, 30), Vector2(30, 48), Vector2(48, 66), Vector2(66, 84), Vector2(84, 110), Vector2(110, 260)]:
		for i in AROUND:
			var a := TAU * i / AROUND
			var b := TAU * (i + 1) / AROUND
			g.quad(Surface.GLOW, LevelGeometry.polar(part.y, a, -22.0), LevelGeometry.polar(maxf(part.x, 0.1), a, -22.0), LevelGeometry.polar(maxf(part.x, 0.1), b, -22.0), LevelGeometry.polar(part.y, b, -22.0), Color(EMBER * glow, 1.0), 60.0)
		glow *= 0.62

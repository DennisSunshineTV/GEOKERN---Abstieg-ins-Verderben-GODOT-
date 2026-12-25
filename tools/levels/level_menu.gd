extends RefCounted
## Kulisse des Hauptmenüs: eine Straße durch die Ruinenstadt, die in die Abendsonne
## führt. Gebaut für eine Kamera um (0, 1,3, 0) mit Blick nach -Z. Links bleibt es dunkel,
## dort steht das Menü, rechts vorn die Figur.
##
## godot --headless --path . --script res://tools/bake_level.gd -- menu

const TARGET := "res://src/ui/main_menu/stage/menu_city.scn"
const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
## Auf dem Bohrturm am Nullpunkt sitzen die Lichter der Bühne (siehe MenuStage).
const DERRICK := Vector3(8.0, 0.0, -176.0)

var g: LevelGeometry
var kit: LevelKit
var ruins: LevelRuins
var works: LevelIndustry
var nature: LevelNature


func build(geometry: LevelGeometry, baker: LevelBaker) -> void:
	g = geometry
	g.random.seed = 5
	kit = LevelKit.new(g)
	ruins = LevelRuins.new(g, kit)
	works = LevelIndustry.new(g, kit)
	nature = kit.nature
	baker.wet = 1.0
	baker.damp = 0.16
	baker.min_sky = 0.10
	baker.lamp_scale = 1.4
	baker.ground_cover = Color(0.235, 0.22, 0.13, 0.55)
	baker.cover_area = Rect2i(-8, -8, 16, 16)
	baker.probes = [[Vector3(0, 9, -34), Vector3(46, 24, 90), 2.2]]
	_street()
	_wrecks()
	_city()
	_derrick()
	_growth()


static func _road_x(z: float) -> float:
	return sin(z * 0.035) * 1.6 - 0.6


func _street() -> void:
	g.quad(Surface.SOIL, Vector3(-46, 0, 12), Vector3(46, 0, 12), Vector3(46, 0, -120), Vector3(-46, 0, -120))
	for k in 30:
		var z := 10.0 - k * 4.0
		var a := _road_x(z)
		var b := _road_x(z - 4.0)
		var left := 4.6 + sin(k * 1.7) * 0.7
		var left_next := 4.6 + sin((k + 1) * 1.7) * 0.7
		var right := 5.0 + sin(k * 2.3 + 1.0) * 0.8
		var right_next := 5.0 + sin((k + 1) * 2.3 + 1.0) * 0.8
		g.quad(Surface.ASPHALT, Vector3(a - left, 0, z), Vector3(a + right, 0, z), Vector3(b + right_next, 0, z - 4.0), Vector3(b - left_next, 0, z - 4.0))
	for side: float in [-0.16, 0.16]:
		var line := PackedVector3Array()
		for k in 28:
			line.append(Vector3(_road_x(8.0 - k * 4.0) + side, 0, 8.0 - k * 4.0))
		kit.paint_line(line, 0.12)
	# Bordstein rechts, teils verschoben
	for k in 26:
		var z := 2.0 - k * 2.6
		if k % 7 == 5:
			continue
		g.push(Vector3(_road_x(z) + 5.9 + g.random.randf_range(-0.1, 0.1), 0.05, z), g.random.randf_range(-0.05, 0.05))
		g.box(Surface.CONCRETE, Vector3.ZERO, Vector3(0.32, 0.30, 2.5), 0.05, false, LIGHT)
		g.pop()


func _wrecks() -> void:
	ruins.car(Vector3(-3.9, 0, -9.5), 0.42, 2)
	ruins.car(Vector3(4.6, 0, -14.0), 2.75, 0)
	ruins.car(Vector3(-2.4, 0, -25.0), -0.5, 3)
	ruins.car(Vector3(3.8, 0, -33.0), 0.9, 4, true)
	ruins.car(Vector3(-6.4, 0, -38.0), 1.9, 1)
	for z: float in [-12.0, -31.0, -52.0]:
		ruins.lamp_post(Vector3(_road_x(z) - 6.2, 0, z), PI * 0.5, 7.5, 0.05 + 0.1 * absf(sin(z)))
	ruins.signpost(LevelRuins.Sign.TO_GATE, Vector3(-6.6, 0, -13.5), 0.4, 2.6, 1.7)
	kit.barrier(Vector3(2.2, 0, -19.0), 0.25, 3.2, 1.05)
	kit.barrier(Vector3(-0.9, 0, -20.2), -0.12, 3.2, 1.05)
	for p: Array in [[-6.8, -4.6, 2.2, 18, 0.9], [6.8, -6.8, 2.4, 22, 1.2], [7.4, -20.0, 3.4, 26, 1.6], [-7.5, -28.0, 3.6, 24, 1.8]]:
		kit.rubble(Vector3(p[0], 0, p[1]), p[2], p[3], p[4])
	ruins.rebar(Vector3(6.2, 0.6, -7.2), 0.4, 1.6, 7)


func _city() -> void:
	# Links die nahe Fassade im Schatten, rechts die Hochstraße, dazwischen freier Blick
	kit.facade(Vector3(-11.5, 0, -17.0), PI * 0.5, 38, 15, 9, 4, 0.0, 0.9)
	ruins.tower(Vector3(-20, 0, -52), 0.12, Vector3(18, 40, 18), 0.6, 3)
	ruins.overpass([Vector3(36, 9.0, -14), Vector3(27, 9.0, -38), Vector3(14, 9.0, -64), Vector3(-8, 9.0, -86), Vector3(-36, 9.2, -98)], 8.5, [4, 5])
	var index := 10
	# x, z, Breite, Höhe, Tiefe, Zerstörung
	for s: Array in [[27, -58, 17, 44, 17, 0.55], [46, -92, 22, 66, 20, 0.45], [24, -118, 18, 56, 18, 0.7], [40, -160, 22, 78, 20, 0.5],
			[-38, -104, 20, 62, 20, 0.65], [-26, -140, 18, 50, 18, 0.8], [-52, -160, 22, 84, 22, 0.4], [-17, -196, 18, 58, 18, 0.75], [68, -128, 22, 60, 20, 0.7]]:
		index += 1
		ruins.tower(Vector3(s[0], 0, s[1]), g.random.randf_range(-0.3, 0.3), Vector3(s[2], s[3], s[4]), s[5], index)
	ruins.decal(LevelRuins.Sign.GEOKERN, Vector3(16.8, 8.2, -34.6), -0.62, 7.0)
	kit.banner(Vector3(17.6, 9.3, -32.0), -0.6, 3.6, 5.4, LevelRuins.Sign.CORE_BANNER)
	kit.banner(Vector3(-10.4, 11.0, -14.0), PI * 0.5, 4.6, 5.8, LevelRuins.Sign.CORE_BANNER)


## Der Bohrturm am Nullpunkt, wo der Abstieg beginnt.
func _derrick() -> void:
	g.push(DERRICK)
	var height := 58.0
	var levels := 9
	for k in levels:
		var low := k * height / levels
		var high := (k + 1) * height / levels
		var wide := lerpf(8.0, 2.0, low / height)
		var thin := lerpf(8.0, 2.0, high / height)
		for m in 4:
			var a := Vector3(wide, low, 0).rotated(Vector3.UP, PI * 0.25 + m * PI * 0.5)
			var b := Vector3(thin, high, 0).rotated(Vector3.UP, PI * 0.25 + m * PI * 0.5)
			var c := Vector3(thin, high, 0).rotated(Vector3.UP, PI * 0.25 + (m + 1) * PI * 0.5)
			works.beam(a, b, 0.7)
			works.beam(b, c, 0.4)
			works.beam(a, c, 0.3)
	g.box(Surface.STEEL, Vector3(0, height + 1.4, 0), Vector3(6, 2.8, 6), 0.1, false, DARK)
	g.box(Surface.CONCRETE, Vector3(0, 4, 0), Vector3(30, 8, 22), 0.2, false)
	g.pop()


func _growth() -> void:
	var road := func(x: float, z: float) -> float:
		var away := absf(x - _road_x(z))
		return smoothstep(3.0, 6.5, away) * float(x > -10.5)
	nature.meadow(Rect2(-11, -64, 34, 68), 3600, road)
	# Halme dicht vor der Kamera geben Tiefe
	for p: Array in [[-1.9, -2.3, 0.5, 6], [-2.6, -3.0, 0.6, 8], [-3.6, -4.2, 0.9, 12], [2.9, -3.2, 0.5, 7], [3.4, -4.6, 0.8, 10], [-1.3, -5.6, 0.4, 4]]:
		nature.tuft(Vector3(p[0], 0, p[1]), p[2], p[3], 0.95)
	for k in 26:
		var x := nature.random.randf_range(-10.0, 18.0)
		var z := nature.random.randf_range(-60.0, -7.0)
		if road.call(x, z) > 0.8:
			nature.bush(Vector3(x, 0, z), nature.random.randf_range(1.2, 2.4), k % 6 == 0)
	for t: Array in [[-8.6, -20.0, 8.0, false], [10.5, -19.0, 8.5, true], [15.0, -40.0, 9.0, false], [-8.2, -46.0, 8.0, true]]:
		nature.tree(Vector3(t[0], 0, t[1]), t[2], t[3])
	for k in 34:
		var z := nature.random.randf_range(-40.0, 2.0)
		nature.carpet(Vector3(_road_x(z) + nature.random.randf_range(-5.0, 5.0), 0, z), nature.random.randf_range(1.0, 2.0), LevelNature.Plant.LITTER if k % 3 else LevelNature.Plant.CREEPER)
	nature.ivy(Vector3(-11.3, 0, 1.0), Vector3(-11.3, 0, -35.0), 12.0, Vector3.RIGHT, 0.85)
	nature.hang(Vector3(-11.2, 14.6, 1.0), Vector3(-11.2, 14.6, -35.0), Vector3.RIGHT, 5.0, 0.6)

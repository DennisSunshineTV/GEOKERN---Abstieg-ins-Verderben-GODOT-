class_name BossModelsAbyss
extends RefCounted
## Endgegner der tiefsten Anlagen (Level 35–40) und die Geräte in ihren Arenen.

const Finish := MeshSculptor.Finish
const DARK := Color(0.13, 0.135, 0.15)
const STEEL := Color(0.40, 0.41, 0.43)
const YELLOW := Color(0.60, 0.42, 0.11)
const RED := Color(1.0, 0.20, 0.09)
const BLUE := Color(0.30, 0.66, 1.0)
const VIOLET := Color(0.66, 0.36, 1.0)
const TEAL := Color(0.15, 0.88, 0.86)
const COPPER := Color(0.52, 0.29, 0.16)

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_ring_crane()
	_slide_slab()
	_compressor()
	_field_splitter()
	_scrap()
	_field_pole()
	_shadow_lens()
	_light_pylon()
	_lock_archon()
	_shield_drone()
	_descent_keeper()
	_ward_module()


func _lamp(color: Color) -> Finish:
	return Finish.new(color, 0.0, 0.3, 1.0)


## 35 Ringkran: hängt mit seinem Laufwagen an der Ringschiene. Ursprung ist die Kanzel.
func _ring_crane() -> void:
	var m := ModelBuilder.new("RingCrane")
	var k := MachineKit.new(m, YELLOW, DARK, STEEL, Color(1.0, 0.32, 0.12))
	# Laufwagen, umgreift die Schiene bei y = 0
	m.part("Trolley", Vector3(0, 7.0, 0))
	for z: float in [-1.0, 1.0]:
		m.box(Vector3(0, 0.1, z * 1.05), Vector3(4.6, 1.5, 0.5), k.shell, Vector3.ZERO, Vector2(0.86, 1.0), 0.1)
		m.box(Vector3(0, 0.1, z * 1.34), Vector3(3.2, 0.7, 0.12), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
		for x: float in [-1.5, 0.0, 1.5]:
			m.tube(Vector3(x, 0.75, z * 0.75), Vector3(x, 0.75, z * 0.42), 0.42, k.trim, 0.42, 14)
			m.box(Vector3(x, 0.12, z * 1.42), Vector3(0.34, 0.14, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, -0.85, 0), Vector3(3.4, 0.6, 2.8), k.frame, Vector3.ZERO, Vector2(1.2, 1.1), 0.1)
	m.tube(Vector3(0, -1.1, 0), Vector3(0, -1.7, 0), 0.95, k.trim, 0.85, 18)
	# Teleskopmast zwischen Laufwagen und Kanzel
	m.part("Mast", Vector3(0, 0, 0))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			m.box(Vector3(x * 0.62, 3.6, z * 0.62), Vector3(0.24, 4.6, 0.24), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
	for j in 4:
		var y := 1.7 + j * 1.15
		for turn in 4:
			var spin := Basis(Vector3.UP, turn * PI * 0.5)
			m.tube(spin * Vector3(-0.62, y, 0.62), spin * Vector3(0.62, y + 1.05, 0.62), 0.06, k.frame, 0.06, 6)
	m.hose(PackedVector3Array([Vector3(0.9, 5.6, 0.4), Vector3(1.3, 3.8, 0.8), Vector3(1.0, 1.4, 0.9)]), 0.1, k.frame)
	m.hose(PackedVector3Array([Vector3(-0.9, 5.6, 0.4), Vector3(-1.4, 3.4, 0.7), Vector3(-1.0, 1.4, 0.9)]), 0.08, k.trim)
	# Kanzel
	m.part("Body")
	m.lathe(Transform3D(Basis(), Vector3(0, 0.7, 0)), [Vector2(0, 0), Vector2(1.5, 0), Vector2(1.6, 0.25), Vector2(1.1, 0.7), Vector2(0, 0.75)], k.trim, 20)
	m.box(Vector3(0, -0.2, 0.1), Vector3(3.3, 1.9, 2.7), k.shell, Vector3.ZERO, Vector2(0.92, 0.9), 0.16)
	m.box(Vector3(0, -1.25, 0.1), Vector3(2.5, 0.7, 2.2), k.frame, Vector3.ZERO, Vector2(1.2, 1.15), 0.12)
	m.box(Vector3(0, 0.05, -1.35), Vector3(2.3, 1.0, 0.5), k.frame, Vector3(0.16, 0, 0), Vector2(0.9, 0.9), 0.1)
	var pane := Finish.new(Color(0.05, 0.08, 0.10), 0.7, 0.16)
	m.box(Vector3(0, 0.15, -1.58), Vector3(1.9, 0.62, 0.12), pane, Vector3(0.16, 0, 0), Vector2.ONE, 0.04)
	for x: float in [-0.62, 0.0, 0.62]:
		k.eye(Vector3(x, -0.62, -1.5), 0.2)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.72, 0.1, 0.2), Vector3(0.3, 1.3, 1.8), k.frame, Vector3.ZERO, Vector2(0.9, 0.85), 0.08)
		m.tube(Vector3(side * 1.6, 0.55, -0.7), Vector3(side * 2.2, 0.55, -0.7), 0.62, k.trim, 0.62, 16)
		m.box(Vector3(side * 1.2, 0.86, 1.0), Vector3(0.2, 0.2, 0.2), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	# Gegengewicht mit Seilwinde, dahinter der Antriebskern
	m.box(Vector3(0, -0.1, 2.05), Vector3(2.5, 1.5, 1.3), k.frame, Vector3.ZERO, Vector2(0.95, 0.9), 0.12)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 1.25, -0.1, 2.2), Vector3(side * 1.6, -0.1, 2.2), 0.66, k.trim, 0.66, 16)
	m.ball(Vector3(0, -0.15, 2.75), Vector3(0.62, 0.62, 0.42), k.glow, Vector3.ZERO, -1, 1, 14, 8)
	m.marker("Core", Vector3(0, -0.15, 2.9))
	m.marker("Muzzle", Vector3(0, -0.62, -1.9))
	for side: float in [-1.0, 1.0]:
		var id := "L" if side < 0.0 else "R"
		m.part("Hatch" + id, Vector3(side * 0.72, -0.15, 2.85), "Body")
		m.box(Vector3(side * -0.36, 0, 0.06), Vector3(0.74, 1.35, 0.16), k.shell, Vector3.ZERO, Vector2(0.95, 1), 0.05)
		m.box(Vector3(side * -0.36, 0, 0.16), Vector3(0.2, 0.8, 0.05), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	for side in 2:
		k.limb("Arm%d" % side, 3.3, 3.5, 0.74, &"none", 0.86)
		m.tube(Vector3(0, 0.2, 0), Vector3(0, -0.6, 0), 0.52, k.frame, 0.62, 14)
		for j in 3:
			var out := Basis(Vector3.UP, TAU * j / 3.0) * Vector3.FORWARD
			var yaw := Vector3(0, TAU * j / 3.0, 0)
			m.box(out * 0.62 + Vector3(0, -0.95, 0), Vector3(0.42, 0.9, 0.34), k.shell, yaw + Vector3(-0.35, 0, 0), Vector2.ONE, 0.07)
			m.spike(out * 0.86 + Vector3(0, -1.25, 0), out * 0.20 + Vector3(0, -2.35, 0), 0.40, out, k.trim)
		m.ball(Vector3(0, -0.75, 0), Vector3.ONE * 0.34, k.glow, Vector3.ZERO, -1, 1, 10, 6)
	m.save(_folder + "ring_crane.scn")


## Wartungsplattform in der Ringkran-Arena, 5,2 m im Quadrat, 1 m hoch.
func _slide_slab() -> void:
	var m := ModelBuilder.new("SlideSlab")
	var k := MachineKit.new(m, Color(0.34, 0.35, 0.37), DARK, YELLOW, Color(1.0, 0.45, 0.12))
	m.part("Body")
	m.box(Vector3(0, 0.55, 0), Vector3(5.0, 0.66, 5.0), k.frame, Vector3.ZERO, Vector2.ONE, 0.08)
	m.box(Vector3(0, 0.90, 0), Vector3(5.2, 0.20, 5.2), k.shell, Vector3.ZERO, Vector2.ONE, 0.05)
	m.box(Vector3(0, 0.12, 0), Vector3(4.2, 0.24, 4.2), k.frame, Vector3.ZERO, Vector2.ONE, 0.06)
	for turn in 4:
		var angle := turn * PI * 0.5
		var spin := Basis(Vector3.UP, angle)
		var yaw := Vector3(0, angle, 0)
		for j in 5:
			m.box(spin * Vector3(-2.0 + j, 0.90, 2.61), Vector3(0.5, 0.17, 0.03), k.trim, yaw, Vector2.ONE, 0.01)
		m.box(spin * Vector3(0, 0.48, 2.52), Vector3(2.0, 0.10, 0.05), k.glow, yaw, Vector2.ONE, 0.015)
		for x: float in [-1.9, 1.9]:
			m.box(spin * Vector3(x, 0.45, 2.5), Vector3(0.5, 0.5, 0.3), k.trim, yaw, Vector2.ONE, 0.05)
		m.torus(ModelBuilder.facing(spin * Vector3(0, 0.62, 2.72), spin * Vector3.RIGHT), 0.24, 0.07, k.trim, 14, 5)
		m.box(spin * Vector3(1.35, 1.005, 1.35), Vector3(1.9, 0.02, 1.9), k.frame, yaw, Vector2.ONE, 0.01)
	m.save(_folder + "slide_slab.scn")


## 36 Kompressionsläufer: gedrungener Vierbeiner, der Rumpf ist ein Druckkessel.
func _compressor() -> void:
	var m := ModelBuilder.new("Compressor")
	var k := MachineKit.new(m, Color(0.47, 0.48, 0.49), DARK, Color(0.58, 0.44, 0.14), BLUE)
	var eye := _lamp(RED)
	m.part("Body")
	# Kessel liegt längs, vorn höher als hinten
	m.lathe(ModelBuilder.facing(Vector3(0, 0.15, 1.9), Vector3(0, 0.12, -1).normalized()), [Vector2(0, 0), Vector2(0.75, 0.06), Vector2(1.05, 0.5), Vector2(1.18, 1.2), Vector2(1.34, 2.4), Vector2(1.30, 3.1), Vector2(0.9, 3.6), Vector2(0, 3.7)], k.frame, 20)
	for z: float in [-1.05, -0.1, 0.85]:
		m.torus(ModelBuilder.facing(Vector3(0, 0.3 - z * 0.12, z), Vector3.FORWARD), 1.32 - z * 0.08, 0.1, k.trim, 26, 6)
	m.box(Vector3(0, 1.15, -0.75), Vector3(2.5, 0.8, 1.9), k.shell, Vector3(-0.12, 0, 0), Vector2(0.72, 0.8), 0.2)
	m.box(Vector3(0, 0.95, 0.85), Vector3(1.7, 0.55, 1.6), k.shell, Vector3(0.12, 0, 0), Vector2(0.75, 0.8), 0.14)
	m.box(Vector3(0, -0.85, -0.1), Vector3(1.5, 0.5, 2.6), k.shell, Vector3.ZERO, Vector2(1.25, 1.1), 0.12)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.45, 0.75, -1.05), Vector3(0.95, 1.15, 1.35), k.shell, Vector3(0, 0, side * -0.25), Vector2(0.75, 0.8), 0.18)
		m.box(Vector3(side * 1.82, 0.85, -1.05), Vector3(0.12, 0.6, 0.7), k.trim, Vector3(0, 0, side * -0.25), Vector2.ONE, 0.04)
		m.box(Vector3(side * 1.2, 0.35, 1.35), Vector3(0.8, 0.95, 1.0), k.shell, Vector3(0, 0, side * -0.2), Vector2(0.8, 0.8), 0.14)
		# Kern hinter der Klappe
		m.ball(Vector3(side * 1.08, 0.2, 0.2), Vector3(0.34, 0.46, 0.52), k.glow, Vector3.ZERO, -1, 1, 12, 8)
		m.hose(PackedVector3Array([Vector3(side * 0.9, 1.3, 0.2), Vector3(side * 1.2, 1.5, 0.7), Vector3(side * 0.7, 1.2, 1.5)]), 0.09, k.frame)
		m.tube(Vector3(side * 0.52, 1.1, 1.3), Vector3(side * 0.62, 1.75, 1.65), 0.2, k.frame, 0.26, 12)
		m.marker("Vent%d" % (0 if side < 0.0 else 1), Vector3(side * 0.64, 1.9, 1.72))
		m.marker("Core%d" % (0 if side < 0.0 else 1), Vector3(side * 1.2, 0.2, 0.2))
	# Manometer auf dem Rücken
	m.lathe(ModelBuilder.facing(Vector3(0, 1.32, 1.15), Vector3(0, 0.7, 1).normalized()), [Vector2(0.42, 0), Vector2(0.46, 0.14), Vector2(0.38, 0.2), Vector2(0, 0.16)], k.trim, 18)
	m.torus(ModelBuilder.facing(Vector3(0, 1.45, 1.33), Vector3(0, 0.7, 1).normalized()), 0.28, 0.035, k.glow, 20, 5)
	m.part("Head", Vector3(0, 0.35, -1.75), "Body")
	m.box(Vector3(0, 0, -0.35), Vector3(1.15, 0.8, 0.95), k.shell, Vector3(0.12, 0, 0), Vector2(0.75, 0.8), 0.14)
	m.box(Vector3(0, -0.42, -0.42), Vector3(0.85, 0.36, 0.85), k.frame, Vector3(-0.1, 0, 0), Vector2(1.1, 1.0), 0.08)
	m.box(Vector3(0, 0.34, -0.55), Vector3(1.0, 0.16, 0.5), k.trim, Vector3(0.22, 0, 0), Vector2(0.9, 0.8), 0.04)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.28, 0.1, -0.86), Vector3(0.28, 0.13, 0.08), eye, Vector3(0, 0, side * 0.24), Vector2.ONE, 0.03)
		m.box(Vector3(side * 0.2, -0.45, -0.86), Vector3(0.08, 0.22, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.marker("Muzzle", Vector3(0, -0.3, -1.1))
	for side in 2:
		var s := -1.0 if side == 0 else 1.0
		m.part("Flap%d" % side, Vector3(s * 1.22, 0.85, 0.2), "Body")
		m.box(Vector3(s * 0.16, -0.6, 0), Vector3(0.18, 1.3, 1.35), k.shell, Vector3(0, 0, s * 0.10), Vector2(0.95, 0.9), 0.06)
		m.box(Vector3(s * 0.28, -0.6, 0), Vector3(0.06, 0.8, 0.8), k.trim, Vector3(0, 0, s * 0.10), Vector2.ONE, 0.02)
	for j in 4:
		k.limb("Leg%d" % j, 1.2, 1.3, 0.86 if j < 2 else 0.7, &"pad", 1.12)
	m.save(_folder + "compressor.scn")


## Sichel aus Plattenstücken, um den Ursprung in der XY-Ebene, offen nach -X.
func _crescent(m: ModelBuilder, k: MachineKit, radius: float, reach: float, side: float) -> void:
	var count := 11
	for j in count:
		var t := float(j) / (count - 1) * 2.0 - 1.0
		var a := t * reach
		var out := Vector3(cos(a) * side, sin(a), 0)
		var wide := lerpf(1.05, 0.16, pow(absf(t), 1.4))
		var length := radius * reach * 2.0 / (count - 1) * 1.12
		var roll := Vector3(0, 0, a if side > 0.0 else PI - a)
		m.box(out * radius, Vector3(wide, length, 0.36 * (1.1 - absf(t) * 0.5)), k.shell, roll, Vector2.ONE, 0.05)
		if absf(t) < 0.8:
			m.box(out * (radius - wide * 0.52), Vector3(0.10, length * 0.86, 0.22), k.glow, roll, Vector2.ONE, 0.02)
			if j % 2 == 0:
				m.box(out * (radius + wide * 0.30), Vector3(0.24, length * 0.6, 0.46), k.trim, roll, Vector2.ONE, 0.04)
	for end: float in [-1.0, 1.0]:
		var a := reach * end
		var tip := Vector3(cos(a) * side, sin(a), 0) * radius
		var along := Vector3(-sin(a) * side, cos(a), 0) * end
		m.spike(tip, tip + along * 1.1 - tip.normalized() * 0.35, 0.22, tip.normalized(), k.trim)


## 37 Feldspalter: violetter Kern mit Klauen zwischen zwei Sichelhälften.
func _field_splitter() -> void:
	var m := ModelBuilder.new("FieldSplitter")
	var k := MachineKit.new(m, Color(0.25, 0.25, 0.29), DARK, COPPER, VIOLET)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.86, k.glow, Vector3.ZERO, -1, 1, 20, 12)
	for tilt: float in [0.0, PI / 3.0, -PI / 3.0]:
		m.torus(Transform3D(Basis(Vector3.BACK, tilt), Vector3.ZERO), 1.08, 0.10, k.frame, 28, 6)
	for y: float in [-1.0, 1.0]:
		m.lathe(Transform3D(Basis(Vector3.RIGHT, 0.0 if y > 0.0 else PI), Vector3(0, y * 0.7, 0)), [Vector2(1.0, 0), Vector2(1.12, 0.2), Vector2(0.8, 0.62), Vector2(0.4, 0.8), Vector2(0, 0.85)], k.shell, 18)
		m.spike(Vector3(0, y * 1.4, 0), Vector3(0, y * 2.7, 0), 0.34, Vector3.BACK, k.trim)
		m.torus(Transform3D(Basis(), Vector3(0, y * 1.2, 0)), 0.72, 0.09, k.trim, 22, 5)
	for j in 4:
		var a := PI * 0.25 + PI * 0.5 * j
		var out := Vector3(cos(a), sin(a), 0)
		m.box(out * 1.2 + Vector3(0, 0, -0.1), Vector3(0.42, 0.6, 0.6), k.frame, Vector3(0, 0, a), Vector2.ONE, 0.08)
		m.spike(out * 1.25 + Vector3(0, 0, -0.3), out * 0.72 + Vector3(0, 0, -1.85), 0.34, out, k.shell)
		m.spike(out * 1.2 + Vector3(0, 0, 0.3), out * 0.9 + Vector3(0, 0, 1.4), 0.26, out, k.trim)
	k.eye(Vector3(0, 0, -0.95), 0.34)
	m.marker("Muzzle", Vector3(0, 0, -1.7))
	for side in 2:
		m.part("Crescent%d" % side)
		_crescent(m, k, 2.55, 1.12, -1.0 if side == 0 else 1.0)
	m.save(_folder + "field_splitter.scn")


## Schrottteile, die der Feldspalter an sich zieht.
func _scrap() -> void:
	var m := ModelBuilder.new("ScrapPlate")
	var k := MachineKit.new(m, Color(0.33, 0.30, 0.28), DARK, Color(0.36, 0.22, 0.14), VIOLET)
	m.part("Body")
	m.prism(Transform3D.IDENTITY, [Vector2(-1.0, -0.8), Vector2(0.7, -1.0), Vector2(1.1, 0.1), Vector2(0.5, 0.9), Vector2(-0.6, 1.0), Vector2(-1.1, 0.2)], 0.22, k.shell, 0.04)
	m.box(Vector3(-0.2, 0.1, -0.14), Vector3(1.4, 0.16, 0.14), k.trim, Vector3(0, 0, 0.5), Vector2.ONE, 0.03)
	m.box(Vector3(0.3, -0.3, 0.16), Vector3(0.9, 0.14, 0.2), k.frame, Vector3(0.1, 0, -0.4), Vector2.ONE, 0.03)
	m.box(Vector3(0.05, 0.05, -0.13), Vector3(0.12, 1.1, 0.04), k.glow, Vector3(0, 0, 0.35), Vector2.ONE, 0.01)
	m.save(_folder + "scrap_plate.scn")

	m = ModelBuilder.new("ScrapBeam")
	k = MachineKit.new(m, Color(0.30, 0.29, 0.28), DARK, Color(0.42, 0.30, 0.10), VIOLET)
	m.part("Body")
	for x: float in [-0.24, 0.24]:
		m.box(Vector3(x, 0, 0), Vector3(0.12, 2.3, 0.5), k.shell, Vector3(0, 0, 0.05 * signf(x)), Vector2.ONE, 0.02)
	m.box(Vector3.ZERO, Vector3(0.44, 2.2, 0.10), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0.5, 0.6, 0), Vector3(0.9, 0.6, 0.14), k.shell, Vector3(0.2, 0.3, 0.3), Vector2(0.7, 1), 0.03)
	m.box(Vector3(0, -0.2, -0.26), Vector3(0.10, 1.2, 0.04), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.save(_folder + "scrap_beam.scn")


## Feldgenerator mit Umpolhebel. Bedienseite ist +Z.
func _field_pole() -> void:
	var m := ModelBuilder.new("FieldPole")
	var k := MachineKit.new(m, Color(0.33, 0.34, 0.37), DARK, COPPER, VIOLET)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.05, 0), Vector2(1.05, 0.22), Vector2(0.8, 0.42), Vector2(0.62, 0.6), Vector2(0, 0.6)], k.frame, 16)
	m.tube(Vector3(0, 0.5, 0), Vector3(0, 3.1, 0), 0.34, k.frame, 0.30, 14)
	for j in 9:
		m.torus(Transform3D(Basis(), Vector3(0, 0.85 + j * 0.2, 0)), 0.46, 0.10, k.trim, 22, 6)
	for a in 3:
		var spin := Basis(Vector3.UP, TAU * (a + 0.5) / 3.0)
		m.box(spin * Vector3(0, 1.6, 0.66), Vector3(0.2, 2.2, 0.16), k.shell, Vector3(0, TAU * (a + 0.5) / 3.0, 0), Vector2.ONE, 0.03)
	m.lathe(Transform3D(Basis(), Vector3(0, 2.8, 0)), [Vector2(0, 0), Vector2(0.75, 0), Vector2(0.8, 0.18), Vector2(0.4, 0.42), Vector2(0, 0.45)], k.shell, 16)
	m.box(Vector3(0, 0.95, 0.78), Vector3(0.62, 0.62, 0.36), k.shell, Vector3(-0.25, 0, 0), Vector2(0.9, 0.9), 0.05)
	m.box(Vector3(0, 1.02, 0.97), Vector3(0.42, 0.34, 0.05), k.glow, Vector3(-0.25, 0, 0), Vector2.ONE, 0.02)
	m.part("Ring", Vector3(0, 3.7, 0))
	m.ball(Vector3.ZERO, Vector3.ONE * 0.32, k.glow, Vector3.ZERO, -1, 1, 14, 8)
	m.torus(Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3.ZERO), 0.62, 0.06, k.trim, 24, 6)
	m.torus(Transform3D(Basis(Vector3.RIGHT, -0.6), Vector3.ZERO), 0.48, 0.045, k.glow, 22, 5)
	m.save(_folder + "field_pole.scn")


## Gebogenes Sensenbein aus zwei Teilen.
func _scythe(m: ModelBuilder, k: MachineKit, name: String, upper: float, lower: float) -> void:
	m.part(name + "Upper")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.30, k.frame, Vector3.ZERO, -1, 1, 10, 6)
	m.box(Vector3(0, -upper * 0.5, 0), Vector3(0.26, upper * 0.92, 0.36), k.shell, Vector3.ZERO, Vector2(1.3, 1.3), 0.06)
	m.box(Vector3(0, -upper * 0.5, -0.20), Vector3(0.10, upper * 0.6, 0.06), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	m.part(name + "Lower")
	m.tube(Vector3(-0.2, 0, 0), Vector3(0.2, 0, 0), 0.24, k.frame, 0.24, 12)
	m.box(Vector3(0, -lower * 0.22, 0), Vector3(0.22, lower * 0.46, 0.42), k.shell, Vector3.ZERO, Vector2(1.2, 1.3), 0.05)
	m.spike(Vector3(0, -lower * 0.36, 0.02), Vector3(0, -lower, 0), 0.34, Vector3.BACK, k.trim)
	m.part(name + "Foot")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.07, k.trim, Vector3.ZERO, -1, 1, 8, 5)


## 38 Schattenlinse: runder Rumpf mit einem einzigen großen Auge und sechs Sensenbeinen.
func _shadow_lens() -> void:
	var m := ModelBuilder.new("ShadowLens")
	var k := MachineKit.new(m, Color(0.13, 0.135, 0.145), Color(0.07, 0.07, 0.08), Color(0.30, 0.31, 0.33), RED)
	m.part("Body")
	m.ball(Vector3(0, 0.1, 0.1), Vector3(1.35, 1.05, 1.45), k.shell, Vector3.ZERO, -1, 1, 22, 12)
	m.torus(Transform3D(Basis(), Vector3(0, 0.05, 0.1)), 1.42, 0.13, k.frame, 32, 6)
	for j in 5:
		var a := -1.0 + j * 0.5
		m.box(Vector3(sin(a) * 0.95, 0.95 - absf(a) * 0.28, 0.35 + cos(a) * 0.55), Vector3(0.24, 0.12, 0.9), k.frame, Vector3(0.35, -a * 0.5, -a * 0.5), Vector2(0.7, 0.8), 0.03)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.05, 0.55, -0.3), Vector3(0.12, 0.34, 0.9), k.trim, Vector3(0, side * 0.35, side * 0.5), Vector2(0.8, 0.8), 0.03)
		m.tube(Vector3(side * 0.5, 0.95, 0.7), Vector3(side * 0.95, 2.0, 1.2), 0.035, k.frame, 0.012, 6)
	m.part("Lens", Vector3(0, 0.05, -0.95), "Body")
	m.lathe(ModelBuilder.facing(Vector3(0, 0, 0.35), Vector3.FORWARD), [Vector2(0.95, 0), Vector2(1.02, 0.4), Vector2(0.92, 0.66), Vector2(0.74, 0.72), Vector2(0.68, 0.5), Vector2(0, 0.42)], k.frame, 26)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.36), Vector3.FORWARD), 0.8, 0.055, k.trim, 28, 6)
	m.ball(Vector3(0, 0, -0.08), Vector3(0.62, 0.62, 0.36), k.glow, Vector3.ZERO, -1, 1, 20, 10)
	for j in 6:
		var a := TAU * j / 6.0
		m.box(Vector3(cos(a) * 0.72, sin(a) * 0.72, -0.3), Vector3(0.34, 0.10, 0.08), k.shell, Vector3(0, 0, a), Vector2.ONE, 0.02)
	m.marker("Muzzle", Vector3(0, 0, -0.6))
	for j in 6:
		_scythe(m, k, "Leg%d" % j, 1.9, 3.0)
	m.save(_folder + "shadow_lens.scn")


## Lichtsender: Dreibein mit drehbarem Strahlerkopf. Bedienseite ist +Z.
func _light_pylon() -> void:
	var m := ModelBuilder.new("LightPylon")
	var k := MachineKit.new(m, Color(0.36, 0.37, 0.38), DARK, Color(0.50, 0.36, 0.12), Color(0.72, 0.95, 1.0))
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(0.8, 0), Vector2(0.8, 0.14), Vector2(0.4, 0.3), Vector2(0, 0.3)], k.frame, 12)
	m.tube(Vector3(0, 0.2, 0), Vector3(0, 3.6, 0), 0.15, k.shell, 0.11, 12)
	for a in 3:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * a / 3.0)
		m.tube(out * 0.92 + Vector3(0, 0.04, 0), Vector3(0, 1.7, 0) + out * 0.1, 0.06, k.trim, 0.06, 8)
	m.box(Vector3(0, 1.0, 0.36), Vector3(0.56, 0.5, 0.26), k.shell, Vector3(-0.3, 0, 0), Vector2(0.9, 0.9), 0.04)
	m.box(Vector3(0, 1.06, 0.51), Vector3(0.38, 0.26, 0.04), k.glow, Vector3(-0.3, 0, 0), Vector2.ONE, 0.015)
	m.part("Ring", Vector3(0, 3.9, 0))
	m.tube(Vector3(0, -0.25, 0), Vector3(0, 0.05, 0), 0.24, k.frame, 0.3, 14)
	for a in 4:
		var turn := TAU * a / 4.0
		var out := Vector3.FORWARD.rotated(Vector3.UP, turn)
		m.lathe(ModelBuilder.facing(out * 0.2 + Vector3(0, 0.24, 0), out + Vector3(0, -0.25, 0)), [Vector2(0.16, 0), Vector2(0.36, 0.34), Vector2(0.40, 0.34), Vector2(0.30, 0.22), Vector2(0, 0.2)], k.shell, 16)
		m.ball(out * 0.44 + Vector3(0, 0.18, 0), Vector3.ONE * 0.24, k.glow, Vector3.ZERO, -1, 1, 12, 7)
	m.lathe(Transform3D(Basis(), Vector3(0, 0.42, 0)), [Vector2(0.55, 0), Vector2(0.5, 0.1), Vector2(0.12, 0.24), Vector2(0, 0.24)], k.shell, 18)
	m.save(_folder + "light_pylon.scn")


## 39 Sperrarchon: schwarzer Ritter mit Turmschild links und Lanze rechts.
func _lock_archon() -> void:
	var m := ModelBuilder.new("LockArchon")
	var k := MachineKit.new(m, Color(0.15, 0.155, 0.17), Color(0.08, 0.08, 0.09), Color(0.36, 0.33, 0.29), RED)
	BossModels.mech_torso(m, k, Vector3(2.7, 1.9, 1.5), 0.85)
	# Kern hinter der Rückenplatte
	m.ball(Vector3(0, 1.55, 1.0), Vector3(0.46, 0.52, 0.3), k.glow, Vector3.ZERO, -1, 1, 14, 8)
	m.marker("Core", Vector3(0, 1.55, 1.15))
	for side: float in [-1.0, 1.0]:
		for j in 3:
			m.box(Vector3(side * (1.55 + j * 0.16), 2.30 - j * 0.30, 0), Vector3(1.25 - j * 0.12, 0.22, 1.35 - j * 0.1), k.shell, Vector3(0, 0, side * (-0.28 - j * 0.16)), Vector2(0.85, 0.85), 0.05)
		m.box(Vector3(side * 1.75, 2.40, -0.72), Vector3(0.7, 0.07, 0.06), k.glow, Vector3(0, 0, side * -0.30), Vector2.ONE, 0.02)
		m.box(Vector3(side * 0.42, 0.35, -0.72), Vector3(0.55, 1.1, 0.16), k.shell, Vector3(0.12, 0, side * 0.08), Vector2(0.75, 1), 0.05)
	m.part("Head", Vector3(0, 2.62, -0.1), "Torso")
	m.box(Vector3(0, 0.18, 0), Vector3(0.62, 0.82, 0.78), k.shell, Vector3.ZERO, Vector2(0.7, 0.75), 0.12)
	m.box(Vector3(0, 0.12, -0.36), Vector3(0.46, 0.62, 0.14), k.frame, Vector3(0.1, 0, 0), Vector2(0.9, 1), 0.05)
	m.box(Vector3(0, 0.24, -0.43), Vector3(0.42, 0.07, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, 0.04, -0.43), Vector3(0.07, 0.36, 0.05), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.prism(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.55, 0.05)), [Vector2(-0.45, -0.1), Vector2(0.42, -0.1), Vector2(0.75, 0.5), Vector2(0.1, 0.42), Vector2(-0.35, 0.2)], 0.08, k.trim, 0.02)
	for side in 2:
		k.limb("Leg%d" % side, 1.55, 1.6, 0.74, &"pad")
	k.limb("Arm0", 1.35, 1.25, 0.56, &"hand")
	k.limb("Arm1", 1.35, 1.25, 0.56, &"hand")
	# Turmschild, Außenseite nach -Z
	m.part("Shield")
	m.prism(Transform3D.IDENTITY, [Vector2(-1.15, 1.5), Vector2(-0.8, 1.95), Vector2(0.8, 1.95), Vector2(1.15, 1.5), Vector2(1.15, -1.1), Vector2(0.0, -2.0), Vector2(-1.15, -1.1)], 0.26, k.shell, 0.07)
	m.prism(Transform3D(Basis(), Vector3(0, 0, -0.14)), [Vector2(-0.8, 1.2), Vector2(-0.6, 1.5), Vector2(0.6, 1.5), Vector2(0.8, 1.2), Vector2(0.8, -0.9), Vector2(0.0, -1.5), Vector2(-0.8, -0.9)], 0.12, k.frame, 0.04)
	m.box(Vector3(0, 0.05, -0.24), Vector3(0.12, 2.4, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, 0.55, -0.24), Vector3(1.1, 0.12, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.02, 0.2, -0.16), Vector3(0.2, 2.4, 0.16), k.trim, Vector3.ZERO, Vector2(0.9, 0.9), 0.04)
	# Lanze, Spitze nach -Z
	m.part("Lance")
	m.tube(Vector3(0, 0, 1.5), Vector3(0, 0, -2.6), 0.09, k.trim, 0.07, 10)
	m.lathe(ModelBuilder.facing(Vector3(0, 0, -0.45), Vector3.FORWARD), [Vector2(0.12, -0.2), Vector2(0.42, 0.0), Vector2(0.30, 0.3), Vector2(0.12, 0.8)], k.shell, 14)
	m.spike(Vector3(0, 0, -2.4), Vector3(0, 0, -4.1), 0.34, Vector3.UP, k.shell)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.16, 0, -2.75), Vector3(0.06, 0.12, 0.9), k.glow, Vector3(0, side * 0.10, 0), Vector2.ONE, 0.02)
	m.ball(Vector3(0, 0, 1.55), Vector3.ONE * 0.16, k.frame, Vector3.ZERO, -1, 1, 10, 6)
	m.marker("Muzzle", Vector3(0, 0, -4.2))
	m.save(_folder + "lock_archon.scn")


## Kleine Verteidigungsdrohne mit schwebender Schildplatte vor sich.
func _shield_drone() -> void:
	var m := ModelBuilder.new("ShieldDrone")
	var k := MachineKit.new(m, Color(0.18, 0.185, 0.20), DARK, Color(0.40, 0.37, 0.32), RED)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3(0.42, 0.34, 0.46), k.shell, Vector3.ZERO, -1, 1, 14, 8)
	k.eye(Vector3(0, 0.02, 0.42), 0.15, Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.62, 0.08, 0), Vector3(0.6, 0.10, 0.2), k.frame, Vector3(0, 0, side * 0.15), Vector2.ONE, 0.03)
		k.thruster(Vector3(side * 0.95, 0.05, 0), 0.19)
		m.tube(Vector3(side * 0.25, -0.1, -0.2), Vector3(side * 0.6, -0.1, -0.85), 0.05, k.trim, 0.04, 8)
	m.part("Plate", Vector3(0, 0, -1.0), "Body")
	m.prism(Transform3D.IDENTITY, [Vector2(-1.0, 1.0), Vector2(-0.6, 1.4), Vector2(0.6, 1.4), Vector2(1.0, 1.0), Vector2(1.0, -1.0), Vector2(0.6, -1.4), Vector2(-0.6, -1.4), Vector2(-1.0, -1.0)], 0.18, k.shell, 0.05)
	m.box(Vector3(0, 0, -0.12), Vector3(1.2, 1.9, 0.08), k.frame, Vector3.ZERO, Vector2(0.9, 1), 0.03)
	m.box(Vector3(0, 0, -0.17), Vector3(0.09, 1.7, 0.04), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	for y: float in [-0.55, 0.55]:
		m.box(Vector3(0, y, -0.17), Vector3(0.8, 0.07, 0.04), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.save(_folder + "shield_drone.scn")


## 40 Abstiegshüter: schwarze Flugmaschine mit rotem Auge und vier Greifklauen.
func _descent_keeper() -> void:
	var m := ModelBuilder.new("DescentKeeper")
	var k := MachineKit.new(m, Color(0.17, 0.175, 0.19), Color(0.08, 0.08, 0.09), Color(0.42, 0.33, 0.20), Color(1.0, 0.26, 0.08))
	m.part("Body")
	m.ball(Vector3(0, 0, 0.1), Vector3(1.75, 1.25, 1.9), k.shell, Vector3.ZERO, -1, 1, 24, 14)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.5), Vector3.FORWARD), 1.45, 0.20, k.frame, 32, 7)
	m.box(Vector3(0, 1.15, 0.2), Vector3(1.4, 0.5, 2.3), k.shell, Vector3(0.05, 0, 0), Vector2(0.7, 0.75), 0.12)
	m.box(Vector3(0, -1.15, 0.2), Vector3(1.1, 0.5, 1.9), k.frame, Vector3.ZERO, Vector2(1.2, 1.1), 0.1)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.7, 0.25, 0.5), Vector3(0.7, 0.7, 2.0), k.shell, Vector3(0, side * 0.12, side * -0.15), Vector2(0.8, 0.8), 0.12)
		m.box(Vector3(side * 2.05, 0.25, 0.4), Vector3(0.08, 0.14, 1.3), k.glow, Vector3(0, side * 0.12, 0), Vector2.ONE, 0.02)
		m.spike(Vector3(side * 1.5, 0.7, 0.9), Vector3(side * 3.0, 1.7, 2.2), 0.6, Vector3.UP, k.shell)
		k.thruster(Vector3(side * 1.15, -0.55, 1.65), 0.44, Vector3(0, -0.45, 1).normalized())
		m.marker("Gun%d" % (0 if side < 0.0 else 1), Vector3(side * 1.75, 0.1, -1.0))
		k.cannon(Vector3(side * 1.75, 0.05, -0.2), 1.1, 0.13)
	k.eye(Vector3(0, 0.05, -1.62), 0.72)
	m.marker("Muzzle", Vector3(0, 0.05, -2.3))
	# Reaktor im Rücken
	m.ball(Vector3(0, 0.1, 1.85), Vector3(0.72, 0.72, 0.4), k.glow, Vector3.ZERO, -1, 1, 16, 9)
	m.torus(ModelBuilder.facing(Vector3(0, 0.1, 1.9), Vector3.BACK), 0.84, 0.13, k.trim, 24, 6)
	m.marker("Core", Vector3(0, 0.1, 2.0))
	for side in 2:
		var s := -1.0 if side == 0 else 1.0
		m.part("Flap%d" % side, Vector3(s * 0.95, 0.1, 2.0), "Body")
		m.box(Vector3(s * -0.48, 0, 0.14), Vector3(0.98, 1.7, 0.2), k.shell, Vector3.ZERO, Vector2(0.9, 1), 0.06)
		m.box(Vector3(s * -0.48, 0, 0.26), Vector3(0.24, 1.0, 0.06), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	for j in 4:
		var s := -1.0 if j % 2 == 0 else 1.0
		var up := 1.0 if j < 2 else -1.0
		m.part("Claw%d" % j, Vector3(s * 1.15, up * 0.72 - 0.1, -0.75), "Body")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.38, k.frame, Vector3.ZERO, -1, 1, 12, 7)
		var elbow := Vector3(s * 1.05, up * 0.85, -0.75)
		var wrist := Vector3(s * 0.95, up * 0.95, -2.15)
		var tip := Vector3(s * -0.05, up * 0.05, -3.35)
		m.tube(Vector3.ZERO, elbow, 0.2, k.frame, 0.17, 10)
		m.box(elbow * 0.55, Vector3(0.5, 0.42, 1.0), k.shell, Vector3(-up * 0.65, -s * 0.95, 0), Vector2(0.85, 0.85), 0.07)
		m.ball(elbow, Vector3.ONE * 0.27, k.trim, Vector3.ZERO, -1, 1, 10, 6)
		m.tube(elbow, wrist, 0.17, k.frame, 0.14, 10)
		m.box(elbow.lerp(wrist, 0.5), Vector3(0.42, 0.42, 1.1), k.shell, Vector3(up * 0.06, s * 0.05, 0), Vector2(0.85, 0.85), 0.07)
		m.box(elbow.lerp(wrist, 0.5) + Vector3(s * 0.23, 0, 0), Vector3(0.05, 0.1, 0.6), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
		m.ball(wrist, Vector3.ONE * 0.22, k.trim, Vector3.ZERO, -1, 1, 10, 6)
		m.spike(wrist, tip, 0.36, Vector3(s, up, 0).normalized(), k.trim)
	m.save(_folder + "descent_keeper.scn")


## Schutzsystem der Abstiegskapsel. Bedienseite ist +Z.
func _ward_module() -> void:
	var m := ModelBuilder.new("WardModule")
	var k := MachineKit.new(m, Color(0.40, 0.41, 0.42), DARK, YELLOW, BLUE)
	m.part("Body")
	m.box(Vector3(0, 0.14, 0), Vector3(2.0, 0.28, 2.0), k.frame, Vector3.ZERO, Vector2(0.92, 0.92), 0.06)
	for x: float in [-1.0, 1.0]:
		m.box(Vector3(x * 0.78, 1.3, -0.1), Vector3(0.34, 2.2, 1.3), k.shell, Vector3.ZERO, Vector2(0.85, 0.85), 0.07)
		m.box(Vector3(x * 0.97, 1.3, -0.1), Vector3(0.05, 1.5, 0.3), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
		m.hose(PackedVector3Array([Vector3(x * 0.7, 0.4, -0.7), Vector3(x * 1.1, 0.7, -0.95), Vector3(x * 0.8, 1.8, -0.8)]), 0.07, k.frame)
	m.tube(Vector3(0, 0.3, -0.1), Vector3(0, 2.2, -0.1), 0.42, k.glow, 0.42, 16)
	m.lathe(Transform3D(Basis(), Vector3(0, 2.2, -0.1)), [Vector2(0, 0), Vector2(0.95, 0), Vector2(0.98, 0.2), Vector2(0.5, 0.45), Vector2(0, 0.48)], k.shell, 12)
	m.box(Vector3(0, 0.85, 0.72), Vector3(0.9, 0.7, 0.32), k.shell, Vector3(-0.3, 0, 0), Vector2(0.92, 0.9), 0.05)
	m.box(Vector3(0, 0.93, 0.89), Vector3(0.64, 0.4, 0.05), k.glow, Vector3(-0.3, 0, 0), Vector2.ONE, 0.02)
	m.part("Ring", Vector3(0, 1.3, -0.1))
	for y: float in [-0.5, 0.0, 0.5]:
		m.torus(Transform3D(Basis(), Vector3(0, y, 0)), 0.52, 0.06, k.trim, 22, 6)
	for a in 3:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 3.0)
		m.box(d * 0.54, Vector3(0.10, 1.2, 0.10), k.frame, Vector3(0, TAU * a / 3.0, 0), Vector2.ONE, 0.02)
	m.save(_folder + "ward_module.scn")

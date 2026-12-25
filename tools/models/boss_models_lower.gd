class_name BossModelsLower
extends RefCounted
## Endgegner der unteren Kapitel aus docs/referenz (heute Level 23, 24, 31–34, 41–44).

const DARK := Color(0.14, 0.145, 0.16)
const STEEL := Color(0.4, 0.4, 0.42)
const YELLOW := Color(0.74, 0.5, 0.1)
const GOLD := Color(1.0, 0.66, 0.16)
const TEAL := Color(0.15, 0.95, 0.9)

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_inferno_titan()
	_pyro_guardian()
	_armor_colossus()
	_graviton()
	_fortress_titan()
	_deep_giant()
	_core_guardian()
	_plasma_titan()
	_omega_guardian()
	_astravorn()


## 11 Infernotitan: Ofen in der Brust, links Greifzange, rechts Hammerpresse.
func _inferno_titan() -> void:
	var m := ModelBuilder.new("InfernoTitan")
	var k := MachineKit.new(m, Color(0.42, 0.38, 0.36), DARK, YELLOW, Color(1.0, 0.42, 0.06))
	BossModels.mech_torso(m, k, Vector3(3.0, 1.8, 1.7), 0.9)
	for x: float in [-0.6, -0.2, 0.2, 0.6]:
		m.box(Vector3(x, 1.5, -0.98), Vector3(0.2, 1.0, 0.12), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	for y: float in [0.9, 2.1]:
		m.box(Vector3(0, y, -1.0), Vector3(1.9, 0.22, 0.24), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 1.95, 2.2, 0), Vector3(0.85, 0.8, 0.9), k.trim, Vector3(0, 0, side * -0.4), -0.4, 1, 14, 6)
		m.box(Vector3(side * 1.95, 2.1, -0.8), Vector3(0.7, 0.12, 0.1), k.glow, Vector3(0, 0, side * -0.3), Vector2.ONE, 0.03)
	m.part("Head", Vector3(0, 2.35, -0.2), "Torso")
	m.ball(Vector3(0, 0.1, 0), Vector3(0.6, 0.65, 0.62), k.shell, Vector3.ZERO, -0.2, 1, 14, 6)
	for x: float in [-0.22, 0.0, 0.22]:
		m.box(Vector3(x, 0.25, -0.54), Vector3(0.1, 0.36, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	for side in 2:
		k.limb("Leg%d" % side, 1.6, 1.65, 0.85, &"pad")
	k.limb("Arm0", 1.6, 1.4, 0.7, &"none")
	m.tube(Vector3(0, 0.2, 0), Vector3(0, -0.7, 0), 0.55, k.frame, 0.7, 14)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.62, -1.15, -0.1), Vector3(0.42, 1.2, 0.9), k.shell, Vector3(0, 0, side * 0.3), Vector2(1, 0.9), 0.1)
		m.spike(Vector3(side * 0.75, -1.5, -0.1), Vector3(side * 0.1, -2.6, -0.1), 0.42, Vector3.BACK, k.trim)
		m.box(Vector3(side * 0.38, -1.3, -0.1), Vector3(0.08, 0.8, 0.5), k.glow, Vector3(0, 0, side * 0.3), Vector2.ONE, 0.03)
	k.limb("Arm1", 1.6, 1.2, 0.7, &"none")
	m.tube(Vector3(0, 0.3, 0), Vector3(0, -0.5, 0), 0.5, k.trim, 0.5, 14)
	m.lathe(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.5, 0)), [Vector2(0.72, 0), Vector2(0.72, 0.5), Vector2(0.5, 0.6), Vector2(0.5, 1.0), Vector2(1.0, 1.15), Vector2(1.1, 1.6), Vector2(0.85, 1.6), Vector2(0.8, 1.45), Vector2(0, 1.45)], k.shell, 16)
	m.torus(Transform3D(Basis(), Vector3(0, -2.05, 0)), 0.96, 0.12, k.glow, 20, 6)
	m.save(_folder + "inferno_titan.scn")


## 12 Pyrowächter: fliegende Maschine mit vier Schwingen, dazu ein Schildsegment.
func _pyro_guardian() -> void:
	var m := ModelBuilder.new("PyroGuardian")
	var k := MachineKit.new(m, Color(0.36, 0.33, 0.33), DARK, Color(0.55, 0.4, 0.25), Color(1.0, 0.5, 0.06))
	m.part("Body")
	m.box(Vector3(0, 0.2, 0), Vector3(1.5, 1.7, 1.3), k.shell, Vector3.ZERO, Vector2(0.9, 0.8), 0.16)
	m.box(Vector3(0, -0.95, 0.1), Vector3(0.9, 1.1, 0.9), k.frame, Vector3.ZERO, Vector2(1.4, 1.3), 0.12)
	k.eye(Vector3(0, 0.3, -0.72), 0.36)
	m.spike(Vector3(0, -1.2, 0), Vector3(0, -2.6, 0.2), 0.36, Vector3.BACK, k.shell)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 0.45, 0.9, 0), Vector3(side * 0.7, 2.2, 0.3), 0.24, Vector3.BACK, k.trim)
		k.thruster(Vector3(side * 0.5, -1.5, 0.3), 0.26)
		m.box(Vector3(side * 0.6, 0.0, -0.62), Vector3(0.24, 0.8, 0.1), k.glow, Vector3(0, 0, side * -0.25), Vector2.ONE, 0.03)
	for side: float in [-1.0, 1.0]:
		var id := "L" if side < 0 else "R"
		m.part("WingUpper" + id, Vector3(side * 0.8, 0.5, 0.1), "Body")
		_wing(m, k, side, 3.4, 0.34)
		m.part("WingLower" + id, Vector3(side * 0.7, -0.3, 0.1), "Body")
		_wing(m, k, side, 2.4, -0.75)
		m.marker("Muzzle" + id, Vector3(side * 1.9, -1.9, -0.7))
	m.save(_folder + "pyro_guardian.scn")

	var plate := ModelBuilder.new("ShieldSegment")
	var p := MachineKit.new(plate, Color(0.4, 0.38, 0.38), DARK, YELLOW, Color(1.0, 0.55, 0.1))
	plate.part("Body")
	for j in 5:
		var a := -0.5 + j * 0.25
		var spin := Basis(Vector3.UP, a)
		plate.box(spin * Vector3(0, 0, -3.6), Vector3(0.94, 2.0, 0.1), p.glow, spin.get_euler(), Vector2.ONE, 0.03)
		for y: float in [-1.06, 1.06]:
			plate.box(spin * Vector3(0, y, -3.6), Vector3(0.98, 0.24, 0.26), p.shell, spin.get_euler(), Vector2.ONE, 0.05)
	for side: float in [-1.0, 1.0]:
		var spin := Basis(Vector3.UP, side * 0.64)
		plate.box(spin * Vector3(0, 0, -3.6), Vector3(0.2, 2.3, 0.3), p.shell, spin.get_euler(), Vector2.ONE, 0.05)
	plate.save(_folder + "shield_segment.scn")


func _wing(m: ModelBuilder, k: MachineKit, side: float, length: float, lift: float) -> void:
	var out := Vector3(side, lift, 0.12).normalized()
	var roll := Vector3(0, 0, side * atan(lift))
	m.ball(Vector3.ZERO, Vector3.ONE * 0.36, k.frame, Vector3.ZERO, -1, 1, 10, 6)
	m.box(out * length * 0.4, Vector3(length * 0.8, 0.42, 0.8), k.shell, roll, Vector2.ONE, 0.1)
	m.box(out * length * 0.42 + Vector3(0, 0, -0.42), Vector3(length * 0.55, 0.14, 0.1), k.glow, roll, Vector2.ONE, 0.03)
	m.spike(out * length * 0.7, out * length * 1.25 + Vector3(0, -0.2, 0.3), 0.42, Vector3.BACK, k.trim)
	m.tube(out * length * 0.7 + Vector3(0, 0.1, 0), out * length * 0.7 + Vector3(0, 0.1, -1.0), 0.13, k.frame, 0.1, 10)


## 13 Panzerkoloss: Vierbeiner mit Raketenwerfern auf beiden Schultern.
func _armor_colossus() -> void:
	var m := ModelBuilder.new("ArmorColossus")
	var k := MachineKit.new(m, Color(0.4, 0.41, 0.42), DARK, Color(0.52, 0.52, 0.5), GOLD)
	m.part("Body")
	m.box(Vector3(0, 0.6, 0), Vector3(3.6, 1.7, 3.2), k.shell, Vector3.ZERO, Vector2(0.72, 0.75), 0.2)
	m.box(Vector3(0, -0.4, 0), Vector3(2.6, 0.9, 2.6), k.frame, Vector3.ZERO, Vector2(1.25, 1.2), 0.14)
	m.box(Vector3(0, 0.35, -1.6), Vector3(2.5, 1.2, 0.7), k.shell, Vector3(0.3, 0, 0), Vector2(0.8, 0.8), 0.16)
	for side: float in [-1.0, 1.0]:
		for j in 3:
			m.box(Vector3(side * (0.5 + j * 0.26), 0.35 + j * 0.05, -1.95 + j * 0.05), Vector3(0.18, 0.34, 0.12), k.glow, Vector3(0.3, 0, 0), Vector2.ONE, 0.03)
	m.box(Vector3(0, 1.6, 0.2), Vector3(1.6, 0.5, 1.8), k.trim, Vector3.ZERO, Vector2(0.75, 0.75), 0.1)
	k.eye(Vector3(0, -0.35, -1.42), 0.34)
	k.eye(Vector3(0, 0.6, 1.5), 0.55, Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		var id := "L" if side < 0 else "R"
		m.part("Pod" + id, Vector3(side * 1.95, 1.9, 0), "Body")
		m.tube(Vector3(side * -0.7, -0.4, 0), Vector3(0, 0, 0), 0.24, k.frame, 0.24, 10)
		m.box(Vector3(side * 0.3, 0.35, 0), Vector3(1.4, 1.1, 1.9), k.shell, Vector3.ZERO, Vector2(0.95, 0.95), 0.1)
		for x in 3:
			for y in 2:
				m.tube(Vector3(side * 0.3 + (x - 1) * 0.4, 0.13 + y * 0.42, -0.9), Vector3(side * 0.3 + (x - 1) * 0.4, 0.13 + y * 0.42, -1.02), 0.15, k.glow, 0.15, 10)
		m.marker("Pod%sMuzzle" % id, Vector3(side * 0.3, 0.7, -1.0))
		m.part("Gun" + id, Vector3(side * 2.1, 0.5, -0.4), "Body")
		m.box(Vector3(0, 0, 0), Vector3(0.7, 0.8, 1.2), k.trim, Vector3.ZERO, Vector2(0.85, 0.85), 0.1)
		k.cannon(Vector3(0, -0.1, -0.5), 2.0, 0.2)
		m.marker("Gun%sMuzzle" % id, Vector3(0, -0.1, -2.6))
	for j in 4:
		k.limb("Leg%d" % j, 1.45, 1.6, 0.85, &"pad", 1.1)
	m.save(_folder + "armor_colossus.scn")


## 14 Graviton: Kern im Ring, umgeben von acht schwebenden Klingen.
func _graviton() -> void:
	var m := ModelBuilder.new("Graviton")
	var k := MachineKit.new(m, Color(0.45, 0.47, 0.52), DARK, Color(0.6, 0.62, 0.66), Color(0.35, 0.65, 1.0))
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.95, k.glow, Vector3.ZERO, -1, 1, 18, 10)
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), 1.05, 0.14, k.frame, 26, 6)
	m.part("Ring", Vector3.ZERO, "Body")
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), 1.6, 0.26, k.shell, 30, 6)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.24), Vector3.FORWARD), 1.6, 0.07, k.glow, 30, 5)
	for j in 8:
		var spin := Basis(Vector3.BACK, TAU * j / 8.0)
		m.box(spin * Vector3(0, 1.95, 0), Vector3(0.6, 0.5, 0.7), k.trim, spin.get_euler(), Vector2(0.7, 0.8), 0.08)
	for j in 8:
		m.part("Blade%d" % j)
		m.box(Vector3(0, 1.3, 0), Vector3(0.95, 2.4, 0.6), k.shell, Vector3.ZERO, Vector2(1.25, 0.8), 0.12)
		m.spike(Vector3(0, 2.4, 0), Vector3(0, 3.5, 0), 0.52, Vector3.BACK, k.trim)
		m.box(Vector3(0, 1.4, -0.3), Vector3(0.2, 1.7, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
		m.box(Vector3(0, 0.1, 0), Vector3(0.5, 0.4, 0.5), k.frame, Vector3.ZERO, Vector2(1.3, 1), 0.06)
	m.save(_folder + "graviton.scn")


## 15 Festungstitan: Bastion auf sechs Beinen mit vier Wabenschilden.
func _fortress_titan() -> void:
	var m := ModelBuilder.new("FortressTitan")
	var k := MachineKit.new(m, Color(0.38, 0.38, 0.4), DARK, Color(0.5, 0.48, 0.44), GOLD)
	m.part("Body")
	m.lathe(Transform3D(), [Vector2(0.9, -1.7), Vector2(1.5, -0.8), Vector2(2.4, 0.0), Vector2(2.6, 0.6), Vector2(1.9, 1.3), Vector2(1.7, 2.0), Vector2(1.0, 2.7), Vector2(0, 2.8)], k.shell, 8)
	m.tube(Vector3(0, -3.0, 0), Vector3(0, -1.6, 0), 0.55, k.glow, 0.7, 16)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var out := Vector3(sin(a), 0, cos(a))
		m.box(out * 0.72 + Vector3(0, -2.3, 0), Vector3(0.24, 1.5, 0.2), k.frame, Vector3(0, a, 0), Vector2.ONE, 0.04)
		m.box(out * 2.0 + Vector3(0, 1.0, 0), Vector3(0.8, 1.0, 0.4), k.trim, Vector3(-0.7, a, 0), Vector2(0.7, 0.8), 0.08)
		m.box(out * 1.75 + Vector3(0, 1.75, 0), Vector3(0.3, 0.5, 0.12), k.glow, Vector3(-0.2, a, 0), Vector2.ONE, 0.03)
		m.box(out * 1.0 + Vector3(0, 2.9, 0), Vector3(0.24, 0.9 + (j % 2) * 0.6, 0.24), k.frame, Vector3.ZERO, Vector2(0.6, 0.6), 0.04)
	k.eye(Vector3(0, 0.55, -2.35), 0.45)
	m.marker("Muzzle", Vector3(0, 0.55, -2.9))
	for j in 4:
		m.part("Shield%d" % j)
		k.hexagon(Transform3D(), 1.25, 0.3)
		m.tube(Vector3(0, 0, 0.15), Vector3(0, 0, 1.0), 0.24, k.frame, 0.3, 10)
	for j in 6:
		k.limb("Leg%d" % j, 2.1, 2.5, 0.72, &"point", 1.05)
	m.save(_folder + "fortress_titan.scn")


## 16 Tiefengigant: Oberkörper hinter dem Arenarand, zwei riesige Hände.
func _deep_giant() -> void:
	var m := ModelBuilder.new("DeepGiant")
	var k := MachineKit.new(m, Color(0.43, 0.38, 0.34), DARK, Color(0.55, 0.46, 0.36), Color(1.0, 0.58, 0.12))
	BossModels.mech_torso(m, k, Vector3(6.0, 3.6, 3.2), 1.6, 1.0)
	k.eye(Vector3(0, 2.2, -1.95), 0.85)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 3.9, 4.0, 0), Vector3(1.8, 1.6, 1.8), k.shell, Vector3(0, 0, side * -0.4), -0.4, 1, 14, 6)
		m.box(Vector3(side * 3.9, 4.2, -1.6), Vector3(1.4, 0.24, 0.16), k.glow, Vector3(0, 0, side * -0.25), Vector2.ONE, 0.04)
		m.spike(Vector3(side * 2.4, 4.9, 0.4), Vector3(side * 3.4, 7.2, 1.6), 0.7, Vector3.BACK, k.trim)
	m.part("Head", Vector3(0, 5.0, -0.9), "Torso")
	m.box(Vector3(0, 0.7, 0), Vector3(1.8, 2.0, 1.9), k.shell, Vector3.ZERO, Vector2(0.62, 0.7), 0.2)
	m.box(Vector3(0, 0.3, -0.95), Vector3(1.0, 0.9, 0.36), k.frame, Vector3.ZERO, Vector2(1.2, 1), 0.1)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.36, 0.95, -0.86), Vector3(0.5, 0.18, 0.14), k.glow, Vector3(0, 0, side * 0.35), Vector2.ONE, 0.04)
		m.spike(Vector3(side * 0.6, 1.4, 0), Vector3(side * 1.3, 2.9, 0.6), 0.32, Vector3.BACK, k.trim)
	m.spike(Vector3(0, 1.5, -0.6), Vector3(0, 3.0, 0.4), 0.34, Vector3.BACK, k.trim)
	m.marker("Muzzle", Vector3(0, 0.3, -1.3))
	for side in 2:
		k.limb("Arm%d" % side, 6.0, 6.5, 1.5, &"none", 1.05)
		var s := -1.0 if side == 0 else 1.0
		m.box(Vector3(0, -0.6, -1.0), Vector3(3.2, 1.1, 3.0), k.shell, Vector3.ZERO, Vector2(0.86, 0.9), 0.24)
		m.box(Vector3(0, 0.05, -1.0), Vector3(2.0, 0.3, 1.6), k.trim, Vector3.ZERO, Vector2(0.8, 0.8), 0.08)
		m.box(Vector3(0, 0.22, -1.0), Vector3(0.9, 0.12, 0.9), k.glow, Vector3.ZERO, Vector2.ONE, 0.04)
		for j in 4:
			var x := lerpf(-1.25, 1.25, j / 3.0)
			m.box(Vector3(x, -0.5, -3.1), Vector3(0.68, 0.72, 1.5), k.shell, Vector3(-0.1, 0, 0), Vector2(0.9, 1), 0.12)
			m.ball(Vector3(x, -0.6, -3.95), Vector3.ONE * 0.36, k.frame, Vector3.ZERO, -1, 1, 8, 5)
			m.box(Vector3(x, -1.05, -4.35), Vector3(0.58, 0.62, 1.2), k.trim, Vector3(-0.75, 0, 0), Vector2(0.9, 1), 0.1)
		m.box(Vector3(s * -1.9, -0.7, -1.6), Vector3(0.7, 0.7, 1.7), k.trim, Vector3(-0.2, s * -0.5, 0), Vector2.ONE, 0.12)
	m.save(_folder + "deep_giant.scn")


## 17 Kernwächter: aufrechter Wächter in Stahl und Gold.
func _core_guardian() -> void:
	var m := ModelBuilder.new("CoreGuardian")
	var k := MachineKit.new(m, Color(0.44, 0.44, 0.47), DARK, Color(0.62, 0.5, 0.28), GOLD)
	BossModels.mech_torso(m, k, Vector3(2.4, 1.7, 1.2), 0.62, 0.6)
	k.hexagon(Transform3D(Basis(Vector3.BACK, PI / 6.0), Vector3(0, 1.6, -0.75)), 0.52, 0.24)
	m.spike(Vector3(0, -0.4, -0.35), Vector3(0, -2.0, -0.2), 0.34, Vector3.BACK, k.trim)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.6, 2.15, 0), Vector3(1.0, 0.75, 1.1), k.shell, Vector3(0, 0, side * -0.35), Vector2(0.7, 0.8), 0.12)
		m.box(Vector3(side * 1.68, 2.45, 0), Vector3(0.9, 0.14, 0.9), k.trim, Vector3(0, 0, side * -0.35), Vector2.ONE, 0.04)
	m.part("Head", Vector3(0, 2.3, -0.1), "Torso")
	m.box(Vector3(0, 0.36, 0), Vector3(0.5, 0.72, 0.62), k.shell, Vector3.ZERO, Vector2(0.8, 0.8), 0.1)
	m.box(Vector3(0, 0.34, -0.32), Vector3(0.36, 0.09, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, 0.16, -0.32), Vector3(0.09, 0.34, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 0.22, 0.6, 0), Vector3(side * 0.44, 1.25, 0.16), 0.11, Vector3.BACK, k.trim)
	for side in 2:
		k.limb("Leg%d" % side, 1.65, 1.7, 0.56, &"pad")
		k.limb("Arm%d" % side, 1.4, 1.4, 0.48, &"hand")
	m.save(_folder + "core_guardian.scn")


## 18 Plasmatitan: Plasmakugel zwischen acht gewölbten Panzerschalen.
func _plasma_titan() -> void:
	var m := ModelBuilder.new("PlasmaTitan")
	var k := MachineKit.new(m, Color(0.45, 0.47, 0.52), DARK, Color(0.6, 0.58, 0.5), Color(1.0, 0.72, 0.35))
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 1.5, k.glow, Vector3.ZERO, -1, 1, 22, 12)
	for j in 8:
		m.part("Shell%d" % j)
		var half := 0.34 if j % 2 == 0 else 0.24
		var tall := 5 if j % 2 == 0 else 3
		for row in tall:
			for column in 3:
				var spin := Basis(Vector3.UP, (column - 1) * half * 0.72) * Basis(Vector3.RIGHT, (row - (tall - 1) * 0.5) * 0.3)
				m.box(spin * Vector3(0, 0, -2.6), Vector3(half * 1.95, 0.82, 0.34), k.shell if column != 1 else k.trim, spin.get_euler(), Vector2(0.96, 1), 0.07)
		m.box(Vector3(0, 0, -2.8), Vector3(0.14, 0.9 if j % 2 == 0 else 0.5, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.save(_folder + "plasma_titan.scn")


## 19 Omega-Wächter: drei Kugeln in einem Dreiecksrahmen.
func _omega_guardian() -> void:
	var m := ModelBuilder.new("OmegaGuardian")
	var k := MachineKit.new(m, Color(0.4, 0.42, 0.44), DARK, Color(0.52, 0.5, 0.44), GOLD)
	var teal := MeshSculptor.Finish.new(TEAL, 0.0, 0.3, 1.0)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3(0.6, 0.6, 0.6), k.frame, Vector3.ZERO, -1, 1, 14, 8)
	k.eye(Vector3(0, 0, -0.5), 0.3)
	for j in 3:
		var a := TAU * j / 3.0
		var out := Vector3(sin(a), cos(a), 0)
		m.tube(out * 0.4, out * 2.6, 0.3, k.shell, 0.24, 10)
		m.box(out * 1.5 + Vector3(0, 0, -0.27), Vector3(0.14, 1.3, 0.1), teal, Vector3(0, 0, -a), Vector2.ONE, 0.03)
	for j in 3:
		m.part("Orb%d" % j)
		m.ball(Vector3.ZERO, Vector3.ONE * 1.05, k.shell, Vector3.ZERO, -1, 1, 18, 10)
		m.torus(ModelBuilder.facing(Vector3(0, 0, -0.7), Vector3.FORWARD), 0.78, 0.13, k.frame, 24, 6)
		k.eye(Vector3(0, 0, -1.02), 0.4)
		for t in 6:
			var spin := Basis(Vector3.BACK, TAU * t / 6.0)
			m.box(spin * Vector3(0, 0.66, -0.9), Vector3(0.16, 0.26, 0.12), k.glow, spin.get_euler(), Vector2.ONE, 0.03)
		for t in 3:
			var spin := Basis(Vector3.BACK, TAU * t / 3.0 + 0.5)
			m.box(spin * Vector3(0, 1.3, -0.1), Vector3(1.3, 0.44, 1.2), k.trim, spin.get_euler(), Vector2(0.65, 0.8), 0.1)
			m.spike(spin * Vector3(0.5, 1.3, -0.2), spin * Vector3(1.6, 0.7, -0.6), 0.26, Vector3.BACK, k.shell)
	m.save(_folder + "omega_guardian.scn")


## 20 ASTRAVORN: gezackter Rumpf mit dreieckigem Auge auf acht Beinen.
func _astravorn() -> void:
	var m := ModelBuilder.new("Astravorn")
	var k := MachineKit.new(m, Color(0.34, 0.33, 0.35), DARK, Color(0.56, 0.52, 0.46), Color(1.0, 0.68, 0.14))
	m.part("Body")
	m.ball(Vector3(0, 0, 0.6), Vector3(2.3, 1.4, 2.8), k.frame, Vector3.ZERO, -1, 1, 18, 9)
	for j in 6:
		var a := -2.5 + j
		var out := Vector3(sin(a), 0, cos(a))
		m.box(out * Vector3(2.0, 0, 2.3) + Vector3(0, 0.7, 0.6), Vector3(1.7, 1.2, 0.7), k.shell, Vector3(-0.75, a, 0), Vector2(0.7, 0.7), 0.16)
	for j in 7:
		var x := (j - 3) * 0.62
		var tall := 2.9 - absf(j - 3) * 0.42
		m.spike(Vector3(x, 1.0, 0.3 + absf(j - 3) * 0.2), Vector3(x * 1.9, 1.0 + tall, 2.0 + absf(j - 3) * 0.3), 0.4, Vector3.BACK, k.trim if j % 2 == 0 else k.shell)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 2.1, 0.1, 0.8), Vector3(0.14, 0.2, 2.6), k.glow, Vector3.ZERO, Vector2.ONE, 0.04)
	m.part("Head", Vector3(0, 0.1, -2.1), "Body")
	var outer := PackedVector2Array([Vector2(-1.7, 1.1), Vector2(1.7, 1.1), Vector2(0.5, -1.4), Vector2(0, -2.0), Vector2(-0.5, -1.4)])
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0, 0)), outer, 1.4, k.shell, 0.24)
	var inner := PackedVector2Array([Vector2(-0.95, 0.65), Vector2(0.95, 0.65), Vector2(0, -0.95)])
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0, -0.68)), inner, 0.3, k.frame, 0.05)
	var eye := PackedVector2Array([Vector2(-0.75, 0.52), Vector2(0.75, 0.52), Vector2(0, -0.74)])
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0, -0.76)), eye, 0.3, k.glow, 0.03)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 1.2, 0.9, -0.2), Vector3(side * 2.4, 2.3, 0.8), 0.42, Vector3.BACK, k.trim)
		m.spike(Vector3(side * 0.8, -0.6, -0.4), Vector3(side * 0.5, -2.2, -1.3), 0.26, Vector3.BACK, k.trim)
	m.marker("Muzzle", Vector3(0, -0.1, -1.2))
	for j in 8:
		k.limb("Leg%d" % j, 3.0, 3.8, 0.66, &"point", 1.1)
	m.save(_folder + "astravorn.scn")

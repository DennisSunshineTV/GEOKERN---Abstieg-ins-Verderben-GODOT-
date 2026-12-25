class_name BossModelsUpper
extends RefCounted
## Endgegner der ersten zehn Level aus docs/referenz (heute Level 1–4, 11–14, 21, 22).

const DARK := Color(0.15, 0.155, 0.17)
const STEEL := Color(0.43, 0.44, 0.46)
const WHITE := Color(0.78, 0.79, 0.8)
const YELLOW := Color(0.78, 0.55, 0.12)
const AMBER := Color(1.0, 0.55, 0.12)
const TEAL := Color(0.15, 0.95, 0.9)

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_steel_warden()
	_trench_colossus()
	_shaft_hunter()
	_rock_breaker()
	_sentinel()
	_crystal_guardian()
	_hydro_beast()
	_titan_alpha()
	_ember_hunter()
	_magma_colossus()


## 1 Stahlwächter: schwerer Zweibeiner mit Reaktorzylinder in der Brust.
func _steel_warden() -> void:
	var m := ModelBuilder.new("SteelWarden")
	var k := MachineKit.new(m, STEEL, DARK, YELLOW, AMBER)
	BossModels.mech_torso(m, k, Vector3(2.7, 1.7, 1.5), 0.8)
	m.tube(Vector3(0, 0.75, -0.86), Vector3(0, 1.75, -0.86), 0.34, k.glow, 0.34, 16)
	for y: float in [0.7, 1.05, 1.42, 1.78]:
		m.torus(Transform3D(Basis(), Vector3(0, y, -0.86)), 0.38, 0.07, k.frame, 18, 6)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.95, 2.35, 0.1), Vector3(1.35, 1.6, 1.7), k.shell, Vector3(0, 0, side * -0.12), Vector2(0.92, 0.92), 0.1)
		m.box(Vector3(side * 1.98, 2.45, -0.78), Vector3(0.9, 0.9, 0.1), k.trim, Vector3(0, 0, side * -0.12), Vector2.ONE, 0.04)
		m.box(Vector3(side * 1.95, 1.72, -0.72), Vector3(0.7, 0.1, 0.08), k.glow, Vector3(0, 0, side * -0.12), Vector2.ONE, 0.02)
	m.part("Head", Vector3(0, 2.3, -0.2), "Torso")
	m.box(Vector3(0, 0.3, 0), Vector3(0.62, 0.6, 0.72), k.trim, Vector3.ZERO, Vector2(0.7, 0.75), 0.08)
	m.box(Vector3(0, 0.3, -0.36), Vector3(0.42, 0.12, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.24, 0.5, 0.1), Vector3(side * 0.34, 1.2, 0.2), 0.035, k.frame, 0.015, 6)
		k.limb("Leg%d" % (0 if side < 0 else 1), 1.55, 1.65, 0.72, &"pad")
		k.limb("Arm%d" % (0 if side < 0 else 1), 1.55, 1.5, 0.62, &"hand")
	m.save(_folder + "steel_warden.scn")


## 2 Grabenkoloss: Kettenbagger mit riesigem Schaufelrad.
func _trench_colossus() -> void:
	var m := ModelBuilder.new("TrenchColossus")
	var k := MachineKit.new(m, Color(0.45, 0.42, 0.37), DARK, YELLOW, AMBER)
	m.part("Body", Vector3(0, 0, 0))
	for side: float in [-1.0, 1.0]:
		var outline := PackedVector2Array()
		for p: Vector2 in [Vector2(-3.0, 0.5), Vector2(-2.5, 0.05), Vector2(2.5, 0.05), Vector2(3.0, 0.5), Vector2(3.0, 1.2), Vector2(1.9, 2.1), Vector2(-1.9, 2.1), Vector2(-3.0, 1.2)]:
			outline.append(p)
		var place := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(side * 2.35, 0, 0.4))
		m.prism(place, outline, 1.3, k.frame, 0.1)
		for j in 13:
			var a := float(j) / 12.0
			m.box(Vector3(side * 2.35, 2.13, 0.4 + lerpf(-1.8, 1.8, a)), Vector3(1.42, 0.12, 0.2), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
			m.box(Vector3(side * 2.35, 0.06, 0.4 + lerpf(-2.4, 2.4, a)), Vector3(1.42, 0.12, 0.26), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
		for j in 5:
			m.tube(Vector3(side * 2.95, 0.75, -1.5 + j * 0.95), Vector3(side * 3.1, 0.75, -1.5 + j * 0.95), 0.4, k.shell, 0.4, 14)
			m.tube(Vector3(side * 3.08, 0.75, -1.5 + j * 0.95), Vector3(side * 3.14, 0.75, -1.5 + j * 0.95), 0.14, k.glow, 0.14, 10)
	m.box(Vector3(0, 2.3, 0.5), Vector3(4.0, 1.1, 5.2), k.shell, Vector3.ZERO, Vector2(0.92, 0.92), 0.14)
	m.part("Upper", Vector3(0, 2.85, 0.5), "Body")
	m.tube(Vector3(0, -0.1, 0), Vector3(0, 0.3, 0), 1.7, k.frame, 1.7, 22)
	m.torus(Transform3D(Basis(), Vector3(0, 0.12, 0)), 1.72, 0.07, k.glow, 26, 5)
	m.box(Vector3(0, 1.1, 0.6), Vector3(3.6, 1.6, 4.0), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.14)
	m.box(Vector3(1.0, 2.55, -0.5), Vector3(1.4, 1.2, 1.5), k.trim, Vector3.ZERO, Vector2(0.86, 0.86), 0.1)
	m.box(Vector3(1.0, 2.65, -1.2), Vector3(1.05, 0.55, 0.1), k.glow, Vector3(-0.08, 0, 0), Vector2.ONE, 0.04)
	m.box(Vector3(1.0, 3.3, -0.4), Vector3(1.6, 0.14, 1.8), k.frame, Vector3.ZERO, Vector2.ONE, 0.04)
	for x: float in [-1.4, -0.8]:
		m.tube(Vector3(x, 1.8, 1.6), Vector3(x, 3.4, 1.8), 0.2, k.frame, 0.16, 12)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.86, 1.1, 0.4), Vector3(0.1, 0.3, 2.4), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	k.eye(Vector3(0, 1.1, 2.7), 0.62, Vector3.BACK)
	m.box(Vector3(-0.3, 1.2, -2.2), Vector3(1.0, 1.0, 1.8), k.frame, Vector3(0.2, 0, 0), Vector2(0.9, 0.9), 0.1)
	m.part("Boom", Vector3(-0.3, 1.4, -2.0), "Upper")
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.75, 0, -1.7), Vector3(0.36, 0.7, 4.2), k.trim, Vector3.ZERO, Vector2(0.9, 0.95), 0.08)
		m.tube(Vector3(side * 0.75, 0.9, 0.2), Vector3(side * 0.75, 0.4, -2.0), 0.14, k.shell, 0.1, 10)
		m.tube(Vector3(side * 0.5, 0, -3.5), Vector3(side * 1.05, 0, -3.5), 0.4, k.frame, 0.4, 14)
	m.part("Wheel", Vector3(0, 0, -3.5), "Boom")
	m.tube(Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), 1.75, k.shell, 1.75, 24)
	m.tube(Vector3(-0.58, 0, 0), Vector3(0.58, 0, 0), 0.55, k.glow, 0.55, 16)
	for j in 10:
		var a := TAU * j / 10.0
		var spin := Basis(Vector3.RIGHT, a)
		m.box(spin * Vector3(0, 2.0, 0), Vector3(1.25, 0.7, 0.62), k.frame, spin.get_euler(), Vector2(1.0, 0.7), 0.08)
		for x: float in [-0.42, 0.0, 0.42]:
			m.spike(spin * Vector3(x, 2.2, -0.2), spin * Vector3(x, 2.75, -0.55), 0.16, spin * Vector3.UP, k.trim)
		for side: float in [-1.0, 1.0]:
			m.box(spin * Vector3(side * 0.54, 1.15, 0), Vector3(0.08, 0.8, 0.16), k.glow, spin.get_euler(), Vector2.ONE, 0.02)
	m.save(_folder + "trench_colossus.scn")


## 3 Schachtjäger: einäugiger Kletterer mit zwei langen Greifarmen.
func _shaft_hunter() -> void:
	var m := ModelBuilder.new("ShaftHunter")
	var k := MachineKit.new(m, Color(0.3, 0.36, 0.45), DARK, Color(0.6, 0.42, 0.24), AMBER)
	m.part("Body")
	m.ball(Vector3(0, 0.1, 0.7), Vector3(1.0, 0.8, 1.3), k.shell, Vector3.ZERO, -0.8, 1, 16, 8)
	m.ball(Vector3(0, -0.15, 0.4), Vector3(0.85, 0.75, 1.2), k.frame, Vector3.ZERO, -1, 0.5, 14, 6)
	for j in 4:
		m.box(Vector3(0, 0.85 - j * 0.1, 0.1 + j * 0.5), Vector3(0.7 - j * 0.1, 0.24, 0.4), k.trim, Vector3(-0.15 * j, 0, 0), Vector2(0.7, 0.8), 0.06)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.95, 0.3, 0.6), Vector3(0.1, 0.14, 1.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
		m.box(Vector3(side * 0.85, 0.35, -0.35), Vector3(0.7, 0.6, 0.8), k.shell, Vector3(0, 0, side * -0.3), Vector2(0.7, 0.8), 0.1)
	m.part("Head", Vector3(0, 0.0, -0.85), "Body")
	m.ball(Vector3(0, 0, -0.1), Vector3(0.62, 0.56, 0.7), k.shell, Vector3.ZERO, -0.7, 1, 16, 8)
	k.eye(Vector3(0, 0.02, -0.72), 0.27)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 0.36, 0.3, -0.52), Vector3.ONE * 0.08, k.glow, Vector3.ZERO, -1, 1, 8, 5)
		m.spike(Vector3(side * 0.34, -0.3, -0.4), Vector3(side * 0.12, -0.62, -1.15), 0.14, Vector3.UP, k.trim)
	for j in 4:
		k.limb("Leg%d" % j, 1.45, 1.75, 0.38, &"claw")
	for j in 2:
		k.limb("Arm%d" % j, 1.9, 2.1, 0.4, &"claw")
	m.save(_folder + "shaft_hunter.scn")


## 4 Felsbrecher: gelber Kran auf vier Stützen mit einer gewaltigen Pranke.
func _rock_breaker() -> void:
	var m := ModelBuilder.new("RockBreaker")
	var k := MachineKit.new(m, YELLOW, DARK, Color(0.5, 0.5, 0.52), AMBER)
	m.part("Body")
	m.tube(Vector3(0, -0.5, 0), Vector3(0, 0.3, 0), 1.7, k.frame, 1.45, 22)
	m.tube(Vector3(0, -1.3, 0), Vector3(0, -0.5, 0), 0.6, k.glow, 0.75, 16)
	for j in 6:
		var a := TAU * j / 6.0
		m.box(Vector3(sin(a) * 0.78, -0.9, cos(a) * 0.78), Vector3(0.24, 0.85, 0.16), k.frame, Vector3(0, a, 0), Vector2.ONE, 0.04)
	m.torus(Transform3D(Basis(), Vector3(0, 0.0, 0)), 1.62, 0.09, k.glow, 26, 5)
	m.part("Upper", Vector3(0, 0.3, 0), "Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, 0.35, 0), 1.35, k.trim, 1.35, 20)
	m.box(Vector3(0, 1.25, 0.6), Vector3(2.9, 1.8, 3.0), k.shell, Vector3.ZERO, Vector2(0.86, 0.88), 0.16)
	m.box(Vector3(0, 1.2, 2.35), Vector3(2.4, 1.5, 0.9), k.frame, Vector3.ZERO, Vector2(0.9, 0.8), 0.12)
	m.box(Vector3(-1.0, 1.9, -1.0), Vector3(1.0, 1.1, 1.1), k.shell, Vector3.ZERO, Vector2(0.85, 0.85), 0.1)
	m.box(Vector3(-1.0, 2.0, -1.54), Vector3(0.76, 0.5, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	k.eye(Vector3(0.1, 1.0, -0.98), 0.45)
	for x: float in [-0.7, 0.0, 0.7]:
		m.box(Vector3(x, 0.75, 2.82), Vector3(0.4, 0.5, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.tube(Vector3(0.9, 2.0, 1.4), Vector3(0.9, 3.6, 1.6), 0.18, k.frame, 0.14, 10)
	for j in 4:
		k.limb("Leg%d" % j, 1.3, 1.35, 0.72, &"pad", 1.1)
	k.limb("Arm0", 2.4, 2.4, 0.85, &"none")
	m.box(Vector3(0, -0.8, 0), Vector3(1.9, 1.4, 1.3), k.trim, Vector3.ZERO, Vector2(0.75, 0.8), 0.16)
	for j in 4:
		var x := lerpf(-0.75, 0.75, j / 3.0)
		m.box(Vector3(x, -1.75, -0.25), Vector3(0.42, 0.9, 0.55), k.frame, Vector3(-0.3, 0, 0), Vector2.ONE, 0.08)
		m.spike(Vector3(x, -2.05, -0.4), Vector3(x, -3.0, -1.3), 0.34, Vector3.BACK, k.trim)
	m.spike(Vector3(1.0, -1.0, 0.4), Vector3(1.1, -2.3, -0.7), 0.36, Vector3.RIGHT, k.trim)
	m.box(Vector3(0, -0.8, -0.68), Vector3(1.2, 0.3, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.save(_folder + "rock_breaker.scn")


## 5 Sentinel IX: schlanke weiße Maschine, dazu drei schwebende Würfel.
func _sentinel() -> void:
	var m := ModelBuilder.new("Sentinel")
	var k := MachineKit.new(m, WHITE, DARK, Color(0.55, 0.57, 0.6), TEAL)
	BossModels.mech_torso(m, k, Vector3(2.1, 1.5, 1.05), 0.55, 0.7)
	k.eye(Vector3(0, 1.45, -0.62), 0.3)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 1.4, 2.05, 0), Vector3(0.55, 0.5, 0.6), k.shell, Vector3(0, 0, side * -0.4), -0.2, 1, 14, 6)
		m.box(Vector3(side * 1.4, 2.0, -0.5), Vector3(0.4, 0.06, 0.06), k.glow, Vector3(0, 0, side * -0.3), Vector2.ONE, 0.02)
	m.part("Head", Vector3(0, 2.25, -0.1), "Torso")
	m.box(Vector3(0, 0.32, 0), Vector3(0.44, 0.62, 0.6), k.shell, Vector3.ZERO, Vector2(0.6, 0.7), 0.1)
	m.box(Vector3(0, 0.3, -0.29), Vector3(0.09, 0.42, 0.06), k.glow, Vector3(0.12, 0, 0), Vector2.ONE, 0.02)
	m.spike(Vector3(0, 0.55, 0.1), Vector3(0, 1.0, 0.5), 0.12, Vector3.UP, k.trim)
	for side in 2:
		k.limb("Leg%d" % side, 1.65, 1.75, 0.5, &"pad")
		k.limb("Arm%d" % side, 1.35, 1.35, 0.42, &"hand")
	m.save(_folder + "sentinel.scn")

	var cube := ModelBuilder.new("SentinelCube")
	var c := MachineKit.new(cube, WHITE, DARK, Color(0.55, 0.57, 0.6), TEAL)
	cube.part("Body")
	cube.box(Vector3.ZERO, Vector3.ONE * 0.85, c.glow, Vector3.ZERO, Vector2.ONE, 0.05)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			cube.box(Vector3(x * 0.46, y * 0.46, 0), Vector3(0.24, 0.24, 1.15), c.shell, Vector3.ZERO, Vector2.ONE, 0.05)
			cube.box(Vector3(x * 0.46, 0, y * 0.46), Vector3(0.22, 1.13, 0.22), c.shell, Vector3.ZERO, Vector2.ONE, 0.05)
			cube.box(Vector3(0, x * 0.46, y * 0.46), Vector3(1.11, 0.2, 0.2), c.frame, Vector3.ZERO, Vector2.ONE, 0.05)
	cube.save(_folder + "sentinel_cube.scn")


## 6 Kristallwächter: dunkler Riese, aus dessen Schultern Kristalle wachsen.
func _crystal_guardian() -> void:
	var m := ModelBuilder.new("CrystalGuardian")
	var violet := Color(0.68, 0.3, 1.0)
	var k := MachineKit.new(m, Color(0.29, 0.27, 0.36), DARK, Color(0.4, 0.4, 0.5), violet)
	var gem := MeshSculptor.Finish.new(Color(0.6, 0.35, 0.95), 0.1, 0.12, 0.45)
	var ice := MeshSculptor.Finish.new(Color(0.2, 0.85, 0.85), 0.1, 0.12, 0.45)
	BossModels.mech_torso(m, k, Vector3(2.9, 1.7, 1.5), 0.75)
	_shard(m, Vector3(0, 0.55, -0.8), Vector3(0, 2.1, -0.95), 0.4, k.glow)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.8, 2.1, 0), Vector3(1.1, 0.9, 1.3), k.shell, Vector3(0, 0, side * -0.3), Vector2(0.7, 0.8), 0.12)
		for j in 5:
			var out := Vector3(side * (0.5 + j * 0.22), 1.1 - j * 0.12, -0.3 + j * 0.22).normalized()
			var foot := Vector3(side * (1.35 + j * 0.2), 2.3, -0.3 + j * 0.2)
			_shard(m, foot, foot + out * (2.1 - absf(j - 1.5) * 0.35), 0.3 - j * 0.02, gem if j % 2 == 0 else ice)
	m.part("Head", Vector3(0, 2.25, -0.35), "Torso")
	m.box(Vector3(0, 0.25, 0), Vector3(0.6, 0.6, 0.8), k.shell, Vector3.ZERO, Vector2(0.6, 0.7), 0.1)
	_shard(m, Vector3(0, 0.3, 0.1), Vector3(0, 1.5, 0.35), 0.2, ice)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.15, 0.25, -0.4), Vector3(0.18, 0.07, 0.06), k.glow, Vector3(0, 0, side * 0.45), Vector2.ONE, 0.02)
		_shard(m, Vector3(side * 0.25, 0.4, 0.1), Vector3(side * 0.6, 1.2, 0.4), 0.13, gem)
	for side in 2:
		k.limb("Leg%d" % side, 1.6, 1.6, 0.72, &"claw")
		k.limb("Arm%d" % side, 1.7, 1.75, 0.6, &"claw")
		_shard(m, Vector3(0, 0.4, 0.2), Vector3(0, 1.6, 0.9), 0.24, ice if side else gem)
	m.save(_folder + "crystal_guardian.scn")


static func _shard(m: ModelBuilder, from: Vector3, to: Vector3, radius: float, finish: MeshSculptor.Finish) -> void:
	var length := from.distance_to(to)
	m.lathe(ModelBuilder.facing(from, (to - from).normalized()), [Vector2(radius * 0.55, 0), Vector2(radius, length * 0.22), Vector2(radius * 0.72, length * 0.72), Vector2(0, length)], finish, 6)


## 7 Hydrobestie: Kopf mit aufklappbarem Kiefer und Halssegmente mit Flossen.
func _hydro_beast() -> void:
	var m := ModelBuilder.new("HydroBeast")
	var k := MachineKit.new(m, Color(0.42, 0.48, 0.5), DARK, Color(0.3, 0.42, 0.44), TEAL)
	var fin := MeshSculptor.Finish.new(Color(0.12, 0.8, 0.78), 0.1, 0.2, 0.5)
	m.part("Head")
	m.box(Vector3(0, 0.45, -1.0), Vector3(1.7, 0.8, 2.6), k.shell, Vector3(0.08, 0, 0), Vector2(0.7, 0.82), 0.16)
	m.box(Vector3(0, 0.75, -0.3), Vector3(1.3, 0.6, 1.5), k.trim, Vector3(0.1, 0, 0), Vector2(0.7, 0.8), 0.12)
	k.eye(Vector3(0, 0.82, -1.35), 0.32, Vector3(0, 0.45, -1).normalized())
	m.ball(Vector3(0, 0.1, -0.2), Vector3(0.8, 0.8, 0.9), k.frame, Vector3.ZERO, -1, 1, 14, 8)
	m.ball(Vector3(0, 0.0, -0.95), Vector3(0.42, 0.3, 0.5), k.glow, Vector3.ZERO, -1, 1, 12, 6)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 0.72, 0.6, -1.3), Vector3.ONE * 0.13, k.glow, Vector3.ZERO, -1, 1, 8, 5)
		for j in 5:
			m.spike(Vector3(side * (0.68 - j * 0.05), 0.12, -0.8 - j * 0.32), Vector3(side * (0.62 - j * 0.05), -0.42, -0.95 - j * 0.34), 0.11, Vector3.FORWARD, MeshSculptor.Finish.new(WHITE, 0.3, 0.4))
		m.spike(Vector3(side * 0.6, 0.9, 0.1), Vector3(side * 1.7, 2.0, 1.4), 0.4, Vector3.UP, fin)
		m.spike(Vector3(side * 0.7, 0.5, 0.2), Vector3(side * 2.1, 0.9, 1.6), 0.4, Vector3.UP, fin)
	m.spike(Vector3(0, 1.0, -0.2), Vector3(0, 2.4, 1.1), 0.4, Vector3.BACK, fin)
	m.marker("Muzzle", Vector3(0, 0.0, -1.7))
	m.part("Jaw", Vector3(0, 0.05, -0.1), "Head")
	m.box(Vector3(0, -0.35, -1.0), Vector3(1.35, 0.4, 2.1), k.shell, Vector3(-0.05, 0, 0), Vector2(1.1, 1.05), 0.12)
	for side: float in [-1.0, 1.0]:
		for j in 5:
			m.spike(Vector3(side * (0.6 - j * 0.05), -0.15, -0.75 - j * 0.3), Vector3(side * (0.56 - j * 0.05), 0.3, -0.85 - j * 0.31), 0.1, Vector3.FORWARD, MeshSculptor.Finish.new(WHITE, 0.3, 0.4))
	for j in 9:
		var size := lerpf(0.85, 1.35, minf(j / 5.0, 1.0))
		m.part("Neck%d" % j)
		m.ball(Vector3.ZERO, Vector3(size, size, size * 0.95), k.shell, Vector3.ZERO, -0.9, 0.9, 14, 6)
		m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), size * 0.96, 0.12, k.frame, 18, 5)
		m.torus(ModelBuilder.facing(Vector3(0, 0, 0.3), Vector3.FORWARD), size * 0.93, 0.05, k.glow, 18, 4)
		if j % 2 == 0:
			m.spike(Vector3(0, size * 0.8, -0.2), Vector3(0, size + 1.1, 0.9), 0.34, Vector3.BACK, fin)
	m.save(_folder + "hydro_beast.scn")


## 8 Titan Alpha: Kuppel auf vier Säulenbeinen, Ringreaktor in der Front.
func _titan_alpha() -> void:
	var m := ModelBuilder.new("TitanAlpha")
	var k := MachineKit.new(m, Color(0.46, 0.46, 0.45), DARK, Color(0.58, 0.57, 0.54), Color(1.0, 0.7, 0.15))
	m.part("Body")
	m.ball(Vector3(0, 0.5, 0.2), Vector3(2.9, 1.7, 2.6), k.shell, Vector3.ZERO, 0.0, 1.0, 20, 6)
	m.lathe(Transform3D(Basis(), Vector3(0, -1.4, 0.2)), [Vector2(1.5, 0), Vector2(2.6, 0.9), Vector2(2.85, 1.9), Vector2(2.6, 2.0)], k.frame, 20)
	for j in 7:
		var a := -1.8 + j * 0.6
		m.box(Vector3(sin(a) * 2.4, 1.35, 0.2 + cos(a) * 2.1), Vector3(1.0, 0.9, 0.5), k.trim, Vector3(-0.6, a, 0), Vector2(0.75, 0.8), 0.1)
	m.box(Vector3(0, 2.1, -0.7), Vector3(1.3, 0.5, 1.4), k.trim, Vector3(-0.12, 0, 0), Vector2(0.7, 0.7), 0.12)
	m.box(Vector3(0, 2.02, -1.42), Vector3(0.9, 0.12, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.part("Core", Vector3(0, -0.1, -2.3), "Body")
	m.lathe(ModelBuilder.facing(Vector3(0, 0, 0.5), Vector3.FORWARD), [Vector2(1.75, 0), Vector2(1.8, 0.55), Vector2(1.55, 0.75), Vector2(1.3, 0.6), Vector2(0, 0.6)], k.frame, 26)
	for j in 3:
		m.torus(ModelBuilder.facing(Vector3(0, 0, -0.32), Vector3.FORWARD), 1.28 - j * 0.34, 0.09, k.glow, 28, 6)
	m.ball(Vector3(0, 0, -0.16), Vector3(0.36, 0.36, 0.24), k.glow, Vector3.ZERO, -1, 1, 14, 6)
	for j in 8:
		var spin := Basis(Vector3.BACK, TAU * j / 8.0)
		m.box(spin * Vector3(0, 1.55, 0) + Vector3(0, 0, -0.1), Vector3(0.5, 0.34, 0.5), k.shell, spin.get_euler(), Vector2.ONE, 0.06)
	for j in 4:
		k.limb("Leg%d" % j, 2.1, 2.4, 1.05, &"pad", 1.05)
	m.save(_folder + "titan_alpha.scn")


## 9 Glutjäger: flinkes Raubtier mit weißem Panzer und glühenden Rückenstacheln.
func _ember_hunter() -> void:
	var m := ModelBuilder.new("EmberHunter")
	var hot := Color(1.0, 0.36, 0.06)
	var k := MachineKit.new(m, WHITE, DARK, Color(0.6, 0.6, 0.62), hot)
	var thorn := MeshSculptor.Finish.new(hot, 0.0, 0.3, 0.8)
	m.part("Body")
	m.ball(Vector3(0, 0, 0.3), Vector3(0.68, 0.6, 1.3), k.frame, Vector3.ZERO, -1, 1, 14, 8)
	for j in 4:
		m.box(Vector3(0, 0.36 - absf(j - 1) * 0.07, -0.5 + j * 0.5), Vector3(1.05 - j * 0.12, 0.42, 0.56), k.shell, Vector3(0.12 * (1 - j), 0, 0), Vector2(0.6, 0.8), 0.09)
	for j in 7:
		var z := -0.75 + j * 0.33
		m.spike(Vector3(0, 0.5, z), Vector3(0, 1.75 - absf(j - 2.5) * 0.16, z + 0.95), 0.12, Vector3.BACK, thorn)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.6, 0.05, 0.3), Vector3(0.06, 0.1, 1.2), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.part("Head", Vector3(0, 0.1, -1.1), "Body")
	m.box(Vector3(0, 0.05, -0.45), Vector3(0.62, 0.5, 1.3), k.shell, Vector3(-0.22, 0, 0), Vector2(0.55, 0.75), 0.1)
	m.box(Vector3(0, -0.2, -0.45), Vector3(0.44, 0.22, 1.0), k.frame, Vector3(-0.3, 0, 0), Vector2.ONE, 0.06)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.27, 0.02, -0.6), Vector3(0.05, 0.12, 0.6), k.glow, Vector3(-0.35, 0, 0), Vector2.ONE, 0.02)
		m.spike(Vector3(side * 0.2, 0.25, 0.0), Vector3(side * 0.42, 0.75, 0.75), 0.1, Vector3.UP, k.shell)
	m.marker("Muzzle", Vector3(0, -0.15, -1.15))
	for j in 5:
		m.part("Tail%d" % j)
		var size := 0.34 - j * 0.045
		m.box(Vector3(0, 0, 0.3), Vector3(size * 1.6, size * 1.3, 0.66), k.shell, Vector3.ZERO, Vector2(0.7, 0.9), 0.06)
		m.spike(Vector3(0, size * 0.5, 0.2), Vector3(0, size + 0.5, 0.75), 0.07, Vector3.BACK, thorn)
	for j in 4:
		k.limb("Leg%d" % j, 1.15, 1.35, 0.3, &"claw")
	m.save(_folder + "ember_hunter.scn")


## 10 Magmakoloss: Gorilla aus Panzerplatten mit drei glühenden Tanks auf dem Rücken.
func _magma_colossus() -> void:
	var m := ModelBuilder.new("MagmaColossus")
	var k := MachineKit.new(m, Color(0.74, 0.7, 0.66), DARK, Color(0.5, 0.45, 0.4), Color(1.0, 0.5, 0.08))
	m.part("Body")
	m.box(Vector3(0, 0, 0.2), Vector3(1.7, 1.0, 1.4), k.frame, Vector3.ZERO, Vector2(1.1, 1), 0.12)
	m.box(Vector3(0, 0.1, 0.75), Vector3(1.8, 1.0, 0.7), k.shell, Vector3.ZERO, Vector2(0.9, 0.8), 0.14)
	m.part("Torso", Vector3(0, 0.4, -0.1), "Body")
	m.ball(Vector3(0, 1.0, -0.5), Vector3(1.6, 1.4, 1.35), k.frame, Vector3.ZERO, -1, 1, 16, 8)
	m.box(Vector3(0, 1.95, -1.1), Vector3(1.9, 0.6, 1.2), k.shell, Vector3(0.45, 0, 0), Vector2(0.75, 0.8), 0.14)
	for j in 9:
		var a := -2.2 + j * 0.55
		var tilt := 0.55 if j % 2 == 0 else 0.2
		m.box(Vector3(sin(a) * 1.62, 1.35 + (0.4 if j % 2 == 0 else -0.35), -0.5 + cos(a) * 1.32), Vector3(1.3, 1.25, 0.6), k.shell, Vector3(-tilt, a, 0), Vector2(0.75, 0.8), 0.14)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 1.85, 1.5, -0.6), Vector3(0.85, 0.8, 0.9), k.shell, Vector3(0, 0, side * -0.5), -0.3, 1, 12, 5)
		m.box(Vector3(side * 0.62, 0.6, -1.72), Vector3(0.9, 0.7, 0.34), k.shell, Vector3(0.2, side * -0.25, 0), Vector2(1.1, 1), 0.1)
	for j in 3:
		var foot := Vector3(-0.95 + j * 0.95, 2.1, 0.0 if j == 1 else 0.1)
		m.tube(foot, foot + Vector3(0, 1.35, 0.35), 0.3, k.glow, 0.3, 14)
		for t: float in [0.0, 0.5, 1.0]:
			m.torus(ModelBuilder.facing(foot + Vector3(0, 1.35, 0.35) * t, Vector3(0, 1.35, 0.35).normalized()), 0.31, 0.09, k.frame, 14, 5)
	m.part("Head", Vector3(0, 0.95, -1.75), "Torso")
	m.box(Vector3(0, 0.1, -0.2), Vector3(0.95, 0.8, 0.8), k.shell, Vector3(0.1, 0, 0), Vector2(0.7, 0.8), 0.14)
	m.box(Vector3(0, -0.28, -0.42), Vector3(0.7, 0.36, 0.46), k.glow, Vector3.ZERO, Vector2(0.9, 0.9), 0.05)
	for j in 5:
		m.spike(Vector3(-0.3 + j * 0.15, -0.1, -0.66), Vector3(-0.27 + j * 0.135, -0.44, -0.7), 0.07, Vector3.FORWARD, k.frame)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.24, 0.18, -0.58), Vector3(0.22, 0.08, 0.08), k.glow, Vector3(0, 0, side * 0.35), Vector2.ONE, 0.02)
	m.marker("Muzzle", Vector3(0, -0.3, -0.8))
	for side in 2:
		k.limb("Leg%d" % side, 1.0, 1.05, 0.72, &"pad", 1.15)
		k.limb("Arm%d" % side, 1.65, 1.6, 0.85, &"hand", 1.15)
	m.save(_folder + "magma_colossus.scn")

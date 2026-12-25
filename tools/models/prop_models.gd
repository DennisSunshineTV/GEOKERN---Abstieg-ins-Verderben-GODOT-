class_name PropModels
extends RefCounted
## Modelle der Weltobjekte: Sammelstücke, Kisten, Terminals, Plattformen und Fallen.

const FOLDER := "res://src/world/models/"
const STEEL := Color(0.44, 0.46, 0.5)
const DARK := Color(0.16, 0.17, 0.19)
const BRONZE := Color(0.6, 0.42, 0.24)
const AMBER := Color(1.0, 0.55, 0.1)
const TEAL := Color(0.12, 0.92, 0.88)
const VIOLET := Color(0.66, 0.35, 1.0)
const RED := Color(1.0, 0.16, 0.08)


func bake() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_core()
	_health()
	_data()
	_energy_cell()
	_repair_module()
	_signal_fragment()
	_crate()
	_terminal()
	_generator()
	_beacon()
	_jump_pad()
	_platform()
	_emitter()
	_vent()


func _core() -> void:
	var m := ModelBuilder.new("Core")
	var k := MachineKit.new(m, BRONZE, DARK, BRONZE, AMBER)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, -0.2), Vector2(0.12, -0.02), Vector2(0.12, 0.02), Vector2(0, 0.2)], k.glow, 6)
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.UP), 0.17, 0.02, k.shell, 14, 5)
	m.save(FOLDER + "core.scn")


func _health() -> void:
	var m := ModelBuilder.new("Health")
	var k := MachineKit.new(m, Color(0.85, 0.87, 0.9), DARK, BRONZE, TEAL)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3(0.38, 0.14, 0.14), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.box(Vector3.ZERO, Vector3(0.14, 0.38, 0.14), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), 0.29, 0.035, k.shell, 18, 6)
	for a in 4:
		var d := Vector3(cos(a * PI * 0.5 + PI * 0.25), sin(a * PI * 0.5 + PI * 0.25), 0)
		m.box(d * 0.29, Vector3(0.09, 0.09, 0.12), k.frame, Vector3(0, 0, a * PI * 0.5 + PI * 0.25), Vector2.ONE, 0.02)
	m.save(FOLDER + "health.scn")


func _data() -> void:
	var m := ModelBuilder.new("Data")
	var k := MachineKit.new(m, Color(0.8, 0.82, 0.88), DARK, BRONZE, VIOLET)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3.ONE * 0.24, k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			m.box(Vector3(x, y, 0) * 0.17, Vector3(0.05, 0.05, 0.38), k.shell, Vector3.ZERO, Vector2.ONE, 0.01)
			m.box(Vector3(x, 0, y) * 0.17, Vector3(0.05, 0.38, 0.05), k.shell, Vector3.ZERO, Vector2.ONE, 0.01)
			m.box(Vector3(0, x, y) * 0.17, Vector3(0.38, 0.05, 0.05), k.shell, Vector3.ZERO, Vector2.ONE, 0.01)
	m.save(FOLDER + "data.scn")


## Auftragsgegenstand: Energiezelle mit Griff.
func _energy_cell() -> void:
	var m := ModelBuilder.new("EnergyCell")
	var k := MachineKit.new(m, Color(0.72, 0.5, 0.12), DARK, STEEL, AMBER)
	m.part("Body")
	m.tube(Vector3(0, -0.3, 0), Vector3(0, 0.3, 0), 0.17, k.glow, 0.17, 14)
	for y: float in [-0.36, 0.36]:
		m.tube(Vector3(0, y - 0.07, 0), Vector3(0, y + 0.07, 0), 0.25, k.shell, 0.25, 8)
		m.torus(Transform3D(Basis(), Vector3(0, y, 0)), 0.25, 0.025, k.trim, 16, 5)
	for a in 4:
		var spin := Basis(Vector3.UP, a * PI * 0.5)
		m.box(spin * Vector3(0.21, 0, 0), Vector3(0.06, 0.62, 0.08), k.frame, Vector3(0, a * PI * 0.5, 0), Vector2.ONE, 0.015)
	m.hose(PackedVector3Array([Vector3(-0.15, 0.42, 0), Vector3(-0.1, 0.62, 0), Vector3(0.1, 0.62, 0), Vector3(0.15, 0.42, 0)]), 0.03, k.trim)
	m.save(FOLDER + "energy_cell.scn")


## Auftragsgegenstand: tragbares Reparaturmodul mit drei Werkzeugarmen.
func _repair_module() -> void:
	var m := ModelBuilder.new("RepairModule")
	var k := MachineKit.new(m, Color(0.72, 0.5, 0.12), DARK, STEEL, TEAL)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3(0.62, 0.4, 0.34), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.05)
	m.box(Vector3(0, 0.02, -0.18), Vector3(0.36, 0.18, 0.05), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, -0.2, 0), Vector3(0.7, 0.08, 0.42), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	for x: float in [-0.2, 0.0, 0.2]:
		m.tube(Vector3(x, 0.18, 0), Vector3(x * 1.6, 0.44, -0.06), 0.035, k.trim, 0.03, 8)
		m.spike(Vector3(x * 1.6, 0.44, -0.06), Vector3(x * 1.3, 0.62, -0.2), 0.04, Vector3.UP, k.glow)
	for side: float in [-1.0, 1.0]:
		m.torus(ModelBuilder.facing(Vector3(side * 0.34, 0, 0), Vector3(side, 0, 0)), 0.12, 0.03, k.trim, 14, 5)
	m.save(FOLDER + "repair_module.scn")


## Bruchstück der Nachricht: gesplitterte Speicherplatte mit leuchtenden Bahnen.
func _signal_fragment() -> void:
	var m := ModelBuilder.new("SignalFragment")
	var k := MachineKit.new(m, Color(0.16, 0.18, 0.24), DARK, STEEL, Color(0.25, 0.6, 1.0))
	m.part("Body")
	m.prism(Transform3D.IDENTITY, [Vector2(-0.3, -0.34), Vector2(0.24, -0.38), Vector2(0.34, 0.06), Vector2(0.12, 0.2), Vector2(0.16, 0.42), Vector2(-0.26, 0.32)], 0.09, k.shell, 0.02)
	for j in 4:
		m.box(Vector3(-0.04, -0.24 + j * 0.14, 0), Vector3(0.36 - j * 0.05, 0.035, 0.12), k.glow, Vector3(0, 0, 0.12 * (j % 2)), Vector2.ONE, 0.005)
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), 0.56, 0.02, k.glow, 26, 5)
	m.save(FOLDER + "signal_fragment.scn")


## Nachschubkiste, 1,1 m Kantenlänge.
func _crate() -> void:
	var m := ModelBuilder.new("Crate")
	var k := MachineKit.new(m, Color(0.5, 0.42, 0.28), DARK, STEEL, AMBER)
	m.part("Body")
	m.box(Vector3(0, 0.55, 0), Vector3(1.0, 1.0, 1.0), k.shell, Vector3.ZERO, Vector2.ONE, 0.05)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			m.box(Vector3(x * 0.47, 0.55, z * 0.47), Vector3(0.16, 1.1, 0.16), k.trim, Vector3.ZERO, Vector2.ONE, 0.03)
	for y: float in [0.08, 1.02]:
		for s: float in [-1.0, 1.0]:
			m.box(Vector3(0, y, s * 0.48), Vector3(0.9, 0.13, 0.12), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
			m.box(Vector3(s * 0.48, y, 0), Vector3(0.12, 0.13, 0.9), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	for turn in 4:
		var spin := Basis(Vector3.UP, turn * PI * 0.5)
		m.box(spin * Vector3(0, 0.55, 0.5), Vector3(0.5, 0.34, 0.05), k.frame, Vector3(0, turn * PI * 0.5, 0), Vector2.ONE, 0.02)
		m.box(spin * Vector3(0, 0.55, 0.525), Vector3(0.36, 0.07, 0.03), k.glow, Vector3(0, turn * PI * 0.5, 0), Vector2.ONE, 0.01)
	m.save(FOLDER + "crate.scn")


## Pult mit schrägem Bildschirm. Bedienseite ist +Z.
func _terminal() -> void:
	var m := ModelBuilder.new("Terminal")
	var k := MachineKit.new(m, STEEL, DARK, BRONZE, TEAL)
	m.part("Body")
	m.box(Vector3(0, 0.06, 0), Vector3(1.3, 0.12, 0.9), k.frame, Vector3.ZERO, Vector2(0.92, 0.9), 0.03)
	m.box(Vector3(0, 0.5, -0.06), Vector3(0.62, 0.85, 0.42), k.shell, Vector3.ZERO, Vector2(0.85, 0.8), 0.05)
	m.box(Vector3(0, 0.98, 0.04), Vector3(1.16, 0.12, 0.62), k.frame, Vector3(0.45, 0, 0), Vector2.ONE, 0.03)
	m.box(Vector3(0, 1.045, 0.07), Vector3(1.0, 0.03, 0.44), k.glow, Vector3(0.45, 0, 0), Vector2.ONE, 0.005)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.62, 1.12, -0.12), Vector3(0.1, 0.75, 0.16), k.trim, Vector3(0, 0, side * -0.12), Vector2(0.7, 0.8), 0.03)
		m.box(Vector3(side * 0.33, 0.45, 0.17), Vector3(0.05, 0.6, 0.04), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.torus(ModelBuilder.facing(Vector3(0, 1.75, -0.15), Vector3(0, 0.2, 1)), 0.3, 0.025, k.glow, 20, 5)
	m.tube(Vector3(0, 1.0, -0.2), Vector3(0, 1.45, -0.2), 0.05, k.frame, 0.035, 8)
	m.save(FOLDER + "terminal.scn")


## Feldgenerator für Sabotageziele, gut 2 m hoch.
func _generator() -> void:
	var m := ModelBuilder.new("Generator")
	var k := MachineKit.new(m, STEEL, DARK, BRONZE, RED)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(0.75, 0), Vector2(0.75, 0.18), Vector2(0.5, 0.34), Vector2(0.42, 0.5), Vector2(0, 0.5)], k.frame, 8)
	m.tube(Vector3(0, 0.45, 0), Vector3(0, 1.75, 0), 0.24, k.glow, 0.24, 12)
	for a in 4:
		var spin := Basis(Vector3.UP, a * PI * 0.5)
		m.box(spin * Vector3(0.42, 1.05, 0), Vector3(0.16, 1.5, 0.22), k.shell, Vector3(0, a * PI * 0.5, 0), Vector2(0.8, 0.8), 0.04)
	m.lathe(Transform3D(Basis(), Vector3(0, 1.7, 0)), [Vector2(0, 0), Vector2(0.55, 0), Vector2(0.6, 0.14), Vector2(0.3, 0.42), Vector2(0, 0.5)], k.shell, 8)
	m.part("Ring", Vector3(0, 1.1, 0))
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.UP), 0.62, 0.05, k.trim, 20, 6)
	for a in 3:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 3.0)
		m.box(d * 0.62, Vector3(0.16, 0.2, 0.16), k.glow, Vector3(0, TAU * a / 3.0, 0), Vector2.ONE, 0.02)
	m.save(FOLDER + "generator.scn")


## Rücksetzpunkt: flache Scheibe mit Projektor.
func _beacon() -> void:
	var m := ModelBuilder.new("Beacon")
	var k := MachineKit.new(m, STEEL, DARK, BRONZE, TEAL)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(1.3, 0.0), Vector2(1.2, 0.03), Vector2(1.05, 0.05), Vector2(0, 0.05)], k.frame, 32)
	m.torus(ModelBuilder.facing(Vector3(0, 0.045, 0), Vector3.UP), 1.0, 0.03, k.glow, 36, 5)
	m.torus(ModelBuilder.facing(Vector3(0, 0.045, 0), Vector3.UP), 0.45, 0.02, k.glow, 24, 5)
	m.part("Ring", Vector3(0, 1.2, 0))
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.UP), 0.9, 0.018, k.glow, 36, 5)
	m.save(FOLDER + "beacon.scn")


func _jump_pad() -> void:
	var m := ModelBuilder.new("JumpPad")
	var k := MachineKit.new(m, STEEL, DARK, BRONZE, TEAL)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(1.25, 0.0), Vector2(1.15, 0.08), Vector2(1.0, 0.1), Vector2(0.95, 0.06), Vector2(0, 0.06)], k.frame, 28)
	m.torus(ModelBuilder.facing(Vector3(0, 0.09, 0), Vector3.UP), 1.02, 0.035, k.glow, 32, 5)
	m.part("Plate")
	m.lathe(Transform3D.IDENTITY, [Vector2(0.86, 0.06), Vector2(0.8, 0.1), Vector2(0, 0.1)], k.shell, 24)
	for a in 3:
		var turn := TAU * a / 3.0
		var d := Vector3.FORWARD.rotated(Vector3.UP, turn)
		m.box(d * 0.42 + Vector3(0, 0.1, 0), Vector3(0.36, 0.03, 0.09), k.glow, Vector3(0, turn, 0), Vector2.ONE, 0.005)
		m.box(d * 0.62 + Vector3(0, 0.1, 0), Vector3(0.24, 0.03, 0.07), k.glow, Vector3(0, turn, 0), Vector2.ONE, 0.005)
	m.save(FOLDER + "jump_pad.scn")


## Schwebeplattform, 3,2 m im Quadrat, Oberkante bei 0.
func _platform() -> void:
	var m := ModelBuilder.new("Platform")
	var k := MachineKit.new(m, STEEL, DARK, BRONZE, TEAL)
	m.part("Body")
	m.box(Vector3(0, -0.12, 0), Vector3(3.2, 0.24, 3.2), k.shell, Vector3.ZERO, Vector2.ONE, 0.06)
	m.box(Vector3(0, -0.34, 0), Vector3(2.5, 0.24, 2.5), k.frame, Vector3.ZERO, Vector2(1.15, 1.15), 0.05)
	for turn in 4:
		var spin := Basis(Vector3.UP, turn * PI * 0.5)
		m.box(spin * Vector3(0, -0.12, 1.59), Vector3(2.4, 0.07, 0.04), k.glow, Vector3(0, turn * PI * 0.5, 0), Vector2.ONE, 0.01)
		m.box(spin * Vector3(1.45, -0.02, 1.45), Vector3(0.36, 0.08, 0.36), k.trim, Vector3(0, turn * PI * 0.5, 0), Vector2.ONE, 0.03)
		k.thruster(spin * Vector3(0.95, -0.48, 0.95), 0.18)
	m.save(FOLDER + "platform.scn")


## Laserpfosten, strahlt nach +X.
func _emitter() -> void:
	var m := ModelBuilder.new("Emitter")
	var k := MachineKit.new(m, STEEL, DARK, Color(0.85, 0.6, 0.1), RED)
	m.part("Body")
	m.box(Vector3(0, 0.08, 0), Vector3(0.44, 0.16, 0.5), k.frame, Vector3.ZERO, Vector2(0.85, 0.85), 0.03)
	m.box(Vector3(-0.04, 0.75, 0), Vector3(0.24, 1.3, 0.3), k.shell, Vector3.ZERO, Vector2(0.85, 0.8), 0.04)
	for y: float in [0.55, 1.15]:
		k.eye(Vector3(0.1, y, 0), 0.075, Vector3.RIGHT)
	m.box(Vector3(-0.04, 1.42, 0), Vector3(0.28, 0.08, 0.34), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	m.save(FOLDER + "emitter.scn")


## Bodendüse für Flammen, Dampf oder Strom.
func _vent() -> void:
	var m := ModelBuilder.new("Vent")
	var k := MachineKit.new(m, DARK, STEEL, BRONZE, AMBER)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(1.05, 0.0), Vector2(0.95, 0.07), Vector2(0.72, 0.09), Vector2(0.62, 0.03)], k.frame, 24)
	m.lathe(Transform3D.IDENTITY, [Vector2(0.64, 0.012), Vector2(0, 0.012)], k.glow, 20)
	for a in 5:
		m.box(Vector3((a - 2) * 0.26, 0.045, 0), Vector3(0.09, 0.05, 1.25 * sqrt(1.0 - pow((a - 2) * 0.26 / 0.68, 2.0))), k.shell, Vector3.ZERO, Vector2.ONE, 0.01)
	m.save(FOLDER + "vent.scn")

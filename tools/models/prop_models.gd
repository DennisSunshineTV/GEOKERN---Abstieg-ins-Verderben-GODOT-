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
	_blueprint()
	_heat_module()
	_projector()
	_rubble_block()
	_ice_block()
	_defense_core()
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
	var k := MachineKit.new(m, Color(0.62, 0.64, 0.68), DARK, BRONZE, AMBER)
	m.part("Body")
	# Schlanker Kristall in zwei gekreuzten Haltebügeln
	m.lathe(Transform3D.IDENTITY, [Vector2(0, -0.185), Vector2(0.062, -0.075), Vector2(0.072, 0.0), Vector2(0.062, 0.075), Vector2(0, 0.185)], k.glow, 6)
	for tilt: float in [-0.5, 0.5]:
		m.torus(Transform3D(Basis(Vector3.FORWARD, tilt), Vector3.ZERO), 0.165, 0.0095, k.shell, 28, 6)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(0, 0, side * 0.150), Vector3(0, 0, side * 0.182), 0.019, k.trim, 0.019, 10)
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


## Auftragsgegenstand: Datenplatte mit dem Schnitt durch die Maschine.
func _blueprint() -> void:
	var m := ModelBuilder.new("Blueprint")
	var k := MachineKit.new(m, Color(0.3, 0.32, 0.36), DARK, BRONZE, TEAL)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3(0.78, 0.56, 0.06), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.42, 0, 0), Vector3(0.08, 0.66, 0.12), k.shell, Vector3.ZERO, Vector2.ONE, 0.02)
		for f: float in [-1.0, 1.0]:
			m.torus(ModelBuilder.facing(Vector3(0, 0.02, f * 0.035), Vector3.FORWARD), 0.19, 0.014, k.glow, 26, 4)
			m.torus(ModelBuilder.facing(Vector3(0, 0.02, f * 0.035), Vector3.FORWARD), 0.10, 0.012, k.glow, 20, 4)
			m.box(Vector3(side * 0.27, 0.02, f * 0.035), Vector3(0.13, 0.014, 0.01), k.glow, Vector3.ZERO, Vector2.ONE, 0.0)
			m.box(Vector3(side * 0.14, -0.22, f * 0.035), Vector3(0.2, 0.014, 0.01), k.glow, Vector3.ZERO, Vector2.ONE, 0.0)
	m.save(FOLDER + "blueprint.scn")


## Auftragsgegenstand: experimentelles Hitzeschutzmodul, Kühlkern in goldenem Käfig.
func _heat_module() -> void:
	var m := ModelBuilder.new("HeatModule")
	var k := MachineKit.new(m, Color(0.78, 0.56, 0.2), DARK, Color(0.75, 0.78, 0.82), Color(0.35, 0.85, 1.0))
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.21, k.glow, Vector3.ZERO, -1, 1, 16, 9)
	for turn: float in [0.0, PI / 3.0, TAU / 3.0]:
		m.torus(Transform3D(Basis(Vector3.BACK, turn) * Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), 0.32, 0.03, k.shell, 24, 6)
	for y: float in [-1.0, 1.0]:
		m.lathe(Transform3D(Basis(Vector3.RIGHT, 0.0 if y > 0.0 else PI), Vector3(0, y * 0.27, 0)), [Vector2(0.24, 0), Vector2(0.2, 0.1), Vector2(0.09, 0.16), Vector2(0, 0.16)], k.trim, 12)
	for j in 6:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * j / 6.0)
		m.box(d * 0.36, Vector3(0.05, 0.3, 0.09), k.trim, Vector3(0, TAU * j / 6.0, 0), Vector2.ONE, 0.015)
	m.save(FOLDER + "heat_module.scn")


## Projektionsgenerator: Dreibein mit drehendem Linsenkopf.
func _projector() -> void:
	var m := ModelBuilder.new("Projector")
	var k := MachineKit.new(m, Color(0.62, 0.65, 0.7), DARK, STEEL, Color(0.15, 0.85, 1.0))
	m.part("Body")
	for a in 3:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 3.0)
		m.tube(Vector3(0, 0.95, 0), d * 0.72 + Vector3.UP * 0.04, 0.075, k.frame, 0.055, 8)
		m.box(d * 0.74 + Vector3.UP * 0.05, Vector3(0.3, 0.1, 0.22), k.shell, Vector3(0, -TAU * a / 3.0, 0), Vector2.ONE, 0.03)
	m.lathe(Transform3D(Basis(), Vector3(0, 0.8, 0)), [Vector2(0, 0), Vector2(0.3, 0), Vector2(0.42, 0.16), Vector2(0.3, 0.34), Vector2(0, 0.34)], k.shell, 14)
	m.part("Ring", Vector3(0, 1.5, 0))
	m.ball(Vector3.ZERO, Vector3.ONE * 0.36, k.shell, Vector3.ZERO, -1, 1, 16, 9)
	for a in 3:
		k.eye(Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 3.0) * 0.36, 0.17, Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 3.0))
	m.torus(ModelBuilder.facing(Vector3(0, 0.3, 0), Vector3.UP), 0.34, 0.035, k.glow, 22, 5)
	m.tube(Vector3(0, 0.3, 0), Vector3(0, 0.75, 0), 0.04, k.frame, 0.02, 6)
	m.save(FOLDER + "projector.scn")


## Verschütteter Zugang: Felsbrocken auf einem Schacht, aus dessen Fugen es glüht.
func _rubble_block() -> void:
	var m := ModelBuilder.new("RubbleBlock")
	var k := MachineKit.new(m, Color(0.27, 0.25, 0.28), DARK, Color(0.72, 0.5, 0.12), Color(1.0, 0.5, 0.15))
	var stone := MeshSculptor.Finish.new(Color(0.2, 0.19, 0.22), 0.0, 0.85)
	m.part("Body")
	m.ball(Vector3(0, 0.8, 0), Vector3(0.62, 0.78, 0.62), k.glow, Vector3.ZERO, -1, 1, 10, 6)
	for j in 13:
		var a := j * 2.39996
		var y := 0.22 + 1.75 * (j / 12.0)
		var reach := 0.78 * sqrt(maxf(1.0 - pow(y / 2.3, 2.0), 0.05))
		var size := 0.92 - 0.3 * (j / 12.0) + 0.12 * sin(j * 5.0)
		m.box(Vector3(cos(a) * reach, y, sin(a) * reach), Vector3(size, size * 0.8, size * 0.9), stone if j % 3 else k.shell, Vector3(j * 1.3, j * 2.1, j * 0.7), Vector2(0.72, 0.8), 0.08)
	m.box(Vector3(0.35, 1.5, 0.5), Vector3(1.7, 0.16, 0.16), k.trim, Vector3(0.3, 0.5, 0.7), Vector2.ONE, 0.02)
	m.save(FOLDER + "rubble_block.scn")


## Vereister Durchgang: Eisblock um ein eingefrorenes Ventil.
func _ice_block() -> void:
	var m := ModelBuilder.new("IceBlock")
	var k := MachineKit.new(m, Color(0.62, 0.78, 0.9), DARK, STEEL, Color(0.35, 0.72, 1.0))
	var ice := MeshSculptor.Finish.new(Color(0.55, 0.76, 0.92), 0.1, 0.12, 0.16)
	var snow := MeshSculptor.Finish.new(Color(0.86, 0.92, 0.97), 0.0, 0.8)
	m.part("Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, 1.7, 0), 0.3, k.frame, 0.3, 12)
	m.torus(ModelBuilder.facing(Vector3(0, 1.25, -0.5), Vector3.FORWARD), 0.34, 0.06, MeshSculptor.Finish.new(RED, 0.2, 0.5), 20, 6)
	for j in 9:
		var a := j * 2.39996
		var tall := 2.3 - 0.13 * j
		var out := Vector3(cos(a), 0, sin(a)) * (0.18 + 0.075 * j)
		m.lathe(Transform3D(Basis(Vector3(sin(a), 0, -cos(a)), -0.05 - 0.05 * j) * Basis(Vector3.UP, j * 1.1), out), [Vector2(0.4 - 0.018 * j, 0), Vector2(0.44 - 0.022 * j, tall * 0.62), Vector2(0.0, tall)], ice, 6)
	m.ball(Vector3(0, 0.04, 0), Vector3(1.25, 0.24, 1.15), snow, Vector3.ZERO, 0.0, 1, 14, 4)
	m.save(FOLDER + "ice_block.scn")


## Leitkern der Verteidigungsanlage: gepanzerter Turm mit glühendem Herz.
func _defense_core() -> void:
	var m := ModelBuilder.new("DefenseCore")
	var k := MachineKit.new(m, Color(0.34, 0.31, 0.32), DARK, BRONZE, Color(1.0, 0.36, 0.08))
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(0.92, 0), Vector2(0.92, 0.2), Vector2(0.62, 0.42), Vector2(0.56, 0.6), Vector2(0, 0.6)], k.shell, 8)
	m.ball(Vector3(0, 1.2, 0), Vector3(0.42, 0.55, 0.42), k.glow, Vector3.ZERO, -1, 1, 14, 9)
	for a in 4:
		var spin := Basis(Vector3.UP, a * PI * 0.5 + PI * 0.25)
		m.box(spin * Vector3(0.52, 1.18, 0), Vector3(0.24, 1.4, 0.4), k.shell, Vector3(0, a * PI * 0.5 + PI * 0.25, 0), Vector2(0.7, 0.7), 0.06)
	m.lathe(Transform3D(Basis(), Vector3(0, 1.75, 0)), [Vector2(0, 0), Vector2(0.6, 0), Vector2(0.7, 0.16), Vector2(0.36, 0.46), Vector2(0, 0.52)], k.shell, 8)
	m.part("Ring", Vector3(0, 1.95, 0))
	for a in 2:
		var d := Vector3(0, 0, -1.0 if a == 0 else 1.0)
		m.lathe(ModelBuilder.facing(d * 0.5, d), [Vector2(0.17, 0), Vector2(0.17, 0.2), Vector2(0.11, 0.24), Vector2(0.11, 0.6), Vector2(0.15, 0.62), Vector2(0.15, 0.72), Vector2(0.07, 0.72), Vector2(0, 0.6)], k.trim, 10)
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.UP), 0.66, 0.05, k.glow, 22, 5)
	m.save(FOLDER + "defense_core.scn")


## Nachschubkiste, 1,1 m Kantenlänge.
func _crate() -> void:
	var m := ModelBuilder.new("Crate")
	var k := MachineKit.new(m, Color(0.30, 0.325, 0.36), Color(0.135, 0.145, 0.165), Color(0.60, 0.62, 0.65), AMBER)
	var paint := MeshSculptor.Finish.new(Color(0.80, 0.47, 0.13), 0.1, 0.5)
	m.part("Body")
	# Transportkoffer: dunkler Kern, helle Schalen oben und unten, dazwischen die Lichtfuge
	m.box(Vector3(0, 0.55, 0), Vector3(0.96, 0.98, 0.96), k.frame, Vector3.ZERO, Vector2.ONE, 0.07)
	m.box(Vector3(0, 0.885, 0), Vector3(1.05, 0.40, 1.05), k.shell, Vector3.ZERO, Vector2(0.93, 0.93), 0.05)
	m.box(Vector3(0, 0.275, 0), Vector3(1.05, 0.50, 1.05), k.shell, Vector3.ZERO, Vector2(1.0, 1.0), 0.05)
	m.box(Vector3(0, 1.085, 0), Vector3(0.62, 0.03, 0.62), k.frame, Vector3.ZERO, Vector2.ONE, 0.012)
	m.box(Vector3(0, 1.098, 0), Vector3(0.30, 0.014, 0.07), k.glow, Vector3.ZERO, Vector2.ONE, 0.004)
	for turn in 4:
		var angle := turn * PI * 0.5
		var spin := Basis(Vector3.UP, angle)
		var yaw := Vector3(0, angle, 0)
		m.box(spin * Vector3(0, 0.605, 0.485), Vector3(0.74, 0.035, 0.02), k.glow, yaw, Vector2.ONE, 0.006)
		m.box(spin * Vector3(0, 0.275, 0.528), Vector3(0.66, 0.29, 0.025), k.frame, yaw, Vector2.ONE, 0.010)
		m.box(spin * Vector3(-0.13, 0.275, 0.543), Vector3(0.30, 0.19, 0.016), k.shell, yaw, Vector2.ONE, 0.006)
		m.box(spin * Vector3(0.20, 0.275, 0.543), Vector3(0.20, 0.19, 0.016), paint, yaw, Vector2.ONE, 0.006)
		# Verschluss über der Fuge
		m.box(spin * Vector3(0, 0.605, 0.520), Vector3(0.17, 0.26, 0.05), k.trim, yaw, Vector2(0.85, 1.0), 0.014)
		m.box(spin * Vector3(0, 0.605, 0.549), Vector3(0.07, 0.10, 0.014), k.frame, yaw, Vector2.ONE, 0.004)
		# Eckschutz
		for y: float in [0.10, 0.97]:
			m.box(spin * Vector3(0.462, y, 0.462), Vector3(0.20, 0.20, 0.20), k.trim, yaw, Vector2.ONE * (0.90 if y > 0.5 else 1.0), 0.045)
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

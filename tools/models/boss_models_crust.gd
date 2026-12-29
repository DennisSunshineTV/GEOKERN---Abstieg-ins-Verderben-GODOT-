class_name BossModelsCrust
extends RefCounted
## Bosse der Level 5 bis 10 nach den Vorlagen in docs/referenz/GEOKERN_Erweiterung,
## dazu die Lasten, mit denen sie werfen.

const DARK := Color(0.13, 0.135, 0.15)
const BLACK := Color(0.05, 0.05, 0.055)
const STEEL := Color(0.40, 0.42, 0.45)
const YELLOW := Color(0.80, 0.55, 0.10)
const BRONZE := Color(0.50, 0.39, 0.26)
const AMBER := Color(1.0, 0.55, 0.12)
const RED := Color(1.0, 0.13, 0.07)
const BLUE := Color(0.2, 0.55, 1.0)
## Länge von Ober- und Unterarm der Lastenkrake, siehe boss_07_cargo_kraken.gd.
const KRAKEN_ARM := 17.0

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_wagon()
	_container()
	_rail_breaker()
	_signal_splitter()
	_cargo_kraken()
	_load_anchor()
	_lock_crown()
	_track_hunter()
	_sluice_giant()


# --- Wurflasten ---------------------------------------------------------------

## Güterwagen, Mitte im Ursprung, 7 m lang.
func _wagon() -> void:
	var m := ModelBuilder.new("Wagon")
	var k := MachineKit.new(m, Color(0.46, 0.13, 0.09), DARK, STEEL, AMBER)
	m.part("Body")
	m.box(Vector3(0, 0.25, 0), Vector3(2.6, 2.1, 7.0), k.shell, Vector3.ZERO, Vector2.ONE, 0.06)
	m.box(Vector3(0, 1.36, 0), Vector3(2.8, 0.14, 7.1), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	m.box(Vector3(0, -0.95, 0), Vector3(2.3, 0.3, 7.1), k.frame, Vector3.ZERO, Vector2.ONE, 0.04)
	for side: float in [-1.0, 1.0]:
		for j in 7:
			m.box(Vector3(side * 1.33, 0.25, -3.2 + j * 1.07), Vector3(0.12, 2.1, 0.16), k.trim if j == 3 else k.shell, Vector3.ZERO, Vector2.ONE, 0.02)
		m.box(Vector3(side * 1.34, 0.1, 0), Vector3(0.1, 1.7, 1.5), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
		for z: float in [-2.7, -1.6, 1.6, 2.7]:
			m.tube(Vector3(side * 0.7, -1.3, z), Vector3(side * 0.92, -1.3, z), 0.42, k.trim, 0.42, 14)
	for end: float in [-1.0, 1.0]:
		m.box(Vector3(0, -1.1, end * 2.15), Vector3(1.6, 0.3, 1.9), k.frame, Vector3.ZERO, Vector2.ONE, 0.04)
		m.box(Vector3(0, -0.9, end * 3.8), Vector3(0.4, 0.4, 0.6), k.trim, Vector3.ZERO, Vector2.ONE, 0.05)
	m.save(_folder + "cargo_wagon.scn")


func _container() -> void:
	var m := ModelBuilder.new("Container")
	var k := MachineKit.new(m, Color(0.20, 0.30, 0.38), DARK, STEEL, AMBER)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3(2.3, 2.3, 4.6), k.shell, Vector3.ZERO, Vector2.ONE, 0.04)
	for side: float in [-1.0, 1.0]:
		for j in 7:
			m.box(Vector3(side * 1.15, 0, -1.95 + j * 0.65), Vector3(0.12, 1.9, 0.26), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
		for y: float in [-1.0, 1.0]:
			m.box(Vector3(side * 1.12, y * 1.12, 0), Vector3(0.2, 0.2, 4.7), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
			for z: float in [-1.0, 1.0]:
				m.box(Vector3(side * 1.12, y * 1.12, z * 2.28), Vector3(0.3, 0.3, 0.3), k.trim, Vector3.ZERO, Vector2.ONE, 0.04)
		m.tube(Vector3(side * 0.3, -1.0, -2.33), Vector3(side * 0.3, 1.0, -2.33), 0.04, k.trim, 0.04, 6)
	m.save(_folder + "cargo_container.scn")


# --- Bosse --------------------------------------------------------------------

## 5 Schienenbrecher: vierbeiniger Gleisbaukran mit Kabine, Geländern und Greifarm.
func _rail_breaker() -> void:
	var m := ModelBuilder.new("RailBreaker")
	var k := MachineKit.new(m, YELLOW, DARK, STEEL, AMBER)
	var black := MeshSculptor.Finish.new(BLACK, 0.3, 0.5)
	var red := MeshSculptor.Finish.new(RED, 0.0, 0.3, 1.0)
	m.part("Body")
	m.box(Vector3(0, 0, 0), Vector3(4.6, 1.1, 5.6), k.frame, Vector3.ZERO, Vector2(1.05, 1.04), 0.14)
	m.box(Vector3(0, 0.75, 0), Vector3(5.2, 0.5, 6.2), k.shell, Vector3.ZERO, Vector2.ONE, 0.08)
	m.box(Vector3(0, -0.8, 0), Vector3(2.6, 0.7, 4.2), k.frame, Vector3.ZERO, Vector2(1.2, 1.1), 0.1)
	for j in 9:
		for end: float in [-1.0, 1.0]:
			m.box(Vector3(-2.3 + j * 0.575, 0.75, end * 3.11), Vector3(0.26, 0.42, 0.04), black, Vector3(0, 0, 0.5), Vector2.ONE, 0.0)
	for side: float in [-1.0, 1.0]:
		# Geländer auf dem Deck
		for y: float in [1.55, 2.0]:
			m.tube(Vector3(side * 2.5, y, -2.9), Vector3(side * 2.5, y, 2.9), 0.04, k.shell, 0.04, 6)
		for j in 6:
			m.tube(Vector3(side * 2.5, 1.0, -2.9 + j * 1.16), Vector3(side * 2.5, 2.0, -2.9 + j * 1.16), 0.045, k.shell, 0.045, 6)
		m.hose(PackedVector3Array([Vector3(side * 1.2, -0.9, -2.0), Vector3(side * 2.1, -1.5, -0.6), Vector3(side * 1.9, -0.6, 1.4)]), 0.12, k.frame)
	for j in 2:
		m.box(Vector3(-0.7 + j * 1.4, 0.0, -2.9), Vector3(0.7, 0.4, 0.14), k.glow, Vector3.ZERO, Vector2.ONE, 0.04)
	# Vier Antriebe an den Ecken, die nach schweren Angriffen glühen
	for j in 4:
		var side := -1.0 if j % 2 == 0 else 1.0
		var end := -1.0 if j < 2 else 1.0
		m.part("Motor%d" % j, Vector3(side * 2.35, 0.1, end * 1.35), "Body")
		m.tube(Vector3(side * -0.3, 0, 0), Vector3(side * 0.75, 0, 0), 0.8, k.frame, 0.72, 18)
		m.torus(ModelBuilder.facing(Vector3(side * 0.7, 0, 0), Vector3(side, 0, 0)), 0.62, 0.14, k.trim, 18, 6)
		m.ball(Vector3(side * 0.62, 0, 0), Vector3(0.26, 0.5, 0.5), k.glow, Vector3.ZERO, -1, 1, 14, 7)
		for f in 4:
			m.box(Vector3(side * 0.88, -0.36 + f * 0.24, 0), Vector3(0.1, 0.07, 1.0), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	m.part("Upper", Vector3(0, 1.0, 0.3), "Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, 0.45, 0), 1.75, k.trim, 1.75, 24)
	m.box(Vector3(0.2, 1.5, 0.9), Vector3(3.2, 2.1, 3.0), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.14)
	m.box(Vector3(0.2, 1.5, 2.7), Vector3(3.0, 1.7, 1.0), k.frame, Vector3.ZERO, Vector2(0.9, 0.85), 0.12)
	for j in 4:
		m.box(Vector3(-0.9 + j * 0.72, 1.5, 3.22), Vector3(0.4, 1.1, 0.06), black, Vector3.ZERO, Vector2.ONE, 0.02)
	# Kabine mit leuchtenden Fenstern
	m.box(Vector3(-1.05, 2.0, -1.2), Vector3(1.6, 2.1, 1.7), k.shell, Vector3.ZERO, Vector2(0.84, 0.86), 0.1)
	m.box(Vector3(-1.05, 2.3, -2.02), Vector3(1.24, 0.95, 0.1), k.glow, Vector3(0.12, 0, 0), Vector2(0.9, 1), 0.03)
	m.box(Vector3(-1.86, 2.3, -1.2), Vector3(0.08, 0.85, 1.1), k.glow, Vector3(0, 0, -0.08), Vector2.ONE, 0.03)
	m.box(Vector3(-1.05, 1.62, -2.1), Vector3(1.5, 0.16, 0.2), black, Vector3.ZERO, Vector2.ONE, 0.02)
	m.tube(Vector3(-1.05, 3.05, -1.0), Vector3(-1.05, 3.3, -1.0), 0.2, k.frame, 0.2, 12)
	m.ball(Vector3(-1.05, 3.42, -1.0), Vector3(0.2, 0.24, 0.2), red, Vector3.ZERO, -1, 1, 12, 6)
	# Ausleger mit Streben
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(1.0 + side * 0.5, 2.6, -0.3), Vector3(0.24, 2.6, 0.5), k.trim, Vector3(0.12, 0, 0), Vector2.ONE, 0.04)
		m.tube(Vector3(1.0 + side * 0.4, 3.7, 0.2), Vector3(0.6 + side * 0.5, 2.5, 2.6), 0.07, k.frame, 0.07, 6)
	m.tube(Vector3(0.3, 3.7, -0.4), Vector3(1.7, 3.7, -0.4), 0.42, k.frame, 0.42, 16)
	m.tube(Vector3(1.4, 2.4, 2.0), Vector3(1.4, 4.0, 2.3), 0.2, k.frame, 0.17, 10)
	for j in 4:
		k.limb("Leg%d" % j, 2.5, 2.9, 1.0, &"pad", 1.05)
		m.box(Vector3(0, 0.12, 0), Vector3(0.9, 0.2, 0.9), black, Vector3.ZERO, Vector2.ONE, 0.04)
	k.limb("Arm0", 5.0, 5.0, 0.85, &"none")
	m.tube(Vector3(0, 0, 0), Vector3(0, -0.7, 0), 0.5, k.frame, 0.7, 14)
	m.torus(ModelBuilder.facing(Vector3(0, -0.7, 0), Vector3.UP), 0.72, 0.16, k.shell, 20, 6)
	for j in 5:
		var a := TAU * j / 5.0
		var d := Vector3(sin(a), 0, cos(a))
		m.box(d * 0.95 + Vector3(0, -1.15, 0), Vector3(0.42, 1.3, 0.36), k.shell, Vector3(-0.55, a, 0), Vector2.ONE, 0.06)
		m.spike(d * 1.25 + Vector3(0, -1.6, 0), d * 0.55 + Vector3(0, -2.9, 0), 0.3, d, k.trim)
	m.save(_folder + "rail_breaker.scn")


## 6 Funkspalter: zerbrochener Antennenring um einen Blitzkern, darunter Greifklauen.
func _signal_splitter() -> void:
	var m := ModelBuilder.new("SignalSplitter")
	var k := MachineKit.new(m, Color(0.17, 0.19, 0.24), Color(0.08, 0.085, 0.1), STEEL, BLUE)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.78, k.glow, Vector3.ZERO, -1, 1, 20, 12)
	for turn: float in [0.0, PI / 3.0, TAU / 3.0]:
		m.torus(Transform3D(Basis(Vector3.BACK, turn), Vector3.ZERO), 0.94, 0.09, k.frame, 26, 6)
	m.box(Vector3(0, 1.15, 0.1), Vector3(1.3, 0.7, 1.1), k.shell, Vector3.ZERO, Vector2(0.6, 0.7), 0.12)
	m.box(Vector3(0, -1.15, 0.1), Vector3(1.5, 0.7, 1.2), k.shell, Vector3.ZERO, Vector2(1.3, 1.2), 0.12)
	m.box(Vector3(0, 0, 0.95), Vector3(1.2, 1.4, 0.6), k.shell, Vector3.ZERO, Vector2(0.8, 0.8), 0.12)
	m.marker("Muzzle", Vector3(0, 0, -1.1))
	m.part("Ring", Vector3.ZERO, "Body")
	for j in 17:
		# Lücke rechts oben: Der Ring ist gebrochen.
		var a := TAU * j / 20.0 + 0.5
		var out := Vector3(sin(a), cos(a), 0)
		m.box(out * 2.35, Vector3(0.82, 0.42, 0.62), k.shell if j % 3 else k.frame, Vector3(0, 0, -a), Vector2(1.08, 1), 0.06)
		if j % 2 == 0:
			m.box(out * 2.12, Vector3(0.4, 0.06, 0.34), k.glow, Vector3(0, 0, -a), Vector2.ONE, 0.01)
		if j % 4 == 1:
			m.tube(out * 2.5, out * (3.3 + 0.35 * (j % 3)), 0.06, k.trim, 0.02, 6)
			m.box(out * 2.95, Vector3(0.42, 0.04, 0.04), k.trim, Vector3(0, 0, -a), Vector2.ONE, 0.0)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		m.box(Vector3(sin(a), cos(a), 0.2) * 1.65, Vector3(0.24, 1.2, 0.26), k.frame, Vector3(0, 0, -a), Vector2.ONE, 0.04)
	# Hängende Klauen
	for j in 5:
		var a := lerpf(-1.15, 1.15, j / 4.0)
		m.part("Claw%d" % j, Vector3(sin(a) * 0.8, -1.35, 0.15 - cos(a) * 0.2), "Body", Vector3(0, 0, a * 0.55))
		m.ball(Vector3.ZERO, Vector3.ONE * 0.24, k.frame, Vector3.ZERO, -1, 1, 10, 6)
		m.box(Vector3(0, -0.65, 0), Vector3(0.3, 1.2, 0.34), k.shell, Vector3.ZERO, Vector2(1.2, 1.2), 0.05)
		m.ball(Vector3(0, -1.3, 0), Vector3.ONE * 0.18, k.glow, Vector3.ZERO, -1, 1, 8, 5)
		m.spike(Vector3(0, -1.3, 0), Vector3(-sin(a) * 0.5, -3.0 - 0.25 * (j % 2), -0.35), 0.2, Vector3.FORWARD, k.trim)
	m.save(_folder + "signal_splitter.scn")


## 7 Lastenkrake: Lagerkran mit Glaskanzel, der auf acht langen Armen hoch über der Halle
## steht. Arme, Greifmagnete und Seile führt der Boss selbst.
func _cargo_kraken() -> void:
	var m := ModelBuilder.new("CargoKraken")
	var k := MachineKit.new(m, YELLOW, DARK, STEEL, AMBER)
	var black := MeshSculptor.Finish.new(BLACK, 0.3, 0.5)
	var red := MeshSculptor.Finish.new(RED, 0.0, 0.3, 1.0)
	# Drehkranz: Er steht fest, an ihm hängen die acht Arme.
	m.part("Hub")
	m.tube(Vector3(0, 0.7, 0), Vector3(0, 1.9, 0), 2.5, k.frame, 2.2, 24)
	m.torus(ModelBuilder.facing(Vector3(0, 1.2, 0), Vector3.UP), 2.55, 0.28, k.trim, 28, 8)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		m.box(out * 2.75 + Vector3(0, 1.3, 0), Vector3(1.5, 1.5, 1.7), k.shell if j % 2 == 0 else black, Vector3(0, PI * 0.5 - a, 0), Vector2(0.86, 0.9), 0.12)
		m.box(out * 3.62 + Vector3(0, 1.55, 0), Vector3(0.7, 0.16, 0.08), k.glow, Vector3(0, PI * 0.5 - a, 0), Vector2.ONE, 0.02)
	m.part("Body")
	# Maschinenhaus mit Laufgang
	m.box(Vector3(0, 2.6, 0.3), Vector3(4.4, 1.5, 4.8), k.shell, Vector3.ZERO, Vector2(0.94, 0.95), 0.14)
	m.box(Vector3(0, 3.42, 0.3), Vector3(5.0, 0.16, 5.6), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 2.2, 2.6, 0.3), Vector3(0.16, 0.9, 3.4), black, Vector3.ZERO, Vector2.ONE, 0.03)
		for y: float in [3.95, 4.4]:
			m.tube(Vector3(side * 2.42, y, -2.4), Vector3(side * 2.42, y, 3.0), 0.04, k.shell, 0.04, 6)
			m.tube(Vector3(-2.42, y, 0.3 + side * 2.7), Vector3(2.42, y, 0.3 + side * 2.7), 0.04, k.shell, 0.04, 6)
		for j in 6:
			m.tube(Vector3(side * 2.42, 3.4, -2.4 + j * 1.08), Vector3(side * 2.42, 4.4, -2.4 + j * 1.08), 0.045, k.shell, 0.045, 6)
	# Kranturm mit Seiltrommeln
	m.box(Vector3(0, 4.7, 0.9), Vector3(2.5, 2.5, 2.4), k.shell, Vector3.ZERO, Vector2(0.82, 0.86), 0.12)
	m.box(Vector3(0, 4.7, -0.36), Vector3(1.5, 1.4, 0.12), black, Vector3.ZERO, Vector2.ONE, 0.03)
	for j in 4:
		m.box(Vector3(0, 4.2 + j * 0.34, -0.44), Vector3(1.3, 0.1, 0.08), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 1.2, 4.6, 0.9), Vector3(side * 2.1, 4.6, 0.9), 0.85, k.frame, 0.85, 18)
		m.torus(ModelBuilder.facing(Vector3(side * 2.1, 4.6, 0.9), Vector3(side, 0, 0)), 0.85, 0.12, k.trim, 18, 6)
		m.hose(PackedVector3Array([Vector3(side * 1.7, 4.0, 0.4), Vector3(side * 2.2, 2.4, -1.3), Vector3(side * 1.5, 0.3, -1.4)]), 0.13, k.frame)
	m.tube(Vector3(0, 5.9, 0.9), Vector3(0, 7.4, 0.9), 0.12, k.frame, 0.07, 8)
	m.ball(Vector3(0, 7.5, 0.9), Vector3.ONE * 0.2, red, Vector3.ZERO, -1, 1, 12, 6)
	# Kanzel: sechseckiger Glasrumpf mit Rippen, hängt vorn unter dem Kranz
	var glass: Array[Vector2] = [Vector2(0.75, -1.5), Vector2(1.45, -0.75), Vector2(1.6, 0.25), Vector2(1.25, 0.95)]
	m.lathe(Transform3D(Basis(Vector3.UP, PI / 6.0), Vector3(0, -0.45, -0.9)), glass, MeshSculptor.Finish.new(Color(0.95, 0.56, 0.18), 0.0, 0.25, 0.42), 6)
	for j in 6:
		var a := TAU * (j + 0.5) / 6.0 + PI / 6.0
		var points := PackedVector3Array()
		for step in glass:
			points.append(Vector3(sin(a) * (step.x + 0.05), step.y - 0.45, cos(a) * (step.x + 0.05) - 0.9))
		for j2 in points.size() - 1:
			m.tube(points[j2], points[j2 + 1], 0.09, k.frame, 0.09, 6)
	for ring: Vector2 in [Vector2(1.62, -0.2), Vector2(1.46, -1.2)]:
		m.torus(ModelBuilder.facing(Vector3(0, ring.y, -0.9), Vector3.UP), ring.x, 0.1, k.shell, 6, 6)
	m.box(Vector3(0, 0.62, -0.9), Vector3(3.0, 0.5, 3.0), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.12)
	m.tube(Vector3(0, -2.2, -0.9), Vector3(0, -1.85, -0.9), 0.85, k.frame, 0.95, 18)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.75, -0.3, -0.7), Vector3(0.34, 1.6, 1.8), k.shell, Vector3(0, 0, side * -0.12), Vector2(0.8, 0.8), 0.08)
		m.box(Vector3(side * 0.95, 0.62, -2.44), Vector3(0.6, 0.26, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	m.marker("Muzzle", Vector3(0, -0.6, -2.6))
	m.marker("Winch0", Vector3(-1.7, 0.6, 1.2))
	m.marker("Winch1", Vector3(1.7, 0.6, 1.2))
	for j in 8:
		_kraken_arm(m, k, "Leg%d" % j, black)
		m.box(Vector3(0, -0.1, 0), Vector3(2.0, 0.9, 2.0), k.shell, Vector3.ZERO, Vector2(0.75, 0.75), 0.1)
		m.box(Vector3(0, -0.62, 0), Vector3(2.5, 0.3, 2.5), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
	# Zwei Greifmagnete, Ursprung an der Unterseite, dazu ein Seil von einem Meter Länge
	for j in 2:
		m.part("Magnet%d" % j)
		m.tube(Vector3(0, 0, 0), Vector3(0, 0.55, 0), 1.5, k.frame, 1.5, 24)
		m.torus(ModelBuilder.facing(Vector3(0, 0.3, 0), Vector3.UP), 1.5, 0.16, k.shell, 24, 6)
		m.torus(ModelBuilder.facing(Vector3(0, 0.02, 0), Vector3.UP), 1.05, 0.1, k.glow, 24, 6)
		m.tube(Vector3(0, 0.55, 0), Vector3(0, 1.0, 0), 1.1, k.shell, 0.6, 18)
		m.tube(Vector3(0, 1.0, 0), Vector3(0, 1.5, 0), 0.3, k.trim, 0.2, 10)
		for c in 4:
			var a := TAU * (c + 0.5) / 4.0
			var out := Vector3(sin(a), 0, cos(a))
			m.box(out * 1.72 + Vector3(0, 0.3, 0), Vector3(0.5, 0.9, 0.4), k.shell, Vector3(0, a, 0), Vector2(0.8, 0.9), 0.06)
			m.spike(out * 1.78 + Vector3(0, -0.05, 0), out * 1.5 + Vector3(0, -0.6, 0), 0.3, out, k.trim)
		m.part("Cable%d" % j)
		for x: float in [-0.22, 0.22]:
			m.tube(Vector3(x, 0, 0), Vector3(x, 1, 0), 0.06, black, 0.06, 6)
	m.save(_folder + "cargo_kraken.scn")


## Kranarm aus gelben Schalen über dunklem Träger, mit Hydraulik und Warnstreifen. Endet
## mit dem leeren Fuß, damit der Pfeilerschuh dort weitergebaut werden kann.
func _kraken_arm(m: ModelBuilder, k: MachineKit, name: String, black: MeshSculptor.Finish) -> void:
	var length := KRAKEN_ARM
	m.part(name + "Upper")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.95, k.frame, Vector3.ZERO, -1, 1, 14, 8)
	m.tube(Vector3.ZERO, Vector3(0, -length, 0), 0.5, k.frame, 0.42, 12)
	_arm_shells(m, k, black, [Vector3(-2.9, 2.9, 1.5), Vector3(-7.2, 4.0, 1.65), Vector3(-12.2, 4.2, 1.45)])
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.62, -1.0, 0.95), Vector3(side * 0.62, -6.8, 1.25), 0.2, k.frame, 0.2, 10)
		m.tube(Vector3(side * 0.62, -6.8, 1.25), Vector3(side * 0.62, -10.6, 1.05), 0.11, k.trim, 0.11, 8)
	m.hose(PackedVector3Array([Vector3(0.5, -0.8, -0.9), Vector3(0.9, -5.0, -1.3), Vector3(0.6, -10.0, -1.1), Vector3(0.5, -16.0, -0.8)]), 0.1, k.frame)
	m.part(name + "Lower")
	m.tube(Vector3(-1.15, 0, 0), Vector3(1.15, 0, 0), 0.95, k.frame, 0.95, 18)
	for side: float in [-1.0, 1.0]:
		m.torus(ModelBuilder.facing(Vector3(side * 1.15, 0, 0), Vector3(side, 0, 0)), 0.8, 0.13, k.shell, 18, 6)
		m.tube(Vector3(side * 0.6, -1.0, 0.85), Vector3(side * 0.6, -5.4, 1.1), 0.19, k.frame, 0.19, 10)
		m.tube(Vector3(side * 0.6, -5.4, 1.1), Vector3(side * 0.6, -9.0, 0.9), 0.1, k.trim, 0.1, 8)
	m.tube(Vector3.ZERO, Vector3(0, -length, 0), 0.42, k.frame, 0.36, 12)
	_arm_shells(m, k, black, [Vector3(-3.3, 3.4, 1.5), Vector3(-8.4, 4.2, 1.35), Vector3(-13.2, 3.2, 1.2)])
	m.part(name + "Foot")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.62, k.frame, Vector3.ZERO, -1, 1, 12, 7)


## Schalen eines Kranarms: Mitte entlang des Arms, Länge und Dicke.
func _arm_shells(m: ModelBuilder, k: MachineKit, black: MeshSculptor.Finish, shells: Array[Vector3]) -> void:
	for item in shells:
		var w := item.z
		m.box(Vector3(0, item.x, 0), Vector3(w, item.y, w * 1.1), k.shell, Vector3.ZERO, Vector2(1.06, 1.06), 0.12)
		for end: float in [-1.0, 1.0]:
			m.box(Vector3(0, item.x + end * (item.y * 0.5 + 0.12), 0), Vector3(w * 1.12, 0.26, w * 1.22), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
		for side: float in [-1.0, 1.0]:
			m.box(Vector3(side * w * 0.52, item.x, 0), Vector3(0.1, item.y * 0.66, w * 0.62), black, Vector3.ZERO, Vector2.ONE, 0.03)
			m.box(Vector3(side * w * 0.57, item.x + item.y * 0.2, 0), Vector3(0.06, item.y * 0.16, w * 0.22), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
		# Warnstreifen quer über die Unterseite
		for j in 3:
			m.box(Vector3(0, item.x - item.y * 0.32 + j * 0.42, -w * 0.56), Vector3(w * 0.9, 0.2, 0.04), black, Vector3(0, 0, 0.35), Vector2.ONE, 0.0)


## Lastanker im Hallenboden: flache Stahlplatte mit Öse, daran klemmt der Magnet fest.
func _load_anchor() -> void:
	var m := ModelBuilder.new("LoadAnchor")
	var k := MachineKit.new(m, YELLOW, DARK, STEEL, AMBER)
	m.part("Body")
	m.tube(Vector3(0, 0.0, 0), Vector3(0, 0.07, 0), 2.1, k.frame, 2.0, 8)
	m.torus(ModelBuilder.facing(Vector3(0, 0.07, 0), Vector3.UP), 1.72, 0.07, k.glow, 32, 5)
	m.torus(ModelBuilder.facing(Vector3(0, 0.07, 0), Vector3.UP), 0.7, 0.05, k.glow, 24, 5)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var out := Vector3(sin(a), 0, cos(a))
		m.box(out * 1.22 + Vector3(0, 0.07, 0), Vector3(0.3, 0.05, 0.7), k.shell, Vector3(0, a, 0), Vector2.ONE, 0.01)
		m.tube(out * 1.9 + Vector3(0, 0.05, 0), out * 1.9 + Vector3(0, 0.13, 0), 0.08, k.trim, 0.08, 8)
	m.save(_folder + "load_anchor.scn")


## 8 Sperrkrone: Kern in sechs Panzersegmenten, die sich wie eine Krone öffnen.
func _lock_crown() -> void:
	var m := ModelBuilder.new("LockCrown")
	var k := MachineKit.new(m, Color(0.23, 0.235, 0.26), DARK, STEEL, RED)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3.ONE * 1.02, k.glow, Vector3.ZERO, -1, 1, 22, 12)
	for y: float in [-0.5, 0.0, 0.5]:
		m.torus(Transform3D(Basis(), Vector3(0, y, 0)), 1.06 * sqrt(1.0 - y * y * 0.8), 0.07, k.frame, 26, 5)
	m.lathe(Transform3D(Basis(), Vector3(0, -1.75, 0)), [Vector2(0.4, 0), Vector2(1.5, 0.25), Vector2(1.75, 0.6), Vector2(1.45, 0.95), Vector2(0.9, 1.0)], k.shell, 24)
	m.torus(Transform3D(Basis(), Vector3(0, -1.12, 0)), 1.7, 0.08, k.glow, 30, 5)
	for j in 4:
		m.box(Vector3(sin(TAU * (j + 0.5) / 4.0), 0, cos(TAU * (j + 0.5) / 4.0)) * 1.35 + Vector3(0, -1.4, 0), Vector3(0.7, 0.6, 0.7), k.frame, Vector3(0, TAU * (j + 0.5) / 4.0, 0), Vector2.ONE, 0.08)
	m.part("Crown", Vector3.ZERO, "Body")
	for j in 6:
		var a := TAU * j / 6.0
		var out := Vector3(sin(a), 0, cos(a))
		m.part("Petal%d" % j, out * 1.35 + Vector3(0, -0.95, 0), "Crown", Vector3(0, a, 0))
		# Platten laufen nach oben zu, Blickrichtung des Teils ist +Z nach außen
		m.box(Vector3(0, 0.45, 0.22), Vector3(1.7, 1.0, 0.34), k.shell, Vector3(-0.22, 0, 0), Vector2(1.06, 1), 0.08)
		m.box(Vector3(0, 1.4, 0.16), Vector3(1.6, 1.05, 0.32), k.shell, Vector3(0.24, 0, 0), Vector2(0.72, 1), 0.08)
		m.box(Vector3(0, 0.95, 0.42), Vector3(0.9, 0.8, 0.16), k.trim, Vector3.ZERO, Vector2(0.8, 1), 0.05)
		m.box(Vector3(0, 0.95, 0.52), Vector3(0.14, 0.62, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
		m.spike(Vector3(0, 1.7, 0.02), Vector3(0, 3.5 + 0.35 * (j % 2), 0.2), 0.42, Vector3.BACK, k.shell)
		m.spike(Vector3(0, 2.75, 0.12), Vector3(0, 3.95 + 0.35 * (j % 2), 0.24), 0.16, Vector3.BACK, k.glow)
	for j in 4:
		k.limb("Leg%d" % j, 1.5, 1.8, 0.62, &"claw", 1.05)
	m.save(_folder + "lock_crown.scn")


## 9 Trassenhetzer: stählerner Skorpion mit langem Gliederschwanz und Scheren.
func _track_hunter() -> void:
	var m := ModelBuilder.new("TrackHunter")
	var k := MachineKit.new(m, Color(0.36, 0.37, 0.40), DARK, Color(0.55, 0.56, 0.6), RED)
	m.part("Body")
	m.ball(Vector3(0, 0, 0.2), Vector3(1.15, 0.62, 1.7), k.shell, Vector3.ZERO, -1, 1, 18, 9)
	m.ball(Vector3(0, -0.12, 0.2), Vector3(1.0, 0.55, 1.6), k.frame, Vector3.ZERO, -1, 1, 14, 8)
	for j in 4:
		m.box(Vector3(0, 0.55 - j * 0.03, -0.7 + j * 0.62), Vector3(1.7 - j * 0.1, 0.2, 0.5), k.trim if j % 2 else k.shell, Vector3(0.18, 0, 0), Vector2(0.8, 1), 0.05)
	m.box(Vector3(0, 0.02, -1.45), Vector3(1.3, 0.7, 0.8), k.shell, Vector3.ZERO, Vector2(0.75, 0.75), 0.1)
	for side: float in [-1.0, 1.0]:
		k.eye(Vector3(side * 0.32, 0.12, -1.88), 0.15)
		m.box(Vector3(side * 0.62, 0.22, -1.72), Vector3(0.16, 0.1, 0.2), k.glow, Vector3(0, side * -0.5, 0), Vector2.ONE, 0.02)
		m.spike(Vector3(side * 0.25, -0.3, -1.7), Vector3(side * 0.12, -0.55, -2.4), 0.14, Vector3.UP, k.trim)
	m.marker("Muzzle", Vector3(0, 0.05, -2.2))
	for j in 7:
		m.part("Tail%d" % j)
		var w := lerpf(0.52, 0.28, j / 6.0)
		m.ball(Vector3.ZERO, Vector3.ONE * w * 0.8, k.frame, Vector3.ZERO, -1, 1, 10, 6)
		m.box(Vector3(0, 0, -0.42), Vector3(w * 1.7, w * 1.4, 0.72), k.shell, Vector3.ZERO, Vector2(0.86, 0.86), 0.06)
		m.box(Vector3(0, w * 0.75, -0.42), Vector3(w * 0.5, 0.08, 0.5), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.part("Sting")
	m.ball(Vector3.ZERO, Vector3.ONE * 0.4, k.shell, Vector3.ZERO, -1, 1, 12, 7)
	m.spike(Vector3(0, 0, -0.2), Vector3(0, -0.5, -1.7), 0.26, Vector3.UP, k.trim)
	m.ball(Vector3(0, 0, -0.32), Vector3.ONE * 0.22, k.glow, Vector3.ZERO, -1, 1, 10, 6)
	for j in 6:
		k.limb("Leg%d" % j, 1.15, 1.5, 0.36, &"point")
	for side in 2:
		k.limb("Arm%d" % side, 1.2, 1.3, 0.46, &"none")
		var s := -1.0 if side == 0 else 1.0
		m.box(Vector3(0, -0.45, 0), Vector3(0.75, 0.8, 0.5), k.shell, Vector3.ZERO, Vector2(0.8, 0.9), 0.1)
		m.spike(Vector3(s * 0.3, -0.7, 0), Vector3(s * 0.12, -1.9, 0), 0.24, Vector3(s, 0, 0), k.trim)
		m.spike(Vector3(-s * 0.28, -0.7, 0), Vector3(-s * 0.02, -1.6, 0), 0.18, Vector3(-s, 0, 0), k.trim)
		m.box(Vector3(0, -0.45, -0.28), Vector3(0.3, 0.4, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.save(_folder + "track_hunter.scn")


## 10 Schleusenriese: gekrönter Koloss aus Bronze und Stein mit Stab und Brustring.
func _sluice_giant() -> void:
	var m := ModelBuilder.new("SluiceGiant")
	var k := MachineKit.new(m, Color(0.40, 0.355, 0.30), Color(0.14, 0.135, 0.135), BRONZE, AMBER)
	BossModels.mech_torso(m, k, Vector3(4.9, 3.1, 2.7), 1.45, 0.8)
	# Brustring mit Leuchtkern
	m.torus(ModelBuilder.facing(Vector3(0, 2.35, -1.5), Vector3.FORWARD), 0.98, 0.26, k.trim, 28, 8)
	m.torus(ModelBuilder.facing(Vector3(0, 2.35, -1.62), Vector3.FORWARD), 0.7, 0.11, k.glow, 26, 6)
	m.ball(Vector3(0, 2.35, -1.45), Vector3(0.42, 0.42, 0.3), k.glow, Vector3.ZERO, -1, 1, 16, 8)
	for j in 8:
		var a := TAU * j / 8.0
		m.box(Vector3(sin(a) * 1.2, 2.35 + cos(a) * 1.2, -1.5), Vector3(0.3, 0.42, 0.34), k.shell, Vector3(0, 0, -a), Vector2(0.8, 1), 0.05)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 3.0, 3.5, 0), Vector3(1.45, 1.25, 1.5), k.shell, Vector3(0, 0, side * -0.35), -0.45, 1, 16, 7)
		m.torus(Transform3D(Basis(Vector3.BACK, side * -0.35), Vector3(side * 2.95, 3.3, 0)), 1.36, 0.14, k.trim, 22, 6)
		m.spike(Vector3(side * 3.2, 4.4, 0.1), Vector3(side * 4.1, 6.0, 0.7), 0.42, Vector3.BACK, k.trim)
		m.box(Vector3(side * 1.1, -0.9, -1.1), Vector3(0.9, 1.9, 0.24), k.shell, Vector3(0.1, 0, side * 0.08), Vector2(1.2, 1), 0.06)
	# Hydraulikzylinder am Rücken
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.9, 1.0, 1.7), Vector3(side * 1.1, 4.4, 1.9), 0.4, k.trim, 0.4, 16)
		m.tube(Vector3(side * 1.1, 4.4, 1.9), Vector3(side * 1.2, 5.6, 2.0), 0.24, MeshSculptor.Finish.new(Color(0.8, 0.82, 0.85), 0.9, 0.2), 0.24, 14)
	for j in 2:
		var side := -1.0 if j == 0 else 1.0
		# Kühlmodule an den Flanken: Klappe außen, Glut dahinter
		m.part("Cooler%d" % j, Vector3(side * 2.35, 1.55, 0.1), "Torso")
		m.box(Vector3(side * 0.1, 0, 0), Vector3(0.3, 1.6, 1.6), k.frame, Vector3.ZERO, Vector2.ONE, 0.08)
		for f in 5:
			m.box(Vector3(side * 0.24, -0.6 + f * 0.3, 0), Vector3(0.12, 0.14, 1.3), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
		m.part("Flap%d" % j, Vector3(side * 2.68, 2.45, 0.1), "Torso")
		m.box(Vector3(0, -0.92, 0), Vector3(0.2, 1.85, 1.9), k.shell, Vector3.ZERO, Vector2.ONE, 0.07)
		m.box(Vector3(side * 0.12, -0.92, 0), Vector3(0.1, 1.2, 0.5), k.trim, Vector3.ZERO, Vector2.ONE, 0.04)
	m.part("Head", Vector3(0, 4.0, -0.35), "Torso")
	m.box(Vector3(0, 0.6, 0), Vector3(1.25, 1.4, 1.35), k.shell, Vector3.ZERO, Vector2(0.72, 0.8), 0.14)
	m.box(Vector3(0, 0.25, -0.68), Vector3(0.8, 0.8, 0.24), k.trim, Vector3.ZERO, Vector2(1.25, 1), 0.08)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.27, 0.72, -0.62), Vector3(0.36, 0.12, 0.12), k.glow, Vector3(0, 0, side * 0.28), Vector2.ONE, 0.03)
	for j in 7:
		var a := lerpf(-1.25, 1.25, j / 6.0)
		var tall := 1.9 if j == 3 else (1.5 if j % 2 else 1.1)
		m.spike(Vector3(sin(a) * 0.55, 1.15, 0.1 - cos(a) * 0.3), Vector3(sin(a) * 1.5, 1.2 + tall, 0.35 - cos(a) * 0.3), 0.24, Vector3.BACK, k.trim)
	for side in 2:
		k.limb("Leg%d" % side, 2.6, 2.7, 1.2, &"pad", 1.05)
		k.limb("Arm%d" % side, 2.8, 2.8, 1.0, &"hand")
	# Stab in der rechten Hand, quer zu den Fingern
	m.part("Staff")
	m.tube(Vector3(0, -5.2, 0), Vector3(0, 6.0, 0), 0.22, k.frame, 0.2, 12)
	for y: float in [-4.6, -1.6, 1.6, 4.6]:
		m.tube(Vector3(0, y - 0.25, 0), Vector3(0, y + 0.25, 0), 0.34, k.trim, 0.34, 12)
	m.torus(ModelBuilder.facing(Vector3(0, 7.2, 0), Vector3.FORWARD), 1.1, 0.2, k.trim, 24, 7)
	m.ball(Vector3(0, 7.2, 0), Vector3.ONE * 0.5, k.glow, Vector3.ZERO, -1, 1, 16, 8)
	for a: float in [-0.9, 0.0, 0.9]:
		m.spike(Vector3(sin(a) * 1.15, 7.2 + cos(a) * 1.15, 0), Vector3(sin(a) * 1.9, 7.2 + cos(a) * 2.2, 0), 0.24, Vector3.BACK, k.trim)
	m.lathe(Transform3D(Basis(), Vector3(0, -5.6, 0)), [Vector2(0.0, 0), Vector2(0.34, 0.3), Vector2(0.5, 0.7), Vector2(0.24, 1.0)], k.trim, 12)
	m.save(_folder + "sluice_giant.scn")

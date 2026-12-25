class_name BossModelsArchive
extends RefCounted
## Bosse der Level 15 bis 20 nach den Vorlagen in docs/referenz/GEOKERN_Erweiterung,
## dazu die Geräte, an denen sie hängen.

const Finish := MeshSculptor.Finish
const DARK := Color(0.12, 0.125, 0.14)
const BLACK := Color(0.05, 0.05, 0.055)
const STEEL := Color(0.42, 0.44, 0.47)
const WHITE := Color(0.72, 0.74, 0.76)
const YELLOW := Color(0.78, 0.54, 0.10)
const BRONZE := Color(0.52, 0.40, 0.26)
const GOLD := Color(0.80, 0.58, 0.22)
const AMBER := Color(1.0, 0.58, 0.14)
const TEAL := Color(0.15, 0.85, 0.95)
const RED := Color(1.0, 0.13, 0.07)
const ICE := Color(0.35, 0.80, 1.0)
const FIRE := Color(1.0, 0.42, 0.08)

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_data_pillar()
	_coupling()
	_archivist()
	_echo_twin()
	_volt_crawler()
	_cleft_tooth()
	_cold_pincer()
	_thermal_lock()


# --- Geräte -------------------------------------------------------------------

## Datensäule des Archivars: Speicherturm mit leuchtenden Fächern, 5 m hoch.
func _data_pillar() -> void:
	var m := ModelBuilder.new("DataPillar")
	var k := MachineKit.new(m, Color(0.30, 0.29, 0.28), DARK, BRONZE, TEAL)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.45, 0), Vector2(1.45, 0.3), Vector2(1.15, 0.55), Vector2(1.0, 0.55)], k.shell, 16)
	m.tube(Vector3(0, 0.5, 0), Vector3(0, 4.2, 0), 0.86, k.frame, 0.86, 16)
	for j in 8:
		var a := TAU * j / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		m.box(Vector3(sin(a + PI / 8.0), 0, cos(a + PI / 8.0)) * 0.98 + Vector3(0, 2.35, 0), Vector3(0.14, 3.7, 0.2), k.shell, Vector3(0, a + PI / 8.0, 0), Vector2.ONE, 0.03)
		for row in 5:
			m.box(d * 0.84 + Vector3(0, 0.98 + row * 0.7, 0), Vector3(0.44, 0.46, 0.12), k.glow, Vector3(0, a, 0), Vector2.ONE, 0.02)
			m.box(d * 0.92 + Vector3(0, 0.68 + row * 0.7, 0), Vector3(0.66, 0.08, 0.2), k.trim, Vector3(0, a, 0), Vector2.ONE, 0.02)
	m.lathe(Transform3D(Basis(), Vector3(0, 4.15, 0)), [Vector2(0.9, 0), Vector2(1.3, 0.12), Vector2(1.3, 0.4), Vector2(0.7, 0.75), Vector2(0, 0.8)], k.shell, 16)
	m.part("Ring", Vector3(0, 5.25, 0))
	m.torus(Transform3D.IDENTITY, 0.75, 0.07, k.trim, 26, 6)
	m.ball(Vector3.ZERO, Vector3.ONE * 0.26, k.glow, Vector3.ZERO, -1, 1, 14, 8)
	for j in 3:
		var a := TAU * j / 3.0
		m.box(Vector3(sin(a), 0, cos(a)) * 0.75, Vector3(0.3, 0.16, 0.16), k.glow, Vector3(0, a, 0), Vector2.ONE, 0.02)
	m.save(_folder + "data_pillar.scn")


## Kupplungsmast der Energieleitung im Kernbus, 6,4 m hoch. Oben liegt die Leitung auf.
func _coupling() -> void:
	var m := ModelBuilder.new("Coupling")
	var k := MachineKit.new(m, Color(0.33, 0.32, 0.31), DARK, YELLOW, AMBER)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.5, 0), Vector2(1.5, 0.35), Vector2(1.0, 0.7), Vector2(0.8, 0.7)], k.shell, 8)
	m.tube(Vector3(0, 0.6, 0), Vector3(0, 5.2, 0), 0.34, k.glow, 0.34, 14)
	for y: float in [1.0, 1.9, 2.8, 3.7, 4.6]:
		m.torus(Transform3D(Basis(), Vector3(0, y, 0)), 0.58, 0.13, k.trim if y == 1.9 or y == 3.7 else k.frame, 20, 6)
	for a in 4:
		var spin := Basis(Vector3.UP, (a + 0.5) * PI * 0.5)
		m.box(spin * Vector3(0.82, 2.9, 0), Vector3(0.2, 4.6, 0.34), k.shell, Vector3(0, (a + 0.5) * PI * 0.5, 0), Vector2.ONE, 0.05)
	m.lathe(Transform3D(Basis(), Vector3(0, 5.1, 0)), [Vector2(0, 0), Vector2(1.05, 0), Vector2(1.2, 0.3), Vector2(0.75, 0.75), Vector2(0, 0.75)], k.shell, 8)
	m.part("Ring", Vector3(0, 6.15, 0))
	m.torus(Transform3D.IDENTITY, 0.62, 0.12, k.glow, 22, 6)
	m.box(Vector3.ZERO, Vector3(0.5, 0.5, 0.5), k.frame, Vector3.ZERO, Vector2.ONE, 0.08)
	m.save(_folder + "coupling.scn")


# --- Bosse --------------------------------------------------------------------

## 15 Archivar-Null: schlanker Automat über einem Kleid aus Speicherbahnen, sehr lange Arme.
## Ursprung des Rumpfs ist die Hüfte, 4,4 m über dem Boden.
func _archivist() -> void:
	var m := ModelBuilder.new("Archivist")
	var k := MachineKit.new(m, WHITE, DARK, Color(0.60, 0.53, 0.42), AMBER)
	var teal := Finish.new(TEAL, 0.0, 0.3, 1.0)
	var gauze := Finish.new(Color(0.50, 0.46, 0.40), 0.0, 0.6, 0.16)
	m.part("Body")
	m.lathe(Transform3D(Basis(), Vector3(0, -0.35, 0)), [Vector2(0.62, 0), Vector2(0.72, 0.2), Vector2(0.48, 0.6)], k.trim, 18)
	m.tube(Vector3(0, -3.9, 0), Vector3(0, 0, 0), 0.24, k.glow, 0.3, 12)
	# Bahnen und Rippen fallen glockenförmig bis kurz über den Boden
	var curve: Array[Vector2] = [Vector2(0.55, -0.1), Vector2(0.85, -1.3), Vector2(1.45, -2.6), Vector2(2.5, -3.6), Vector2(3.7, -4.15)]
	for j in 10:
		var a := TAU * j / 10.0
		var d := Vector3(sin(a), 0, cos(a))
		var line := PackedVector3Array()
		for p in curve:
			line.append(d * p.x + Vector3.UP * p.y)
		m.hose(line, 0.13, k.shell, 12, 6)
		m.spike(d * 3.5 + Vector3(0, -4.05, 0), d * 4.5 + Vector3(0, -4.28, 0), 0.2, Vector3.UP, k.trim)
		# Stoffbahn zwischen zwei Rippen, unten breiter und mit schmalem Schlitz
		a += TAU / 20.0
		d = Vector3(sin(a), 0, cos(a))
		for n in 4:
			var top := curve[n] * Vector2(0.94, 1.0)
			var low := curve[n + 1] * Vector2(0.94, 1.0)
			var size := Vector3(low.x * 0.5, top.distance_to(low) * 1.03, 0.04)
			m.box(d * (top.x + low.x) * 0.5 + Vector3.UP * (top.y + low.y) * 0.5, size, gauze, Vector3(atan2(top.x - low.x, top.y - low.y), a, 0), Vector2(top.x / low.x, 1.0), 0.0)
	m.part("Torso", Vector3(0, 0.2, 0), "Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, 1.5, 0), 0.26, k.frame, 0.34, 12)
	for y: float in [0.3, 0.65, 1.0]:
		m.torus(Transform3D(Basis(), Vector3(0, y, 0)), 0.36, 0.07, k.trim, 18, 5)
	m.box(Vector3(0, 2.05, 0), Vector3(1.15, 1.5, 0.85), k.frame, Vector3.ZERO, Vector2(1.5, 1.15), 0.12)
	m.box(Vector3(0, 2.15, -0.42), Vector3(0.8, 1.4, 0.25), k.shell, Vector3(0.06, 0, 0), Vector2(1.7, 1), 0.08)
	m.prism(Transform3D(Basis(), Vector3(0, 2.2, -0.6)), [Vector2(0, 0.62), Vector2(-0.2, 0.3), Vector2(-0.12, -0.5), Vector2(0, -0.8), Vector2(0.12, -0.5), Vector2(0.2, 0.3)], 0.14, k.glow, 0.02)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.95, 2.95, 0), Vector3(1.5, 0.28, 1.35), k.shell, Vector3(0, 0, side * -0.32), Vector2(0.8, 0.7), 0.08)
		m.spike(Vector3(side * 1.4, 2.8, 0), Vector3(side * 2.35, 2.35, 0.1), 0.42, Vector3.UP, k.shell)
		m.box(Vector3(side * 0.42, 1.55, -0.45), Vector3(0.1, 0.8, 0.08), k.trim, Vector3(0, 0, side * -0.25), Vector2.ONE, 0.02)
	m.tube(Vector3(0, 2.8, 0), Vector3(0, 3.55, 0), 0.16, k.frame, 0.14, 10)
	m.part("Head", Vector3(0, 3.6, -0.05), "Torso")
	m.ball(Vector3(0, 0.35, 0), Vector3(0.44, 0.62, 0.5), k.shell, Vector3.ZERO, -1, 1, 18, 10)
	m.torus(ModelBuilder.facing(Vector3(0, 0.42, -0.34), Vector3.FORWARD), 0.3, 0.08, k.trim, 22, 6)
	m.ball(Vector3(0, 0.42, -0.36), Vector3(0.24, 0.24, 0.18), teal, Vector3.ZERO, -1, 1, 16, 8)
	m.box(Vector3(0, -0.1, -0.24), Vector3(0.34, 0.3, 0.3), k.frame, Vector3.ZERO, Vector2(1.2, 1), 0.06)
	m.marker("Eye", Vector3(0, 0.42, -0.7))
	m.part("Halo", Vector3(0, 5.1, 0), "Torso")
	m.torus(Transform3D.IDENTITY, 1.55, 0.12, k.trim, 36, 6)
	m.torus(Transform3D.IDENTITY, 1.15, 0.05, k.frame, 30, 5)
	for j in 10:
		var a := TAU * j / 10.0
		m.box(Vector3(sin(a), 0, cos(a)) * 1.55 + Vector3(0, -0.12, 0), Vector3(0.56, 0.08, 0.16), k.glow, Vector3(0, a, 0), Vector2.ONE, 0.02)
		if j % 5 != 0:
			m.box(Vector3(sin(a), 0, cos(a)) * 1.35, Vector3(0.05, 0.05, 0.42), k.frame, Vector3(0, a, 0), Vector2.ONE, 0.0)
	for side in 2:
		k.limb("Arm%d" % side, 3.0, 3.2, 0.36, &"none", 0.9)
		m.ball(Vector3(0, -0.2, 0), Vector3(0.3, 0.42, 0.16), k.shell, Vector3.ZERO, -1, 1, 12, 7)
		for f in 4:
			var x := -0.24 + f * 0.16
			m.hose(PackedVector3Array([Vector3(x * 0.8, -0.5, 0), Vector3(x * 1.4, -0.95, -0.14), Vector3(x * 1.6, -1.35, -0.02)]), 0.05, k.frame, 6, 5)
			m.spike(Vector3(x * 1.6, -1.3, -0.03), Vector3(x * 1.7, -1.8, 0.2), 0.07, Vector3.FORWARD, k.trim)
		m.hose(PackedVector3Array([Vector3(0, -0.25, -0.1), Vector3(0.05, -0.55, -0.4), Vector3(0.02, -0.85, -0.5)]), 0.055, k.frame, 6, 5)
		m.marker("Hand%d" % side, Vector3(0, -1.2, 0))
	m.save(_folder + "archivist.scn")


## 16 Echozwilling: schmaler weißer Läufer mit Vogelhelm, langen Klauen und Lichtring.
func _echo_twin() -> void:
	var m := ModelBuilder.new("EchoTwin")
	var k := MachineKit.new(m, Color(0.78, 0.80, 0.82), Color(0.10, 0.11, 0.13), STEEL, TEAL)
	m.part("Body")
	m.box(Vector3.ZERO, Vector3(0.9, 0.5, 0.7), k.frame, Vector3.ZERO, Vector2(1.2, 1), 0.08)
	m.box(Vector3(0, -0.15, -0.35), Vector3(0.5, 0.6, 0.2), k.shell, Vector3(0.1, 0, 0), Vector2(1.4, 1), 0.06)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 0.52, 0, 0), Vector3(0.28, 0.32, 0.34), k.shell, Vector3.ZERO, -1, 1, 12, 7)
	m.part("Torso", Vector3(0, 0.25, 0), "Body")
	m.hose(PackedVector3Array([Vector3(0, 0, 0.1), Vector3(0, 0.5, 0.2), Vector3(0, 1.0, 0.0)]), 0.22, k.frame, 8, 8)
	for j in 4:
		m.box(Vector3(0, 0.12 + j * 0.24, 0.36), Vector3(0.34, 0.16, 0.18), k.shell, Vector3(0.15 * (j - 1.5), 0, 0), Vector2(0.8, 0.8), 0.04)
	m.box(Vector3(0, 1.25, -0.1), Vector3(1.3, 1.0, 1.0), k.frame, Vector3(-0.25, 0, 0), Vector2(1.3, 1.1), 0.14)
	m.box(Vector3(0, 1.6, 0.15), Vector3(1.7, 0.5, 1.3), k.shell, Vector3(-0.3, 0, 0), Vector2(0.75, 0.7), 0.12)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.42, 1.2, -0.62), Vector3(0.62, 0.66, 0.2), k.shell, Vector3(0.05, side * -0.25, side * 0.1), Vector2(1.15, 1), 0.07)
		m.box(Vector3(side * 0.2, 0.86, -0.6), Vector3(0.09, 0.36, 0.08), k.glow, Vector3(0, 0, side * 0.35), Vector2.ONE, 0.02)
		m.spike(Vector3(side * 0.8, 1.7, 0.1), Vector3(side * 1.75, 1.95, 0.55), 0.42, Vector3.UP, k.shell)
		m.tube(Vector3(side * 0.3, 1.0, 0.45), Vector3(side * 0.36, 1.7, 0.75), 0.1, k.trim, 0.07, 8)
	m.ball(Vector3(0, 1.15, -0.68), Vector3(0.2, 0.2, 0.12), k.glow, Vector3.ZERO, -1, 1, 14, 7)
	m.part("Head", Vector3(0, 1.75, -0.75), "Torso")
	m.tube(Vector3(0, -0.1, 0.3), Vector3(0, 0.1, -0.1), 0.15, k.frame, 0.13, 10)
	m.ball(Vector3(0, 0.22, -0.18), Vector3(0.34, 0.36, 0.58), k.shell, Vector3(-0.1, 0, 0), -1, 1, 18, 10)
	m.spike(Vector3(0, 0.22, -0.5), Vector3(0, -0.12, -1.25), 0.26, Vector3.UP, k.shell)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.24, 0.2, -0.5), Vector3(0.08, 0.13, 0.42), k.glow, Vector3(0.2, side * 0.42, 0), Vector2.ONE, 0.02)
		m.spike(Vector3(side * 0.24, 0.36, 0.1), Vector3(side * 0.42, 0.5, 0.75), 0.14, Vector3.UP, k.shell)
	m.marker("Eye", Vector3(0, 0.1, -1.2))
	m.part("Halo", Vector3(0, 2.75, 0.55), "Torso")
	for j in 24:
		if j % 8 == 7:
			continue
		var a := TAU * j / 24.0
		m.box(Vector3(sin(a), cos(a), 0) * 1.25, Vector3(0.29, 0.07, 0.07), k.glow, Vector3(0, 0, -a), Vector2.ONE, 0.01)
	m.torus(ModelBuilder.facing(Vector3(0, 0, 0.05), Vector3.FORWARD), 1.33, 0.03, k.frame, 40, 5)
	for side in 2:
		k.limb("Leg%d" % side, 1.6, 1.6, 0.42, &"claw", 0.95)
		k.limb("Arm%d" % side, 2.1, 2.3, 0.36, &"none", 1.0)
		m.box(Vector3(0, -0.22, 0), Vector3(0.4, 0.42, 0.26), k.shell, Vector3.ZERO, Vector2(0.8, 0.9), 0.06)
		for f in 4:
			var x := -0.2 + f * 0.135
			m.tube(Vector3(x, -0.36, 0), Vector3(x * 1.7, -0.86, -0.1), 0.05, k.frame, 0.045, 6)
			m.spike(Vector3(x * 1.7, -0.82, -0.1), Vector3(x * 1.9, -1.6, 0.18), 0.09, Vector3.FORWARD, k.trim)
		m.spike(Vector3(0.0, -0.3, -0.12), Vector3(0.02, -0.95, -0.5), 0.08, Vector3.FORWARD, k.trim)
	m.save(_folder + "echo_twin.scn")


## 17 Voltkriecher: sechsbeiniger Käfer, dessen Rücken eine glühende Batterie ist.
func _volt_crawler() -> void:
	var m := ModelBuilder.new("VoltCrawler")
	var k := MachineKit.new(m, Color(0.38, 0.38, 0.40), DARK, Color(0.52, 0.50, 0.47), AMBER)
	m.part("Body")
	m.box(Vector3(0, -0.15, -0.3), Vector3(1.9, 0.9, 3.0), k.frame, Vector3.ZERO, Vector2(1.1, 1.0), 0.16)
	m.box(Vector3(0, 0.35, -1.35), Vector3(1.9, 0.9, 1.4), k.shell, Vector3(-0.1, 0, 0), Vector2(0.8, 0.75), 0.16)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.95, 0.15, -0.7), Vector3(0.4, 0.7, 2.2), k.shell, Vector3(0, 0, side * 0.25), Vector2(0.8, 0.85), 0.1)
		m.box(Vector3(side * 0.7, 0.78, -1.3), Vector3(0.14, 0.12, 0.9), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
		m.hose(PackedVector3Array([Vector3(side * 0.7, 0.5, -0.6), Vector3(side * 1.25, 0.9, 0.2), Vector3(side * 0.9, 0.5, 1.2)]), 0.09, k.frame)
	# Zwei Bögen über dem Rücken
	for side: float in [-1.0, 1.0]:
		var arch := PackedVector3Array()
		for n in 9:
			var a := lerpf(0.15, PI - 0.1, n / 8.0)
			arch.append(Vector3(side * (0.45 + 0.35 * sin(a)), 0.4 + sin(a) * 2.35, 0.7 - cos(a) * 2.15))
		m.hose(arch, 0.17, k.shell, 26, 8)
		for n in 7:
			m.box(arch[n + 1], Vector3(0.44, 0.4, 0.2), k.trim, Vector3(-lerpf(0.15, PI - 0.1, (n + 1) / 8.0) + PI * 0.5, 0, 0), Vector2.ONE, 0.05)
	m.part("Coil", Vector3(0, 0.75, 0.95), "Body", Vector3(0.18, 0, 0))
	m.tube(Vector3(0, 0, -1.35), Vector3(0, 0, 1.35), 0.72, k.glow, 0.72, 20)
	for n in 6:
		m.torus(ModelBuilder.facing(Vector3(0, 0, -1.25 + n * 0.5), Vector3.BACK), 0.76, 0.12, k.frame, 24, 6)
	for end: float in [-1.0, 1.0]:
		m.lathe(ModelBuilder.facing(Vector3(0, 0, end * 1.3), Vector3(0, 0, end)), [Vector2(0.92, 0), Vector2(0.92, 0.22), Vector2(0.55, 0.45), Vector2(0, 0.45)], k.shell, 20)
	m.part("Head", Vector3(0, 0.05, -2.05), "Body")
	m.box(Vector3(0, 0, -0.1), Vector3(1.15, 0.95, 0.8), k.shell, Vector3.ZERO, Vector2(0.8, 0.8), 0.12)
	m.box(Vector3(0, 0.02, -0.52), Vector3(0.62, 0.56, 0.12), k.glow, Vector3.ZERO, Vector2.ONE, 0.05)
	m.box(Vector3(0, 0.42, -0.44), Vector3(0.95, 0.2, 0.42), k.frame, Vector3(0.2, 0, 0), Vector2.ONE, 0.05)
	for x: float in [-0.14, 0.14]:
		m.box(Vector3(x, 0.02, -0.6), Vector3(0.05, 0.56, 0.05), k.frame, Vector3.ZERO, Vector2.ONE, 0.0)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 0.4, -0.35, -0.4), Vector3(side * 0.22, -0.75, -1.1), 0.17, Vector3.UP, k.trim)
	m.marker("Muzzle", Vector3(0, 0, -0.75))
	for j in 6:
		k.limb("Leg%d" % j, 1.9, 2.5, 0.5, &"point", 1.05)
		m.ball(Vector3(0, 0.15, 0), Vector3.ONE * 0.13, k.glow, Vector3.ZERO, -1, 1, 8, 5)
	m.save(_folder + "volt_crawler.scn")


## 18 Spaltzahn: vierbeinige Gesteinsbohrmaschine mit gewaltigem Schneckenbohrer.
func _cleft_tooth() -> void:
	var m := ModelBuilder.new("CleftTooth")
	var k := MachineKit.new(m, YELLOW, BLACK, STEEL, AMBER)
	var dark := Finish.new(Color(0.22, 0.22, 0.24), 0.5, 0.5)
	m.part("Body")
	m.box(Vector3(0, 0, 0.3), Vector3(2.7, 1.5, 3.4), dark, Vector3.ZERO, Vector2(1.05, 0.95), 0.18)
	m.box(Vector3(0, 0.95, 0.5), Vector3(2.4, 0.9, 2.8), k.shell, Vector3.ZERO, Vector2(0.75, 0.8), 0.16)
	m.box(Vector3(0, 0.55, -1.35), Vector3(2.2, 1.3, 0.9), k.shell, Vector3(0.2, 0, 0), Vector2(0.8, 0.9), 0.14)
	m.box(Vector3(0, 0.95, -1.75), Vector3(1.7, 0.34, 0.2), k.frame, Vector3(0.2, 0, 0), Vector2.ONE, 0.05)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.48, 0.95, -1.84), Vector3(0.5, 0.2, 0.14), k.glow, Vector3(0.2, 0, side * -0.12), Vector2.ONE, 0.03)
		m.tube(Vector3(side * 0.7, 1.4, 1.2), Vector3(side * 0.8, 2.3, 1.7), 0.2, k.frame, 0.17, 10)
		m.torus(Transform3D(Basis(), Vector3(side * 0.8, 2.3, 1.7)), 0.18, 0.05, k.trim, 14, 5)
		m.hose(PackedVector3Array([Vector3(side * 0.6, 1.5, 0.2), Vector3(side * 0.9, 2.15, -0.5), Vector3(side * 0.5, 1.3, -1.3)]), 0.07, k.frame)
		for j in 4:
			m.box(Vector3(side * 1.05, 1.42 - 0.0, -0.4 + j * 0.55), Vector3(0.5, 0.06, 0.24), k.frame, Vector3(0, 0.4, side * -0.35), Vector2.ONE, 0.0)
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		# Seitliches Antriebsgehäuse, sonst hinter der Klappe
		m.part("Drive%d" % n, Vector3(side * 1.4, 0.1, 0.5), "Body")
		m.tube(Vector3(0, 0, 0), Vector3(side * 0.34, 0, 0), 0.72, k.frame, 0.72, 20)
		m.torus(ModelBuilder.facing(Vector3(side * 0.34, 0, 0), Vector3(side, 0, 0)), 0.5, 0.1, k.trim, 20, 6)
		m.ball(Vector3(side * 0.3, 0, 0), Vector3(0.2, 0.42, 0.42), k.glow, Vector3.ZERO, -1, 1, 14, 7)
		m.part("Flap%d" % n, Vector3(side * 1.82, 0.95, 0.5), "Body")
		m.box(Vector3(0, -0.85, 0), Vector3(0.18, 1.75, 1.9), k.shell, Vector3.ZERO, Vector2(1, 0.85), 0.08)
		for j in 3:
			m.box(Vector3(side * 0.1, -0.45 - j * 0.4, 0), Vector3(0.05, 0.16, 1.4), k.frame, Vector3(0.0, 0, 0), Vector2.ONE, 0.0)
	m.part("Neck", Vector3(0, -0.05, -1.5), "Body")
	m.tube(Vector3(0, 0, 0.3), Vector3(0, 0, -0.75), 0.72, k.frame, 0.86, 18)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.7), Vector3.FORWARD), 0.88, 0.17, k.shell, 26, 7)
	m.part("Drill", Vector3(0, 0, -0.8), "Neck")
	m.lathe(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), [Vector2(0.78, 0), Vector2(0.74, 0.4), Vector2(0.5, 1.6), Vector2(0.24, 2.6), Vector2(0.0, 3.2)], dark, 18)
	var thread := PackedVector3Array()
	for n in 49:
		var t := n / 48.0
		var a := t * TAU * 5.0
		var r := lerpf(0.86, 0.1, pow(t, 1.1))
		thread.append(Vector3(cos(a) * r, sin(a) * r, -0.05 - t * 2.95))
	m.hose(thread, 0.13, k.trim, 150, 5)
	for n in 6:
		var a := TAU * n / 6.0
		m.box(Vector3(cos(a) * 0.72, sin(a) * 0.72, -0.25), Vector3(0.24, 0.24, 0.5), k.shell, Vector3(0, 0, a), Vector2.ONE, 0.04)
	m.ball(Vector3(0, 0, -3.1), Vector3.ONE * 0.11, k.glow, Vector3.ZERO, -1, 1, 8, 5)
	m.marker("Tip", Vector3(0, 0, -3.2))
	for j in 4:
		k.limb("Leg%d" % j, 1.9, 2.4, 0.78, &"claw", 1.05)
	m.save(_folder + "cleft_tooth.scn")


## 19 Kältezange: Kuppel einer Kühlwartungsmaschine auf festem Sockel mit zwei Zangenarmen.
func _cold_pincer() -> void:
	var m := ModelBuilder.new("ColdPincer")
	var k := MachineKit.new(m, Color(0.34, 0.38, 0.44), Color(0.13, 0.145, 0.17), Color(0.50, 0.55, 0.60), ICE)
	var snow := Finish.new(Color(0.80, 0.87, 0.93), 0.0, 0.85)
	var red := Finish.new(RED, 0.0, 0.3, 1.0)
	m.part("Base")
	m.lathe(Transform3D.IDENTITY, [Vector2(4.6, 0), Vector2(4.6, 0.5), Vector2(4.0, 0.9), Vector2(3.7, 1.0), Vector2(3.7, 2.4), Vector2(4.1, 2.7), Vector2(3.4, 2.7)], k.frame, 32)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		m.box(d * 3.85 + Vector3(0, 1.5, 0), Vector3(0.7, 2.7, 0.7), k.shell, Vector3(0, a, 0), Vector2(0.85, 0.8), 0.08)
		m.hose(PackedVector3Array([d.rotated(Vector3.UP, 0.32) * 3.6 + Vector3(0, 2.2, 0), d.rotated(Vector3.UP, 0.32) * 4.4 + Vector3(0, 2.0, 0), d.rotated(Vector3.UP, 0.32) * 4.5 + Vector3(0, 0.3, 0)]), 0.2, k.glow if j % 2 else k.trim, 10, 8)
		m.ball(d * 4.5 + Vector3(0, 0.35, 0), Vector3(0.9, 0.35, 0.9), snow, Vector3.ZERO, 0, 1, 10, 4)
	m.part("Body", Vector3(0, 2.7, 0))
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(3.5, 0), Vector2(3.5, 0.3)], k.frame, 32)
	m.lathe(Transform3D(Basis(), Vector3(0, 1.95, 0)), [Vector2(3.35, 0), Vector2(3.75, 0.1), Vector2(3.7, 0.5), Vector2(3.1, 1.6), Vector2(2.0, 2.4), Vector2(1.0, 2.7), Vector2(0, 2.7)], k.shell, 32)
	m.ball(Vector3(0, 2.9, 0), Vector3(3.35, 1.9, 3.35), snow, Vector3.ZERO, 0.62, 1, 24, 5)
	for j in 24:
		var a := TAU * j / 24.0
		m.box(Vector3(sin(a), 0, cos(a)) * 3.42 + Vector3(0, 1.15, 0), Vector3(0.2, 1.75, 0.3), k.shell, Vector3(0.0, a, 0), Vector2.ONE, 0.04)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		m.box(Vector3(sin(a), 0, cos(a)) * 3.0 + Vector3(0, 3.2, 0), Vector3(0.7, 2.0, 0.5), k.frame, Vector3(-0.75, a, 0), Vector2(0.8, 1), 0.08)
	m.tube(Vector3(0, 4.5, 0), Vector3(0, 5.6, 0), 1.1, k.frame, 0.8, 18)
	m.torus(Transform3D(Basis(), Vector3(0, 4.9, 0)), 1.1, 0.14, k.glow, 26, 6)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 3.2, 3.4, 0), Vector3(1.9, 1.5, 1.9), k.shell, Vector3(0, 0, side * -0.4), Vector2(0.85, 0.85), 0.16)
		for x: float in [-1.0, 1.0]:
			m.ball(Vector3(side * (0.9 + 0.9 * (x + 1.0)), 2.2, -3.55 + 0.75 * (x + 1.0) * 0.6), Vector3.ONE * 0.13, red, Vector3.ZERO, -1, 1, 8, 5)
	m.marker("Vent", Vector3(0, 1.1, -3.9))
	m.part("Core", Vector3(0, 0.3, 0), "Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, 1.75, 0), 3.2, k.glow, 3.2, 32)
	for side in 2:
		var s := -1.0 if side == 0 else 1.0
		k.limb("Arm%d" % side, 5.0, 5.6, 1.25, &"none", 1.0)
		m.tube(Vector3(-0.8, 0, 0), Vector3(0.8, 0, 0), 0.75, k.frame, 0.75, 16)
		for jaw in 2:
			var way := -1.0 if jaw == 0 else 1.0
			m.part("Jaw%d%d" % [side, jaw], Vector3(0, -0.4, way * 0.45), "Arm%dFoot" % side)
			m.box(Vector3(0, -0.7, way * 0.5), Vector3(1.0, 1.7, 0.7), k.shell, Vector3(way * -0.5, 0, 0), Vector2(0.9, 0.9), 0.12)
			m.box(Vector3(0, -2.0, way * 0.75), Vector3(0.9, 1.7, 0.6), k.shell, Vector3(way * 0.2, 0, 0), Vector2(0.9, 0.9), 0.1)
			m.spike(Vector3(0, -2.6, way * 0.62), Vector3(0, -4.2, way * -0.25), 0.55, Vector3(0, 0, way), k.trim)
			for n in 3:
				m.spike(Vector3(0, -1.5 - n * 0.6, way * 0.42), Vector3(0, -1.7 - n * 0.6, way * -0.08), 0.16, Vector3(0, -1, 0), k.trim)
			m.ball(Vector3(0, -1.3, way * 0.98), Vector3(0.45, 0.5, 0.16), snow, Vector3.ZERO, -1, 1, 8, 5)
		m.part("Joint%d" % side, Vector3.ZERO, "Arm%dLower" % side)
		m.tube(Vector3(-1.05, 0, 0), Vector3(1.05, 0, 0), 0.5, k.glow, 0.5, 16)
		m.torus(ModelBuilder.facing(Vector3(s * 0.95, 0, 0), Vector3(1, 0, 0)), 0.55, 0.12, k.trim, 18, 6)
	m.save(_folder + "cold_pincer.scn")


## 20 Thermalsperre: gepanzerter Wächter mit goldener Maske, Streitkolben und Schild.
func _thermal_lock() -> void:
	var m := ModelBuilder.new("ThermalLock")
	var k := MachineKit.new(m, Color(0.31, 0.29, 0.30), Color(0.11, 0.105, 0.11), GOLD, FIRE)
	BossModels.mech_torso(m, k, Vector3(4.6, 3.2, 2.6), 1.4, 0.75)
	# Ringkern in der Brust
	for ring: Vector2 in [Vector2(0.92, 0.2), Vector2(0.5, 0.1)]:
		m.torus(ModelBuilder.facing(Vector3(0, 2.4, -1.5), Vector3.FORWARD), ring.x, ring.y, k.trim, 28, 7)
	m.torus(ModelBuilder.facing(Vector3(0, 2.4, -1.56), Vector3.FORWARD), 0.7, 0.13, k.glow, 28, 6)
	m.ball(Vector3(0, 2.4, -1.5), Vector3(0.36, 0.36, 0.24), k.glow, Vector3.ZERO, -1, 1, 16, 8)
	m.marker("Core", Vector3(0, 2.4, -1.9))
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 2.75, 3.6, 0), Vector3(2.2, 1.3, 2.5), k.shell, Vector3(0, 0, side * -0.38), Vector2(0.72, 0.78), 0.2)
		m.box(Vector3(side * 3.1, 3.05, 0), Vector3(1.9, 0.5, 2.7), k.shell, Vector3(0, 0, side * -0.5), Vector2(0.9, 0.9), 0.1)
		m.box(Vector3(side * 2.7, 4.18, 0), Vector3(1.6, 0.14, 0.5), k.trim, Vector3(0, 0, side * -0.38), Vector2.ONE, 0.03)
		for z: float in [-1.32, 1.32]:
			m.box(Vector3(side * 2.9, 3.35, z), Vector3(1.1, 0.12, 0.08), k.glow, Vector3(0, 0, side * -0.42), Vector2.ONE, 0.02)
		# Beinschürzen
		m.box(Vector3(side * 1.25, -1.1, -0.7), Vector3(1.3, 2.4, 0.3), k.shell, Vector3(0.14, side * -0.2, side * 0.1), Vector2(1.25, 1), 0.08)
		m.box(Vector3(side * 2.0, -1.0, 0.2), Vector3(0.3, 2.3, 1.7), k.shell, Vector3(0, 0, side * 0.2), Vector2(1, 1.2), 0.08)
		m.box(Vector3(side * 1.3, -1.7, -0.94), Vector3(0.14, 1.0, 0.08), k.glow, Vector3(0.14, 0, side * 0.1), Vector2.ONE, 0.02)
	m.box(Vector3(0, -0.6, -1.0), Vector3(0.9, 2.2, 0.28), k.trim, Vector3(0.08, 0, 0), Vector2(1.3, 1), 0.07)
	# Schutzplatten über den Kühlrippen an Brust und Rücken
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		m.part("Heart%d" % n, Vector3(side * 1.55, 2.3, -1.28), "Torso")
		m.box(Vector3.ZERO, Vector3(1.1, 1.7, 0.24), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
		for f in 5:
			m.box(Vector3(0, -0.6 + f * 0.3, -0.14), Vector3(0.9, 0.14, 0.12), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
		m.part("Plate%d" % n, Vector3(side * 2.2, 2.3, -1.46), "Torso")
		m.box(Vector3(side * -0.66, 0, 0), Vector3(1.3, 2.0, 0.22), k.shell, Vector3.ZERO, Vector2(1.0, 1), 0.08)
		m.box(Vector3(side * -0.66, 0.1, -0.13), Vector3(0.7, 0.9, 0.08), k.trim, Vector3(0, 0, side * 0.12), Vector2(0.7, 1), 0.03)
	m.part("Head", Vector3(0, 4.1, -0.45), "Torso")
	m.box(Vector3(0, 0.45, 0), Vector3(1.0, 1.1, 1.1), k.frame, Vector3.ZERO, Vector2(0.8, 0.8), 0.14)
	m.prism(Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.45, -0.62)), [Vector2(-0.55, 0.62), Vector2(-0.5, 0.05), Vector2(-0.2, -0.45), Vector2(0, -0.72), Vector2(0.2, -0.45), Vector2(0.5, 0.05), Vector2(0.55, 0.62), Vector2(0, 0.44)], 0.24, k.trim, 0.05)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.25, 0.46, -0.78), Vector3(0.3, 0.1, 0.1), k.glow, Vector3(0, 0, side * 0.35), Vector2.ONE, 0.02)
		m.hose(PackedVector3Array([Vector3(side * 0.42, 0.85, -0.2), Vector3(side * 0.95, 1.05, -0.1), Vector3(side * 1.25, 1.45, -0.35)]), 0.15, k.trim, 8, 6)
		m.spike(Vector3(side * 1.22, 1.4, -0.33), Vector3(side * 1.2, 2.15, -0.75), 0.17, Vector3(side, 0, 0), k.trim)
	for side in 2:
		k.limb("Leg%d" % side, 2.5, 2.6, 1.2, &"pad", 1.12)
		k.limb("Arm%d" % side, 2.6, 2.7, 1.05, &"hand", 1.08)
	# Streitkolben in der Rechten
	m.part("Mace")
	m.tube(Vector3(0, -5.0, 0), Vector3(0, 4.6, 0), 0.2, k.frame, 0.2, 12)
	for y: float in [-4.4, -2.6, 2.4, 3.6]:
		m.tube(Vector3(0, y - 0.2, 0), Vector3(0, y + 0.2, 0), 0.3, k.trim, 0.3, 12)
	m.box(Vector3(0, 6.1, 0), Vector3(1.1, 3.4, 1.1), k.shell, Vector3.ZERO, Vector2(0.92, 0.92), 0.12)
	for side: float in [-1.0, 1.0]:
		for n in 5:
			m.box(Vector3(side * 0.66, 4.9 + n * 0.6, 0), Vector3(0.36, 0.34, 0.9), k.trim if n % 2 else k.shell, Vector3.ZERO, Vector2(0.8, 0.8), 0.05)
			m.box(Vector3(0, 4.9 + n * 0.6, side * 0.58), Vector3(0.6, 0.16, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.lathe(Transform3D(Basis(), Vector3(0, 7.7, 0)), [Vector2(0.5, 0), Vector2(0.36, 0.4), Vector2(0, 0.7)], k.trim, 8)
	m.lathe(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -5.0, 0)), [Vector2(0.24, 0), Vector2(0.42, 0.2), Vector2(0.36, 0.6), Vector2(0, 0.9)], k.trim, 10)
	# Schild am linken Unterarm, Blick des Teils nach -Z
	m.part("Shield")
	m.prism(Transform3D.IDENTITY, [Vector2(-1.25, 1.9), Vector2(-1.45, 0.3), Vector2(-1.0, -1.7), Vector2(0, -2.6), Vector2(1.0, -1.7), Vector2(1.45, 0.3), Vector2(1.25, 1.9), Vector2(0, 2.35)], 0.36, k.shell, 0.12)
	m.prism(Transform3D(Basis(), Vector3(0, 0, -0.22)), [Vector2(-0.75, 1.3), Vector2(-0.85, 0.2), Vector2(0, -1.8), Vector2(0.85, 0.2), Vector2(0.75, 1.3), Vector2(0, 1.6)], 0.14, k.trim, 0.05)
	for side: float in [-1.0, 1.0]:
		for n in 3:
			m.box(Vector3(side * 0.27, 0.85 - n * 0.55, -0.32), Vector3(0.66 - n * 0.1, 0.16, 0.1), k.glow, Vector3(0, 0, side * 0.6), Vector2.ONE, 0.03)
	m.save(_folder + "thermal_lock.scn")

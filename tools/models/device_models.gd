class_name DeviceModels
extends RefCounted
## Geräte für Aufgaben, bei denen nicht gehackt wird: Ventilrad, Schaltkasten, Riegel und so
## weiter. Vorn ist +Z, die Grundfläche etwa 1,3 x 0,8 m. Welche Teile sich bewegen, steht
## in [Terminal].

const FOLDER := "res://src/world/models/"
const YELLOW := Color(0.78, 0.53, 0.10)
const DARK := Color(0.16, 0.17, 0.19)
const STEEL := Color(0.44, 0.46, 0.5)
const COPPER := Color(0.62, 0.36, 0.2)
const AMBER := Color(1.0, 0.55, 0.12)

var m: ModelBuilder
var k: MachineKit
var _red := MeshSculptor.Finish.new(Color(0.62, 0.07, 0.04), 0.3, 0.45)
var _white := MeshSculptor.Finish.new(Color(0.78, 0.78, 0.74), 0.0, 0.6)
var _black := MeshSculptor.Finish.new(Color(0.04, 0.04, 0.045), 0.2, 0.5)
var _copper := MeshSculptor.Finish.new(COPPER, 0.5, 0.4)


func bake() -> void:
	_valve()
	_pressure()
	_power_box()
	_bolt_lock()
	_data_rack()
	_probe()
	_transmitter()
	_shield_coil()
	_fan()
	_cooler()
	_coupling()
	_charger()


func _begin(name: String, shell: Color) -> void:
	m = ModelBuilder.new(name)
	k = MachineKit.new(m, shell, DARK, STEEL, AMBER)
	m.part("Body")
	m.box(Vector3(0, 0.07, 0), Vector3(1.36, 0.14, 0.86), k.frame, Vector3.ZERO, Vector2(0.94, 0.92), 0.03)


## Zustandslampen vorn am Sockel.
func _lamps(y := 0.16) -> void:
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.52, y, 0.34), Vector3(0.18, 0.05, 0.1), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)


## Runde Anzeige mit Skalenstrichen. Der Zeiger ist ein eigenes Teil.
func _dial(at: Vector3, radius: float) -> void:
	m.tube(at, at + Vector3(0, 0, 0.1), radius * 1.12, k.trim, radius * 1.12, 24)
	m.tube(at + Vector3(0, 0, 0.09), at + Vector3(0, 0, 0.112), radius, _white, radius, 24)
	for j in 9:
		var a := lerpf(-2.1, 2.1, j / 8.0)
		var out := Vector3(sin(a), cos(a), 0)
		m.box(at + out * radius * 0.82 + Vector3(0, 0, 0.115), Vector3(0.018, radius * 0.2, 0.01), _red if j > 6 else _black, Vector3(0, 0, -a), Vector2.ONE, 0.0)


## Rohrleitung mit Flanschen und großem Handrad.
func _valve() -> void:
	_begin("Valve", YELLOW)
	m.tube(Vector3(-0.8, 0.72, -0.08), Vector3(0.8, 0.72, -0.08), 0.21, k.shell, 0.21, 18)
	for x: float in [-0.74, -0.36, 0.36, 0.74]:
		m.tube(Vector3(x - 0.045, 0.72, -0.08), Vector3(x + 0.045, 0.72, -0.08), 0.31, k.trim, 0.31, 18)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.55, 0.32, -0.08), Vector3(0.14, 0.5, 0.36), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	m.ball(Vector3(0, 0.72, -0.08), Vector3(0.34, 0.34, 0.32), k.shell, Vector3.ZERO, -1, 1, 18, 10)
	m.tube(Vector3(0, 0.72, 0.1), Vector3(0, 0.95, 0.42), 0.09, k.trim, 0.07, 12)
	_lamps()
	m.part("Move", Vector3(0, 0.96, 0.43), "Body", Vector3(-0.6, 0, 0))
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.BACK), 0.46, 0.048, _red, 32, 8)
	m.ball(Vector3.ZERO, Vector3(0.1, 0.1, 0.08), k.trim, Vector3.ZERO, -1, 1, 12, 7)
	for j in 5:
		var a := TAU * j / 5.0
		m.tube(Vector3.ZERO, Vector3(sin(a), cos(a), 0) * 0.46, 0.03, _red, 0.03, 8)
	m.save(FOLDER + "device_valve.scn")


## Druckkessel mit Kolben und großem Manometer.
func _pressure() -> void:
	_begin("Pressure", Color(0.30, 0.36, 0.40))
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.45, 0.14, -0.1), Vector3(side * 0.45, 1.05, -0.1), 0.19, k.shell, 0.19, 18)
		m.ball(Vector3(side * 0.45, 1.05, -0.1), Vector3(0.19, 0.13, 0.19), k.shell, Vector3.ZERO, -1, 1, 16, 8)
		for y: float in [0.35, 0.85]:
			m.torus(ModelBuilder.facing(Vector3(side * 0.45, y, -0.1), Vector3.UP), 0.19, 0.025, k.trim, 20, 6)
		m.hose(PackedVector3Array([Vector3(side * 0.45, 1.12, -0.1), Vector3(side * 0.36, 1.36, -0.05), Vector3(side * 0.2, 1.3, 0.0)]), 0.045, _black)
	m.box(Vector3(0, 0.55, -0.12), Vector3(0.34, 0.85, 0.3), k.frame, Vector3.ZERO, Vector2.ONE, 0.04)
	_dial(Vector3(0, 1.24, 0.0), 0.33)
	_lamps()
	m.part("Move", Vector3(0, 1.24, 0.125), "Body")
	m.box(Vector3(0, 0.1, 0), Vector3(0.035, 0.3, 0.014), _red, Vector3.ZERO, Vector2(0.4, 1.0), 0.0)
	m.tube(Vector3(0, 0, -0.01), Vector3(0, 0, 0.02), 0.04, _black, 0.04, 10)
	m.part("Lift", Vector3(0, 0.62, 0.12), "Body")
	m.tube(Vector3.ZERO, Vector3(0, 0, 0.26), 0.05, k.trim, 0.05, 10)
	m.box(Vector3(0, 0, 0.3), Vector3(0.5, 0.09, 0.09), _red, Vector3.ZERO, Vector2.ONE, 0.03)
	m.save(FOLDER + "device_pressure.scn")


## Schaltkasten mit Messerschalter, Isolatoren und Blitzzeichen.
func _power_box() -> void:
	_begin("PowerBox", Color(0.36, 0.40, 0.42))
	m.box(Vector3(0, 0.98, -0.16), Vector3(1.14, 1.68, 0.42), k.shell, Vector3.ZERO, Vector2.ONE, 0.04)
	m.box(Vector3(0, 1.86, -0.12), Vector3(1.26, 0.08, 0.56), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	m.box(Vector3(0, 0.98, 0.055), Vector3(0.94, 1.46, 0.03), _black, Vector3.ZERO, Vector2.ONE, 0.01)
	# Gelbes Schild mit Blitz
	m.box(Vector3(0, 1.5, 0.08), Vector3(0.36, 0.36, 0.02), MeshSculptor.Finish.new(YELLOW, 0.2, 0.5), Vector3.ZERO, Vector2.ONE, 0.01)
	for part: Array in [[Vector3(-0.005, 1.575, 0.095), 0.42], [Vector3(0.005, 1.425, 0.095), 0.42]]:
		m.box(part[0], Vector3(0.05, 0.19, 0.012), _black, Vector3(0, 0, -part[1]), Vector2.ONE, 0.0)
	m.box(Vector3(0, 1.5, 0.095), Vector3(0.14, 0.04, 0.012), _black, Vector3(0, 0, 0.1), Vector2.ONE, 0.0)
	for x: float in [-0.24, 0.0, 0.24]:
		for y: float in [0.62, 1.14]:
			m.box(Vector3(x, y, 0.1), Vector3(0.1, 0.12, 0.1), _copper, Vector3.ZERO, Vector2.ONE, 0.01)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.4, 1.5, 0.08), Vector3(0.1, 0.24, 0.03), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
		m.hose(PackedVector3Array([Vector3(side * 0.4, 1.88, -0.2), Vector3(side * 0.5, 2.1, -0.24), Vector3(side * 0.72, 1.5, -0.3), Vector3(side * 0.7, 0.1, -0.3)]), 0.05, _black)
	m.part("Move", Vector3(0, 0.62, 0.14), "Body")
	for x: float in [-0.24, 0.0, 0.24]:
		m.box(Vector3(x, 0.26, 0), Vector3(0.05, 0.52, 0.03), _copper, Vector3.ZERO, Vector2.ONE, 0.0)
	m.box(Vector3(0, 0.44, 0.03), Vector3(0.62, 0.08, 0.06), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	m.tube(Vector3(0, 0.44, 0.04), Vector3(0, 0.44, 0.34), 0.045, _red, 0.055, 12)
	m.save(FOLDER + "device_power_box.scn")


## Schwerer Riegel zwischen zwei Böcken, darüber ein Schloss.
func _bolt_lock() -> void:
	_begin("BoltLock", Color(0.42, 0.40, 0.38))
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.5, 0.66, -0.05), Vector3(0.3, 1.04, 0.56), k.shell, Vector3.ZERO, Vector2(0.86, 0.86), 0.05)
		m.torus(ModelBuilder.facing(Vector3(side * 0.34, 0.82, -0.05), Vector3.RIGHT), 0.17, 0.045, k.trim, 20, 7)
	m.box(Vector3(0, 0.3, -0.05), Vector3(0.74, 0.3, 0.42), k.frame, Vector3.ZERO, Vector2.ONE, 0.04)
	# Schlosszeichen
	m.box(Vector3(0, 1.4, -0.05), Vector3(0.44, 0.36, 0.16), MeshSculptor.Finish.new(YELLOW, 0.35, 0.45), Vector3.ZERO, Vector2.ONE, 0.04)
	m.tube(Vector3(0, 1.42, 0.03), Vector3(0, 1.42, 0.045), 0.05, _black, 0.05, 12)
	m.box(Vector3(0, 1.34, 0.036), Vector3(0.035, 0.13, 0.015), _black, Vector3.ZERO, Vector2.ONE, 0.0)
	m.tube(Vector3(0, 0.45, -0.18), Vector3(0, 1.24, -0.12), 0.05, k.frame, 0.05, 10)
	_lamps()
	m.part("Lift", Vector3(0, 1.56, -0.05), "Body")
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.13, -0.02, 0), Vector3(side * 0.13, 0.16, 0), 0.032, k.trim, 0.032, 10)
	m.hose(PackedVector3Array([Vector3(-0.13, 0.15, 0), Vector3(-0.09, 0.27, 0), Vector3(0.09, 0.27, 0), Vector3(0.13, 0.15, 0)]), 0.032, k.trim)
	m.part("Move", Vector3(0, 0.82, -0.05), "Body")
	m.tube(Vector3(-0.6, 0, 0), Vector3(0.6, 0, 0), 0.125, k.trim, 0.125, 18)
	m.tube(Vector3(0, 0, 0.06), Vector3(0, 0, 0.42), 0.045, _red, 0.045, 10)
	m.ball(Vector3(0, 0, 0.44), Vector3.ONE * 0.085, _red, Vector3.ZERO, -1, 1, 12, 7)
	m.save(FOLDER + "device_bolt_lock.scn")


## Speicherschrank, dessen Einschub herausfährt.
func _data_rack() -> void:
	_begin("DataRack", Color(0.13, 0.15, 0.19))
	m.box(Vector3(0, 1.0, -0.14), Vector3(0.96, 1.72, 0.54), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
	for row in 7:
		var y := 0.34 + row * 0.23
		if row == 4:
			continue
		m.box(Vector3(0, y, 0.135), Vector3(0.84, 0.18, 0.03), k.frame, Vector3.ZERO, Vector2.ONE, 0.01)
		for j in 5:
			m.box(Vector3(-0.32 + j * 0.1, y, 0.154), Vector3(0.05 if (j + row) % 3 else 0.075, 0.025, 0.01), k.glow, Vector3.ZERO, Vector2.ONE, 0.0)
		m.tube(Vector3(0.24, y, 0.17), Vector3(0.36, y, 0.17), 0.014, k.trim, 0.014, 6)
	m.box(Vector3(0, 1.26, 0.13), Vector3(0.86, 0.2, 0.02), _black, Vector3.ZERO, Vector2.ONE, 0.0)
	m.part("Move", Vector3(0, 1.26, 0.0), "Body")
	m.box(Vector3(0, 0, 0), Vector3(0.8, 0.15, 0.4), k.trim, Vector3.ZERO, Vector2.ONE, 0.01)
	m.box(Vector3(0, 0, 0.2), Vector3(0.86, 0.19, 0.03), k.shell, Vector3.ZERO, Vector2.ONE, 0.01)
	for j in 4:
		m.box(Vector3(-0.27 + j * 0.18, 0.08, 0), Vector3(0.11, 0.03, 0.26), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.save(FOLDER + "device_data_rack.scn")


## Messgerät auf drei Beinen: Sonde im Boden, Schreiber und Zeiger.
func _probe() -> void:
	_begin("Probe", Color(0.70, 0.46, 0.12))
	for j in 3:
		var a := TAU * j / 3.0
		var out := Vector3(sin(a), 0, cos(a))
		m.tube(Vector3(0, 1.0, -0.02) + out * 0.1, Vector3(0, 0.12, -0.02) + out * Vector3(0.52, 0, 0.36), 0.04, k.trim, 0.035, 10)
	m.box(Vector3(0, 1.22, -0.06), Vector3(0.9, 0.56, 0.3), k.shell, Vector3.ZERO, Vector2.ONE, 0.05)
	_dial(Vector3(-0.2, 1.24, 0.06), 0.2)
	# Schreiber mit Ausschlag
	m.box(Vector3(0.23, 1.24, 0.095), Vector3(0.36, 0.38, 0.02), _black, Vector3.ZERO, Vector2.ONE, 0.01)
	var heights: Array[float] = [0.03, 0.05, 0.16, 0.3, 0.2, 0.09, 0.04]
	for j in heights.size():
		m.box(Vector3(0.095 + j * 0.045, 1.24, 0.11), Vector3(0.018, heights[j], 0.01), k.glow, Vector3.ZERO, Vector2.ONE, 0.0)
	_lamps()
	m.part("Move", Vector3(-0.2, 1.24, 0.18), "Body")
	m.box(Vector3(0, 0.06, 0), Vector3(0.025, 0.18, 0.01), _red, Vector3.ZERO, Vector2(0.4, 1.0), 0.0)
	m.part("Lift", Vector3(0, 0.62, -0.02), "Body")
	m.tube(Vector3(0, -0.1, 0), Vector3(0, 0.36, 0), 0.075, k.trim, 0.075, 14)
	m.spike(Vector3(0, -0.1, 0), Vector3(0, -0.46, 0), 0.13, Vector3.FORWARD, k.frame)
	m.save(FOLDER + "device_probe.scn")


## Sender: Funkschüssel auf einem Gerätekasten.
func _transmitter() -> void:
	_begin("Transmitter", Color(0.62, 0.64, 0.66))
	m.box(Vector3(0, 0.46, -0.04), Vector3(0.82, 0.66, 0.5), k.shell, Vector3.ZERO, Vector2(0.92, 0.92), 0.05)
	for j in 5:
		m.box(Vector3(-0.24 + j * 0.12, 0.38 + j * 0.025, 0.225), Vector3(0.06, 0.12 + j * 0.05, 0.03), k.glow, Vector3(-0.03, 0, 0), Vector2.ONE, 0.01)
	m.tube(Vector3(0, 0.76, -0.04), Vector3(0, 1.2, -0.04), 0.07, k.frame, 0.06, 12)
	m.tube(Vector3(0.36, 0.76, -0.2), Vector3(0.36, 1.9, -0.2), 0.025, k.trim, 0.012, 8)
	m.ball(Vector3(0.36, 1.92, -0.2), Vector3.ONE * 0.05, k.glow, Vector3.ZERO, -1, 1, 10, 6)
	m.part("Move", Vector3(0, 1.34, -0.04), "Body")
	var frame := ModelBuilder.facing(Vector3(0, 0, -0.08), Vector3(0, 0.25, 1).normalized())
	m.lathe(frame, [Vector2(0.0, 0.0), Vector2(0.2, 0.03), Vector2(0.4, 0.13), Vector2(0.52, 0.26), Vector2(0.54, 0.25), Vector2(0.41, 0.09), Vector2(0.2, -0.02), Vector2(0.0, -0.05)], k.trim, 26)
	m.tube(frame * Vector3(0, 0, 0), frame * Vector3(0, 0.42, 0), 0.02, k.frame, 0.02, 8)
	m.ball(frame * Vector3(0, 0.44, 0), Vector3.ONE * 0.06, k.glow, Vector3.ZERO, -1, 1, 12, 7)
	m.ball(Vector3(0, -0.06, -0.1), Vector3.ONE * 0.12, k.frame, Vector3.ZERO, -1, 1, 12, 7)
	m.save(FOLDER + "device_transmitter.scn")


## Schildgenerator: leuchtender Kern in gegenläufigen Ringen.
func _shield_coil() -> void:
	_begin("ShieldCoil", Color(0.34, 0.38, 0.46))
	m.lathe(Transform3D(Basis(), Vector3(0, 0.12, 0)), [Vector2(0, 0), Vector2(0.42, 0), Vector2(0.36, 0.22), Vector2(0.2, 0.38), Vector2(0.16, 0.5), Vector2(0, 0.5)], k.shell, 20)
	for y: float in [0.34, 0.46]:
		m.torus(ModelBuilder.facing(Vector3(0, y, 0), Vector3.UP), 0.31, 0.03, _copper, 24, 6)
	m.ball(Vector3(0, 1.2, 0), Vector3.ONE * 0.19, k.glow, Vector3.ZERO, -1, 1, 18, 10)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.5, 0.12, 0), Vector3(side * 0.62, 1.2, 0), 0.045, k.frame, 0.04, 10)
	_lamps()
	m.part("Move", Vector3(0, 1.2, 0), "Body")
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3(0.3, 1, 0).normalized()), 0.55, 0.04, k.trim, 32, 7)
	m.part("Spin", Vector3(0, 1.2, 0), "Body")
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3(1, 0.2, 0).normalized()), 0.4, 0.035, _copper, 28, 7)
	m.save(FOLDER + "device_shield_coil.scn")


## Lüfter im Rahmen mit Schutzgitter.
func _fan() -> void:
	_begin("Fan", YELLOW)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.62, 0.86, -0.08), Vector3(0.12, 1.46, 0.36), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
		m.box(Vector3(0, 0.86 + side * 0.68, -0.08), Vector3(1.36, 0.12, 0.36), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
	for radius: float in [0.58, 0.4, 0.22]:
		m.torus(ModelBuilder.facing(Vector3(0, 0.86, 0.12), Vector3.BACK), radius, 0.014, k.trim, 32, 5)
	for j in 4:
		var a := PI * j / 4.0
		var out := Vector3(cos(a), sin(a), 0) * 0.6
		m.tube(Vector3(0, 0.86, 0.12) - out, Vector3(0, 0.86, 0.12) + out, 0.012, k.trim, 0.012, 6)
	m.box(Vector3(0, 0.86, -0.2), Vector3(1.2, 0.1, 0.06), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	_lamps()
	m.part("Spin", Vector3(0, 0.86, -0.06), "Body")
	m.tube(Vector3(0, 0, -0.1), Vector3(0, 0, 0.1), 0.13, _red, 0.1, 16)
	for j in 6:
		var a := TAU * j / 6.0
		m.box(Vector3(cos(a), sin(a), 0) * 0.33, Vector3(0.42, 0.2, 0.025), k.trim, Vector3(0, 0, a), Vector2.ONE, 0.01)
	m.save(FOLDER + "device_fan.scn")


## Kühlaggregat: Lamellenblock mit Kältemittelschleife und kleinem Lüfter obenauf.
func _cooler() -> void:
	_begin("Cooler", Color(0.66, 0.70, 0.72))
	for j in 11:
		m.box(Vector3(-0.5 + j * 0.1, 0.72, -0.06), Vector3(0.035, 1.02, 0.5), k.trim, Vector3.ZERO, Vector2.ONE, 0.0)
	for y: float in [0.24, 1.22]:
		m.box(Vector3(0, y, -0.06), Vector3(1.2, 0.1, 0.6), k.shell, Vector3.ZERO, Vector2.ONE, 0.03)
	for j in 4:
		var y := 0.42 + j * 0.2
		m.tube(Vector3(-0.56, y, 0.21), Vector3(0.56, y, 0.21), 0.032, _copper, 0.032, 10)
		var side := 1.0 if j % 2 == 0 else -1.0
		if j < 3:
			m.hose(PackedVector3Array([Vector3(side * 0.55, y, 0.21), Vector3(side * 0.66, y + 0.05, 0.21), Vector3(side * 0.66, y + 0.15, 0.21), Vector3(side * 0.55, y + 0.2, 0.21)]), 0.032, _copper)
	m.tube(Vector3(0, 1.27, -0.06), Vector3(0, 1.44, -0.06), 0.36, k.shell, 0.38, 24)
	m.torus(ModelBuilder.facing(Vector3(0, 1.44, -0.06), Vector3.UP), 0.36, 0.035, k.glow, 28, 6)
	_lamps()
	m.part("Spin", Vector3(0, 1.46, -0.06), "Body")
	m.tube(Vector3(0, -0.03, 0), Vector3(0, 0.05, 0), 0.08, _red, 0.06, 12)
	for j in 5:
		var a := TAU * j / 5.0
		m.box(Vector3(cos(a), 0, sin(a)) * 0.2, Vector3(0.24, 0.02, 0.13), k.frame, Vector3(0, -a, 0), Vector2.ONE, 0.0)
	m.save(FOLDER + "device_cooler.scn")


## Starkstromkupplung: Der Stecker rechts fährt in die Buchse links.
func _coupling() -> void:
	_begin("Coupling", Color(0.50, 0.30, 0.10))
	m.box(Vector3(0, 0.26, -0.04), Vector3(1.24, 0.24, 0.4), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	m.box(Vector3(-0.5, 0.6, -0.04), Vector3(0.18, 0.56, 0.36), k.shell, Vector3.ZERO, Vector2.ONE, 0.04)
	m.tube(Vector3(-0.6, 0.82, -0.04), Vector3(-0.16, 0.82, -0.04), 0.27, k.shell, 0.27, 22)
	m.tube(Vector3(-0.17, 0.82, -0.04), Vector3(-0.155, 0.82, -0.04), 0.22, _black, 0.22, 22)
	m.torus(ModelBuilder.facing(Vector3(-0.2, 0.82, -0.04), Vector3.RIGHT), 0.275, 0.035, k.glow, 26, 6)
	m.hose(PackedVector3Array([Vector3(-0.58, 0.82, -0.04), Vector3(-0.8, 0.8, -0.1), Vector3(-0.84, 0.4, -0.2), Vector3(-0.8, 0.05, -0.3)]), 0.1, _black)
	_lamps(0.18)
	m.part("Move", Vector3(0, 0.82, -0.04), "Body")
	m.tube(Vector3(0.3, 0, 0), Vector3(0.68, 0, 0), 0.24, k.shell, 0.24, 22)
	m.torus(ModelBuilder.facing(Vector3(0.34, 0, 0), Vector3.RIGHT), 0.245, 0.03, k.glow, 26, 6)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		var out := Vector3(0, sin(a), cos(a)) * 0.12
		m.tube(out + Vector3(0.06, 0, 0), out + Vector3(0.32, 0, 0), 0.04, _copper, 0.04, 10)
	m.box(Vector3(0.5, -0.36, 0), Vector3(0.2, 0.3, 0.3), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	m.tube(Vector3(0.42, 0.34, 0), Vector3(0.66, 0.34, 0), 0.035, _red, 0.035, 10)
	for x: float in [0.44, 0.64]:
		m.tube(Vector3(x, 0.2, 0), Vector3(x, 0.34, 0), 0.028, _red, 0.028, 8)
	m.save(FOLDER + "device_coupling.scn")


## Ladestation mit offenem Schacht, in den die Energiezelle sinkt.
func _charger() -> void:
	_begin("Charger", Color(0.30, 0.34, 0.38))
	m.box(Vector3(0, 0.44, -0.04), Vector3(0.92, 0.62, 0.6), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.05)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.32, 0.98, -0.04), Vector3(0.14, 0.5, 0.36), k.shell, Vector3(0, 0, side * -0.06), Vector2(0.8, 0.8), 0.04)
		m.box(Vector3(side * 0.24, 0.96, -0.04), Vector3(0.03, 0.3, 0.2), _copper, Vector3.ZERO, Vector2.ONE, 0.0)
	# Batteriezeichen mit drei Balken
	m.box(Vector3(0, 0.46, 0.25), Vector3(0.48, 0.22, 0.03), _black, Vector3.ZERO, Vector2.ONE, 0.01)
	m.box(Vector3(0.265, 0.46, 0.25), Vector3(0.04, 0.1, 0.03), _black, Vector3.ZERO, Vector2.ONE, 0.0)
	for j in 3:
		m.box(Vector3(-0.14 + j * 0.14, 0.46, 0.27), Vector3(0.1, 0.15, 0.015), k.glow, Vector3.ZERO, Vector2.ONE, 0.0)
	_lamps()
	m.part("Move", Vector3(0, 1.0, -0.04), "Body")
	m.tube(Vector3(0, -0.22, 0), Vector3(0, 0.24, 0), 0.15, k.glow, 0.15, 18)
	for y: float in [-0.24, 0.0, 0.24]:
		m.tube(Vector3(0, y - 0.04, 0), Vector3(0, y + 0.04, 0), 0.18, k.trim, 0.18, 18)
	m.tube(Vector3(0, 0.28, 0), Vector3(0, 0.36, 0), 0.06, k.frame, 0.06, 10)
	m.save(FOLDER + "device_charger.scn")

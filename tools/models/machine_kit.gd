class_name MachineKit
extends RefCounted
## Wiederkehrende Baugruppen für Gegner und Bosse: Gliedmaßen, Hände, Düsen, Panzer.

const Finish := MeshSculptor.Finish

var m: ModelBuilder
## Außenpanzer, Gestell, Akzent und Leuchtteile.
var shell: Finish
var frame: Finish
var trim: Finish
var glow: Finish


func _init(builder: ModelBuilder, p_shell: Color, p_frame: Color, p_trim: Color, p_glow: Color) -> void:
	m = builder
	shell = Finish.new(p_shell, 0.4, 0.45)
	frame = Finish.new(p_frame, 0.5, 0.45)
	trim = Finish.new(p_trim, 0.5, 0.4)
	glow = Finish.new(p_glow, 0.0, 0.3, 1.0)


## Zweiteilige Gliedmaße für [Limb]: "<name>Upper" und "<name>Lower" hängen nach -Y,
## "<name>Foot" ist das Endstück. [param width] ist die Dicke am Ansatz.
func limb(name: String, upper: float, lower: float, width: float, foot := &"pad", bulk := 1.0) -> void:
	m.part(name + "Upper")
	m.ball(Vector3.ZERO, Vector3.ONE * width * 0.62, frame, Vector3.ZERO, -1, 1, 12, 7)
	m.tube(Vector3(0, 0, 0), Vector3(0, -upper, 0), width * 0.3, frame, width * 0.24, 10)
	m.box(Vector3(0, -upper * 0.5, -width * 0.1), Vector3(width * 1.05, upper * 0.72, width * 1.15) * Vector3(bulk, 1, bulk), shell, Vector3.ZERO, Vector2(1.15, 1.15), width * 0.12)
	m.box(Vector3(0, -upper * 0.48, -width * 0.68 * bulk), Vector3(width * 0.55, upper * 0.5, width * 0.18), trim, Vector3.ZERO, Vector2(1.1, 1), width * 0.05)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * width * 0.6 * bulk, -upper * 0.5, 0), Vector3(width * 0.06, upper * 0.34, width * 0.16), glow, Vector3.ZERO, Vector2.ONE, width * 0.02)
	m.part(name + "Lower")
	m.tube(Vector3(-width * 0.55, 0, 0), Vector3(width * 0.55, 0, 0), width * 0.42, frame, width * 0.42, 12)
	m.tube(Vector3(0, 0, 0), Vector3(0, -lower, 0), width * 0.22, frame, width * 0.18, 8)
	m.box(Vector3(0, -lower * 0.44, -width * 0.06), Vector3(width * 0.92, lower * 0.7, width * 0.95) * Vector3(bulk, 1, bulk), shell, Vector3.ZERO, Vector2(1.25, 1.3), width * 0.12)
	m.box(Vector3(0, -lower * 0.4, -width * 0.6 * bulk), Vector3(width * 0.16, lower * 0.42, width * 0.08), glow, Vector3.ZERO, Vector2.ONE, width * 0.02)
	m.box(Vector3(0, -lower * 0.02, -width * 0.42), Vector3(width * 0.8, width * 0.7, width * 0.35), trim, Vector3.ZERO, Vector2(0.8, 0.9), width * 0.08)
	m.part(name + "Foot")
	match foot:
		&"pad":
			m.ball(Vector3.ZERO, Vector3.ONE * width * 0.36, frame, Vector3.ZERO, -1, 1, 10, 6)
			m.box(Vector3(0, -width * 0.32, -width * 0.18), Vector3(width * 1.25, width * 0.4, width * 1.9), shell, Vector3.ZERO, Vector2(0.72, 0.68), width * 0.1)
			for side: float in [-1.0, 1.0]:
				m.box(Vector3(side * width * 0.36, -width * 0.38, -width * 1.15), Vector3(width * 0.4, width * 0.26, width * 0.5), frame, Vector3.ZERO, Vector2(0.8, 0.6), width * 0.06)
		&"claw":
			m.ball(Vector3.ZERO, Vector3.ONE * width * 0.34, frame, Vector3.ZERO, -1, 1, 10, 6)
			for k in 3:
				var a := -0.6 + k * 0.6
				m.spike(Vector3(sin(a) * width * 0.2, 0, -cos(a) * width * 0.2), Vector3(sin(a) * width * 1.3, -width * 0.42, -cos(a) * width * 1.5), width * 0.26, Vector3.UP, trim)
			m.spike(Vector3(0, 0, width * 0.1), Vector3(0, -width * 0.42, width * 0.9), width * 0.22, Vector3.UP, trim)
		&"point":
			m.spike(Vector3(0, width * 0.4, 0), Vector3(0, -width * 0.45, 0), width * 0.4, Vector3.FORWARD, trim)
		&"hand":
			hand(width)
		&"none":
			m.ball(Vector3.ZERO, Vector3.ONE * width * 0.4, frame, Vector3.ZERO, -1, 1, 10, 6)


## Greifhand, Finger nach -Y. Gehört ins aktuelle Teil.
func hand(width: float, fingers := 4) -> void:
	m.ball(Vector3.ZERO, Vector3.ONE * width * 0.4, frame, Vector3.ZERO, -1, 1, 10, 6)
	m.box(Vector3(0, -width * 0.62, 0), Vector3(width * 1.25, width * 0.95, width * 0.7), shell, Vector3.ZERO, Vector2(0.85, 0.9), width * 0.1)
	m.box(Vector3(0, -width * 0.6, -width * 0.38), Vector3(width * 0.8, width * 0.5, width * 0.1), glow, Vector3.ZERO, Vector2.ONE, width * 0.03)
	for k in fingers:
		var x := lerpf(-0.48, 0.48, float(k) / maxi(fingers - 1, 1)) * width
		m.box(Vector3(x, -width * 1.38, -width * 0.1), Vector3(width * 0.24, width * 0.62, width * 0.28), shell, Vector3(-0.35, 0, 0), Vector2.ONE, width * 0.05)
		m.box(Vector3(x, -width * 1.86, -width * 0.42), Vector3(width * 0.2, width * 0.55, width * 0.24), trim, Vector3(-0.95, 0, 0), Vector2(1.2, 1.2), width * 0.05)
	m.box(Vector3(width * 0.72, -width * 0.85, -width * 0.3), Vector3(width * 0.26, width * 0.7, width * 0.28), trim, Vector3(-0.6, 0, 0.35), Vector2.ONE, width * 0.05)


## Rundes Auge aus Ring und Linse, blickt in [param direction].
func eye(at: Vector3, radius: float, direction := Vector3.FORWARD) -> void:
	m.lathe(ModelBuilder.facing(at - direction * radius * 0.5, direction), [Vector2(radius * 1.25, 0), Vector2(radius * 1.4, radius * 0.3),
			Vector2(radius * 1.25, radius * 0.75), Vector2(radius, radius * 0.6), Vector2(0, radius * 0.5)], frame, 16)
	m.ball(at + direction * radius * 0.05, Vector3.ONE * radius * 0.85, glow, Vector3.ZERO, -1, 1, 14, 8)


## Triebwerksdüse, Strahl in [param direction].
func thruster(at: Vector3, radius: float, direction := Vector3.DOWN) -> void:
	m.lathe(ModelBuilder.facing(at, direction), [Vector2(radius * 0.6, -radius), Vector2(radius * 0.8, 0), Vector2(radius, radius * 1.1), Vector2(radius * 0.8, radius * 1.1), Vector2(radius * 0.5, radius * 0.4)], frame, 12)
	m.ball(at + direction * radius * 0.5, Vector3.ONE * radius * 0.55, glow, Vector3.ZERO, -1, 1, 8, 5)


## Kanonenlauf nach -Z.
func cannon(at: Vector3, length: float, radius: float) -> void:
	m.lathe(ModelBuilder.facing(at, Vector3.FORWARD), [Vector2(radius * 1.3, 0), Vector2(radius * 1.3, length * 0.35), Vector2(radius, length * 0.4),
			Vector2(radius, length * 0.85), Vector2(radius * 1.35, length * 0.88), Vector2(radius * 1.35, length), Vector2(radius * 0.75, length), Vector2(radius * 0.7, length * 0.9), Vector2(0, length * 0.9)], frame, 12)
	m.torus(ModelBuilder.facing(at + Vector3.FORWARD * length * 0.5, Vector3.FORWARD), radius * 1.04, radius * 0.16, glow, 12, 5)


## Sechseck im Raum: Rahmen plus leuchtende Füllung.
func hexagon(at: Transform3D, radius: float, depth: float) -> void:
	var outline := PackedVector2Array()
	for k in 6:
		outline.append(Vector2.from_angle(TAU * k / 6.0) * radius)
	m.prism(at, outline, depth, shell, depth * 0.3)
	var inner := PackedVector2Array()
	for k in 6:
		inner.append(Vector2.from_angle(TAU * k / 6.0) * radius * 0.82)
	m.prism(at, inner, depth * 1.12, glow)

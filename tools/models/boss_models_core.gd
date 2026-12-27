class_name BossModelsCore
extends RefCounted
## Endgegner im Herzen der Erde (Level 44–50) und die Geräte in ihren Arenen.

const Finish := MeshSculptor.Finish
const DARK := Color(0.12, 0.12, 0.13)
const STEEL := Color(0.40, 0.40, 0.42)
const CERAMIC := Color(0.27, 0.27, 0.285)
const BRONZE := Color(0.58, 0.36, 0.15)
const YELLOW := Color(0.62, 0.42, 0.09)
const EMBER := Color(1.0, 0.48, 0.10)
const BLUE := Color(0.42, 0.78, 1.0)
const VIOLET := Color(0.56, 0.40, 1.0)
const RED := Color(1.0, 0.18, 0.08)
## Maße von [SegmentFloor].
const SEGMENT_COUNT := 8
const SEGMENT_INNER := 12.0
const SEGMENT_OUTER := 32.0

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_core_avatar()
	_ring_breaker()
	_ring_segment()
	_valve_rider()
	_valve_wheel()
	_volt_keeper()
	_protocol_guard()
	_program_core()
	_null_bolt()
	_astravorn()
	_repair_port()


# --- Hilfen ---------------------------------------------------------------------

## Kantige Panzerplatte: Umriss in der XY-Ebene, nach vorn (-Z) gewölbt durch die Fase.
func _plate(m: ModelBuilder, at: Vector3, turn: Vector3, outline: Array[Vector2], depth: float, finish: Finish, bevel := 0.08) -> void:
	m.prism(Transform3D(Basis.from_euler(turn), at), PackedVector2Array(outline), depth, finish, bevel)


## Runder Kern aus Ringen, Lamellen und Linse, blickt nach -Z.
func _iris(m: ModelBuilder, k: MachineKit, at: Vector3, radius: float, teeth := 12) -> void:
	m.lathe(ModelBuilder.facing(at + Vector3(0, 0, radius * 0.25), Vector3.FORWARD), [Vector2(radius * 1.42, 0), Vector2(radius * 1.5, radius * 0.22), Vector2(radius * 1.3, radius * 0.42), Vector2(radius * 1.05, radius * 0.40), Vector2(radius * 0.95, radius * 0.18), Vector2(0, radius * 0.16)], k.frame, 28)
	m.torus(ModelBuilder.facing(at + Vector3(0, 0, -radius * 0.12), Vector3.FORWARD), radius * 1.18, radius * 0.07, k.trim, 28, 6)
	for j in teeth:
		var a := TAU * j / teeth
		var out := Vector3(cos(a), sin(a), 0)
		m.box(at + out * radius * 0.78 + Vector3(0, 0, -radius * 0.02), Vector3(radius * 0.34, radius * 0.12, radius * 0.1), k.trim if j % 3 == 0 else k.frame, Vector3(0, 0, a), Vector2.ONE, 0.01)
	m.torus(ModelBuilder.facing(at + Vector3(0, 0, -radius * 0.02), Vector3.FORWARD), radius * 0.92, radius * 0.045, k.glow, 28, 5)
	m.ball(at + Vector3(0, 0, radius * 0.02), Vector3(radius * 0.52, radius * 0.52, radius * 0.22), k.glow, Vector3.ZERO, -1, 1, 18, 8)


# --- Level 44 ---------------------------------------------------------------------

## Kernavatar: achtbeinige Vorhut. Kopfschild mit dreieckigem Auge.
func _core_avatar() -> void:
	var m := ModelBuilder.new("CoreAvatar")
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
	# Ladeanschluss auf dem Rücken, hier trifft der Kernstrahl
	m.lathe(Transform3D(Basis(), Vector3(0, 1.1, 1.5)), [Vector2(0.95, 0), Vector2(1.05, 0.5), Vector2(0.8, 0.62), Vector2(0.72, 0.3), Vector2(0, 0.28)], k.trim, 20)
	m.ball(Vector3(0, 1.45, 1.5), Vector3(0.62, 0.34, 0.62), k.glow, Vector3.ZERO, -1, 1, 14, 7)
	m.marker("Core", Vector3(0, 1.7, 1.5))
	m.part("Head", Vector3(0, 0.1, -2.1), "Body")
	var tilt := Vector3(0.12, 0, 0)
	_plate(m, Vector3.ZERO, tilt, [Vector2(-1.7, 1.1), Vector2(1.7, 1.1), Vector2(0.5, -1.4), Vector2(0, -2.0), Vector2(-0.5, -1.4)], 1.4, k.shell, 0.24)
	_plate(m, Vector3(0, 0, -0.68), tilt, [Vector2(-0.95, 0.65), Vector2(0.95, 0.65), Vector2(0, -0.95)], 0.3, k.frame, 0.05)
	_plate(m, Vector3(0, 0, -0.76), tilt, [Vector2(-0.75, 0.52), Vector2(0.75, 0.52), Vector2(0, -0.74)], 0.3, k.glow, 0.03)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 1.2, 0.9, -0.2), Vector3(side * 2.4, 2.3, 0.8), 0.42, Vector3.BACK, k.trim)
		m.spike(Vector3(side * 0.8, -0.6, -0.4), Vector3(side * 0.5, -2.2, -1.3), 0.26, Vector3.BACK, k.trim)
	m.marker("Muzzle", Vector3(0, -0.1, -1.2))
	for j in 8:
		k.limb("Leg%d" % j, 3.0, 3.8, 0.66, &"point", 1.1)
	m.save(_folder + "core_avatar.scn")


# --- Level 45 ---------------------------------------------------------------------

## Ringbrecher: Bergungsmaschine auf vier Beinen mit Greifarm und Kranausleger.
func _ring_breaker() -> void:
	var m := ModelBuilder.new("RingBreaker")
	var k := MachineKit.new(m, YELLOW, DARK, Color(0.30, 0.30, 0.31), EMBER)
	m.part("Body")
	m.box(Vector3(0, -0.35, 0.2), Vector3(3.0, 1.2, 4.6), k.frame, Vector3.ZERO, Vector2(1.1, 1.05), 0.16)
	m.box(Vector3(0, 0.75, -0.2), Vector3(3.5, 1.5, 3.4), k.shell, Vector3(-0.05, 0, 0), Vector2(0.78, 0.84), 0.22)
	m.box(Vector3(0, 0.62, -1.75), Vector3(2.6, 1.7, 0.7), k.trim, Vector3(0.12, 0, 0), Vector2(0.86, 0.9), 0.14)
	_iris(m, k, Vector3(0, 0.55, -2.2), 0.62)
	for side: float in [-1.0, 1.0]:
		_plate(m, Vector3(side * 1.95, 0.85, -0.5), Vector3(0, side * PI * 0.5, 0), [Vector2(-1.5, -0.6), Vector2(1.3, -0.6), Vector2(1.7, 0.2), Vector2(1.0, 0.95), Vector2(-1.1, 0.95)], 0.35, k.shell, 0.1)
		m.box(Vector3(side * 2.16, 0.75, -0.6), Vector3(0.06, 0.28, 1.9), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
		for j in 4:
			m.box(Vector3(side * 2.2, 0.75, -1.35 + j * 0.5), Vector3(0.05, 0.3, 0.2), k.shell, Vector3(0.6, 0, 0), Vector2.ONE, 0.01)
		m.box(Vector3(side * 1.15, 1.62, -1.3), Vector3(0.5, 0.24, 0.3), k.glow, Vector3.ZERO, Vector2.ONE, 0.04)
		m.hose(PackedVector3Array([Vector3(side * 1.2, -0.7, -1.8), Vector3(side * 1.9, -1.1, -0.6), Vector3(side * 1.5, -0.8, 1.0)]), 0.12, k.frame)
		m.tube(Vector3(side * 0.8, 1.3, 1.5), Vector3(side * 1.0, 2.7, 1.9), 0.2, k.frame, 0.16, 10)
		m.box(Vector3(side * 1.02, 2.85, 1.95), Vector3(0.4, 0.3, 0.4), k.trim, Vector3(0.2, 0, 0), Vector2(1.2, 1.2), 0.05)
	# Motorblock mit Kern im Heck
	m.box(Vector3(0, 0.35, 2.5), Vector3(2.8, 1.9, 1.3), k.trim, Vector3.ZERO, Vector2(0.9, 0.9), 0.16)
	m.lathe(ModelBuilder.facing(Vector3(0, 0.35, 3.05), Vector3.BACK), [Vector2(1.02, 0), Vector2(1.06, 0.3), Vector2(0.86, 0.36), Vector2(0.8, 0.1), Vector2(0, 0.08)], k.frame, 24)
	m.ball(Vector3(0, 0.35, 3.15), Vector3(0.62, 0.62, 0.36), k.glow, Vector3.ZERO, -1, 1, 16, 8)
	m.marker("Core", Vector3(0, 0.35, 3.3))
	m.marker("Muzzle", Vector3(0, 0.55, -2.6))
	for side: float in [-1.0, 1.0]:
		var id := "L" if side < 0.0 else "R"
		m.part("Hatch" + id, Vector3(side * 1.02, 0.35, 3.34), "Body")
		_plate(m, Vector3(side * -0.52, 0, 0), Vector3.ZERO, [Vector2(-0.5, -0.9), Vector2(0.5, -0.9), Vector2(0.5, 0.9), Vector2(-0.5, 0.9)], 0.18, k.shell, 0.05)
		m.box(Vector3(side * -0.5, 0, 0.11), Vector3(0.18, 1.3, 0.05), k.frame, Vector3.ZERO, Vector2.ONE, 0.02)
	# Kranausleger auf dem Rücken
	m.part("Boom", Vector3(0.9, 1.7, 0.6), "Body")
	m.tube(Vector3(0, -0.2, 0), Vector3(0, 0.35, 0), 0.72, k.trim, 0.64, 18)
	m.box(Vector3(0, 0.75, 0.3), Vector3(1.0, 0.9, 1.5), k.shell, Vector3.ZERO, Vector2(0.85, 0.85), 0.12)
	for x: float in [-0.3, 0.3]:
		for y: float in [0.6, 1.1]:
			m.tube(Vector3(x, y, -0.3), Vector3(x * 0.5, 2.0 + (y - 0.6) * 0.5, -5.2), 0.07, k.shell, 0.05, 6)
	for j in 8:
		var t := j / 8.0
		var a := Vector3(-0.3, 0.6, -0.3).lerp(Vector3(-0.15, 2.0, -5.2), t)
		var b := Vector3(0.3, 1.1, -0.3).lerp(Vector3(0.15, 2.25, -5.2), t + 0.1)
		m.tube(a, b, 0.035, k.frame, 0.035, 5)
		m.tube(Vector3(-a.x, a.y, a.z), Vector3(-b.x, b.y, b.z), 0.035, k.frame, 0.035, 5)
	m.box(Vector3(0, 0.9, 1.4), Vector3(1.3, 0.8, 0.9), k.trim, Vector3.ZERO, Vector2.ONE, 0.1)
	m.tube(Vector3(-0.12, 2.1, -5.3), Vector3(0.12, 2.1, -5.3), 0.26, k.trim, 0.26, 14)
	m.part("Hook", Vector3(0, 1.9, -5.35), "Boom")
	m.tube(Vector3(0, 0.1, 0), Vector3(0, -1.5, 0), 0.03, k.frame, 0.03, 5)
	m.box(Vector3(0, -1.65, 0), Vector3(0.34, 0.4, 0.26), k.shell, Vector3.ZERO, Vector2.ONE, 0.05)
	m.torus(ModelBuilder.facing(Vector3(0, -2.05, 0), Vector3.FORWARD), 0.2, 0.06, k.trim, 14, 6)
	# Ein starker Greifarm links, ein Schweißarm rechts
	for side in 2:
		k.limb("Arm%d" % side, 2.6, 2.7, 0.78 if side == 0 else 0.6, &"none", 1.0)
		m.tube(Vector3(0, 0.2, 0), Vector3(0, -0.55, 0), 0.5, k.frame, 0.6, 14)
		for j in 3:
			var out := Basis(Vector3.UP, TAU * j / 3.0) * Vector3.FORWARD
			var yaw := Vector3(0, TAU * j / 3.0, 0)
			m.box(out * 0.62 + Vector3(0, -0.9, 0), Vector3(0.46, 0.9, 0.34), k.shell, yaw + Vector3(-0.3, 0, 0), Vector2.ONE, 0.07)
			m.spike(out * 0.88 + Vector3(0, -1.2, 0), out * 0.25 + Vector3(0, -2.3, 0), 0.4, out, k.trim)
		m.ball(Vector3(0, -0.7, 0), Vector3.ONE * 0.3, k.glow, Vector3.ZERO, -1, 1, 10, 6)
	for j in 4:
		k.limb("Leg%d" % j, 2.5, 3.0, 0.86, &"pad", 1.05)
	m.save(_folder + "ring_breaker.scn")


## Bodensegment der Bergungsplattform, eines von acht. Ursprung ist die Mitte der Arena,
## das Segment liegt in Richtung -Z. Maße wie in [SegmentFloor].
func _ring_segment() -> void:
	var m := ModelBuilder.new("RingSegment")
	var k := MachineKit.new(m, Color(0.33, 0.325, 0.32), DARK, Color(0.62, 0.43, 0.10), EMBER)
	var plate := Finish.new(Color(0.27, 0.265, 0.26), 0.45, 0.55)
	var half := PI / SEGMENT_COUNT - 0.010
	var inner := SEGMENT_INNER
	var outer := SEGMENT_OUTER
	m.part("Body")
	var rings: Array[float] = [inner, 17.0, 22.0, 27.0, outer]
	for r in rings.size() - 1:
		var parts := 2 + r
		for c in parts:
			var from := lerpf(-half, half, float(c) / parts) + 0.05 / rings[r]
			var to := lerpf(-half, half, float(c + 1) / parts) - 0.05 / rings[r]
			var outline: Array[Vector2] = []
			for a: float in [from, lerpf(from, to, 0.5), to]:
				outline.append(Vector2(sin(a), cos(a)) * (rings[r] + 0.04))
			for a: float in [to, lerpf(from, to, 0.5), from]:
				outline.append(Vector2(sin(a), cos(a)) * (rings[r + 1] - 0.04))
			_plate(m, Vector3(0, -0.2, 0), Vector3(-PI * 0.5, 0, 0), outline, 0.4, plate if (r + c) % 3 else k.shell, 0.05)
	for side: float in [-1.0, 1.0]:
		var way := Vector3(sin(half * side), 0, -cos(half * side))
		m.tube(way * (inner + 0.4) + Vector3(0, -0.7, 0), way * (outer - 0.4) + Vector3(0, -0.7, 0), 0.26, k.frame, 0.26, 8)
		for n in 5:
			var at := way * lerpf(inner + 2.0, outer - 2.0, n / 4.0) - Vector3(side * 0.1, 0, 0) + Vector3(0, -0.2, 0)
			m.box(at, Vector3(0.16, 0.12, 1.5), k.glow, Vector3(0, -half * side, 0), Vector2.ONE, 0.02)
	for n in 4:
		var r := lerpf(inner + 1.5, outer - 1.5, n / 3.0)
		m.tube(Vector3(sin(-half) * r, -0.75, -cos(half) * r), Vector3(sin(half) * r, -0.75, -cos(half) * r), 0.2, k.frame, 0.2, 8)
	# Ankerpunkte zum Greifen, an der Außenkante
	for side: float in [-1.0, 1.0]:
		var a := half * 0.5 * side
		m.torus(ModelBuilder.facing(Vector3(sin(a), 0, -cos(a)) * (outer - 0.7) + Vector3(0, 0.02, 0), Vector3.UP), 0.5, 0.09, k.trim, 16, 5)
	m.save(_folder + "ring_segment.scn")


# --- Level 46 ---------------------------------------------------------------------

## Ventilreiter: sechsbeinige Wartungsmaschine mit Schläuchen, Auspuffrohren und Heizkessel.
func _valve_rider() -> void:
	var m := ModelBuilder.new("ValveRider")
	var k := MachineKit.new(m, Color(0.40, 0.42, 0.44), DARK, Color(0.52, 0.31, 0.17), BLUE)
	var hot := Finish.new(EMBER, 0.0, 0.3, 1.0)
	m.part("Body")
	m.lathe(ModelBuilder.facing(Vector3(0, 0.1, 2.3), Vector3.FORWARD), [Vector2(0, 0), Vector2(0.95, 0.05), Vector2(1.35, 0.5), Vector2(1.55, 1.5), Vector2(1.5, 2.9), Vector2(1.15, 3.7), Vector2(0, 3.8)], k.frame, 22)
	for z: float in [-0.9, 0.2, 1.3]:
		m.torus(ModelBuilder.facing(Vector3(0, 0.1, z), Vector3.FORWARD), 1.6, 0.11, k.trim, 26, 6)
	m.box(Vector3(0, 1.25, 0.2), Vector3(2.3, 0.7, 2.7), k.shell, Vector3.ZERO, Vector2(0.7, 0.85), 0.18)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.4, 0.75, -0.7), Vector3(1.0, 1.0, 1.5), k.shell, Vector3(0, 0, side * -0.35), Vector2(0.75, 0.8), 0.16)
		m.box(Vector3(side * 1.4, 0.6, 1.0), Vector3(0.9, 0.9, 1.4), k.shell, Vector3(0, 0, side * -0.35), Vector2(0.75, 0.8), 0.14)
		for j in 3:
			var z := 0.4 + j * 0.7
			m.lathe(Transform3D(Basis(Vector3.FORWARD, side * 0.35) * Basis(Vector3.RIGHT, 0.3), Vector3(side * 0.75, 1.4, z)), [Vector2(0.2, 0), Vector2(0.2, 1.1 + j * 0.2), Vector2(0.3, 1.2 + j * 0.2), Vector2(0.3, 1.5 + j * 0.2), Vector2(0.22, 1.5 + j * 0.2), Vector2(0.18, 1.2 + j * 0.2), Vector2(0, 1.2 + j * 0.2)], k.trim if j % 2 else k.frame, 12)
		m.hose(PackedVector3Array([Vector3(side * 0.6, 1.5, -1.0), Vector3(side * 1.9, 1.9, -0.4), Vector3(side * 2.2, 0.6, 0.6), Vector3(side * 1.2, -0.6, 1.4)]), 0.13, k.frame)
		m.hose(PackedVector3Array([Vector3(side * 0.9, -0.6, -1.5), Vector3(side * 1.7, -1.2, -0.4), Vector3(side * 1.1, -0.8, 1.3)]), 0.1, k.trim)
	# Links kalte, rechts heiße Kammer
	for side: float in [-1.0, 1.0]:
		var lamp := k.glow if side < 0.0 else hot
		m.box(Vector3(side * 1.92, 0.75, -0.7), Vector3(0.1, 0.5, 0.9), lamp, Vector3(0, 0, side * -0.35), Vector2.ONE, 0.04)
		m.box(Vector3(side * 1.86, 0.6, 1.0), Vector3(0.1, 0.35, 0.8), lamp, Vector3(0, 0, side * -0.35), Vector2.ONE, 0.04)
	_iris(m, k, Vector3(0, 0.1, -1.75), 0.72)
	m.marker("Muzzle", Vector3(0, 0.1, -2.3))
	m.marker("Core", Vector3(0, 0.1, -2.0))
	# Ventilrad als Drehkranz auf dem Rücken
	m.part("Wheel", Vector3(0, 1.75, 0.2), "Body")
	m.tube(Vector3(0, -0.1, 0), Vector3(0, 0.45, 0), 0.24, k.frame, 0.2, 12)
	m.torus(Transform3D(Basis(), Vector3(0, 0.45, 0)), 1.05, 0.11, k.trim, 26, 7)
	for j in 6:
		var a := TAU * j / 6.0
		m.tube(Vector3(0, 0.42, 0), Vector3(cos(a), 0.45, sin(a)) * Vector3(1.02, 1, 1.02), 0.06, k.trim, 0.06, 6)
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Lance%d" % side, Vector3(x * 1.25, -0.25, -1.5), "Body")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.36, k.frame, Vector3.ZERO, -1, 1, 12, 7)
		m.lathe(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), [Vector2(0.22, 0), Vector2(0.2, 1.3), Vector2(0.34, 1.45), Vector2(0.4, 2.0), Vector2(0.3, 2.0), Vector2(0.2, 1.5), Vector2(0, 1.5)], k.trim, 14)
		m.ball(Vector3(0, 0, -1.72), Vector3.ONE * 0.2, k.glow if side == 0 else hot, Vector3.ZERO, -1, 1, 10, 6)
		m.marker("Nozzle%d" % side, Vector3(0, 0, -2.1))
	for j in 6:
		k.limb("Leg%d" % j, 2.3, 2.9, 0.6, &"claw", 1.0)
	m.save(_folder + "valve_rider.scn")


## Ventilsäule der Kühlarena. Das Rad heißt "Ring" (siehe [BossSwitch]).
func _valve_wheel() -> void:
	var m := ModelBuilder.new("ValveWheel")
	var k := MachineKit.new(m, Color(0.36, 0.38, 0.40), DARK, Color(0.50, 0.12, 0.07), BLUE)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.05, 0), Vector2(1.05, 0.25), Vector2(0.8, 0.35), Vector2(0.62, 0.5), Vector2(0.62, 1.5), Vector2(0.8, 1.62), Vector2(0.8, 1.9), Vector2(0.5, 2.0), Vector2(0.4, 2.6), Vector2(0.3, 2.7), Vector2(0.2, 3.4), Vector2(0, 3.4)], k.shell, 20)
	for j in 8:
		var a := TAU * j / 8.0
		m.tube(Vector3(cos(a) * 0.9, 0.24, sin(a) * 0.9), Vector3(cos(a) * 0.9, 0.34, sin(a) * 0.9), 0.08, k.frame, 0.08, 6)
		m.box(Vector3(cos(a) * 0.64, 1.0, sin(a) * 0.64), Vector3(0.08, 0.7, 0.16), k.glow, Vector3(0, -a, 0), Vector2.ONE, 0.02)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.5, 0.8, 0), Vector3(side * 1.25, 0.8, 0), 0.3, k.frame, 0.3, 14)
		m.tube(Vector3(side * 1.25, 0.8, 0), Vector3(side * 1.25, -0.1, 0), 0.3, k.frame, 0.3, 14)
		m.tube(Vector3(side * 0.95, 0.8, 0), Vector3(side * 1.08, 0.8, 0), 0.42, k.shell, 0.42, 14)
	m.part("Ring", Vector3(0, 3.3, 0))
	m.torus(Transform3D.IDENTITY, 0.95, 0.1, k.trim, 28, 7)
	for j in 5:
		var a := TAU * j / 5.0
		m.tube(Vector3(0, 0.02, 0), Vector3(cos(a) * 0.92, 0, sin(a) * 0.92), 0.05, k.trim, 0.05, 6)
	m.ball(Vector3.ZERO, Vector3(0.2, 0.16, 0.2), k.glow, Vector3.ZERO, -1, 1, 10, 6)
	m.save(_folder + "valve_wheel.scn")


# --- Level 47 ---------------------------------------------------------------------

## Spannungshüter: schwebender Wächter mit Schwingen, hinter ihm ein geteilter Ring.
func _volt_keeper() -> void:
	var m := ModelBuilder.new("VoltKeeper")
	var k := MachineKit.new(m, Color(0.30, 0.31, 0.36), DARK, Color(0.50, 0.38, 0.24), VIOLET)
	m.part("Body")
	_plate(m, Vector3(0, 0.5, -0.5), Vector3(0.18, 0, 0), [Vector2(-1.0, 1.3), Vector2(1.0, 1.3), Vector2(1.35, 0.4), Vector2(0.5, -1.3), Vector2(0, -2.6), Vector2(-0.5, -1.3), Vector2(-1.35, 0.4)], 0.9, k.shell, 0.2)
	m.box(Vector3(0, 0.4, 0.3), Vector3(1.7, 2.2, 1.1), k.frame, Vector3.ZERO, Vector2(0.8, 0.85), 0.16)
	_iris(m, k, Vector3(0, 0.55, -1.05), 0.52)
	m.box(Vector3(0, -1.0, -0.86), Vector3(0.12, 1.1, 0.12), k.glow, Vector3(0.28, 0, 0), Vector2.ONE, 0.03)
	m.box(Vector3(0, 2.1, -0.15), Vector3(0.75, 0.8, 0.9), k.shell, Vector3(-0.1, 0, 0), Vector2(0.7, 0.75), 0.14)
	m.box(Vector3(0, 2.08, -0.62), Vector3(0.52, 0.12, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	m.spike(Vector3(0, 2.4, 0), Vector3(0, 3.6, 0.7), 0.22, Vector3.BACK, k.trim)
	m.marker("Muzzle", Vector3(0, 0.55, -1.6))
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 1.35, 1.35, 0), Vector3(0.9, 0.8, 1.0), k.shell, Vector3(0, 0, side * 0.4), Vector2(0.8, 0.8), 0.14)
		m.ball(Vector3(side * 1.75, 1.3, 0.1), Vector3.ONE * 0.4, k.frame, Vector3.ZERO, -1, 1, 12, 7)
		m.spike(Vector3(side * 0.5, -1.0, 0.4), Vector3(side * 0.9, -3.2, 0.9), 0.32, Vector3.BACK, k.shell)
		k.thruster(Vector3(side * 0.55, -0.9, 0.6), 0.28)
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Wing%d" % side, Vector3(x * 1.8, 1.3, 0.1), "Body")
		m.tube(Vector3.ZERO, Vector3(x * 1.6, 0.7, 0.2), 0.2, k.frame, 0.14, 10)
		for j in 4:
			var root := Vector3(x * (0.4 + j * 0.42), 0.2 + j * 0.16, 0.12)
			var tip := root + Vector3(x * (1.5 - j * 0.12), -2.6 + j * 1.15, 0.3)
			m.spike(root, tip, 0.34, Vector3.BACK, k.shell if j % 2 else k.trim)
			m.tube(root + Vector3(0, 0, -0.18), root.lerp(tip, 0.62) + Vector3(0, 0, -0.2), 0.045, k.glow, 0.02, 6)
		m.marker("Tip%d" % side, Vector3(x * 1.7, 0.8, 0.1))
	# Ringsegmente, die sich beim Aufladen aufstellen
	m.part("Halo", Vector3(0, 0.7, 1.15), "Body")
	for j in 8:
		var a := TAU * j / 8.0 + PI / 8.0
		var out := Vector3(cos(a), sin(a), 0)
		m.box(out * 2.75, Vector3(0.5, 1.75, 0.36), k.shell, Vector3(0, 0, a), Vector2(1.0, 0.8), 0.1)
		m.box(out * 2.95 + Vector3(0, 0, -0.2), Vector3(0.1, 1.2, 0.06), k.glow, Vector3(0, 0, a), Vector2.ONE, 0.02)
		m.tube(out * 0.5, out * 2.55, 0.055, k.trim, 0.055, 6)
		m.ball(Vector3(cos(a + PI / 8.0), sin(a + PI / 8.0), 0) * 2.8, Vector3.ONE * 0.2, k.glow, Vector3.ZERO, -1, 1, 8, 5)
	m.tube(Vector3(0, 0, -0.5), Vector3(0, 0, 0.2), 0.6, k.frame, 0.5, 18)
	m.save(_folder + "volt_keeper.scn")


# --- Level 48 ---------------------------------------------------------------------

## Protokollwache: schlanke, weiße Gestalt mit Strahlenkranz, vier Klingenarmen und Schurz.
func _protocol_guard() -> void:
	var m := ModelBuilder.new("ProtocolGuard")
	var k := MachineKit.new(m, Color(0.72, 0.71, 0.70), Color(0.16, 0.16, 0.17), BRONZE, Color(1.0, 0.56, 0.14))
	m.part("Body")
	m.ball(Vector3(0, 0.1, 0), Vector3(0.52, 0.42, 0.42), k.frame, Vector3.ZERO, -1, 1, 14, 8)
	# Rock aus Lamellen
	for j in 10:
		var a := TAU * j / 10.0
		var out := Vector3(sin(a), 0, -cos(a))
		m.box(out * 0.72 + Vector3(0, -1.35, 0), Vector3(0.50, 2.9, 0.12), k.shell if j % 2 else k.frame, Vector3(0.16, -a, 0), Vector2(0.62, 1.0), 0.04)
	_plate(m, Vector3(0, -1.15, -0.98), Vector3(-0.14, 0, 0), [Vector2(-0.34, 1.2), Vector2(0.34, 1.2), Vector2(0.40, -1.0), Vector2(0, -1.55), Vector2(-0.40, -1.0)], 0.1, k.trim, 0.03)
	m.box(Vector3(0, -1.1, -1.06), Vector3(0.09, 1.5, 0.04), k.glow, Vector3(-0.14, 0, 0), Vector2.ONE, 0.01)
	m.ball(Vector3(0, -2.9, 0), Vector3(0.36, 0.5, 0.36), k.glow, Vector3.ZERO, -1, 1, 12, 7)
	m.part("Torso", Vector3(0, 0.35, 0), "Body")
	m.tube(Vector3.ZERO, Vector3(0, 0.6, 0), 0.24, k.frame, 0.3, 12)
	_plate(m, Vector3(0, 1.15, -0.12), Vector3(0.06, 0, 0), [Vector2(-0.86, 0.72), Vector2(0.86, 0.72), Vector2(0.62, -0.2), Vector2(0.22, -0.72), Vector2(-0.22, -0.72), Vector2(-0.62, -0.2)], 0.72, k.shell, 0.14)
	m.box(Vector3(0, 1.1, 0.34), Vector3(1.0, 1.0, 0.4), k.frame, Vector3.ZERO, Vector2(0.8, 0.85), 0.08)
	_iris(m, k, Vector3(0, 1.22, -0.55), 0.26, 8)
	for side: float in [-1.0, 1.0]:
		_plate(m, Vector3(side * 1.02, 1.72, 0), Vector3(0, 0, side * -0.45), [Vector2(-0.45, -0.2), Vector2(0.5, -0.2), Vector2(0.42, 0.18), Vector2(0, 0.36), Vector2(-0.42, 0.18)], 0.8, k.shell, 0.1)
		m.box(Vector3(side * 1.04, 1.70, -0.42), Vector3(0.6, 0.08, 0.04), k.trim, Vector3(0, 0, side * -0.45), Vector2.ONE, 0.01)
	m.marker("Core", Vector3(0, 1.22, -0.8))
	m.part("Head", Vector3(0, 2.25, 0), "Torso")
	m.tube(Vector3(0, -0.35, 0.02), Vector3(0, 0.05, 0), 0.13, k.frame, 0.12, 10)
	m.ball(Vector3(0, 0.34, 0), Vector3(0.30, 0.44, 0.36), k.shell, Vector3.ZERO, -1, 1, 16, 10)
	_plate(m, Vector3(0, 0.30, -0.30), Vector3(0.08, 0, 0), [Vector2(-0.17, 0.2), Vector2(0.17, 0.2), Vector2(0.10, -0.2), Vector2(0, -0.34), Vector2(-0.10, -0.2)], 0.14, k.frame, 0.03)
	m.box(Vector3(0, 0.36, -0.385), Vector3(0.05, 0.3, 0.03), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.spike(Vector3(0, 0.6, -0.05), Vector3(0, 1.2, 0.35), 0.1, Vector3.BACK, k.trim)
	m.part("Halo", Vector3(0, 2.45, 0.55), "Torso")
	m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.FORWARD), 1.35, 0.09, k.trim, 40, 7)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.06), Vector3.FORWARD), 1.18, 0.03, k.glow, 40, 5)
	for j in 6:
		var a := TAU * j / 6.0
		var out := Vector3(cos(a), sin(a), 0)
		m.box(out * 1.36, Vector3(0.42, 0.3, 0.2), k.shell, Vector3(0, 0, a), Vector2(0.8, 1), 0.04)
		m.spike(out * 1.5, out * 2.0, 0.1, Vector3.FORWARD, k.trim)
	# Zwei große Klingenarme und zwei kleinere darunter
	for j in 4:
		var name := "Arm%d" % j
		var size := 1.0 if j < 2 else 0.8
		m.part(name + "Upper")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.2 * size, k.frame, Vector3.ZERO, -1, 1, 10, 6)
		m.tube(Vector3.ZERO, Vector3(0, -1.6 * size, 0), 0.11 * size, k.frame, 0.09 * size, 8)
		m.box(Vector3(0, -0.8 * size, -0.02), Vector3(0.3, 1.1, 0.3) * size, k.shell, Vector3.ZERO, Vector2(1.2, 1.2), 0.05)
		m.part(name + "Lower")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.16 * size, k.trim, Vector3.ZERO, -1, 1, 10, 6)
		m.tube(Vector3.ZERO, Vector3(0, -1.7 * size, 0), 0.09 * size, k.frame, 0.07 * size, 8)
		m.box(Vector3(0, -0.75 * size, -0.02), Vector3(0.26, 1.2, 0.28) * size, k.shell, Vector3.ZERO, Vector2(1.3, 1.3), 0.05)
		m.part(name + "Foot")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.15 * size, k.trim, Vector3.ZERO, -1, 1, 10, 6)
		m.spike(Vector3(0, 0.1, 0), Vector3(0, -2.3 * size, -0.25), 0.17 * size, Vector3.FORWARD, k.shell)
		m.box(Vector3(0, -0.9 * size, -0.16 * size), Vector3(0.03, 1.2 * size, 0.05), k.glow, Vector3(0.08, 0, 0), Vector2.ONE, 0.01)
	m.save(_folder + "protocol_guard.scn")


## Schwebender Programmkern: Oktaeder in einem Ring. Ursprung in der Mitte.
func _program_core() -> void:
	var m := ModelBuilder.new("ProgramCore")
	var k := MachineKit.new(m, Color(0.70, 0.70, 0.70), DARK, BRONZE, Color(1.0, 0.24, 0.12))
	m.part("Body")
	for j in 4:
		var a := TAU * j / 4.0
		m.spike(Vector3(0, 0.0, 0), Vector3(cos(a), 0, sin(a)) * 0.85, 0.34, Vector3.UP, k.shell)
	m.ball(Vector3.ZERO, Vector3(0.52, 0.72, 0.52), k.glow, Vector3.ZERO, -1, 1, 6, 4)
	m.part("Ring")
	m.torus(Transform3D.IDENTITY, 1.05, 0.07, k.trim, 30, 6)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		m.box(Vector3(cos(a), 0, sin(a)) * 1.06, Vector3(0.3, 0.26, 0.2), k.shell, Vector3(0, -a, 0), Vector2.ONE, 0.04)
	m.save(_folder + "program_core.scn")


# --- Level 49 ---------------------------------------------------------------------

## Nullriegel: aufrechtes Rad vor dem Reaktortor. Drei Plattenringe drehen sich um die
## Figur in der Mitte. Ursprung ist die Nabe, Blick nach -Z.
func _null_bolt() -> void:
	var m := ModelBuilder.new("NullBolt")
	var k := MachineKit.new(m, Color(0.44, 0.37, 0.32), DARK, BRONZE, Color(1.0, 0.62, 0.14))
	m.part("Body")
	m.lathe(ModelBuilder.facing(Vector3(0, 0, 1.1), Vector3.FORWARD), [Vector2(0, 0), Vector2(1.9, 0), Vector2(2.1, 0.3), Vector2(2.1, 0.7), Vector2(1.7, 0.9), Vector2(0, 0.95)], k.frame, 32)
	for j in 6:
		var a := TAU * j / 6.0
		var out := Vector3(cos(a), sin(a), 0)
		m.box(out * 3.2 + Vector3(0, 0, 0.75), Vector3(3.0, 0.42, 0.4), k.frame, Vector3(0, 0, a), Vector2(0.8, 1), 0.06)
	# Oberkörper der Wache in der Nabe
	_plate(m, Vector3(0, -0.15, -0.15), Vector3(0.08, 0, 0), [Vector2(-1.15, 0.75), Vector2(1.15, 0.75), Vector2(0.8, -0.35), Vector2(0.28, -1.5), Vector2(-0.28, -1.5), Vector2(-0.8, -0.35)], 0.9, k.shell, 0.16)
	m.ball(Vector3(0, 1.12, -0.3), Vector3(0.42, 0.54, 0.46), k.shell, Vector3.ZERO, -1, 1, 16, 9)
	_plate(m, Vector3(0, 1.05, -0.68), Vector3(0.08, 0, 0), [Vector2(-0.2, 0.2), Vector2(0.2, 0.2), Vector2(0.12, -0.3), Vector2(-0.12, -0.3)], 0.14, k.frame, 0.03)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 1.35, 0.55, -0.05), Vector3(0.5, 0.46, 0.5), k.shell, Vector3.ZERO, -1, 1, 14, 8)
		m.tube(Vector3(side * 1.45, 0.4, -0.05), Vector3(side * 1.6, -0.6, -0.2), 0.2, k.frame, 0.17, 10)
		m.box(Vector3(side * 1.5, -0.95, -0.35), Vector3(0.4, 1.0, 0.44), k.shell, Vector3(-0.3, 0, side * 0.15), Vector2(1.1, 1.1), 0.08)
	m.lathe(ModelBuilder.facing(Vector3(0, 0.12, -0.55), Vector3.FORWARD), [Vector2(0.5, 0), Vector2(0.54, 0.16), Vector2(0.4, 0.2), Vector2(0.34, 0.06), Vector2(0, 0.05)], k.trim, 22)
	m.ball(Vector3(0, 0.12, -0.66), Vector3(0.32, 0.32, 0.16), k.glow, Vector3.ZERO, -1, 1, 14, 8)
	m.box(Vector3(0, -0.85, -0.66), Vector3(0.09, 1.1, 0.06), k.glow, Vector3(0.08, 0, 0), Vector2.ONE, 0.02)
	m.marker("Core", Vector3(0, 0.12, -0.9))
	m.marker("Muzzle", Vector3(0, 0.12, -1.4))
	# Ringe von außen nach innen. Je eine Platte ist ein eigenes Teil.
	for r in 3:
		m.part("Ring%d" % r, Vector3.ZERO, "Body")
		var radius: float = NULL_RINGS[r]
		m.torus(ModelBuilder.facing(Vector3(0, 0, 0.35 - r * 0.15), Vector3.FORWARD), radius, 0.2, k.trim, 48, 7)
		m.torus(ModelBuilder.facing(Vector3(0, 0, 0.12 - r * 0.15), Vector3.FORWARD), radius, 0.07, k.glow, 48, 5)
		var count: int = NULL_PLATES[r]
		for j in count:
			var a := TAU * j / count
			m.box(Vector3(cos(a + PI / count), sin(a + PI / count), 0) * radius + Vector3(0, 0, 0.1 - r * 0.15), Vector3(0.5, 0.5, 0.5), k.frame, Vector3(0, 0, a + PI / count), Vector2.ONE, 0.08)
		for j in count:
			var a := TAU * j / count
			m.part("Plate%d_%d" % [r, j], Vector3(cos(a), sin(a), 0) * radius + Vector3(0, 0, -0.25 - r * 0.18), "Ring%d" % r, Vector3(0, 0, a - PI * 0.5))
			var span := PI / count * 0.86
			var outline: Array[Vector2] = []
			for t: float in [-1.0, -0.33, 0.33, 1.0]:
				outline.append(Vector2(sin(t * span), cos(t * span)) * (radius - 0.62) - Vector2(0, radius))
			for t: float in [1.0, 0.33, -0.33, -1.0]:
				outline.append(Vector2(sin(t * span), cos(t * span)) * (radius + 0.72) - Vector2(0, radius))
			_plate(m, Vector3.ZERO, Vector3.ZERO, outline, 0.5, k.shell, 0.12)
			m.box(Vector3(0, 0.16, -0.3), Vector3(radius * span * 0.9, 0.12, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
			m.box(Vector3(0, -0.26, -0.28), Vector3(radius * span * 0.6, 0.2, 0.1), k.frame, Vector3.ZERO, Vector2.ONE, 0.03)
	m.save(_folder + "null_bolt.scn")


## Halbmesser und Plattenzahl der drei Ringe, siehe Boss von Level 49.
const NULL_RINGS: Array[float] = [5.3, 3.9, 2.5]
const NULL_PLATES: Array[int] = [6, 5, 4]


# --- Level 50 ---------------------------------------------------------------------

## ASTRAVORN: vier mächtige Beine aus Keramikplatten, hängender Kopfschild mit rundem
## Kern, bronzene Federn. Teile mit dem Namen "Shed…" verliert es in der letzten Phase.
func _astravorn() -> void:
	var m := ModelBuilder.new("Astravorn")
	var k := MachineKit.new(m, CERAMIC, DARK, BRONZE, EMBER)
	m.part("Body")
	m.ball(Vector3(0, 0.1, 0.4), Vector3(2.1, 1.3, 2.9), k.frame, Vector3.ZERO, -1, 1, 20, 10)
	m.box(Vector3(0, 0.9, 0.3), Vector3(2.4, 1.3, 3.8), k.shell, Vector3(-0.08, 0, 0), Vector2(0.6, 0.8), 0.24)
	for j in 4:
		m.box(Vector3(0, 1.62 - j * 0.16, -0.9 + j * 1.05), Vector3(0.9 - j * 0.1, 0.42, 1.0), k.shell, Vector3(-0.35, 0, 0), Vector2(0.5, 0.8), 0.12)
	for side: float in [-1.0, 1.0]:
		# Hüftgelenke
		for z: float in [-1.5, 1.9]:
			m.tube(Vector3(side * 1.4, 0.35, z), Vector3(side * 2.5, 0.45, z * 1.15), 0.62, k.frame, 0.72, 16)
			m.torus(ModelBuilder.facing(Vector3(side * 2.35, 0.44, z * 1.13), Vector3(side, 0.1, 0).normalized()), 0.74, 0.1, k.trim, 20, 6)
		m.hose(PackedVector3Array([Vector3(side * 0.7, -0.9, -1.4), Vector3(side * 1.5, -1.5, 0.2), Vector3(side * 0.8, -1.0, 2.2)]), 0.14, k.frame)
		m.box(Vector3(side * 1.05, 1.3, 1.5), Vector3(0.12, 0.16, 1.7), k.glow, Vector3(-0.08, 0, 0), Vector2.ONE, 0.03)
	m.box(Vector3(0, 0.3, 3.3), Vector3(1.5, 1.1, 1.2), k.shell, Vector3(0.3, 0, 0), Vector2(0.7, 0.7), 0.16)
	# Seitliche Energiemodule, anfangs unter Klappen
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Module%d" % side, Vector3(x * 2.0, 0.1, 0.3), "Body")
		m.tube(Vector3(x * -0.4, 0, 0), Vector3(x * 0.25, 0, 0), 0.82, k.frame, 0.78, 20)
		m.torus(ModelBuilder.facing(Vector3(x * 0.26, 0, 0), Vector3(x, 0, 0)), 0.66, 0.1, k.trim, 22, 6)
		m.ball(Vector3(x * 0.2, 0, 0), Vector3(0.3, 0.54, 0.54), k.glow, Vector3.ZERO, -1, 1, 14, 8)
		m.part("Cover%d" % side, Vector3(x * 2.42, 0.95, 0.3), "Body")
		_plate(m, Vector3(x * 0.08, -0.85, 0), Vector3(0, x * PI * 0.5, 0), [Vector2(-1.15, 0.8), Vector2(1.15, 0.8), Vector2(0.95, -0.7), Vector2(0, -1.05), Vector2(-0.95, -0.7)], 0.32, k.shell, 0.1)
		m.box(Vector3(x * 0.28, -0.7, 0), Vector3(0.06, 0.12, 1.3), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	# Kopfschild
	m.part("Head", Vector3(0, 0.35, -2.5), "Body")
	_plate(m, Vector3(0, 0.1, 0), Vector3(0.10, 0, 0), [Vector2(-1.15, 1.7), Vector2(-0.4, 2.1), Vector2(0.4, 2.1), Vector2(1.15, 1.7), Vector2(1.5, 0.5), Vector2(0.8, -1.4), Vector2(0, -3.1), Vector2(-0.8, -1.4), Vector2(-1.5, 0.5)], 1.2, k.shell, 0.26)
	_iris(m, k, Vector3(0, 0.45, -0.78), 0.78, 16)
	m.box(Vector3(0, -1.35, -0.6), Vector3(0.10, 1.5, 0.12), k.glow, Vector3(0.12, 0, 0), Vector2.ONE, 0.03)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 0.7, -0.9, -0.3), Vector3(side * 0.42, -3.0, -0.9), 0.3, Vector3.FORWARD, k.shell)
		m.spike(Vector3(side * 1.0, 0.1, -0.6), Vector3(side * 0.7, -1.5, -0.9), 0.16, Vector3.FORWARD, k.trim)
	m.marker("Muzzle", Vector3(0, 0.45, -1.5))
	m.marker("Core", Vector3(0, 0.45, -1.0))
	# Verschluss vor dem Kern: zwei Schalen
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Lid%d" % side, Vector3(x * 1.05, 0.45, -1.02), "Head")
		_plate(m, Vector3(x * -0.52, 0, 0), Vector3.ZERO, [Vector2(-0.5, -0.75), Vector2(0.5, -0.75), Vector2(0.5, 0.75), Vector2(-0.5, 0.75)], 0.2, k.shell, 0.06)
		m.box(Vector3(x * -0.86, 0, -0.10), Vector3(0.06, 1.0, 0.06), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
		m.box(Vector3(x * -0.42, 0, -0.12), Vector3(0.3, 0.8, 0.06), k.trim, Vector3.ZERO, Vector2.ONE, 0.02)
	# Abwerfbare Panzerung an Kopf und Schultern
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("ShedCheek%d" % side, Vector3(x * 1.35, 0.6, -0.25), "Head")
		_plate(m, Vector3(x * 0.15, 0.1, 0), Vector3(0, x * 0.75, x * -0.1), [Vector2(-0.6, 1.6), Vector2(0.45, 2.5), Vector2(0.75, 0.3), Vector2(0.2, -1.9), Vector2(-0.5, -0.6)], 0.42, k.shell, 0.12)
		m.box(Vector3(x * 0.42, 0.1, -0.32), Vector3(0.07, 0.9, 0.07), k.glow, Vector3(0, x * 0.75, x * -0.2), Vector2.ONE, 0.02)
		m.part("ShedShoulder%d" % side, Vector3(x * 1.7, 1.3, -1.2), "Body")
		_plate(m, Vector3(x * 0.4, 0.35, 0), Vector3(-0.5, x * 0.6, x * -0.4), [Vector2(-1.0, -0.7), Vector2(1.0, -0.7), Vector2(1.2, 0.4), Vector2(0.1, 2.1), Vector2(-1.0, 0.7)], 0.5, k.shell, 0.14)
		_plate(m, Vector3(x * 0.8, 0.1, -0.5), Vector3(-0.3, x * 0.8, x * -0.6), [Vector2(-0.7, -0.5), Vector2(0.7, -0.5), Vector2(0.7, 0.4), Vector2(0, 1.3), Vector2(-0.6, 0.4)], 0.36, k.shell, 0.1)
		m.part("ShedBack%d" % side, Vector3(x * 1.1, 1.35, 1.6), "Body")
		_plate(m, Vector3(x * 0.3, 0.2, 0.3), Vector3(-0.9, x * 0.5, x * -0.4), [Vector2(-0.9, -1.0), Vector2(0.9, -1.0), Vector2(0.9, 0.5), Vector2(0, 1.7), Vector2(-0.9, 0.5)], 0.42, k.shell, 0.12)
	# Federkranz aus Bronze
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Fan%d" % side, Vector3(x * 1.0, 1.8, 0.4), "Body")
		m.ball(Vector3.ZERO, Vector3(0.5, 0.42, 0.6), k.frame, Vector3.ZERO, -1, 1, 12, 7)
		for j in 5:
			var a := 0.25 + j * 0.30
			var length := 4.4 - absf(j - 1.5) * 0.55
			var out := Vector3(x * sin(a), cos(a), 0.55 + j * 0.06).normalized()
			m.spike(out * 0.3, out * length, 0.36, Vector3.FORWARD, k.trim)
			m.tube(out * 0.5 + Vector3(0, 0, -0.2), out * length * 0.55 + Vector3(0, 0, -0.32), 0.035, k.glow, 0.02, 5)
	# Zusatzwaffen, die in Phase 2 ausfahren
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		m.part("Gun%d" % side, Vector3(x * 1.5, -0.75, -1.3), "Body")
		m.ball(Vector3.ZERO, Vector3.ONE * 0.42, k.frame, Vector3.ZERO, -1, 1, 12, 7)
		k.cannon(Vector3(0, 0, -0.1), 1.9, 0.24)
		m.marker("GunTip%d" % side, Vector3(0, 0, -2.1))
	for j in 4:
		_slab_leg(m, k, "Leg%d" % j, 3.4, 4.6, 1.1)
	m.save(_folder + "astravorn.scn")


## Bein aus schrägen Keramikplatten mit bronzenen Kanten.
func _slab_leg(m: ModelBuilder, k: MachineKit, name: String, upper: float, lower: float, width: float) -> void:
	m.part(name + "Upper")
	m.ball(Vector3.ZERO, Vector3.ONE * width * 0.66, k.frame, Vector3.ZERO, -1, 1, 14, 8)
	m.tube(Vector3.ZERO, Vector3(0, -upper, 0), width * 0.34, k.frame, width * 0.28, 12)
	for side: float in [-1.0, 1.0]:
		_plate(m, Vector3(side * width * 0.46, -upper * 0.46, 0), Vector3(0, side * PI * 0.5, 0), [Vector2(-width * 0.7, upper * 0.40), Vector2(width * 0.55, upper * 0.46), Vector2(width * 0.72, -upper * 0.15), Vector2(width * 0.2, -upper * 0.42), Vector2(-width * 0.6, -upper * 0.30)], width * 0.3, k.shell, width * 0.09)
		m.box(Vector3(side * width * 0.63, -upper * 0.5, 0), Vector3(width * 0.05, upper * 0.3, width * 0.1), k.glow, Vector3(0.25, 0, 0), Vector2.ONE, 0.02)
	m.box(Vector3(0, -upper * 0.44, -width * 0.62), Vector3(width * 0.86, upper * 0.7, width * 0.34), k.shell, Vector3(0.06, 0, 0), Vector2(1.25, 1), width * 0.1)
	m.spike(Vector3(0, -upper * 0.12, -width * 0.6), Vector3(0, upper * 0.22, -width * 1.15), width * 0.36, Vector3.FORWARD, k.shell)
	m.part(name + "Lower")
	m.tube(Vector3(-width * 0.62, 0, 0), Vector3(width * 0.62, 0, 0), width * 0.46, k.frame, width * 0.46, 16)
	for side: float in [-1.0, 1.0]:
		m.torus(ModelBuilder.facing(Vector3(side * width * 0.63, 0, 0), Vector3(side, 0, 0)), width * 0.36, width * 0.07, k.trim, 18, 5)
	m.tube(Vector3.ZERO, Vector3(0, -lower, 0), width * 0.27, k.frame, width * 0.2, 10)
	_plate(m, Vector3(0, -lower * 0.40, -width * 0.42), Vector3(0.04, 0, 0), [Vector2(-width * 0.62, lower * 0.34), Vector2(0, lower * 0.50), Vector2(width * 0.62, lower * 0.34), Vector2(width * 0.72, -lower * 0.1), Vector2(width * 0.42, -lower * 0.46), Vector2(-width * 0.42, -lower * 0.46), Vector2(-width * 0.72, -lower * 0.1)], width * 0.5, k.shell, width * 0.12)
	m.box(Vector3(0, -lower * 0.46, width * 0.32), Vector3(width * 0.8, lower * 0.66, width * 0.5), k.shell, Vector3(-0.04, 0, 0), Vector2(1.3, 1.2), width * 0.1)
	m.box(Vector3(0, -lower * 0.42, -width * 0.72), Vector3(width * 0.12, lower * 0.34, width * 0.07), k.glow, Vector3(0.04, 0, 0), Vector2.ONE, 0.02)
	m.spike(Vector3(0, lower * 0.02, -width * 0.4), Vector3(0, lower * 0.26, -width * 0.95), width * 0.34, Vector3.FORWARD, k.trim)
	m.part(name + "Foot")
	m.ball(Vector3.ZERO, Vector3.ONE * width * 0.4, k.frame, Vector3.ZERO, -1, 1, 12, 7)
	m.box(Vector3(0, -width * 0.2, 0), Vector3(width * 1.1, width * 0.5, width * 1.1), k.shell, Vector3.ZERO, Vector2(0.7, 0.7), width * 0.1)
	for j in 4:
		var a := -0.75 + j * 0.5 if j < 3 else PI
		var out := Vector3(sin(a), 0, -cos(a))
		m.spike(out * width * 0.3 + Vector3(0, -width * 0.1, 0), out * width * 1.35 + Vector3(0, -width * 0.42, 0), width * 0.28, Vector3.UP, k.shell if j != 1 else k.trim)


## Anschlussstation an der zentralen Steuerung. Das Teil "Ring" dreht sich, sobald sie läuft.
func _repair_port() -> void:
	var m := ModelBuilder.new("RepairPort")
	var k := MachineKit.new(m, Color(0.34, 0.345, 0.36), DARK, BRONZE, BLUE)
	m.part("Body")
	m.box(Vector3(0, 0.14, 0), Vector3(1.9, 0.28, 1.5), k.frame, Vector3.ZERO, Vector2(0.94, 0.92), 0.06)
	m.box(Vector3(0, 0.62, 0.05), Vector3(1.3, 0.8, 0.8), k.shell, Vector3.ZERO, Vector2(0.86, 0.8), 0.1)
	m.box(Vector3(0, 1.12, 0.12), Vector3(1.6, 0.16, 0.86), k.shell, Vector3(0.42, 0, 0), Vector2.ONE, 0.05)
	m.box(Vector3(0, 1.21, 0.16), Vector3(1.36, 0.03, 0.62), k.glow, Vector3(0.42, 0, 0), Vector2.ONE, 0.01)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.86, 0.75, -0.2), Vector3(0.24, 1.3, 0.6), k.frame, Vector3(0.1, 0, 0), Vector2(0.8, 0.8), 0.06)
		m.box(Vector3(side * 0.99, 0.8, -0.2), Vector3(0.03, 0.7, 0.12), k.glow, Vector3(0.1, 0, 0), Vector2.ONE, 0.01)
		m.tube(Vector3(side * 0.7, 1.3, -0.35), Vector3(side * 0.5, 2.0, -0.45), 0.07, k.trim, 0.06, 8)
	m.part("Ring", Vector3(0, 2.45, -0.45))
	m.torus(Transform3D.IDENTITY, 0.6, 0.07, k.trim, 28, 6)
	m.torus(Transform3D(Basis(Vector3.RIGHT, 1.1), Vector3.ZERO), 0.46, 0.035, k.glow, 24, 5)
	m.ball(Vector3.ZERO, Vector3.ONE * 0.2, k.glow, Vector3.ZERO, -1, 1, 12, 7)
	m.save(_folder + "repair_port.scn")

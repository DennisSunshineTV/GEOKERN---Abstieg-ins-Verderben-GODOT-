class_name BossModelsMantle
extends RefCounted
## Bosse der Level 25 bis 30 nach den Vorlagen in docs/referenz/GEOKERN_Erweiterung,
## dazu die Geräte in ihren Arenen.

const Finish := MeshSculptor.Finish
const DARK := Color(0.12, 0.12, 0.13)
const BLACK := Color(0.055, 0.055, 0.06)
const SOOT := Color(0.17, 0.165, 0.165)
const STEEL := Color(0.42, 0.43, 0.45)
const BONE := Color(0.66, 0.63, 0.57)
const WHITE := Color(0.70, 0.70, 0.69)
const COPPER := Color(0.62, 0.32, 0.17)
const RUST := Color(0.40, 0.22, 0.13)
const BRONZE := Color(0.50, 0.38, 0.24)
const CRIMSON := Color(0.46, 0.09, 0.07)
const EMBER := Color(1.0, 0.40, 0.08)
const AMBER := Color(1.0, 0.58, 0.14)
const ICE := Color(0.35, 0.80, 1.0)
const VIOLET := Color(0.74, 0.60, 1.0)

## Bodensegmente der Arena von Level 28: innerer und äußerer Rand, Anzahl.
const SEGMENT_INNER := 10.0
const SEGMENT_OUTER := 31.6
const SEGMENT_COUNT := 6

var _folder := ""


func bake(folder: String) -> void:
	_folder = folder
	_fan_unit()
	_heat_tower()
	_floor_segment()
	_clamp_wall()
	_soot_creeper()
	_steam_weaver()
	_melt_mirror()
	_quake_walker()
	_heat_eater()
	_depth_clamp()


# --- Geräte -------------------------------------------------------------------

## Grubenlüfter: Trommel mit Gitter und Flügelrad, bläst nach -Z. 5,4 m hoch.
func _fan_unit() -> void:
	var m := ModelBuilder.new("FanUnit")
	var k := MachineKit.new(m, Color(0.36, 0.30, 0.26), DARK, RUST, EMBER)
	m.part("Body")
	m.box(Vector3(0, 0.3, 0.1), Vector3(4.2, 0.6, 2.4), k.frame, Vector3.ZERO, Vector2(0.92, 0.9), 0.08)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 2.05, 1.6, 0.1), Vector3(0.6, 2.6, 1.6), k.shell, Vector3(0, 0, side * -0.12), Vector2(0.8, 0.8), 0.1)
		m.box(Vector3(side * 2.05, 1.9, -0.76), Vector3(0.2, 0.7, 0.1), k.glow, Vector3(0, 0, side * -0.12), Vector2.ONE, 0.02)
	var hub := Vector3(0, 3.0, 0)
	m.lathe(ModelBuilder.facing(hub + Vector3(0, 0, 0.8), Vector3.FORWARD), [Vector2(2.05, 0), Vector2(2.45, 0.1), Vector2(2.45, 1.55), Vector2(2.2, 1.7), Vector2(2.05, 1.7), Vector2(2.05, 0)], k.shell, 28)
	for j in 12:
		var a := TAU * j / 12.0
		m.box(hub + Vector3(cos(a), sin(a), 0) * 2.46, Vector3(0.16, 0.42, 1.5), k.trim, Vector3(0, 0, a), Vector2.ONE, 0.03)
	for ring in 4:
		m.torus(ModelBuilder.facing(hub + Vector3(0, 0, -0.84), Vector3.FORWARD), 0.5 + ring * 0.5, 0.025, k.frame, 28, 4)
	for j in 8:
		var a := TAU * j / 8.0
		m.tube(hub + Vector3(cos(a) * 0.4, sin(a) * 0.4, -0.86), hub + Vector3(cos(a) * 2.1, sin(a) * 2.1, -0.86), 0.03, k.frame, 0.03, 5)
	m.tube(hub + Vector3(0, 0, 0.7), hub + Vector3(0, 0, 1.3), 0.7, k.frame, 0.5, 14)
	m.part("Ring", hub)
	m.ball(Vector3(0, 0, -0.1), Vector3(0.46, 0.46, 0.5), k.trim, Vector3.ZERO, -1, 1, 14, 7)
	for j in 6:
		var a := TAU * j / 6.0
		m.box(Vector3(cos(a), sin(a), 0) * 1.18, Vector3(1.6, 0.74, 0.09), k.trim, Vector3(0.55, 0, 0) if j % 3 == 0 else Vector3(0.55 * cos(a), 0.55 * sin(a), a), Vector2.ONE, 0.02)
	m.save(_folder + "fan_unit.scn")


## Wärmeturm: Glassäule voll Glut zwischen Rippen, 6 m hoch.
func _heat_tower() -> void:
	var m := ModelBuilder.new("HeatTower")
	var k := MachineKit.new(m, Color(0.36, 0.34, 0.33), DARK, COPPER, EMBER)
	m.part("Body")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.4, 0), Vector2(1.4, 0.4), Vector2(1.05, 0.8), Vector2(0.8, 0.8)], k.shell, 18)
	m.tube(Vector3(0, 0.7, 0), Vector3(0, 4.9, 0), 0.62, k.glow, 0.62, 18)
	for j in 6:
		var a := TAU * j / 6.0
		m.box(Vector3(sin(a), 0, cos(a)) * 0.84 + Vector3(0, 2.8, 0), Vector3(0.16, 4.2, 0.4), k.frame, Vector3(0, a, 0), Vector2.ONE, 0.03)
	for ring in 5:
		m.torus(Transform3D(Basis(), Vector3(0, 1.1 + ring * 0.86, 0)), 0.92, 0.09, k.trim, 22, 6)
	m.lathe(Transform3D(Basis(), Vector3(0, 4.85, 0)), [Vector2(0.8, 0), Vector2(1.2, 0.15), Vector2(1.2, 0.5), Vector2(0.6, 0.85), Vector2(0, 0.85)], k.shell, 18)
	m.hose(PackedVector3Array([Vector3(0.9, 5.0, 0), Vector3(1.6, 4.6, 0), Vector3(1.6, 1.0, 0), Vector3(1.2, 0.3, 0)]), 0.13, k.trim, 14, 7)
	m.part("Ring", Vector3(0, 5.95, 0))
	m.torus(Transform3D.IDENTITY, 0.6, 0.09, k.trim, 22, 6)
	for j in 3:
		var a := TAU * j / 3.0
		m.box(Vector3(sin(a), 0, cos(a)) * 0.6, Vector3(0.26, 0.2, 0.2), k.glow, Vector3(0, a, 0), Vector2.ONE, 0.02)
	m.save(_folder + "heat_tower.scn")


## Sektor des Bodens, den der Bebenläufer absenkt. Mitte der Arena im Ursprung, Blick -Z.
func _floor_segment() -> void:
	var m := ModelBuilder.new("FloorSegment")
	var k := MachineKit.new(m, Color(0.30, 0.29, 0.285), DARK, Color(0.62, 0.43, 0.10), EMBER)
	var plate := Finish.new(Color(0.25, 0.245, 0.24), 0.45, 0.55)
	var half := PI / SEGMENT_COUNT - 0.012
	m.part("Body")
	var rings: Array[float] = [SEGMENT_INNER, 15.6, 21.2, 26.6, SEGMENT_OUTER]
	# Jedes Feld ist eine eigene Platte mit Fuge, damit der Boden nicht glatt wirkt.
	for r in rings.size() - 1:
		var parts := 3 + r
		for c in parts:
			var from := lerpf(-half, half, float(c) / parts) + 0.05 / rings[r]
			var to := lerpf(-half, half, float(c + 1) / parts) - 0.05 / rings[r]
			var outline := PackedVector2Array()
			for a: float in [from, lerpf(from, to, 0.5), to]:
				outline.append(Vector2(sin(a), cos(a)) * (rings[r] + 0.04))
			for a: float in [to, lerpf(from, to, 0.5), from]:
				outline.append(Vector2(sin(a), cos(a)) * (rings[r + 1] - 0.04))
			m.prism(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, -0.2, 0)), outline, 0.4, plate if (r + c) % 3 else k.shell, 0.05)
	# Träger darunter und Leuchten an den Flanken
	for side: float in [-1.0, 1.0]:
		var way := Vector3(sin(half * side), 0, -cos(half * side))
		m.tube(way * (SEGMENT_INNER + 0.4) + Vector3(0, -0.6, 0), way * (SEGMENT_OUTER - 0.4) + Vector3(0, -0.6, 0), 0.2, k.frame, 0.2, 8)
		for n in 4:
			var at := way * lerpf(SEGMENT_INNER + 2.0, SEGMENT_OUTER - 2.0, n / 3.0) - Vector3(side * 0.1, 0, 0) + Vector3(0, -0.2, 0)
			m.box(at, Vector3(0.16, 0.12, 1.4), k.glow, Vector3(0, -half * side, 0), Vector2.ONE, 0.02)
	m.tube(Vector3(0, -0.4, -21), Vector3(0, -3.4, -21), 1.3, k.frame, 1.0, 16)
	m.save(_folder + "floor_segment.scn")


## Druckwand: Panzerplatte, die aus dem Boden fährt. 5 m breit, 3,4 m hoch.
func _clamp_wall() -> void:
	var m := ModelBuilder.new("ClampWall")
	var k := MachineKit.new(m, Color(0.27, 0.27, 0.28), DARK, CRIMSON, AMBER)
	m.part("Body")
	m.box(Vector3(0, 1.6, 0), Vector3(4.9, 3.2, 0.7), k.shell, Vector3.ZERO, Vector2(0.94, 0.7), 0.1)
	m.box(Vector3(0, 3.2, 0), Vector3(4.2, 0.36, 0.6), k.trim, Vector3.ZERO, Vector2.ONE, 0.06)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 2.2, 1.7, 0), Vector3(0.6, 3.5, 1.0), k.frame, Vector3.ZERO, Vector2(0.9, 0.8), 0.08)
		m.box(Vector3(0, 2.5, side * 0.36), Vector3(3.4, 0.14, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
		for x: float in [-1.2, 0.0, 1.2]:
			m.box(Vector3(x, 1.3, side * 0.4), Vector3(0.9, 1.6, 0.16), k.frame, Vector3.ZERO, Vector2(0.9, 0.9), 0.05)
	m.save(_folder + "clamp_wall.scn")


# --- Bosse --------------------------------------------------------------------

## 25 Rußschleicher: flacher, schneller Läufer mit Schuppenpanzer. Unter den Klappen auf
## dem Rücken liegen die Filter.
func _soot_creeper() -> void:
	var m := ModelBuilder.new("SootCreeper")
	var k := MachineKit.new(m, SOOT, BLACK, Color(0.27, 0.26, 0.26), EMBER)
	m.part("Body")
	m.box(Vector3(0, -0.1, 0.1), Vector3(2.2, 0.7, 3.8), k.frame, Vector3.ZERO, Vector2(1.1, 1.0), 0.14)
	# Schuppen von hinten nach vorn
	for j in 5:
		var z := 1.9 - j * 0.78
		var wide := 2.0 + sin((j + 0.6) / 5.0 * PI) * 0.7
		m.box(Vector3(0, 0.38 + sin((j + 0.5) / 5.0 * PI) * 0.18, z), Vector3(wide, 0.42, 1.0), k.shell, Vector3(-0.16, 0, 0), Vector2(0.62, 0.86), 0.1)
		for side: float in [-1.0, 1.0]:
			m.box(Vector3(side * wide * 0.5, 0.05, z), Vector3(0.5, 0.62, 0.84), k.shell, Vector3(0, 0, side * 0.55), Vector2(0.8, 0.85), 0.09)
			m.box(Vector3(side * (wide * 0.5 + 0.12), -0.2, z), Vector3(0.07, 0.07, 0.5), k.glow, Vector3.ZERO, Vector2.ONE, 0.01)
	m.box(Vector3(0, 0.98, -0.2), Vector3(0.5, 0.3, 1.5), k.trim, Vector3(-0.06, 0, 0), Vector2(0.6, 0.8), 0.06)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.62, 0.5, 1.9), Vector3(side * 0.8, 0.85, 2.7), 0.17, k.frame, 0.2, 10)
		m.torus(ModelBuilder.facing(Vector3(side * 0.8, 0.85, 2.7), Vector3(side * 0.2, 0.4, 0.8)), 0.2, 0.05, k.trim, 12, 5)
	m.part("Filter", Vector3(0, 0.55, 0.9), "Body")
	m.tube(Vector3(0, 0, -0.75), Vector3(0, 0, 0.75), 0.44, k.glow, 0.44, 16)
	for n in 5:
		m.torus(ModelBuilder.facing(Vector3(0, 0, -0.68 + n * 0.34), Vector3.BACK), 0.46, 0.06, k.frame, 16, 5)
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		m.part("Flap%d" % n, Vector3(side * 1.0, 0.72, 0.9), "Body")
		m.box(Vector3(side * -0.48, 0.24, 0), Vector3(1.06, 0.16, 1.75), k.shell, Vector3(0, 0, side * -0.22), Vector2(0.94, 0.92), 0.05)
		for j in 3:
			m.box(Vector3(side * -0.48, 0.34, -0.5 + j * 0.5), Vector3(0.7, 0.05, 0.12), k.frame, Vector3(0, 0, side * -0.22), Vector2.ONE, 0.0)
	m.part("Head", Vector3(0, 0.0, -1.9), "Body")
	m.box(Vector3(0, 0.05, -0.35), Vector3(1.5, 0.72, 1.1), k.shell, Vector3(0.1, 0, 0), Vector2(0.72, 0.72), 0.12)
	m.box(Vector3(0, -0.1, -0.9), Vector3(1.1, 0.36, 0.26), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
	for j in 4:
		m.box(Vector3(-0.36 + j * 0.24, -0.08, -1.04), Vector3(0.12, 0.24, 0.08), k.glow, Vector3.ZERO, Vector2.ONE, 0.02)
	for side: float in [-1.0, 1.0]:
		m.spike(Vector3(side * 0.55, -0.2, -0.7), Vector3(side * 0.24, -0.42, -1.75), 0.17, Vector3.UP, k.trim)
		m.box(Vector3(side * 0.62, 0.2, -0.5), Vector3(0.12, 0.1, 0.5), k.glow, Vector3(0.1, side * 0.2, 0), Vector2.ONE, 0.02)
	m.marker("Muzzle", Vector3(0, -0.05, -1.2))
	for j in 6:
		k.limb("Leg%d" % j, 1.25, 1.6, 0.4, &"point", 1.05)
	m.save(_folder + "soot_creeper.scn")


## 26 Dampfweber: Spinne mit Kesselturm. Jedes Bein hat ein eigenes, sichtbares Gelenk.
func _steam_weaver() -> void:
	var m := ModelBuilder.new("SteamWeaver")
	var k := MachineKit.new(m, BONE, DARK, COPPER, AMBER)
	m.part("Body")
	m.lathe(Transform3D(Basis(), Vector3(0, -0.75, 0)), [Vector2(0, 0), Vector2(0.9, 0), Vector2(1.7, 0.45), Vector2(1.95, 0.75), Vector2(1.95, 1.05), Vector2(1.5, 1.3)], k.frame, 24)
	m.lathe(Transform3D(Basis(), Vector3(0, 0.4, 0)), [Vector2(1.55, 0), Vector2(1.72, 0.1), Vector2(1.72, 0.4), Vector2(1.6, 0.5), Vector2(1.6, 1.3), Vector2(1.75, 1.4), Vector2(1.75, 1.62), Vector2(1.2, 2.1), Vector2(0, 2.25)], k.shell, 24)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		m.box(d * 1.6 + Vector3(0, 1.3, 0), Vector3(0.66, 0.46, 0.12), k.glow, Vector3(0, a, 0), Vector2.ONE, 0.03)
		m.box(d.rotated(Vector3.UP, PI / 8.0) * 1.66 + Vector3(0, 1.3, 0), Vector3(0.26, 0.95, 0.26), k.frame, Vector3(0, a + PI / 8.0, 0), Vector2.ONE, 0.04)
		m.box(d * 1.88 + Vector3(0, 0.15, 0), Vector3(0.7, 0.42, 0.24), k.trim, Vector3(0, a, 0), Vector2(0.9, 0.9), 0.05)
	m.tube(Vector3(0, 2.5, 0), Vector3(0, 3.1, 0), 0.6, k.frame, 0.5, 16)
	m.torus(Transform3D(Basis(), Vector3(0, 2.75, 0)), 0.62, 0.08, k.trim, 18, 6)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.95, 2.3, 0.6), Vector3(side * 1.05, 3.4, 0.8), 0.16, k.trim, 0.18, 10)
		m.hose(PackedVector3Array([Vector3(side * 1.6, 0.6, 0.6), Vector3(side * 2.3, 1.1, 0.7), Vector3(side * 1.7, 1.9, 0.5)]), 0.12, k.trim, 12, 7)
	m.marker("Stack0", Vector3(-1.05, 3.5, 0.8))
	m.marker("Stack1", Vector3(1.05, 3.5, 0.8))
	# Kessel im Bauch, nur bei umgestürzter Maschine offen
	m.part("Kettle", Vector3(0, 0.1, -1.5), "Body")
	m.ball(Vector3.ZERO, Vector3(0.82, 0.72, 0.5), k.glow, Vector3.ZERO, -1, 1, 18, 9)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.1), Vector3.FORWARD), 0.86, 0.13, k.frame, 22, 6)
	m.marker("Muzzle", Vector3(0, 0, -0.8))
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		m.part("Flap%d" % n, Vector3(side * 0.95, 0.1, -1.78), "Body")
		m.box(Vector3(side * -0.48, 0, -0.16), Vector3(1.0, 1.7, 0.2), k.shell, Vector3(0, side * 0.12, 0), Vector2(0.9, 0.9), 0.06)
		m.box(Vector3(side * -0.48, 0, -0.29), Vector3(0.5, 0.12, 0.08), k.glow, Vector3(0, side * 0.12, 0), Vector2.ONE, 0.02)
	for j in 6:
		k.limb("Leg%d" % j, 2.7, 3.3, 0.62, &"claw", 1.1)
		m.part("Knee%d" % j, Vector3.ZERO, "Leg%dLower" % j)
		m.ball(Vector3.ZERO, Vector3.ONE * 0.44, k.glow, Vector3.ZERO, -1, 1, 14, 7)
		m.torus(ModelBuilder.facing(Vector3.ZERO, Vector3.RIGHT), 0.46, 0.09, k.trim, 18, 6)
	m.save(_folder + "steam_weaver.scn")


## 27 Schmelzspiegel: schlanker Krieger aus geschliffenen Spiegelflächen mit goldenem
## Gesicht, Klingen am Unterarm und einem offenen Ring hinter den Schultern.
func _melt_mirror() -> void:
	var m := ModelBuilder.new("MeltMirror")
	var k := MachineKit.new(m, Color(0.55, 0.50, 0.64), Color(0.08, 0.075, 0.095), Color(0.86, 0.60, 0.24), VIOLET)
	var mirror := Finish.new(Color(0.76, 0.72, 0.86), 1.0, 0.12)
	var edge := Finish.new(Color(0.80, 0.68, 1.0), 0.0, 0.2, 0.55)
	k.shell = mirror
	BossModels.mech_torso(m, k, Vector3(2.3, 1.6, 1.2), 0.72)
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 1.45, -0.76)), PackedVector2Array([Vector2(-0.95, 0.75), Vector2(0, 0.45), Vector2(0.95, 0.75), Vector2(0.75, -0.1), Vector2(0, -0.95), Vector2(-0.75, -0.1)]), 0.3, mirror, 0.12)
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 1.5, -0.95)), PackedVector2Array([Vector2(-0.3, 0.2), Vector2(0.3, 0.2), Vector2(0, -0.4)]), 0.1, k.glow, 0.02)
	for side: float in [-1.0, 1.0]:
		for j in 3:
			var out := Vector3(side * (1.25 + j * 0.3), 2.25 - j * 0.36, 0.05)
			m.spike(out - Vector3(side * 0.5, 0.1, 0), out + Vector3(side * (1.5 - j * 0.3), 0.55 - j * 0.35, 0.3), 0.42 - j * 0.07, Vector3.UP, mirror)
		m.box(Vector3(side * 0.55, 0.45, -0.5), Vector3(0.45, 0.5, 0.2), mirror, Vector3(0.2, side * -0.4, 0), Vector2(0.8, 1), 0.06)
	# Der Ring: zwei offene Bögen aus Scherben
	for side: float in [-1.0, 1.0]:
		for j in 6:
			var a := 0.45 + j * 0.42
			var at := Vector3(side * sin(a) * 2.7, 1.9 + cos(a) * 2.7, 0.95)
			m.box(at, Vector3(0.5, 1.18, 0.16), mirror, Vector3(0, 0, -side * a - PI * 0.5), Vector2(0.7, 0.9), 0.06)
			m.box(at + Vector3(0, 0, -0.1), Vector3(0.06, 0.9, 0.06), edge, Vector3(0, 0, -side * a - PI * 0.5), Vector2.ONE, 0.01)
	m.part("Head", Vector3(0, 2.2, -0.1), "Torso")
	m.ball(Vector3(0, 0.32, 0), Vector3(0.36, 0.5, 0.42), mirror, Vector3.ZERO, -1, 1, 14, 8)
	m.prism(Transform3D(Basis(), Vector3(0, 0.3, -0.38)), PackedVector2Array([Vector2(-0.24, 0.3), Vector2(0.24, 0.3), Vector2(0.2, -0.1), Vector2(0, -0.42), Vector2(-0.2, -0.1)]), 0.14, k.trim, 0.05)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.11, 0.38, -0.47), Vector3(0.14, 0.045, 0.05), k.glow, Vector3(0, 0, side * 0.35), Vector2.ONE, 0.01)
		m.spike(Vector3(side * 0.22, 0.6, 0.0), Vector3(side * 0.62, 1.25, 0.25), 0.13, Vector3.UP, mirror)
	# Kühlflächen: eine auf der Brust, eine auf dem Rücken, dahinter glühende Lamellen
	for n in 2:
		var way := -1.0 if n == 0 else 1.0
		m.part("Cooler%d" % n, Vector3(0, 1.45, way * 0.74), "Torso")
		m.box(Vector3.ZERO, Vector3(1.25, 1.05, 0.2), k.glow, Vector3.ZERO, Vector2.ONE, 0.04)
		for j in 5:
			m.box(Vector3(0, -0.42 + j * 0.21, way * 0.1), Vector3(1.35, 0.06, 0.14), k.frame, Vector3.ZERO, Vector2.ONE, 0.01)
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		m.part("Flap%d" % n, Vector3(side * 0.82, 1.45, -1.0), "Torso")
		m.prism(Transform3D(Basis(Vector3.UP, side * 0.16), Vector3(side * -0.4, 0, -0.06)), PackedVector2Array([Vector2(-0.42, 0.62), Vector2(0.42, 0.62), Vector2(0.42, -0.62), Vector2(-0.42, -0.62)]), 0.14, mirror, 0.05)
	for n in 2:
		k.limb("Leg%d" % n, 1.75, 1.85, 0.56, &"pad", 0.95)
		k.limb("Arm%d" % n, 1.55, 1.5, 0.46, &"hand", 0.95)
		m.part("Blade%d" % n, Vector3(0, -0.2, 0.0), "Arm%dLower" % n)
		m.spike(Vector3(0, -0.3, 0.26), Vector3(0, -3.0, 0.75), 0.34, Vector3.BACK, mirror)
		m.spike(Vector3(0, -0.2, 0.2), Vector3(0, 1.0, 0.9), 0.24, Vector3.BACK, mirror)
	for n in 2:
		for joint: String in ["Arm%dLower", "Leg%dLower"]:
			m.part((joint % n).replace("Lower", "Joint"), Vector3.ZERO, joint % n)
			m.ball(Vector3.ZERO, Vector3.ONE * 0.36, k.glow, Vector3.ZERO, -1, 1, 12, 7)
	m.save(_folder + "melt_mirror.scn")


## 28 Bebenläufer: hohe Beine, runder Rumpf mit großem Auge und Stampfkolben am Bauch.
func _quake_walker() -> void:
	var m := ModelBuilder.new("QuakeWalker")
	var k := MachineKit.new(m, Color(0.58, 0.50, 0.44), DARK, Color(0.45, 0.24, 0.14), AMBER)
	m.part("Body")
	m.ball(Vector3.ZERO, Vector3(1.7, 1.45, 1.75), k.frame, Vector3.ZERO, -1, 1, 22, 12)
	for j in 6:
		var a := TAU * (j + 0.5) / 6.0
		m.box(Vector3(sin(a) * 1.5, 0.45, cos(a) * 1.5), Vector3(1.4, 1.3, 0.5), k.shell, Vector3(-0.42, a, 0), Vector2(0.72, 0.8), 0.14)
		m.box(Vector3(sin(a) * 1.45, -0.6, cos(a) * 1.45), Vector3(1.25, 0.8, 0.44), k.shell, Vector3(0.5, a, 0), Vector2(1.15, 0.8), 0.12)
	m.lathe(Transform3D(Basis(), Vector3(0, 1.0, 0)), [Vector2(1.2, 0), Vector2(1.2, 0.3), Vector2(0.8, 0.62), Vector2(0, 0.7)], k.shell, 20)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.5, 1.5, 0.5), Vector3(side * 0.72, 3.3, 0.9), 0.06, k.frame, 0.03, 6)
		m.ball(Vector3(side * 0.72, 3.3, 0.9), Vector3.ONE * 0.1, k.glow, Vector3.ZERO, -1, 1, 8, 5)
	for j in 4:
		m.box(Vector3(-0.45 + j * 0.3, 1.45, -0.62), Vector3(0.16, 0.1, 0.4), k.glow, Vector3(0.4, 0, 0), Vector2.ONE, 0.02)
	m.part("Eye", Vector3(0, 0.05, -1.55), "Body")
	m.lathe(ModelBuilder.facing(Vector3(0, 0, 0.25), Vector3.FORWARD), [Vector2(0.98, 0), Vector2(1.05, 0.3), Vector2(0.94, 0.55), Vector2(0.72, 0.42), Vector2(0, 0.3)], k.frame, 24)
	m.ball(Vector3(0, 0, -0.1), Vector3(0.6, 0.6, 0.26), k.glow, Vector3.ZERO, -1, 1, 18, 9)
	m.torus(ModelBuilder.facing(Vector3(0, 0, -0.22), Vector3.FORWARD), 0.8, 0.07, k.trim, 24, 6)
	for n in 2:
		var way := -1.0 if n == 0 else 1.0
		m.part("Lid%d" % n, Vector3(0, 0, -0.1), "Eye")
		m.ball(Vector3.ZERO, Vector3(0.82, 0.82, 0.5), k.shell, Vector3(0 if n == 0 else PI, 0, 0), 0.04, 1.0, 18, 6)
	m.marker("Muzzle", Vector3(0, 0, -0.6))
	m.part("Piston", Vector3(0, -1.2, 0), "Body")
	m.tube(Vector3(0, 0.4, 0), Vector3(0, -1.0, 0), 0.42, k.trim, 0.42, 16)
	m.lathe(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.9, 0)), [Vector2(0.5, 0), Vector2(1.0, 0.2), Vector2(1.05, 0.6), Vector2(0.8, 0.75), Vector2(0, 0.75)], k.frame, 20)
	m.torus(Transform3D(Basis(), Vector3(0, -1.3, 0)), 1.04, 0.08, k.glow, 22, 6)
	for j in 4:
		k.limb("Leg%d" % j, 3.2, 4.1, 0.78, &"claw", 1.05)
	m.save(_folder + "quake_walker.scn")


## 29 Hitzefresser: Ofen auf Schwebesockel mit zwei Pressarmen. Die Kühlrippen an
## Schultern und Rücken fahren aus, je heißer er wird.
func _heat_eater() -> void:
	var m := ModelBuilder.new("HeatEater")
	var k := MachineKit.new(m, WHITE, DARK, Color(0.55, 0.36, 0.20), EMBER)
	m.part("Base")
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0.35), Vector2(1.7, 0.35), Vector2(2.5, 0.7), Vector2(2.7, 1.1), Vector2(2.5, 1.35), Vector2(1.7, 1.45)], k.frame, 28)
	for j in 10:
		var a := TAU * j / 10.0
		m.box(Vector3(sin(a), 0, cos(a)) * 2.3 + Vector3(0, 0.95, 0), Vector3(0.7, 0.9, 1.0), k.shell, Vector3(0.2, a, 0), Vector2(0.8, 0.8), 0.1)
	m.torus(Transform3D(Basis(), Vector3(0, 0.42, 0)), 1.7, 0.16, k.glow, 30, 6)
	m.part("Oven", Vector3(0, 1.45, 0))
	m.tube(Vector3(0, 0, 0), Vector3(0, 1.3, 0), 1.35, k.glow, 1.35, 24)
	for j in 12:
		var a := TAU * j / 12.0
		m.box(Vector3(sin(a), 0, cos(a)) * 1.42 + Vector3(0, 0.65, 0), Vector3(0.16, 1.4, 0.24), k.frame, Vector3(0, a, 0), Vector2.ONE, 0.03)
	m.torus(Transform3D(Basis(), Vector3(0, 0.65, 0)), 1.5, 0.09, k.trim, 28, 6)
	m.part("Body", Vector3(0, 2.75, 0))
	m.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.8, 0), Vector2(1.9, 0.35), Vector2(1.3, 0.75), Vector2(1.0, 0.8)], k.frame, 24)
	m.box(Vector3(0, 1.9, 0.1), Vector3(2.5, 2.4, 2.0), k.shell, Vector3.ZERO, Vector2(1.25, 1.05), 0.2)
	m.box(Vector3(0, 3.15, 0.1), Vector3(2.7, 0.6, 1.9), k.shell, Vector3.ZERO, Vector2(0.7, 0.7), 0.16)
	for x: float in [-0.4, 0.0, 0.4]:
		m.box(Vector3(x, 1.95, -0.98), Vector3(0.22, 1.5, 0.14), k.glow, Vector3.ZERO, Vector2.ONE, 0.03)
	for y: float in [1.1, 2.8]:
		m.box(Vector3(0, y, -1.0), Vector3(1.7, 0.24, 0.26), k.frame, Vector3.ZERO, Vector2.ONE, 0.05)
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * 2.05, 2.4, 0), Vector3(1.0, 0.95, 1.05), k.shell, Vector3(0, 0, side * -0.4), -0.5, 1, 16, 7)
		m.hose(PackedVector3Array([Vector3(side * 0.9, 0.6, 0.9), Vector3(side * 1.7, 0.9, 1.4), Vector3(side * 1.3, 2.3, 1.1)]), 0.14, k.trim, 12, 7)
		m.tube(Vector3(side * 0.7, 3.2, 0.7), Vector3(side * 0.85, 4.3, 1.0), 0.2, k.frame, 0.24, 12)
	m.marker("Mouth", Vector3(0, 1.95, -1.4))
	m.marker("Stack0", Vector3(-0.85, 4.4, 1.0))
	m.marker("Stack1", Vector3(0.85, 4.4, 1.0))
	# Kühlrippen: links, rechts, hinten
	for n in 3:
		var a: float = [-PI * 0.5, PI * 0.5, PI][n]
		var out := Vector3(sin(a), 0, -cos(a))
		var foot := out * (1.5 if n < 2 else 1.1) + Vector3(0, 3.5 if n < 2 else 2.2, 0.0)
		m.part("Fin%d" % n, foot, "Body", Vector3(0, -a, 0))
		m.box(Vector3(0, 0, 0), Vector3(0.95, 0.9, 0.5), k.glow, Vector3.ZERO, Vector2.ONE, 0.06)
		for j in 4:
			m.box(Vector3(-0.42 + j * 0.28, 0, -0.06), Vector3(0.07, 1.1, 0.72), k.frame, Vector3.ZERO, Vector2.ONE, 0.01)
	for side in 2:
		k.limb("Arm%d" % side, 2.5, 2.7, 0.95, &"none", 1.15)
		m.tube(Vector3(-0.7, 0, 0), Vector3(0.7, 0, 0), 0.6, k.frame, 0.6, 16)
		for way: float in [-1.0, 1.0]:
			m.box(Vector3(way * 0.62, -0.9, 0), Vector3(0.55, 1.5, 1.3), k.shell, Vector3(0, 0, way * 0.18), Vector2(0.9, 0.85), 0.12)
			m.box(Vector3(way * 0.4, -1.75, 0), Vector3(0.6, 0.6, 1.1), k.trim, Vector3(0, 0, way * -0.35), Vector2(0.8, 0.9), 0.1)
			m.box(Vector3(way * 0.33, -0.95, 0), Vector3(0.08, 1.0, 0.8), k.glow, Vector3(0, 0, way * 0.18), Vector2.ONE, 0.02)
	m.save(_folder + "heat_eater.scn")


## 30 Tiefenklammer: gedrungener Rumpf auf vier Stützbeinen, darüber zwei riesige Klammern.
## Unter den Hauben an den Schultern sitzen die Antriebe.
func _depth_clamp() -> void:
	var m := ModelBuilder.new("DepthClamp")
	var k := MachineKit.new(m, Color(0.46, 0.45, 0.44), DARK, CRIMSON, AMBER)
	m.part("Body")
	m.box(Vector3(0, 0, 0.2), Vector3(3.6, 1.8, 3.4), k.frame, Vector3.ZERO, Vector2(0.9, 0.9), 0.2)
	m.box(Vector3(0, 1.6, 0.1), Vector3(2.8, 2.4, 2.4), k.shell, Vector3.ZERO, Vector2(1.2, 1.05), 0.22)
	m.box(Vector3(0, 3.0, 0.2), Vector3(3.0, 0.7, 2.2), k.trim, Vector3.ZERO, Vector2(0.75, 0.75), 0.16)
	m.prism(Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(0, 1.5, -1.3)), PackedVector2Array([Vector2(-1.1, 1.2), Vector2(1.1, 1.2), Vector2(0.8, -0.4), Vector2(0, -1.5), Vector2(-0.8, -0.4)]), 0.4, k.trim, 0.12)
	m.box(Vector3(0, 1.55, -1.58), Vector3(0.3, 1.3, 0.14), k.glow, Vector3(0.1, 0, 0), Vector2.ONE, 0.04)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.62, 2.35, -1.5), Vector3(0.62, 0.16, 0.14), k.glow, Vector3(0.1, 0, side * 0.3), Vector2.ONE, 0.03)
		m.box(Vector3(side * 1.75, 0.2, -0.8), Vector3(0.9, 1.3, 1.6), k.shell, Vector3(0, side * 0.2, side * 0.2), Vector2(0.8, 0.8), 0.14)
		m.box(Vector3(side * 1.9, 2.5, 0.3), Vector3(1.5, 1.3, 1.7), k.frame, Vector3(0, 0, side * -0.25), Vector2(0.9, 0.9), 0.16)
		m.tube(Vector3(side * 0.8, 2.6, 1.3), Vector3(side * 1.0, 4.1, 1.8), 0.26, k.frame, 0.3, 12)
		m.hose(PackedVector3Array([Vector3(side * 1.2, 0.8, 1.6), Vector3(side * 2.3, 1.4, 1.9), Vector3(side * 2.2, 2.6, 1.0)]), 0.16, k.trim, 14, 7)
	m.marker("Core", Vector3(0, 1.5, -1.8))
	for n in 2:
		var side := -1.0 if n == 0 else 1.0
		m.part("Drive%d" % n, Vector3(side * 2.0, 2.55, -0.72), "Body")
		m.tube(Vector3(0, 0, 0.3), Vector3(0, 0, -0.42), 0.72, k.glow, 0.66, 20)
		for ring in 3:
			m.torus(ModelBuilder.facing(Vector3(0, 0, -0.36 + ring * 0.26), Vector3.FORWARD), 0.72, 0.08, k.frame, 20, 6)
		m.part("Cover%d" % n, Vector3(side * 2.0, 3.45, -0.75), "Body")
		m.box(Vector3(0, -0.9, -0.42), Vector3(1.75, 1.85, 0.26), k.shell, Vector3.ZERO, Vector2(0.9, 0.9), 0.1)
		m.box(Vector3(0, -0.9, -0.58), Vector3(0.3, 1.5, 0.1), k.trim, Vector3.ZERO, Vector2.ONE, 0.03)
	for n in 2:
		k.limb("Arm%d" % n, 3.6, 3.8, 1.15, &"none", 1.05)
		m.tube(Vector3(-0.9, 0, 0), Vector3(0.9, 0, 0), 0.85, k.frame, 0.85, 18)
		# Jede Klammer besteht aus zwei gebogenen Backen
		for jaw in 2:
			var way := -1.0 if jaw == 0 else 1.0
			m.part("Jaw%d%d" % [n, jaw], Vector3(way * 0.5, -0.35, 0), "Arm%dFoot" % n)
			m.box(Vector3(way * 0.75, -0.75, 0), Vector3(1.0, 2.0, 1.5), k.shell, Vector3(0, 0, way * 0.7), Vector2(0.95, 0.95), 0.16)
			m.box(Vector3(way * 1.35, -2.2, 0), Vector3(0.95, 1.9, 1.4), k.shell, Vector3(0, 0, way * 0.05), Vector2(0.95, 0.9), 0.15)
			m.box(Vector3(way * 1.62, -2.0, 0), Vector3(0.3, 1.5, 0.9), k.trim, Vector3(0, 0, way * 0.05), Vector2(0.9, 0.9), 0.06)
			m.box(Vector3(way * 1.0, -3.5, 0), Vector3(0.8, 1.5, 1.2), k.shell, Vector3(0, 0, way * -0.6), Vector2(0.95, 0.9), 0.13)
			m.spike(Vector3(way * 0.75, -3.9, 0), Vector3(way * 0.05, -4.7, 0), 0.5, Vector3(way, 0, 0), k.frame)
			for j in 3:
				m.spike(Vector3(way * 0.92, -1.6 - j * 0.6, 0), Vector3(way * 0.35, -1.75 - j * 0.6, 0), 0.2, Vector3.DOWN, k.frame)
	for j in 4:
		k.limb("Leg%d" % j, 2.6, 3.2, 1.05, &"pad", 1.1)
		m.box(Vector3(0, 0.1, 0), Vector3(0.7, 0.5, 0.7), k.trim, Vector3.ZERO, Vector2(0.8, 0.8), 0.08)
	m.save(_folder + "depth_clamp.scn")

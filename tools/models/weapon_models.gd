class_name WeaponModels
extends RefCounted
## Tavens fünf Waffen. Ursprung ist der Griff, der Lauf zeigt nach -Z.
## Marken: Muzzle (Mündung) und Support (linke Hand).

const Finish := MeshSculptor.Finish
const FOLDER := "res://src/combat/weapons/models/"

var dark := Finish.new(Color(0.16, 0.165, 0.18), 0.45, 0.42)
var body := Finish.new(Color(0.36, 0.37, 0.4), 0.45, 0.4)
var light := Finish.new(Color(0.62, 0.64, 0.67), 0.35, 0.4)
var bronze := Finish.new(Color(0.72, 0.5, 0.28), 0.55, 0.36)
var rubber := Finish.new(Color(0.09, 0.09, 0.1), 0.0, 0.85)


func bake() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_pulse_rifle()
	_scattergun()
	_lance()
	_plasma()
	_arc()


static func glow(color: Color) -> Finish:
	return Finish.new(color, 0.0, 0.3, 1.0)


func _grip(m: ModelBuilder) -> void:
	m.box(Vector3(0, -0.035, 0.012), Vector3(0.034, 0.12, 0.05), rubber, Vector3(0.28, 0, 0), Vector2.ONE, 0.01)
	m.box(Vector3(0, 0.0, -0.06), Vector3(0.012, 0.05, 0.012), dark, Vector3(-0.2, 0, 0), Vector2.ONE, 0.003)
	m.box(Vector3(0, -0.028, -0.055), Vector3(0.014, 0.008, 0.085), dark, Vector3.ZERO, Vector2.ONE, 0.003)


func _pulse_rifle() -> void:
	var teal := glow(Color(0.1, 0.92, 0.88))
	var m := ModelBuilder.new("PulseRifle")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, -0.05), Vector3(0.056, 0.09, 0.36), body, Vector3.ZERO, Vector2(0.8, 1), 0.012)
	m.box(Vector3(0, 0.065, 0.2), Vector3(0.042, 0.075, 0.18), dark, Vector3(-0.06, 0, 0), Vector2(0.9, 0.95), 0.012)
	m.box(Vector3(0, 0.05, 0.3), Vector3(0.046, 0.12, 0.035), rubber, Vector3.ZERO, Vector2.ONE, 0.01)
	m.box(Vector3(0, 0.055, -0.33), Vector3(0.05, 0.062, 0.24), dark, Vector3.ZERO, Vector2(0.75, 1), 0.012)
	m.tube(Vector3(0, 0.06, -0.44), Vector3(0, 0.06, -0.56), 0.016, light, 0.019, 10)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.028, 0.068, -0.32), Vector3(0.006, 0.014, 0.17), teal, Vector3.ZERO, Vector2.ONE, 0.002)
		m.box(Vector3(side * 0.03, 0.055, 0.02), Vector3(0.008, 0.05, 0.12), bronze, Vector3.ZERO, Vector2(1, 0.8), 0.004)
	m.box(Vector3(0, 0.125, -0.03), Vector3(0.024, 0.03, 0.14), dark, Vector3.ZERO, Vector2(0.8, 0.8), 0.006)
	m.box(Vector3(0, 0.132, -0.103), Vector3(0.016, 0.016, 0.006), teal, Vector3.ZERO, Vector2.ONE, 0.002)
	m.marker("Muzzle", Vector3(0, 0.06, -0.58))
	m.marker("Support", Vector3(0, 0.02, -0.32))
	m.part("Magazine", Vector3(0, 0.02, -0.14), "Body")
	m.box(Vector3(0, -0.055, 0), Vector3(0.034, 0.12, 0.062), dark, Vector3(-0.14, 0, 0), Vector2.ONE, 0.008)
	m.box(Vector3(0, -0.05, -0.034), Vector3(0.014, 0.07, 0.008), teal, Vector3(-0.14, 0, 0), Vector2.ONE, 0.002)
	m.save(FOLDER + "pulse_rifle.scn")


func _scattergun() -> void:
	var amber := glow(Color(1.0, 0.5, 0.08))
	var m := ModelBuilder.new("Scattergun")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, -0.03), Vector3(0.07, 0.1, 0.3), dark, Vector3.ZERO, Vector2(0.8, 1), 0.014)
	m.box(Vector3(0, 0.052, 0.19), Vector3(0.048, 0.085, 0.17), bronze, Vector3(-0.08, 0, 0), Vector2(0.9, 0.9), 0.014)
	for side: float in [-1.0, 1.0]:
		m.tube(Vector3(side * 0.024, 0.078, -0.17), Vector3(side * 0.024, 0.078, -0.5), 0.022, body, 0.024, 10)
		m.tube(Vector3(side * 0.024, 0.078, -0.485), Vector3(side * 0.024, 0.078, -0.505), 0.017, amber, 0.017, 10)
		m.box(Vector3(side * 0.037, 0.06, -0.04), Vector3(0.008, 0.03, 0.17), amber, Vector3.ZERO, Vector2.ONE, 0.003)
	m.box(Vector3(0, 0.078, -0.44), Vector3(0.108, 0.058, 0.05), light, Vector3.ZERO, Vector2(0.9, 1), 0.01)
	m.box(Vector3(0, 0.122, -0.12), Vector3(0.02, 0.016, 0.26), dark, Vector3.ZERO, Vector2.ONE, 0.005)
	m.marker("Muzzle", Vector3(0, 0.078, -0.52))
	m.marker("Support", Vector3(0, 0.01, -0.31))
	m.part("Magazine", Vector3(0, 0.03, -0.3), "Body")
	m.box(Vector3(0, 0, 0), Vector3(0.062, 0.052, 0.16), bronze, Vector3.ZERO, Vector2(0.85, 1), 0.012)
	m.save(FOLDER + "scattergun.scn")


func _lance() -> void:
	var blue := glow(Color(0.35, 0.65, 1.0))
	var m := ModelBuilder.new("Lance")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, 0.02), Vector3(0.058, 0.1, 0.38), light, Vector3.ZERO, Vector2(0.75, 1), 0.014)
	m.box(Vector3(0, 0.045, 0.26), Vector3(0.044, 0.11, 0.12), dark, Vector3(-0.1, 0, 0), Vector2(0.9, 0.9), 0.014)
	for y: float in [0.035, 0.088]:
		m.box(Vector3(0, y, -0.46), Vector3(0.036, 0.02, 0.62), dark, Vector3.ZERO, Vector2(0.8, 1), 0.006)
	m.box(Vector3(0, 0.0615, -0.42), Vector3(0.012, 0.03, 0.54), blue, Vector3.ZERO, Vector2.ONE, 0.002)
	for k in 5:
		m.box(Vector3(0, 0.0615, -0.22 - k * 0.125), Vector3(0.056, 0.092, 0.02), body, Vector3.ZERO, Vector2(0.9, 1), 0.006)
	m.tube(Vector3(0, 0.145, 0.06), Vector3(0, 0.145, -0.12), 0.019, dark, 0.024, 12)
	m.tube(Vector3(0, 0.145, -0.115), Vector3(0, 0.145, -0.125), 0.018, blue, 0.018, 12)
	m.box(Vector3(0, 0.12, -0.03), Vector3(0.014, 0.03, 0.05), dark, Vector3.ZERO, Vector2.ONE, 0.003)
	m.marker("Muzzle", Vector3(0, 0.0615, -0.8))
	m.marker("Support", Vector3(0, 0.01, -0.3))
	m.part("Magazine", Vector3(0, 0.03, 0.08), "Body")
	m.box(Vector3(0, -0.05, 0), Vector3(0.036, 0.09, 0.075), body, Vector3(0.1, 0, 0), Vector2.ONE, 0.008)
	m.box(Vector3(0, -0.05, -0.04), Vector3(0.018, 0.05, 0.006), blue, Vector3(0.1, 0, 0), Vector2.ONE, 0.002)
	m.save(FOLDER + "lance.scn")


func _plasma() -> void:
	var hot := glow(Color(1.0, 0.3, 0.1))
	var m := ModelBuilder.new("PlasmaThrower")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.065, 0.02), Vector3(0.09, 0.11, 0.32), dark, Vector3.ZERO, Vector2(0.8, 1), 0.018)
	m.box(Vector3(0, 0.06, 0.22), Vector3(0.05, 0.09, 0.12), body, Vector3.ZERO, Vector2(0.9, 0.9), 0.014)
	m.lathe(ModelBuilder.facing(Vector3(0, 0.07, -0.12), Vector3.FORWARD), [Vector2(0.05, 0), Vector2(0.07, 0.03),
			Vector2(0.07, 0.12), Vector2(0.052, 0.16), Vector2(0.052, 0.3), Vector2(0.066, 0.33), Vector2(0.066, 0.4), Vector2(0.046, 0.41), Vector2(0.03, 0.34), Vector2(0, 0.33)], body, 14)
	for k in 3:
		m.torus(ModelBuilder.facing(Vector3(0, 0.07, -0.3 - k * 0.045), Vector3.FORWARD), 0.053, 0.007, hot, 14, 5)
	m.ball(Vector3(0, 0.07, -0.47), Vector3(0.032, 0.032, 0.02), hot, Vector3.ZERO, -1, 1, 10, 6)
	m.marker("Muzzle", Vector3(0, 0.07, -0.55))
	m.marker("Support", Vector3(0, 0.0, -0.22))
	m.part("Magazine", Vector3(0, 0.13, 0.04), "Body")
	m.tube(Vector3(0, 0.03, 0.09), Vector3(0, 0.03, -0.09), 0.036, bronze, 0.036, 12)
	m.tube(Vector3(0, 0.03, 0.055), Vector3(0, 0.03, -0.055), 0.0385, hot, 0.0385, 12)
	m.save(FOLDER + "plasma_thrower.scn")


func _arc() -> void:
	var violet := glow(Color(0.6, 0.45, 1.0))
	var m := ModelBuilder.new("ArcCaster")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, 0.03), Vector3(0.07, 0.1, 0.3), light, Vector3.ZERO, Vector2(0.75, 1), 0.016)
	m.box(Vector3(0, 0.055, 0.22), Vector3(0.05, 0.08, 0.1), dark, Vector3.ZERO, Vector2(0.9, 0.9), 0.014)
	m.tube(Vector3(0, 0.06, -0.1), Vector3(0, 0.06, -0.34), 0.03, dark, 0.018, 12)
	for k in 4:
		m.torus(ModelBuilder.facing(Vector3(0, 0.06, -0.15 - k * 0.05), Vector3.FORWARD), 0.05 - k * 0.006, 0.009, violet if k % 2 else bronze, 16, 6)
	for k in 3:
		var a := TAU * k / 3.0 + PI / 2.0
		var out := Vector3(cos(a), sin(a), 0)
		m.spike(Vector3(0, 0.06, -0.31) + out * 0.036, Vector3(0, 0.06, -0.52) + out * 0.022, 0.011, out, light)
	m.ball(Vector3(0, 0.06, -0.4), Vector3.ONE * 0.022, violet, Vector3.ZERO, -1, 1, 10, 6)
	m.marker("Muzzle", Vector3(0, 0.06, -0.5))
	m.marker("Support", Vector3(0, 0.0, -0.2))
	m.part("Magazine", Vector3(0, 0.0, 0.1), "Body")
	m.box(Vector3(0, -0.02, 0), Vector3(0.05, 0.07, 0.08), dark, Vector3.ZERO, Vector2(1, 0.8), 0.01)
	m.box(Vector3(0, -0.02, -0.042), Vector3(0.03, 0.045, 0.006), violet, Vector3.ZERO, Vector2.ONE, 0.002)
	m.save(FOLDER + "arc_caster.scn")

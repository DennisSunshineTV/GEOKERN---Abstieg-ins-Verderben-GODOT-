class_name WeaponModels
extends RefCounted
## Tavens sechs Waffen. Ursprung ist der Griff, der Lauf zeigt nach -Z.
## Marken: Muzzle (Mündung) und Support (linke Hand). Ein Teil "Pump" gleitet nach jedem
## Schuss mit der linken Hand zurück und wieder vor.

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
	_shotgun()
	_scattergun()
	_lance()
	_plasma()
	_arc()


static func glow(color: Color) -> Finish:
	return Finish.new(color, 0.0, 0.3, 1.0)


## Farbiger Lack auf dem Gehäuse, an den Kanten abgewetzt.
static func paint(color: Color) -> Finish:
	return Finish.new(color, 0.32, 0.38)


func _grip(m: ModelBuilder) -> void:
	m.box(Vector3(0, -0.035, 0.012), Vector3(0.034, 0.12, 0.05), rubber, Vector3(0.28, 0, 0), Vector2.ONE, 0.01)
	m.box(Vector3(0, 0.0, -0.06), Vector3(0.012, 0.05, 0.012), dark, Vector3(-0.2, 0, 0), Vector2.ONE, 0.003)
	m.box(Vector3(0, -0.028, -0.055), Vector3(0.014, 0.008, 0.085), dark, Vector3.ZERO, Vector2.ONE, 0.003)
	m.box(Vector3(0, -0.003, -0.095), Vector3(0.014, 0.056, 0.008), dark, Vector3(0.12, 0, 0), Vector2.ONE, 0.003)
	var lean := Basis.from_euler(Vector3(0.28, 0, 0))
	for k in 5:
		m.box(Vector3(0, -0.035, 0.012) + lean * Vector3(0, -0.036 + k * 0.014, 0), Vector3(0.0352, 0.006, 0.0512), rubber, Vector3(0.28, 0, 0), Vector2.ONE, 0.0005)


## Montageschiene mit Zähnen, [param y] ist die Oberkante des Gehäuses darunter.
func _rail(m: ModelBuilder, y: float, back: float, front: float) -> void:
	m.box(Vector3(0, y + 0.003, (back + front) * 0.5), Vector3(0.02, 0.01, back - front), dark, Vector3.ZERO, Vector2.ONE, 0.002)
	var count := int((back - front) / 0.022)
	for k in count:
		m.box(Vector3(0, y + 0.0105, back - 0.011 - k * 0.022), Vector3(0.025, 0.007, 0.012), dark, Vector3.ZERO, Vector2(0.8, 1), 0.0015)


## Schrauben, die links und rechts aus dem Gehäuse schauen. Punkte als (y, z).
func _bolts(m: ModelBuilder, width: float, points: Array[Vector2], radius := 0.0055) -> void:
	for point in points:
		m.tube(Vector3(-width * 0.5, point.x, point.y), Vector3(width * 0.5, point.x, point.y), radius, light, radius, 8)


## Dunkle Schlitze quer durch das Gehäuse, vom ersten Punkt aus nach vorn.
func _vents(m: ModelBuilder, start: Vector3, size: Vector3, count: int, step: float, lean := 0.0) -> void:
	for k in count:
		m.box(start + Vector3(0, 0, -k * step), size, rubber, Vector3(lean, 0, 0), Vector2.ONE, 0.001)


## Fuge rund um ein Gehäuse mit denselben Maßen.
func _seam(m: ModelBuilder, center: Vector3, size: Vector2, taper: float) -> void:
	m.box(center, Vector3(size.x + 0.0015, size.y + 0.0015, 0.003), rubber, Vector3.ZERO, Vector2(taper, 1), 0.001)


func _pulse_rifle() -> void:
	var green := glow(Color(0.15, 0.95, 0.25))
	var coat := paint(Color(0.07, 0.34, 0.12))
	var m := ModelBuilder.new("PulseRifle")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, -0.05), Vector3(0.056, 0.09, 0.36), coat, Vector3.ZERO, Vector2(0.8, 1), 0.012)
	m.box(Vector3(0, 0.065, 0.2), Vector3(0.042, 0.075, 0.18), dark, Vector3(-0.06, 0, 0), Vector2(0.9, 0.95), 0.012)
	m.box(Vector3(0, 0.05, 0.3), Vector3(0.046, 0.12, 0.035), rubber, Vector3.ZERO, Vector2.ONE, 0.01)
	m.box(Vector3(0, 0.055, -0.33), Vector3(0.05, 0.062, 0.24), dark, Vector3.ZERO, Vector2(0.75, 1), 0.012)
	m.tube(Vector3(0, 0.06, -0.44), Vector3(0, 0.06, -0.55), 0.0135, light, 0.0135, 12)
	m.tube(Vector3(0, 0.06, -0.515), Vector3(0, 0.06, -0.575), 0.021, dark, 0.0195, 12)
	_vents(m, Vector3(0, 0.06, -0.531), Vector3(0.043, 0.012, 0.007), 3, 0.014)
	_vents(m, Vector3(0, 0.0385, -0.25), Vector3(0.0495, 0.009, 0.026), 5, 0.038, 0.35)
	_seam(m, Vector3(0, 0.06, 0.085), Vector2(0.056, 0.09), 0.8)
	_seam(m, Vector3(0, 0.06, -0.075), Vector2(0.056, 0.09), 0.8)
	_bolts(m, 0.058, [Vector2(0.03, 0.105), Vector2(0.03, -0.095), Vector2(0.03, -0.205), Vector2(0.088, -0.205)])
	# Magazinschacht, Spannhebel, Wangenauflage und Kimme.
	m.box(Vector3(0, 0.012, -0.14), Vector3(0.048, 0.032, 0.084), coat, Vector3(-0.08, 0, 0), Vector2.ONE, 0.006)
	m.box(Vector3(-0.031, 0.088, -0.03), Vector3(0.018, 0.009, 0.024), light, Vector3.ZERO, Vector2.ONE, 0.003)
	m.box(Vector3(0, 0.104, 0.2), Vector3(0.034, 0.014, 0.125), rubber, Vector3(-0.06, 0, 0), Vector2(0.8, 1), 0.005)
	m.box(Vector3(0, 0.052, 0.2), Vector3(0.0425, 0.022, 0.1), rubber, Vector3(-0.06, 0, 0), Vector2.ONE, 0.003)
	_rail(m, 0.104, 0.11, -0.225)
	m.box(Vector3(0, 0.09, -0.42), Vector3(0.016, 0.014, 0.026), dark, Vector3.ZERO, Vector2(0.8, 0.8), 0.003)
	m.box(Vector3(0, 0.106, -0.42), Vector3(0.005, 0.024, 0.008), dark, Vector3.ZERO, Vector2.ONE, 0.001)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 0.028, 0.068, -0.32), Vector3(0.006, 0.014, 0.17), green, Vector3.ZERO, Vector2.ONE, 0.002)
		m.box(Vector3(side * 0.03, 0.055, 0.02), Vector3(0.008, 0.05, 0.12), dark, Vector3.ZERO, Vector2(1, 0.8), 0.004)
	for z: float in [0.012, -0.072]:
		m.box(Vector3(0, 0.122, z), Vector3(0.03, 0.018, 0.018), body, Vector3.ZERO, Vector2(0.85, 1), 0.003)
	m.tube(Vector3(0, 0.143, 0.045), Vector3(0, 0.143, -0.11), 0.0165, dark, 0.0165, 12)
	m.tube(Vector3(0, 0.143, -0.085), Vector3(0, 0.143, -0.12), 0.0205, dark, 0.0215, 12)
	m.tube(Vector3(0, 0.143, 0.056), Vector3(0, 0.143, 0.03), 0.0195, dark, 0.0185, 12)
	m.tube(Vector3(0, 0.143, -0.11), Vector3(0, 0.143, -0.1215), 0.0165, green, 0.0165, 12)
	m.tube(Vector3(0, 0.155, -0.03), Vector3(0, 0.168, -0.03), 0.009, light, 0.009, 10)
	m.marker("Muzzle", Vector3(0, 0.06, -0.58))
	m.marker("Support", Vector3(0, 0.02, -0.32))
	m.part("Magazine", Vector3(0, 0.02, -0.14), "Body")
	m.box(Vector3(0, -0.055, 0), Vector3(0.034, 0.12, 0.062), dark, Vector3(-0.14, 0, 0), Vector2.ONE, 0.008)
	m.box(Vector3(0, -0.05, -0.034), Vector3(0.014, 0.07, 0.008), green, Vector3(-0.14, 0, 0), Vector2.ONE, 0.002)
	m.save(FOLDER + "pulse_rifle.scn")


func _shotgun() -> void:
	var red := glow(Color(1.0, 0.12, 0.08))
	var coat := paint(Color(0.5, 0.035, 0.03))
	var shell := Finish.new(Color(0.075, 0.075, 0.08), 0.0, 0.45)
	var wood := Finish.new(Color(0.3, 0.155, 0.075), 0.0, 0.5)
	var m := ModelBuilder.new("Shotgun")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.066, -0.02), Vector3(0.05, 0.088, 0.24), coat, Vector3.ZERO, Vector2(0.8, 1), 0.012)
	m.box(Vector3(0.0245, 0.074, -0.05), Vector3(0.006, 0.028, 0.085), dark, Vector3.ZERO, Vector2.ONE, 0.002)
	m.box(Vector3(0, 0.045, 0.19), Vector3(0.042, 0.08, 0.2), wood, Vector3(-0.12, 0, 0), Vector2(0.9, 0.9), 0.014)
	m.box(Vector3(0, 0.03, 0.295), Vector3(0.046, 0.128, 0.032), dark, Vector3(-0.05, 0, 0), Vector2.ONE, 0.01)
	# Lauf mit Schiene und Korn, darunter das Röhrenmagazin.
	m.tube(Vector3(0, 0.092, -0.13), Vector3(0, 0.092, -0.62), 0.0165, dark, 0.0165, 12)
	m.tube(Vector3(0, 0.092, -0.585), Vector3(0, 0.092, -0.625), 0.021, light, 0.021, 12)
	m.box(Vector3(0, 0.115, -0.33), Vector3(0.011, 0.007, 0.5), dark, Vector3.ZERO, Vector2.ONE, 0.002)
	m.box(Vector3(0, 0.122, -0.595), Vector3(0.006, 0.012, 0.012), red, Vector3.ZERO, Vector2.ONE, 0.002)
	m.tube(Vector3(0, 0.05, -0.13), Vector3(0, 0.05, -0.53), 0.014, light, 0.014, 10)
	m.tube(Vector3(0, 0.05, -0.525), Vector3(0, 0.05, -0.55), 0.0175, bronze, 0.0175, 10)
	m.box(Vector3(0, 0.072, -0.495), Vector3(0.042, 0.07, 0.022), dark, Vector3.ZERO, Vector2(0.9, 1), 0.006)
	for k in 7:
		m.box(Vector3(0, 0.1095, -0.13 - k * 0.07), Vector3(0.008, 0.009, 0.012), dark, Vector3.ZERO, Vector2.ONE, 0.001)
	_seam(m, Vector3(0, 0.066, 0.07), Vector2(0.05, 0.088), 0.8)
	_seam(m, Vector3(0, 0.066, -0.118), Vector2(0.05, 0.088), 0.8)
	_bolts(m, 0.052, [Vector2(0.036, 0.085), Vector2(0.036, -0.1), Vector2(0.094, 0.085)])
	# Rillen im Kolben, Schaftkappe und Riemenöse.
	_vents(m, Vector3(0, 0.048, 0.16), Vector3(0.0425, 0.045, 0.004), 4, -0.022, -0.12)
	m.torus(Transform3D(Basis.from_euler(Vector3(0, 0, PI * 0.5)), Vector3(0, 0.002, 0.225)), 0.012, 0.0028, light, 10, 5)
	# Ersatzpatronen an der linken Seite.
	m.box(Vector3(-0.026, 0.066, -0.03), Vector3(0.008, 0.05, 0.16), rubber, Vector3.ZERO, Vector2.ONE, 0.002)
	for k in 5:
		var z := 0.028 - k * 0.029
		m.tube(Vector3(-0.037, 0.045, z), Vector3(-0.037, 0.097, z), 0.0095, shell, 0.0095, 8)
		m.tube(Vector3(-0.037, 0.036, z), Vector3(-0.037, 0.049, z), 0.0105, bronze, 0.0105, 8)
	m.marker("Muzzle", Vector3(0, 0.092, -0.64))
	# Näher als bei den anderen Waffen, damit die Hand den Vorderschaft wirklich erreicht.
	m.marker("Support", Vector3(0, 0.005, -0.26))
	m.part("Pump", Vector3(0, 0.05, -0.275), "Body")
	m.box(Vector3(0, 0, 0), Vector3(0.052, 0.048, 0.16), wood, Vector3.ZERO, Vector2(0.85, 1), 0.012)
	for k in 5:
		m.box(Vector3(0, -0.001, -0.06 + k * 0.03), Vector3(0.057, 0.05, 0.012), dark, Vector3.ZERO, Vector2(0.85, 1), 0.005)
	# Patrone, die beim Nachladen vom Gürtel in die Röhre wandert.
	m.part("Magazine", Vector3(0, 0.02, -0.1), "Body")
	m.tube(Vector3(0, 0, 0.03), Vector3(0, 0, -0.03), 0.0095, shell, 0.0095, 8)
	m.tube(Vector3(0, 0, 0.04), Vector3(0, 0, 0.026), 0.0105, bronze, 0.0105, 8)
	m.save(FOLDER + "shotgun.scn")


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
	for k in 4:
		m.box(Vector3(0, 0.06, 0.02 - k * 0.04), Vector3(0.0855, 0.036, 0.007), dark, Vector3.ZERO, Vector2.ONE, 0.002)
	_rail(m, 0.109, 0.1, -0.175)
	m.box(Vector3(0, 0.1, -0.44), Vector3(0.012, 0.03, 0.014), dark, Vector3.ZERO, Vector2(0.6, 0.6), 0.003)
	m.box(Vector3(0, 0.117, -0.44), Vector3(0.006, 0.01, 0.006), amber, Vector3.ZERO, Vector2.ONE, 0.001)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.215, -0.375]:
			m.tube(Vector3(side * 0.024, 0.078, z), Vector3(side * 0.024, 0.078, z - 0.014), 0.0265, dark, 0.0265, 12)
	# Scharnier, an dem die Läufe abkippen.
	m.tube(Vector3(-0.04, 0.025, -0.165), Vector3(0.04, 0.025, -0.165), 0.014, light, 0.014, 12)
	_seam(m, Vector3(0, 0.06, 0.09), Vector2(0.07, 0.1), 0.8)
	_bolts(m, 0.072, [Vector2(0.028, 0.075), Vector2(0.028, -0.11), Vector2(0.092, 0.075)])
	_vents(m, Vector3(0, 0.056, 0.15), Vector3(0.0495, 0.05, 0.004), 4, -0.022, -0.08)
	m.box(Vector3(0, 0.044, 0.275), Vector3(0.05, 0.098, 0.016), rubber, Vector3(-0.08, 0, 0), Vector2(0.95, 1), 0.005)
	m.marker("Muzzle", Vector3(0, 0.078, -0.52))
	m.marker("Support", Vector3(0, 0.01, -0.31))
	m.part("Magazine", Vector3(0, 0.03, -0.3), "Body")
	m.box(Vector3(0, 0, 0), Vector3(0.062, 0.052, 0.16), bronze, Vector3.ZERO, Vector2(0.85, 1), 0.012)
	for k in 5:
		m.box(Vector3(0, -0.001, -0.052 + k * 0.026), Vector3(0.0635, 0.053, 0.007), rubber, Vector3.ZERO, Vector2(0.85, 1), 0.003)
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
	for z: float in [0.03, -0.075]:
		m.box(Vector3(0, 0.124, z), Vector3(0.026, 0.024, 0.018), body, Vector3.ZERO, Vector2(0.9, 1), 0.003)
	m.tube(Vector3(0, 0.145, 0.085), Vector3(0, 0.145, 0.045), 0.024, dark, 0.021, 12)
	m.tube(Vector3(0, 0.16, -0.02), Vector3(0, 0.176, -0.02), 0.01, light, 0.01, 10)
	_rail(m, 0.109, 0.17, -0.155)
	_seam(m, Vector3(0, 0.06, 0.14), Vector2(0.058, 0.1), 0.75)
	_seam(m, Vector3(0, 0.06, -0.09), Vector2(0.058, 0.1), 0.75)
	_bolts(m, 0.06, [Vector2(0.03, 0.175), Vector2(0.03, -0.12), Vector2(0.088, 0.175), Vector2(0.088, -0.12)])
	_vents(m, Vector3(0, 0.07, 0.06), Vector3(0.0545, 0.03, 0.007), 5, 0.02, 0.3)
	m.box(Vector3(0, 0.106, 0.26), Vector3(0.034, 0.014, 0.09), rubber, Vector3(-0.1, 0, 0), Vector2(0.8, 1), 0.005)
	m.box(Vector3(0, 0.0615, -0.765), Vector3(0.05, 0.086, 0.024), light, Vector3.ZERO, Vector2(0.9, 1), 0.006)
	# Stromkabel zu den Schienen und angeklapptes Zweibein.
	for side: float in [-1.0, 1.0]:
		m.hose([Vector3(side * 0.03, 0.04, -0.06), Vector3(side * 0.042, 0.025, -0.14), Vector3(side * 0.036, 0.02, -0.24), Vector3(side * 0.02, 0.03, -0.32)], 0.0055, bronze, 10, 6)
		m.tube(Vector3(side * 0.014, 0.018, -0.7), Vector3(side * 0.022, 0.014, -0.45), 0.0055, body, 0.0045, 8)
		m.ball(Vector3(side * 0.022, 0.014, -0.445), Vector3.ONE * 0.008, rubber, Vector3.ZERO, -1, 1, 8, 5)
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
	_seam(m, Vector3(0, 0.065, 0.13), Vector2(0.09, 0.11), 0.8)
	_seam(m, Vector3(0, 0.065, -0.06), Vector2(0.09, 0.11), 0.8)
	_bolts(m, 0.092, [Vector2(0.03, 0.155), Vector2(0.03, -0.09), Vector2(0.1, 0.155)], 0.007)
	_vents(m, Vector3(0, 0.07, 0.1), Vector3(0.0865, 0.045, 0.008), 6, 0.024, 0.25)
	# Halterung und Schläuche des Tanks.
	for z: float in [0.105, -0.025]:
		m.box(Vector3(0, 0.126, z), Vector3(0.062, 0.022, 0.016), body, Vector3.ZERO, Vector2(1.1, 1), 0.004)
	for side: float in [-1.0, 1.0]:
		m.hose([Vector3(side * 0.018, 0.16, -0.045), Vector3(side * 0.024, 0.17, -0.085), Vector3(side * 0.03, 0.155, -0.125), Vector3(side * 0.03, 0.128, -0.165)], 0.0075, rubber, 10, 7)
		m.ball(Vector3(side * 0.03, 0.13, -0.163), Vector3(0.012, 0.012, 0.012), bronze, Vector3.ZERO, -1, 1, 8, 5)
	for k in 8:
		var turn := Basis(Vector3.FORWARD, TAU * k / 8.0)
		m.box(Vector3(0, 0.07, -0.195) + turn * Vector3(0, 0.071, 0), Vector3(0.012, 0.008, 0.07), dark, turn.get_euler(), Vector2.ONE, 0.002)
	m.box(Vector3(0, 0.055, 0.285), Vector3(0.052, 0.095, 0.018), rubber, Vector3.ZERO, Vector2(0.9, 1), 0.006)
	m.marker("Muzzle", Vector3(0, 0.07, -0.55))
	m.marker("Support", Vector3(0, 0.0, -0.22))
	m.part("Magazine", Vector3(0, 0.13, 0.04), "Body")
	m.tube(Vector3(0, 0.03, 0.09), Vector3(0, 0.03, -0.09), 0.036, bronze, 0.036, 12)
	m.tube(Vector3(0, 0.03, 0.055), Vector3(0, 0.03, -0.055), 0.0385, hot, 0.0385, 12)
	m.save(FOLDER + "plasma_thrower.scn")


func _arc() -> void:
	var teal := glow(Color(0.1, 0.92, 0.86))
	var coat := paint(Color(0.03, 0.4, 0.39))
	var m := ModelBuilder.new("ArcCaster")
	m.part("Body")
	_grip(m)
	m.box(Vector3(0, 0.06, 0.03), Vector3(0.07, 0.1, 0.3), coat, Vector3.ZERO, Vector2(0.75, 1), 0.016)
	m.box(Vector3(0, 0.055, 0.22), Vector3(0.05, 0.08, 0.1), dark, Vector3.ZERO, Vector2(0.9, 0.9), 0.014)
	m.tube(Vector3(0, 0.06, -0.1), Vector3(0, 0.06, -0.34), 0.03, dark, 0.018, 12)
	for k in 4:
		m.torus(ModelBuilder.facing(Vector3(0, 0.06, -0.15 - k * 0.05), Vector3.FORWARD), 0.05 - k * 0.006, 0.009, teal if k % 2 else bronze, 16, 6)
	for k in 3:
		var a := TAU * k / 3.0 + PI / 2.0
		var out := Vector3(cos(a), sin(a), 0)
		m.spike(Vector3(0, 0.06, -0.31) + out * 0.036, Vector3(0, 0.06, -0.52) + out * 0.022, 0.011, out, light)
	m.ball(Vector3(0, 0.06, -0.4), Vector3.ONE * 0.022, teal, Vector3.ZERO, -1, 1, 10, 6)
	_seam(m, Vector3(0, 0.06, 0.13), Vector2(0.07, 0.1), 0.75)
	_seam(m, Vector3(0, 0.06, -0.075), Vector2(0.07, 0.1), 0.75)
	_bolts(m, 0.072, [Vector2(0.026, 0.155), Vector2(0.026, -0.1), Vector2(0.092, 0.155), Vector2(0.092, -0.1)])
	_vents(m, Vector3(0, 0.066, 0.1), Vector3(0.0645, 0.034, 0.007), 6, 0.022, -0.3)
	_rail(m, 0.109, 0.16, -0.1)
	m.box(Vector3(0, 0.055, 0.275), Vector3(0.052, 0.086, 0.016), rubber, Vector3.ZERO, Vector2(0.9, 1), 0.005)
	for side: float in [-1.0, 1.0]:
		m.hose([Vector3(side * 0.03, 0.03, -0.09), Vector3(side * 0.05, 0.018, -0.16), Vector3(side * 0.044, 0.026, -0.24), Vector3(side * 0.018, 0.05, -0.31)], 0.005, bronze, 10, 6)
	m.marker("Muzzle", Vector3(0, 0.06, -0.5))
	m.marker("Support", Vector3(0, 0.0, -0.2))
	m.part("Magazine", Vector3(0, 0.0, 0.1), "Body")
	m.box(Vector3(0, -0.02, 0), Vector3(0.05, 0.07, 0.08), dark, Vector3.ZERO, Vector2(1, 0.8), 0.01)
	m.box(Vector3(0, -0.02, -0.042), Vector3(0.03, 0.045, 0.006), teal, Vector3.ZERO, Vector2.ONE, 0.002)
	m.save(FOLDER + "arc_caster.scn")

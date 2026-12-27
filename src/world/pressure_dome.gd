class_name PressureDome
extends Node3D
## Schutzfeld, unter dem der Druck der Tiefe nicht ankommt. Leuchtet blau, solange es hält.

const COLOR := Color(0.18, 0.55, 1.0)

static var _all: Array[PressureDome] = []

var radius := 3.5
var is_on := true

var _power := 0.0
var _strain := 0.0
var _life := INF
var _view := MeshInstance3D.new()
var _lamp := OmniLight3D.new()


static func create(at: Vector3, p_radius: float, starts_on := true) -> PressureDome:
	var dome := PressureDome.new()
	dome.position = at
	dome.radius = p_radius
	dome.is_on = starts_on
	return dome


## Vorübergehendes Feld, zum Beispiel im Bosskampf.
static func spawn(at: Vector3, p_radius: float, seconds: float) -> PressureDome:
	var dome := create(at, p_radius)
	dome._life = seconds
	Battle.current.add_child(dome)
	Sound.play(&"barrier_on", at, -4.0, 0.1)
	return dome


## Steht [param point] unter einem Feld, das gerade hält?
static func is_covered(point: Vector3) -> bool:
	for dome in _all:
		var gap := point - dome.global_position
		if dome.is_on and Vector2(gap.x, gap.z).length() < dome.radius - 0.15 and gap.y > -1.0 and gap.y < dome.radius:
			return true
	return false


func _enter_tree() -> void:
	_all.append(self)


func _exit_tree() -> void:
	_all.erase(self)


func _ready() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 40
	sphere.rings = 20
	_view.mesh = sphere
	_view.scale = Vector3(radius, radius * 0.92, radius)
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_view.layers = 2
	_view.visibility_range_end = 90.0
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/pressure_dome.gdshader")
	_view.material_override = material
	add_child(_view)
	_view.set_instance_shader_parameter(&"tint", COLOR)
	_view.set_instance_shader_parameter(&"size", radius)
	_lamp.light_color = Color(0.45, 0.72, 1.0)
	_lamp.omni_range = radius * 2.2
	_lamp.position.y = radius * 0.6
	_lamp.light_cull_mask = 2
	_lamp.distance_fade_enabled = true
	_lamp.distance_fade_begin = 26.0
	add_child(_lamp)
	_power = 1.0 if is_on and _life == INF else 0.0


## Meldet eine Druckwelle: Die Waben glühen kurz auf.
func press(strength := 1.0) -> void:
	_strain = maxf(_strain, strength)


func _process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		is_on = false
		if _power <= 0.0:
			queue_free()
			return
	_power = move_toward(_power, 1.0 if is_on else 0.0, delta * 2.4)
	_strain = move_toward(_strain, 0.0, delta * 1.4)
	_view.set_instance_shader_parameter(&"power", _power)
	_view.set_instance_shader_parameter(&"strain", _strain * _power)
	_lamp.light_energy = _power * (1.6 + _strain * 2.0)

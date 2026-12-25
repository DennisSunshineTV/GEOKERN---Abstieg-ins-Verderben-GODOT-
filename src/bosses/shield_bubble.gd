class_name ShieldBubble
extends MeshInstance3D
## Sichtbarer Schutzschild um einen Boss. Ob er Treffer abfängt, entscheidet der Boss.

var is_up := false

var _power := 0.0
var _hit := 0.0


func _init(size: Vector3, color: Color) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 40
	sphere.rings = 20
	mesh = sphere
	scale = size
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers = 2
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/shield_bubble.gdshader")
	material_override = material
	set_instance_shader_parameter(&"tint", color)
	visible = false


func set_up(up: bool) -> void:
	if up == is_up:
		return
	is_up = up
	Sound.play(&"barrier_on" if up else &"shield_break", global_position, 2.0)


func flash() -> void:
	_hit = 1.0


func _process(delta: float) -> void:
	_power = move_toward(_power, 1.0 if is_up else 0.0, delta * (2.0 if is_up else 5.0))
	_hit = move_toward(_hit, 0.0, delta * 5.0)
	visible = _power > 0.0
	if visible:
		set_instance_shader_parameter(&"power", _power)
		set_instance_shader_parameter(&"hit", _hit)

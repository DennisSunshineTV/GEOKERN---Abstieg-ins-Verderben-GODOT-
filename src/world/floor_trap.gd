class_name FloorTrap
extends Node3D
## Bodenfläche, die im Takt unter Strom steht oder glüht. Mehrere hintereinander mit
## versetztem [member phase] ergeben eine Welle, der man folgen kann.

const HEIGHT := 0.55
const WARN_TIME := 0.7

var color := Color(1.0, 0.72, 0.2)
var on_time := 1.5
var off_time := 2.1
var damage := 12.0
var phase := 0.0

var _size := Vector2(4, 4)
var _time := 0.0
var _view := MeshInstance3D.new()
var _next_arc := 0.0


## [param size] ist Breite und Länge, [param yaw] die Richtung des Wegs.
static func create(at: Vector3, size: Vector2, yaw: float, p_phase: float, p_color: Color) -> FloorTrap:
	var trap := FloorTrap.new()
	trap.position = at
	trap.rotation.y = yaw
	trap._size = size
	trap.phase = p_phase
	trap.color = p_color
	return trap


func _ready() -> void:
	var plane := PlaneMesh.new()
	plane.size = _size
	_view.mesh = plane
	_view.position.y = 0.035
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/shock_plate.gdshader")
	_view.material_override = material
	add_child(_view)
	_view.set_instance_shader_parameter(&"tint", color)
	_view.set_instance_shader_parameter(&"size", _size)


func _physics_process(delta: float) -> void:
	_time += delta
	if Battle.current == null:
		return
	var player := Battle.current.player
	var local := global_transform.affine_inverse() * player.global_position
	if local.length() > 45.0:
		return
	var cycle := on_time + off_time
	var t := fposmod(_time + phase, cycle)
	var is_on := t < on_time
	var is_warning := t > cycle - WARN_TIME
	_view.set_instance_shader_parameter(&"power", 1.0 if is_on else (0.5 if is_warning else 0.0))
	if not is_on:
		return
	if _time > _next_arc:
		_next_arc = _time + randf_range(0.12, 0.4)
		var from := global_transform * Vector3(randf_range(-0.5, 0.5) * _size.x, 0.05, randf_range(-0.5, 0.5) * _size.y)
		var to := from + Vector3(randf_range(-1.2, 1.2), randf_range(0.2, 0.9), randf_range(-1.2, 1.2))
		Battle.current.effects.lightning(from, to, color, 0.02, 0.1)
		if local.length() < 12.0 and randf() < 0.25:
			Sound.play(&"shot_arc", global_position, -14.0, 0.2)
	if absf(local.x) < _size.x * 0.5 and absf(local.z) < _size.y * 0.5 and local.y > -0.3 and local.y < HEIGHT:
		player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position, Vector3.UP))

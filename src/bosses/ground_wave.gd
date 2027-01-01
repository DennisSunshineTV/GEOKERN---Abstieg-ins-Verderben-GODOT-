class_name GroundWave
extends Node3D
## Druckwelle, die als Ring über den Boden läuft, nach außen oder auf die Mitte zu. Man
## überspringt sie.

const HEIGHT := 0.75

var _speed := 12.0
var _reach := 30.0
var _damage := 15.0
var _radius := 0.5
var _has_hit := false
var _is_inward := false
var _ring := MeshInstance3D.new()


static func spawn(at: Vector3, speed: float, reach: float, damage: float, color: Color) -> GroundWave:
	var wave := GroundWave.new()
	wave._speed = speed * Battle.current.difficulty.enemy_speed
	wave._reach = reach
	wave._damage = damage
	wave.position = at
	Battle.current.add_child(wave)
	wave._ring.set_instance_shader_parameter(&"shield_color", color)
	return wave


## Welle, die bei [param reach] beginnt und sich auf [param at] zusammenzieht.
static func spawn_inward(at: Vector3, speed: float, reach: float, damage: float, color: Color) -> GroundWave:
	var wave := spawn(at, speed, reach, damage, color)
	wave._is_inward = true
	wave._radius = reach
	return wave


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	var tube := CylinderMesh.new()
	tube.top_radius = 1.0
	tube.bottom_radius = 1.0
	tube.height = 1.0
	tube.radial_segments = 48
	tube.rings = 0
	tube.cap_top = false
	tube.cap_bottom = false
	_ring.mesh = tube
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/bosses/ground_wave.gdshader")
	_ring.material_override = material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	_ring.scale = Vector3(_radius, HEIGHT, _radius)
	_ring.position.y = HEIGHT * 0.5


func _process(delta: float) -> void:
	_radius += _speed * delta * (-1.0 if _is_inward else 1.0)
	_ring.scale = Vector3(_radius, HEIGHT * minf(1.0, (_reach - _radius) * 0.4 + 0.05), _radius)
	_ring.position.y = _ring.scale.y * 0.5
	if _radius < 0.6 if _is_inward else _radius > _reach:
		queue_free()
		return
	if _has_hit:
		return
	var player := Battle.current.player
	var offset := player.global_position - global_position
	var gap := absf(Vector2(offset.x, offset.z).length() - _radius)
	if gap < 0.3 + _speed * delta and offset.y < HEIGHT * 0.8 and offset.y > -1.0:
		_has_hit = player.take_hit(Hit.create(Hit.Team.ENEMY, _damage, player.global_position + Vector3.UP,
				Vector3(offset.x, 0, offset.z).normalized() * (-1.0 if _is_inward else 1.0), 7.0))

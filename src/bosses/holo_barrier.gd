class_name HoloBarrier
extends Node3D
## Virtuelle Schranke in der Arena von Level 48. Rot schmerzt sie und stößt zurück. Während
## sie sich aufbaut, ist sie noch durchlässig. Bewegt wird sie vom Boss.

const DANGER := Color(1.0, 0.2, 0.12)
const DEPTH := 0.42
const PAUSE := 0.7

var size := Vector2(8, 2.4)
var damage := 14.0
## Aufbauzeit, in der sie harmlos ist.
var warn_time := 1.0

var _view := MeshInstance3D.new()
var _age := 0.0
var _next_hit := 0.0
var _fade := -1.0


static func create(p_size: Vector2, p_warn := 1.0) -> HoloBarrier:
	var barrier := HoloBarrier.new()
	barrier.size = p_size
	barrier.warn_time = p_warn
	return barrier


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = size
	_view.mesh = quad
	_view.position.y = size.y * 0.5
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/holo_panel.gdshader")
	_view.material_override = material
	add_child(_view)
	_view.set_instance_shader_parameter(&"size", size)
	_view.set_instance_shader_parameter(&"tint", DANGER)
	_view.set_instance_shader_parameter(&"solidity", 0.0)


## Ändert die Breite, etwa an einer runden Arenawand. Zu schmale Reste verschwinden.
func set_width(width: float) -> void:
	size.x = maxf(width, 0.0)
	visible = size.x > 0.4
	_view.scale.x = maxf(size.x, 0.01) / (_view.mesh as QuadMesh).size.x
	_view.set_instance_shader_parameter(&"size", size)


## Baut sich an neuer Stelle wieder auf.
func restart() -> void:
	_age = 0.0
	_next_hit = 0.0


## Schaltet sich ab und verschwindet.
func dissolve() -> void:
	if _fade < 0.0:
		_fade = 0.3


func _physics_process(delta: float) -> void:
	_age += delta
	var solidity := clampf((_age - warn_time) / 0.25, 0.0, 1.0) if _age > warn_time else 0.25 + 0.2 * sin(_age * 26.0)
	if _fade >= 0.0:
		_fade -= delta
		solidity = maxf(_fade / 0.3, 0.0) * 0.6
		if _fade < 0.0:
			queue_free()
			return
	_view.set_instance_shader_parameter(&"solidity", solidity)
	if not visible or _age < warn_time or _fade >= 0.0 or _age < _next_hit or Battle.current == null:
		return
	var player := Battle.current.player
	var local := global_transform.affine_inverse() * player.global_position
	if absf(local.z) > DEPTH or absf(local.x) > size.x * 0.5 or local.y < -0.5 or local.y > size.y:
		return
	_next_hit = _age + PAUSE
	var back := global_basis.z.normalized() * signf(local.z if absf(local.z) > 0.01 else 1.0)
	if player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position + Vector3.UP, back, 8.0)):
		Battle.current.effects.sparks(player.global_position + Vector3.UP, back, DANGER, 1.4)

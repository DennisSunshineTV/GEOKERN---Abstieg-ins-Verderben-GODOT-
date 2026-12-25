class_name HoloGate
extends Node3D
## Projizierte Wand quer zum Weg aus mehreren Feldern. Rote Felder schmerzen und stoßen
## zurück, durch das blasse kann man hindurchgehen. Die Lücke springt im Takt weiter.

const DANGER := Color(1.0, 0.2, 0.12)
const SAFE := Color(0.15, 0.9, 0.95)
const WARN_TIME := 0.6
const DEPTH := 0.4

var damage := 12.0
var hold_time := 3.2

var _size := Vector2(6, 3.2)
var _count := 3
var _open := 0
var _next := 1
var _time := 0.0
var _panels: Array[MeshInstance3D] = []


static func create(at: Vector3, size: Vector2, yaw: float, phase: float) -> HoloGate:
	var gate := HoloGate.new()
	gate.position = at
	gate.rotation.y = yaw
	gate._size = size
	gate._count = maxi(2, roundi(size.x / 2.1))
	gate._open = int(phase) % gate._count
	gate._next = (gate._open + 1) % gate._count
	gate._time = phase
	return gate


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(_size.x / _count - 0.06, _size.y)
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/holo_panel.gdshader")
	for k in _count:
		var panel := MeshInstance3D.new()
		panel.mesh = quad
		panel.material_override = material
		panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		panel.position = Vector3(((k + 0.5) / _count - 0.5) * _size.x, _size.y * 0.5, 0)
		add_child(panel)
		panel.set_instance_shader_parameter(&"size", quad.size)
		_panels.append(panel)
	# Projektorleiste am Boden
	var bar := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(_size.x, 0.05, 0.24)
	bar.mesh = box
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.1, 0.11, 0.13)
	metal.metallic = 0.6
	metal.roughness = 0.45
	bar.material_override = metal
	bar.position.y = 0.02
	add_child(bar)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time > hold_time:
		_time = 0.0
		_open = _next
		# Weiter zu einem anderen Feld, hin und zurück statt im Kreis.
		_next = (_open + 1 + (randi() % (_count - 1))) % _count if _count > 2 else 1 - _open
	var is_warning := _time > hold_time - WARN_TIME
	for k in _count:
		var is_safe := k == _open
		var solidity := 0.0 if is_safe else 1.0
		if is_warning and k == _next:
			solidity = 0.35
		elif is_warning and is_safe:
			solidity = 0.35 + 0.25 * sin(_time * 30.0)
		_panels[k].set_instance_shader_parameter(&"solidity", solidity)
		_panels[k].set_instance_shader_parameter(&"tint", SAFE if is_safe else DANGER)
	if Battle.current:
		_check(Battle.current.player)


func _check(player: Player) -> void:
	var local := global_transform.affine_inverse() * player.global_position
	if absf(local.z) > DEPTH or absf(local.x) > _size.x * 0.5 or local.y < -0.5 or local.y > _size.y:
		return
	var panel := clampi(int((local.x / _size.x + 0.5) * _count), 0, _count - 1)
	# Das nächste offene Feld gilt schon während der Warnung als frei.
	if panel == _open or panel == _next and _time > hold_time - WARN_TIME:
		return
	var back := global_basis.z * signf(local.z if absf(local.z) > 0.01 else 1.0)
	if player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position + Vector3.UP, back, 7.0)):
		Battle.current.effects.sparks(player.global_position + Vector3.UP, back, DANGER, 1.4)

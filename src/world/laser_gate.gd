class_name LaserGate
extends Node3D
## Laserschranke quer zum Weg. Der untere Strahl lässt sich überspringen, der obere
## unterrollen. Beide schalten im Takt ab. Mit [member travel] fährt die Schranke
## stattdessen am Weg hin und her und bleibt an.

const MODEL := preload("res://src/world/models/emitter.scn")
const COLOR := Color(1.0, 0.14, 0.06)
const WARN_TIME := 0.55

enum Pattern { LOW, HIGH, ALTERNATE }

var pattern := Pattern.LOW
var on_time := 1.9
var off_time := 1.5
var damage := 14.0
## So weit fährt die Schranke nach beiden Seiten. 0 = fest.
var travel := 0.0

var _length := 4.0
var _time := 0.0
var _home := Vector3.ZERO
var _beams: Array[MeshInstance3D] = []
## Zuletzt gezeigte Strahldicke je Strahl. 0 = aus.
var _widths: Array[float] = [0.0, 0.0]


static func create(from: Vector3, to: Vector3, p_pattern: Pattern, phase: float) -> LaserGate:
	var gate := LaserGate.new()
	var way := to - from
	gate._length = way.length()
	gate.pattern = p_pattern
	gate._time = phase
	# Lokal +X zeigt zum anderen Pfosten.
	gate.transform = Transform3D(Basis(Vector3.UP, atan2(-way.z, way.x)), from)
	return gate


func _ready() -> void:
	_home = position
	for side in 2:
		var model := MODEL.instantiate() as Node3D
		model.position.x = 0.0 if side == 0 else _length
		model.rotation.y = 0.0 if side == 0 else PI
		add_child(model)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 8
	mesh.rings = 0
	mesh.cap_top = false
	mesh.cap_bottom = false
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/combat/shaders/beam.gdshader")
	for height: float in [0.55, 1.15]:
		var beam := MeshInstance3D.new()
		beam.mesh = mesh
		beam.material_override = material
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(_length * 0.5, height, 0))
		beam.visible = false
		add_child(beam)
		beam.set_instance_shader_parameter(&"beam_color", COLOR)
		_beams.append(beam)


func _physics_process(delta: float) -> void:
	_time += delta
	var cycle := on_time + off_time
	var t := fmod(_time, cycle)
	var turn := int(_time / cycle) % 2
	var is_near := Battle.current != null \
			and Battle.current.player.global_position.distance_to(global_transform.origin) < 40.0
	if travel > 0.0:
		t = 0.0
		if is_near:
			position = _home + basis.z * sin(_time * 0.9) * travel
	for k in 2:
		var used := pattern == Pattern.ALTERNATE and turn == k or int(pattern) == k
		var is_on := used and t < on_time
		var is_warning := used and t > cycle - WARN_TIME or (pattern == Pattern.ALTERNATE and turn != k and t > cycle - WARN_TIME)
		_show_beam(k, (0.05 if is_on else 0.008) if is_near and (is_on or is_warning) else 0.0)
		if is_on and is_near:
			_burn(0.55 if k == 0 else 1.15)


func _show_beam(index: int, width: float) -> void:
	if _widths[index] == width:
		return
	_widths[index] = width
	_beams[index].visible = width > 0.0
	if width > 0.0:
		_beams[index].basis = Basis(Vector3.FORWARD, PI * 0.5) * Basis.from_scale(Vector3(width, _length, width))


func _burn(height: float) -> void:
	var player := Battle.current.player
	var local := global_transform.affine_inverse() * player.global_position
	if local.x < 0.0 or local.x > _length or absf(local.z) > 0.36:
		return
	var is_rolling := player.state == Player.State.DODGE
	var top := 0.85 if is_rolling else 1.75
	if height > local.y and height < local.y + top:
		var push := global_basis.z * signf(local.z if absf(local.z) > 0.01 else 1.0)
		player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position + Vector3.UP * height, push, 5.0))

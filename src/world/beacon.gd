class_name Beacon
extends Node3D
## Sichtbarer Rücksetzpunkt. Bernstein = noch nicht erreicht, Türkis = aktiv.

const MODEL := preload("res://src/world/models/beacon.scn")
const WAITING := Color(1.0, 0.55, 0.12)
const ACTIVE := Color(0.12, 0.92, 0.88)

var is_active := false

var _model: MachineModel
var _column: MeshInstance3D
var _time := 0.0
var _pulse := 0.0


func _ready() -> void:
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	_model.set_shadows(false)
	_model.set_reach(70.0)
	_column = create_column(0.95, 3.2)
	add_child(_column)
	_apply(WAITING)


func activate(silent := false) -> void:
	if is_active:
		return
	is_active = true
	_apply(ACTIVE)
	if silent:
		return
	_pulse = 1.0
	Battle.current.effects.wave(global_position + Vector3.UP * 0.1, 4.0, 0.6, ACTIVE)
	Battle.current.effects.sparks(global_position + Vector3.UP * 0.4, Vector3.UP, ACTIVE, 1.0)
	Sound.play_ui(&"checkpoint", -3.0)
	GameInput.rumble(0.2, 0.3, 0.12)


## Lichtsäule, auch für Ziele und Sprungfelder.
static func create_column(radius: float, height: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 0
	mesh.cap_top = false
	mesh.cap_bottom = false
	var view := MeshInstance3D.new()
	view.mesh = mesh
	view.position.y = height * 0.5
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/column.gdshader")
	view.material_override = material
	return view


func _process(delta: float) -> void:
	_time += delta
	_pulse = maxf(_pulse - delta, 0.0)
	_model.part("Ring").position.y = 1.0 + sin(_time * 1.6) * 0.55
	_model.part("Ring").scale = Vector3.ONE * (1.0 + _pulse * 0.6)


func _apply(color: Color) -> void:
	_model.set_tint(Color(color, 1.0))
	_column.set_instance_shader_parameter(&"tint", color)

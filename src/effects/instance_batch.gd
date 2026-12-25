class_name InstanceBatch
extends MultiMeshInstance3D
## Zeichnet viele gleiche Teile in einem Draw Call. Je Bild: [method begin],
## beliebig oft [method add], dann [method finish].

const STRIDE := 20

var _buffer := PackedFloat32Array()
var _count := 0
var _capacity := 0


func _init(mesh: Mesh, material: Material, capacity: int) -> void:
	_capacity = capacity
	_buffer.resize(capacity * STRIDE)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = mesh
	multimesh.instance_count = capacity
	multimesh.visible_instance_count = 0
	multimesh.physics_interpolation_quality = MultiMesh.INTERP_QUALITY_FAST
	material_override = material
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	# Die Teile können überall im Level sein.
	custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)


func begin() -> void:
	_count = 0


func add(frame: Transform3D, color: Color, custom_x := 0.0, custom_y := 0.0) -> void:
	if _count >= _capacity:
		return
	var at := _count * STRIDE
	var b := frame.basis
	_buffer[at] = b.x.x
	_buffer[at + 1] = b.y.x
	_buffer[at + 2] = b.z.x
	_buffer[at + 3] = frame.origin.x
	_buffer[at + 4] = b.x.y
	_buffer[at + 5] = b.y.y
	_buffer[at + 6] = b.z.y
	_buffer[at + 7] = frame.origin.y
	_buffer[at + 8] = b.x.z
	_buffer[at + 9] = b.y.z
	_buffer[at + 10] = b.z.z
	_buffer[at + 11] = frame.origin.z
	_buffer[at + 12] = color.r
	_buffer[at + 13] = color.g
	_buffer[at + 14] = color.b
	_buffer[at + 15] = color.a
	_buffer[at + 16] = custom_x
	_buffer[at + 17] = custom_y
	_count += 1


func finish() -> void:
	if _count == 0 and multimesh.visible_instance_count == 0:
		return
	multimesh.buffer = _buffer
	multimesh.visible_instance_count = _count

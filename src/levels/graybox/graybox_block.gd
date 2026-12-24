@tool
class_name GrayboxBlock
extends StaticBody3D
## Quader mit Kollision für Levelrohbauten. Das Raster im Material zeigt Meter.
## Der Ursprung liegt mittig auf der Oberseite, damit y direkt die Laufhöhe ist.

@export var size := Vector3(4, 1, 4):
	set(value):
		size = value.max(Vector3.ONE * 0.01)
		_rebuild()
@export var material: Material:
	set(value):
		material = value
		_rebuild()

var _mesh_instance := MeshInstance3D.new()
var _collision := CollisionShape3D.new()


func _init() -> void:
	_mesh_instance.mesh = BoxMesh.new()
	_collision.shape = BoxShape3D.new()
	add_child(_mesh_instance, false, INTERNAL_MODE_FRONT)
	add_child(_collision, false, INTERNAL_MODE_FRONT)
	_rebuild()


func _rebuild() -> void:
	var mesh := _mesh_instance.mesh as BoxMesh
	mesh.size = size
	mesh.material = material
	(_collision.shape as BoxShape3D).size = size
	_mesh_instance.position.y = -size.y * 0.5
	_collision.position.y = -size.y * 0.5

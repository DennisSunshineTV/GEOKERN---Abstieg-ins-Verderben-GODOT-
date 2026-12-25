class_name ShadowBlobs
extends Node3D
## Weiche Bodenschatten für Figur und Gegner. Im Sprung sieht man damit den Landepunkt.

const REACH := 14.0
const CAPACITY := 24

var _batch: InstanceBatch


func _ready() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(2, 2)
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/shadow_blob.gdshader")
	_batch = InstanceBatch.new(plane, material, CAPACITY)
	add_child(_batch)


func _process(_delta: float) -> void:
	var battle := Battle.current
	if battle == null or battle.player == null:
		return
	_batch.begin()
	_add(battle.player.get_visual_position(), 0.42, 0.62)
	for target in battle.targets:
		if target is Enemy and target.global_position.distance_squared_to(battle.player.global_position) < 1600.0:
			var enemy := target as Enemy
			_add(enemy.get_global_transform_interpolated().origin, enemy.body_radius * 1.25, 0.5)
	_batch.finish()


func _add(at: Vector3, radius: float, strength: float) -> void:
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.4, at + Vector3.DOWN * REACH, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y < 0.5:
		return
	var height := maxf(at.y - hit.position.y, 0.0)
	var normal: Vector3 = hit.normal
	var side := normal.cross(Vector3.FORWARD).normalized()
	var size := radius * (1.0 + height * 0.06)
	_batch.add(Transform3D(Basis(side * size, normal, side.cross(normal) * size), hit.position + normal * 0.025),
			Color(0, 0, 0, strength * (1.0 - height / REACH * 0.7)))

class_name Motes
extends MeshInstance3D
## Schwebende Teilchen um die Kamera, ein einziger Zeichenaufruf: Staub, Funken, Energie.

const SHADER := preload("res://src/levels/environment/shaders/motes.gdshader")

@export_range(0, 3000, 50) var count := 500
@export var color := Color(1.0, 0.85, 0.65)
@export var opacity := 0.5
## Kantenlänge in Metern.
@export var size := 0.03
## Strömung in Metern je Sekunde.
@export var drift := Vector3(0.15, 0.05, 0.0)


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 9
	var points := PackedVector3Array()
	var corners := PackedVector2Array()
	var extra := PackedVector2Array()
	var indices := PackedInt32Array()
	for k in count:
		var point := Vector3(random.randf(), random.randf(), random.randf())
		var variant := Vector2(random.randf(), 0.0)
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			points.append(point)
			corners.append(corner)
			extra.append(variant)
		var start := k * 4
		indices.append_array([start, start + 1, start + 2, start, start + 2, start + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = corners
	arrays[Mesh.ARRAY_TEX_UV2] = extra
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh = result
	# Der Shader setzt die Teilchen selbst, die Hülle darf nie aus dem Bild fallen.
	custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	# Nicht mit in die Spiegelungen aufnehmen, die nur Ebene 1 sehen.
	layers = 2
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("opacity", opacity)
	material.set_shader_parameter("size", size)
	material.set_shader_parameter("drift", drift)
	material_override = material

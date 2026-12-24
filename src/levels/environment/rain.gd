class_name Rain
extends MeshInstance3D
## Regen um die Kamera herum, ein einziger Zeichenaufruf. Unter Dächern bleibt es
## trocken, weil die Höhenkarte der Umgebung die Tropfen aufhält.

const SHADER := preload("res://src/levels/environment/shaders/rain.gdshader")

@export var environment: LevelEnvironment
@export_range(0, 8000, 100) var drops := 3200
@export_range(0, 3000, 100) var splashes := 900
@export var opacity := 0.16


func _ready() -> void:
	mesh = _build_mesh()
	# Der Shader setzt die Tropfen selbst, die Hülle darf nie aus dem Bild fallen.
	custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	# Nicht mit in die Spiegelungen aufnehmen, die nur Ebene 1 sehen.
	layers = 2
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("cover_map", environment.cover_map)
	var area := environment.cover_area
	material.set_shader_parameter("cover_area",
			Vector4(area.position.x, area.position.y, area.size.x, area.size.y))
	material.set_shader_parameter("opacity", opacity)
	material_override = material


func _build_mesh() -> ArrayMesh:
	var random := RandomNumberGenerator.new()
	random.seed = 5
	var points := PackedVector3Array()
	var corners := PackedVector2Array()
	var extra := PackedVector2Array()
	var indices := PackedInt32Array()
	for k in drops + splashes:
		var point := Vector3(random.randf(), random.randf(), random.randf())
		var variant := Vector2(random.randf(), 0.0 if k < drops else 1.0)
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
	return result

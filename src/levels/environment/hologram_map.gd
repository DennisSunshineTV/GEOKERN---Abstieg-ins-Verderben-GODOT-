class_name HologramMap
extends MeshInstance3D
## Drahtgitter eines Bergmassivs mit Leuchtring, wie es über dem Kartentisch schwebt.

## Ebene „player_barrier“: hält nur die Spielfigur auf, nicht Kamera und Schüsse.
const BARRIER_LAYER := 1 << 8
## So hoch, dass auch ein Sprung von der Galerie nicht darüber führt.
const BARRIER_HEIGHT := 12.0
const SHADER := preload("res://src/levels/environment/shaders/hologram.gdshader")

@export var radius := 3.6
@export var peak := 2.6
@export var turn_speed := 0.12


func _ready() -> void:
	mesh = _build_mesh()
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("strength", 0.5)
	material_override = material
	_add_barrier()


func _process(delta: float) -> void:
	rotate_y(turn_speed * delta)


## Das Netz selbst ist nur Licht. Eine unsichtbare Säule hält die Figur davon ab, hineinzulaufen.
func _add_barrier() -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = BARRIER_HEIGHT
	var collision := CollisionShape3D.new()
	collision.shape = shape
	var body := StaticBody3D.new()
	body.collision_layer = BARRIER_LAYER
	body.collision_mask = 0
	# Dreht sich nicht mit.
	body.top_level = true
	body.add_child(collision)
	add_child(body)
	body.global_position = global_position + Vector3.UP * (BARRIER_HEIGHT * 0.5 - 1.0)


func _build_mesh() -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = 11
	noise.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	noise.frequency = 0.16
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var add := func(a: Vector3, b: Vector3, width: float, brightness: float) -> void:
		# Zwei gekreuzte Bänder je Linie, damit sie aus jeder Richtung sichtbar ist
		for side: Vector3 in [Vector3.UP, (b - a).cross(Vector3.UP).normalized()]:
			var w := side * width
			for p: Vector3 in [a - w, b - w, b + w, a - w, b + w, a + w]:
				points.append(p)
				colors.append(Color(brightness, 0, 0))
	var height := func(x: float, z: float) -> Vector3:
		var falloff := clampf(1.0 - Vector2(x, z).length() / radius, 0.0, 1.0)
		var ridge := noise.get_noise_2d(x * 2.2 + 3.0, z * 2.2) * 0.5 + 0.5
		return Vector3(x, peak * pow(falloff, 0.8) * (0.25 + ridge), z)
	var cells := 22
	for j in cells + 1:
		for i in cells:
			var u := (float(i) / cells * 2.0 - 1.0) * radius
			var next := (float(i + 1) / cells * 2.0 - 1.0) * radius
			var v := (float(j) / cells * 2.0 - 1.0) * radius
			if Vector2(maxf(absf(u), absf(next)), v).length() > radius:
				continue
			add.call(height.call(u, v), height.call(next, v), 0.008, 0.8)
			add.call(height.call(v, u), height.call(v, next), 0.008, 0.8)
	for circle: Vector3 in [Vector3(radius, 0.0, 0.7), Vector3(radius * 1.12, 3.9, 1.6), Vector3(radius * 0.7, 0.0, 0.4)]:
		for k in 72:
			var a := TAU * k / 72.0
			var b := TAU * (k + 1) / 72.0
			var lift := Vector3.UP * circle.y
			add.call(Vector3(cos(a), 0, sin(a)) * circle.x + lift, Vector3(cos(b), 0, sin(b)) * circle.x + lift, 0.022 * circle.z, circle.z)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result

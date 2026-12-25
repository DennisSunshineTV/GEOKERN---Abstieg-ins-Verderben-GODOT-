extends MeshInstance3D
## Vogelschwarm, der weit oben seine Kreise zieht. Bewegung und Flügelschlag rechnet der
## Shader, dadurch kostet der Schwarm nichts.

const SHADER := preload("res://src/levels/environment/shaders/birds.gdshader")

@export var count := 22
@export var radius := 46.0
@export var wingspan := 1.5


func _ready() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random := RandomNumberGenerator.new()
	random.seed = 12
	for k in count:
		var seed_color := Color(random.randf(), random.randf(), random.randf(), random.randf())
		for side: float in [-1.0, 1.0]:
			# Zwei Dreiecke je Flügel: innen breit, außen spitz
			for corner: Vector2 in [Vector2(0, -0.16), Vector2(0.5, -0.10), Vector2(0, 0.14),
					Vector2(0, 0.14), Vector2(0.5, -0.10), Vector2(1.0, 0.16)]:
				tool.set_color(seed_color)
				tool.add_vertex(Vector3(corner.x * side, 0, corner.y) * wingspan * 0.5)
	mesh = tool.commit()
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"radius", radius)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -radius * 1.6, Vector3.ONE * radius * 3.2)

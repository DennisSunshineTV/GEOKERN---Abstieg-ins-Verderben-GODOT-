class_name ConveyorBelt
extends StaticBody3D
## Laufendes Förderband. Trägt Figur und Gegner mit und zeigt mit Pfeilen, wohin.
## Lage und Tempo stehen im [LevelPath], die Rollen darunter gehören zur Umgebung.

const SHADER := preload("res://src/world/shaders/conveyor.gdshader")

var _length := 1.0
var _width := 1.0
var _speed := 0.0


## [param motion]: Breite und Tempo.
static func create(from: Vector3, to: Vector3, motion: Vector2) -> ConveyorBelt:
	var belt := ConveyorBelt.new()
	var way := to - from
	belt._length = way.length()
	belt._width = motion.x
	belt._speed = motion.y
	belt.transform = Transform3D(Basis.looking_at(way.normalized()), (from + to) * 0.5)
	belt.constant_linear_velocity = way.normalized() * motion.y
	return belt


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = Vector3(_width, 0.2, _length)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = -0.08
	add_child(collision)
	var plane := PlaneMesh.new()
	plane.size = Vector2(_width - 0.5, _length)
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"speed", _speed)
	material.set_shader_parameter(&"size", plane.size)
	var arrows := MeshInstance3D.new()
	arrows.mesh = plane
	arrows.material_override = material
	arrows.position.y = 0.03
	arrows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(arrows)

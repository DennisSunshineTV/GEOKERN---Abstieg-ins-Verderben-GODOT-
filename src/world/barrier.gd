class_name Barrier
extends Node3D
## Kraftfeld, das eine Kampffläche umschließt oder ein Tor versperrt.

const SHADER := preload("res://src/world/shaders/barrier.gdshader")
const HEIGHT := 9.0

var is_closed := false

var _material := ShaderMaterial.new()
var _body := StaticBody3D.new()
var _view := MeshInstance3D.new()
var _power := 0.0


## Geschlossener Ring.
static func ring(radius: float, color: Color) -> Barrier:
	var barrier := Barrier.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = HEIGHT
	mesh.radial_segments = 48
	mesh.rings = 0
	mesh.cap_top = false
	mesh.cap_bottom = false
	barrier._build(mesh, Vector2(TAU * radius, HEIGHT), color)
	var count := maxi(ceili(TAU * radius / 2.5), 12)
	for k in count:
		var angle := TAU * k / count
		barrier._add_wall(Vector3(sin(angle), 0, cos(angle)) * (radius + 0.5), angle, TAU * radius / count + 0.6)
	return barrier


## Zieht den Ring auf einen anderen Umriss, etwa an die Kante einer Plattform. [param points]
## sind die Ecken rund um die Mitte.
func fit(points: PackedVector3Array) -> void:
	var length := 0.0
	for k in points.size():
		length += points[k].distance_to(points[(k + 1) % points.size()])
	for wall in _body.get_children():
		wall.free()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := 0.0
	for k in points.size():
		var a := points[k]
		var b := points[(k + 1) % points.size()]
		var end := at + a.distance_to(b)
		for corner: Array in [[a, at, 1], [a, at, 0], [b, end, 0], [a, at, 1], [b, end, 0], [b, end, 1]]:
			tool.set_uv(Vector2(corner[1] / length, corner[2]))
			tool.add_vertex(corner[0] + Vector3.UP * HEIGHT * (0.5 - corner[2]))
		at = end
		var out := (b - a).cross(Vector3.UP).normalized()
		if out.dot(a + b) < 0.0:
			out = -out
		_add_wall((a + b) * 0.5 + out * 0.5, atan2(out.x, out.z), a.distance_to(b) + 0.4)
	_view.mesh = tool.commit()
	_material.set_shader_parameter(&"size", Vector2(length, HEIGHT))


## Ebene Wand quer zu lokal Z.
static func wall(width: float, color: Color) -> Barrier:
	var barrier := Barrier.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(width, HEIGHT)
	barrier._build(mesh, mesh.size, color)
	barrier._add_wall(Vector3.ZERO, 0.0, width)
	return barrier


func set_closed(closed: bool) -> void:
	if closed == is_closed:
		return
	is_closed = closed
	_body.collision_layer = 1 if closed else 0
	set_process(true)
	Sound.play(&"barrier_on" if closed else &"barrier_off", global_position + Vector3.UP, 0.0)


func set_color(color: Color) -> void:
	_material.set_shader_parameter(&"tint", color)


func _build(mesh: PrimitiveMesh, size: Vector2, color: Color) -> void:
	_view.mesh = mesh
	_view.position.y = HEIGHT * 0.5 - 0.6
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material.shader = SHADER
	_material.set_shader_parameter(&"size", size)
	_material.set_shader_parameter(&"tint", color)
	_view.material_override = _material
	add_child(_view)
	_body.collision_layer = 0
	_body.collision_mask = 0
	add_child(_body)
	visible = false
	set_process(false)


func _add_wall(at: Vector3, yaw: float, width: float) -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, HEIGHT + 6.0, 1.0)
	collision.shape = shape
	collision.position = at + Vector3.UP * (HEIGHT * 0.5 + 2.0)
	collision.rotation.y = yaw
	_body.add_child(collision)


func _process(delta: float) -> void:
	_power = move_toward(_power, 1.0 if is_closed else 0.0, delta * 2.5)
	visible = _power > 0.0
	_material.set_shader_parameter(&"power", _power)
	if Battle.current:
		_material.set_shader_parameter(&"focus", Battle.current.player.get_visual_position() + Vector3.UP)
	if not is_closed and _power <= 0.0:
		set_process(false)

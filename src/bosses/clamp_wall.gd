class_name ClampWall
extends StaticBody3D
## Panzerplatte, die in der Arena aus dem Boden fährt und einen Bereich versperrt.

const MODEL := preload("res://src/bosses/models/clamp_wall.scn")
const HEIGHT := 3.4
const WARNING := 0.9

var _model: MachineModel
var _shape := CollisionShape3D.new()
var _age := 0.0
var _life := 10.0
var _rise := 0.0


static func spawn(at: Vector3, yaw: float, life: float) -> ClampWall:
	var wall := ClampWall.new()
	wall.position = at
	wall.rotation.y = yaw
	wall._life = life
	Battle.current.add_child(wall)
	return wall


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var box := BoxShape3D.new()
	box.size = Vector3(4.9, HEIGHT, 0.9)
	_shape.shape = box
	_shape.position.y = HEIGHT * 0.5
	_shape.disabled = true
	add_child(_shape)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.visible = false
	Battle.current.effects.mark(global_position, 2.4, WARNING, Color(1.0, 0.3, 0.1))


## Fährt sofort wieder ein.
func retract() -> void:
	_life = minf(_life, _age)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < WARNING:
		return
	if not _model.visible:
		_model.visible = true
		Sound.play(&"slam", global_position, -2.0)
		Battle.current.effects.debris(global_position, Color(0.3, 0.29, 0.28), 1.4)
	var is_up := _age < _life
	_rise = move_toward(_rise, 1.0 if is_up else 0.0, delta * (4.5 if is_up else 1.6))
	if is_up and _shape.disabled:
		_push_aside()
		_shape.disabled = _rise < 0.5
	elif not is_up:
		_shape.disabled = _rise < 0.6
		if _rise <= 0.0:
			queue_free()
	_model.global_transform = global_transform * Transform3D(Basis(), Vector3.DOWN * (1.0 - _rise) * (HEIGHT + 0.2))


## Schiebt die Figur zur Seite, bevor die Wand fest wird.
func _push_aside() -> void:
	var player := Battle.current.player
	var local := to_local(player.global_position)
	if absf(local.x) < 2.8 and absf(local.z) < 1.1 and local.y < HEIGHT:
		var side := 1.0 if local.z >= 0.0 else -1.0
		player.push(global_basis.z * side * 9.0 + Vector3.UP * 2.0)

class_name HoverPlatform
extends AnimatableBody3D
## Schwebende Plattform, ruhend oder zwischen zwei Punkten pendelnd.

const MODEL := preload("res://src/world/models/platform.scn")
const SPEED := 2.2
const PAUSE := 1.2

var from := Vector3.ZERO
var to := Vector3.ZERO

var _model: MachineModel
var _time := 0.0


static func create(p_from: Vector3, p_to: Vector3) -> HoverPlatform:
	var platform := HoverPlatform.new()
	platform.from = p_from
	platform.to = p_to
	platform.position = p_from
	return platform


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = from != to
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.2, 0.4, 3.2)
	collision.shape = shape
	collision.position.y = -0.2
	add_child(collision)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	set_physics_process(from != to)


func _physics_process(delta: float) -> void:
	_time += delta
	var travel := from.distance_to(to) / SPEED
	var cycle := (travel + PAUSE) * 2.0
	var t := fmod(_time, cycle)
	var ratio := 0.0
	if t < PAUSE:
		ratio = 0.0
	elif t < PAUSE + travel:
		ratio = (t - PAUSE) / travel
	elif t < PAUSE * 2.0 + travel:
		ratio = 1.0
	else:
		ratio = 1.0 - (t - PAUSE * 2.0 - travel) / travel
	global_position = from.lerp(to, smoothstep(0.0, 1.0, ratio))


func _process(_delta: float) -> void:
	if from != to:
		_model.global_transform = get_global_transform_interpolated()

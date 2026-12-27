class_name CrumblingPlate
extends AnimatableBody3D
## Platte, die kurz nach dem Betreten wegbricht und nach einer Weile zurückkehrt.
## Wer in Bewegung bleibt, kommt immer hinüber.

enum Kind { GLASS, METAL }

const MODELS: Array[PackedScene] = [
	preload("res://src/world/models/glass_plate.scn"), preload("res://src/world/models/loose_plate.scn"),
]
const COLORS: Array[Color] = [Color(0.78, 0.66, 1.0), Color(1.0, 0.55, 0.16)]
## Kantenlänge in Metern.
const SIZE := 4.0
const HOLD_TIME := 0.95
const FALL_TIME := 1.5
const AWAY_TIME := 2.0

enum State { READY, SHAKING, FALLING, AWAY }

var kind := Kind.GLASS

var _state := State.READY
var _time := 0.0
var _speed := 0.0
var _home := Vector3.ZERO
var _model: MachineModel
var _collision := CollisionShape3D.new()


static func create(at: Vector3, yaw: float, p_kind: Kind) -> CrumblingPlate:
	var plate := CrumblingPlate.new()
	plate.position = at
	plate.rotation.y = yaw
	plate.kind = p_kind
	return plate


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = false
	_home = global_position
	var shape := BoxShape3D.new()
	shape.size = Vector3(SIZE, 0.4, SIZE)
	_collision.shape = shape
	_collision.position.y = -0.2
	add_child(_collision)
	_model = MachineModel.new(MODELS[kind])
	add_child(_model)
	_model.global_transform = global_transform


func _physics_process(delta: float) -> void:
	_time += delta
	match _state:
		State.READY:
			if _is_stepped_on():
				_enter(State.SHAKING)
				_model.set_tint(Color(COLORS[kind], 1.0))
				Sound.play(&"crate_break", global_position, -10.0, 0.2)
		State.SHAKING:
			var strength := 0.012 + 0.03 * _time / HOLD_TIME
			_model.global_transform = global_transform.translated(Vector3(randf_range(-1, 1), randf_range(-0.6, 0.2), randf_range(-1, 1)) * strength)
			_model.set_charge(_time / HOLD_TIME * 2.0)
			if _time > HOLD_TIME:
				_break()
		State.FALLING:
			_speed += 14.0 * delta
			global_position.y -= _speed * delta
			_model.global_transform = global_transform * Transform3D(Basis.from_euler(Vector3(_time * 0.5, 0, _time * 0.35)), Vector3.ZERO)
			_model.set_dissolve(clampf(_time / FALL_TIME, 0.0, 1.0))
			if _time > FALL_TIME:
				_enter(State.AWAY)
				_model.visible = false
		State.AWAY:
			if _time > AWAY_TIME:
				_return()


func _is_stepped_on() -> bool:
	if Battle.current == null or Battle.current.player == null:
		return false
	var player := Battle.current.player
	var local := to_local(player.global_position)
	return absf(local.x) < SIZE * 0.5 and absf(local.z) < SIZE * 0.5 and local.y > -0.2 and local.y < 0.25 and player.is_on_floor()


func _enter(state: State) -> void:
	_state = state
	_time = 0.0


func _break() -> void:
	_enter(State.FALLING)
	_speed = 0.0
	_collision.disabled = true
	_model.set_charge(0.0)
	Sound.play(&"crate_break", global_position, 0.0, 0.1)
	Battle.current.effects.debris(global_position, COLORS[kind] * 0.5, 1.6)


func _return() -> void:
	_enter(State.READY)
	global_position = _home
	_collision.disabled = false
	_model.visible = true
	_model.set_dissolve(0.0)
	_model.set_tint(Color(0, 0, 0, 0))
	_model.global_transform = global_transform
	Battle.current.effects.warp(_home, COLORS[kind], 1.6)

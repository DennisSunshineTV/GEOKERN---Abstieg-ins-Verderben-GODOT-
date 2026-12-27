class_name JumpPad
extends Node3D
## Katapultiert die Figur im Bogen auf eine Plattform.

const MODEL := preload("res://src/world/models/jump_pad.scn")
const COLOR := Color(0.12, 0.92, 0.88)
## So hoch über das Ziel führt der Bogen.
const CLEARANCE := 1.3

var target := Vector3.ZERO

var _model: MachineModel
var _pulse := 0.0
var _pause := 0.0


func _ready() -> void:
	_model = MachineModel.new(MODEL)
	add_child(_model)
	var way := target - global_position
	_model.global_transform = Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.z)), global_position)
	_model.set_shadows(false)
	_model.set_reach(70.0)
	add_child(Beacon.create_column(0.85, 2.4))


func _physics_process(delta: float) -> void:
	_pause -= delta
	if Battle.current == null or _pause > 0.0:
		return
	var player := Battle.current.player
	var offset := player.global_position - global_position
	if Vector2(offset.x, offset.z).length() < 0.95 and offset.y > -0.2 and offset.y < 0.5 and player.is_controllable:
		_pause = 0.6
		_pulse = 1.0
		player.launch(get_launch_velocity(player))
		Sound.play(&"jump_pad", global_position)
		GameInput.rumble(0.3, 0.6, 0.18)
		Battle.current.effects.wave(global_position + Vector3.UP * 0.12, 2.6, 0.4, COLOR)


## Anfangsgeschwindigkeit für einen Bogen, der auf dem Ziel endet.
func get_launch_velocity(player: Player) -> Vector3:
	var gravity := player.movement.get_gravity()
	var fall := gravity * player.movement.fall_gravity_scale
	var rise := target.y - player.global_position.y + CLEARANCE
	var up := sqrt(2.0 * gravity * rise)
	var time := up / gravity + sqrt(2.0 * CLEARANCE / fall)
	var way := target - player.global_position
	return Vector3(way.x / time, up, way.z / time)


func _process(delta: float) -> void:
	_pulse = maxf(_pulse - delta * 3.0, 0.0)
	_model.part("Plate").position.y = sin(_pulse * PI) * 0.35
	_model.set_charge(_pulse * 3.0)

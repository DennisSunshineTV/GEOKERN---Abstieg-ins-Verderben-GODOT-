class_name RepairPort
extends Interactable
## Pult am Steuerstand von GEOKERN. Leuchtet, solange es bedient werden kann.

enum State { DARK, READY, HELD, DONE }

const MODEL := preload("res://src/bosses/models/repair_port.scn")
const READY := Color(1.0, 0.62, 0.20)
const HELD := Color(0.20, 0.90, 1.0)
const DONE := Color(0.16, 0.50, 1.0)
const DARK := Color(0.02, 0.02, 0.025)

var state := State.DARK

var _model := MachineModel.new(MODEL)
var _column := Beacon.create_column(0.9, 7.0)


func _init() -> void:
	reach = 2.7
	is_enabled = false


func _ready() -> void:
	add_child(_model)
	_model.global_transform = global_transform
	add_child(_column)
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 1.5, 1.5)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.75
	body.add_child(collision)
	add_child(body)
	set_state(State.DARK)


func set_state(p_state: State) -> void:
	state = p_state
	progress = 0.0
	is_enabled = state == State.READY
	var color: Color = [DARK, READY, HELD, DONE][state]
	_model.set_tint(color)
	_column.visible = state == State.READY
	_column.set_instance_shader_parameter(&"tint", color)


## Gibt das Pult für einen Handgriff frei.
func arm(label: String, seconds: float) -> void:
	prompt = label
	hold_time = seconds
	set_state(State.READY)
	Sound.play(&"beep", global_position, -3.0)


func _process(delta: float) -> void:
	_model.update(delta)
	_model.part("Ring").rotate_y(delta * [0.0, 2.8, 5.0, 0.8][state])
	_model.set_charge([0.0, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008), 0.6, 0.15][state])

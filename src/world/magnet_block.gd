class_name MagnetBlock
extends AnimatableBody3D
## Schwerer Metallblock, den ein Magnetfeld quer zum Weg hin und her zieht. Er ist fest und
## schiebt zur Seite, am Rand bleibt immer genug Platz.

const MODEL := preload("res://src/world/models/magnet_block.scn")
const SIZE := Vector3(2.2, 2.3, 2.2)
const COLOR := Color(0.62, 0.36, 1.0)
const PERIOD := 4.2

var swing := 1.6
var phase := 0.0

var _home := Vector3.ZERO
var _time := 0.0
var _model: MachineModel
var _next_arc := 0.0


## [param p_swing] ist der Ausschlag zu jeder Seite in Metern.
static func create(at: Vector3, yaw: float, p_swing: float, p_phase: float) -> MagnetBlock:
	var block := MagnetBlock.new()
	block.position = at
	block.rotation.y = yaw
	block.swing = p_swing
	block.phase = p_phase
	return block


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_home = global_position
	var shape := BoxShape3D.new()
	shape.size = SIZE
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = SIZE.y * 0.5 + 0.12
	add_child(collision)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.set_tint(Color(COLOR, 1.0))


func _physics_process(delta: float) -> void:
	_time += delta
	var turn := TAU * (_time / PERIOD + phase)
	# Am Ende jeder Seite kurz verweilen.
	var way := clampf(sin(turn) * 1.35, -1.0, 1.0)
	global_position = _home + global_basis.x * swing * smoothstep(-1.0, 1.0, way) * 2.0 - global_basis.x * swing


func _process(delta: float) -> void:
	var lift := sin(_time * 2.1 + phase * 9.0) * 0.05
	_model.global_transform = get_global_transform_interpolated().translated(Vector3.UP * lift)
	_model.update(delta)
	if _time < _next_arc or Battle.current == null or Battle.current.player == null:
		return
	_next_arc = _time + randf_range(0.25, 0.8)
	if global_position.distance_to(Battle.current.player.global_position) < 32.0:
		var side := 1.0 if randf() < 0.5 else -1.0
		var from := global_transform * Vector3(side * SIZE.x * 0.5, randf_range(0.4, 2.0), randf_range(-0.8, 0.8))
		Battle.current.effects.lightning(from, from + global_basis.x * side * randf_range(1.0, 2.2) + Vector3.DOWN * randf_range(0.2, 1.0), COLOR, 0.025, 0.12)

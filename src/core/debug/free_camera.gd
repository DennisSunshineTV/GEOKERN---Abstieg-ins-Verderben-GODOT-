class_name FreeCamera
extends Camera3D
## Freie Kamera zum Begutachten von Leveln. Nutzt dieselbe Eingabekette wie das Spiel.

@export var speed := 9.0
@export var sprint_factor := 2.5
## Höher = direkter. Bildratenunabhängig gedämpft.
@export var responsiveness := 12.0

var _velocity := Vector3.ZERO


func _ready() -> void:
	# Bewegt sich pro Bild statt pro Physikschritt und darf nicht interpoliert werden.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	var look := GameInput.consume_look_delta(delta)
	rotation.y = wrapf(rotation.y - look.x, -PI, PI)
	rotation.x = clampf(rotation.x - look.y, -1.45, 1.45)

	var move := GameInput.get_move_vector()
	var lift := Input.get_axis(InputActions.DODGE, InputActions.JUMP)
	var target := (basis * Vector3(move.x, 0.0, move.y) + Vector3.UP * lift) * speed
	if Input.is_action_pressed(InputActions.SPRINT):
		target *= sprint_factor
	_velocity = _velocity.lerp(target, 1.0 - exp(-responsiveness * delta))
	position += _velocity * delta

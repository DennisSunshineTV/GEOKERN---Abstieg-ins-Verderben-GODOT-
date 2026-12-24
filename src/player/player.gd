class_name Player
extends CharacterBody3D
## Spielfigur: Eingabe, Bewegung und Zustände. Das Aussehen liegt in [TavenModel].
##
## Der Körper selbst dreht sich nie. Die Blickrichtung steht in [member facing],
## damit Kollision und Bewegung unabhängig von der Darstellung bleiben.

signal jumped
signal landed(impact_speed: float)
signal dodged

enum State { GROUND, AIR, DODGE }

## Ab dieser Aufprallgeschwindigkeit vibriert das Gamepad. Normale Sprünge bleiben still.
const HARD_LANDING_SPEED := 17.0

@export var movement: PlayerMovement

@onready var model: TavenModel = $Model

var state := State.GROUND
## Blickrichtung als Gierwinkel. 0 = Richtung -Z.
var facing := 0.0
var is_sprinting := false
var is_aiming := false

var _jump_buffer := 0.0
var _dodge_buffer := 0.0
var _coyote := 0.0
var _dodge_time := 0.0
var _dodge_cooldown := 0.0
var _dodge_direction := Vector3.FORWARD
## True, solange ein eigener Sprung steigt. Nur dann wirkt das frühe Loslassen.
var _is_jump_rising := false
var _is_grounded := false
var _previous_facing := 0.0
var _step_offset := 0.0
var _previous_step_offset := 0.0
var _teleport_tick := -10


func _ready() -> void:
	floor_snap_length = movement.step_height
	facing = rotation.y
	rotation = Vector3.ZERO
	_previous_facing = facing
	landed.connect(_on_landed)
	dodged.connect(GameInput.rumble.bind(0.25, 0.0, 0.09))


# Ereignisse statt Abfrage: Kein Tastendruck geht zwischen zwei Physikschritten
# verloren, und was ein Menü verbraucht, löst hier nichts aus.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.JUMP):
		_jump_buffer = movement.input_buffer
	elif event.is_action_pressed(InputActions.DODGE):
		_dodge_buffer = movement.input_buffer
	elif event.is_action_pressed(InputActions.SPRINT):
		is_sprinting = true


func _physics_process(delta: float) -> void:
	_previous_facing = facing
	_previous_step_offset = _step_offset
	_step_offset *= exp(-16.0 * delta)
	_update_timers(delta)

	var stick := GameInput.get_move_vector()
	var wish := Vector3(stick.x, 0.0, stick.y).rotated(Vector3.UP, _get_camera_yaw())
	_update_modes(wish)

	if state == State.DODGE:
		_process_dodge(wish, delta)
	else:
		_process_move(wish, delta)
	_try_start_dodge(wish)
	_try_start_jump()
	_move(delta)


## Setzt die Figur ohne Übergang an eine neue Stelle.
func teleport(target: Transform3D) -> void:
	global_position = target.origin
	facing = target.basis.get_euler().y
	_previous_facing = facing
	velocity = Vector3.ZERO
	state = State.AIR
	_is_grounded = false
	is_sprinting = false
	_jump_buffer = 0.0
	_dodge_buffer = 0.0
	_step_offset = 0.0
	_previous_step_offset = 0.0
	_teleport_tick = Engine.get_physics_frames()
	reset_physics_interpolation()


## Position für das aktuell gezeichnete Bild.
func get_visual_position() -> Vector3:
	# Direkt nach einem Teleport liefert Godot hier noch die alte Position.
	if Engine.get_physics_frames() <= _teleport_tick + 2:
		return global_position
	return get_global_transform_interpolated().origin


## Blickrichtung für das aktuell gezeichnete Bild.
func get_visual_facing() -> float:
	return lerp_angle(_previous_facing, facing, Engine.get_physics_interpolation_fraction())


## Restlicher Höhenversatz nach einer Stufe. Glättet Treppen für Modell und Kamera.
func get_visual_step_offset() -> float:
	return lerpf(_previous_step_offset, _step_offset, Engine.get_physics_interpolation_fraction())


## Fortschritt der Rolle von 0 bis 1.
func get_dodge_progress() -> float:
	return clampf(_dodge_time / movement.dodge_duration, 0.0, 1.0)


func _update_timers(delta: float) -> void:
	_jump_buffer -= delta
	_dodge_buffer -= delta
	_coyote -= delta
	_dodge_cooldown -= delta


func _update_modes(wish: Vector3) -> void:
	is_aiming = state != State.DODGE and Input.is_action_pressed(InputActions.AIM)
	# Tastatur: halten. Gamepad: einmal drücken, gilt bis der Stick losgelassen wird.
	var is_held := Input.is_action_pressed(InputActions.SPRINT)
	if is_aiming or wish.length() < 0.5 \
			or (GameInput.device == GameInput.Device.KEYBOARD and not is_held):
		is_sprinting = false


func _process_move(wish: Vector3, delta: float) -> void:
	var speed := movement.run_speed
	if is_aiming:
		speed = movement.aim_speed
	elif is_sprinting:
		speed = movement.sprint_speed
	if state == State.GROUND:
		_set_horizontal(_get_ground_velocity(wish, speed, delta))
	else:
		_set_horizontal(_get_air_velocity(wish, speed, delta))
		_apply_gravity(delta)

	if is_aiming:
		_turn_towards(_get_camera_yaw(), movement.turn_rate, delta)
	elif not wish.is_zero_approx():
		_turn_towards(_yaw_of(wish),
				movement.turn_rate if state == State.GROUND else movement.air_turn_rate, delta)


func _get_ground_velocity(wish: Vector3, max_speed: float, delta: float) -> Vector3:
	var current := _get_horizontal()
	if wish.is_zero_approx():
		return current.move_toward(Vector3.ZERO, movement.deceleration * delta)
	var target := wish * max_speed
	var speed := current.length()
	if speed < 0.5:
		return current.move_toward(target, movement.acceleration * delta)
	if current.dot(target) < 0.0:
		return current.move_toward(target, movement.reverse_acceleration * delta)
	# Richtung und Tempo getrennt führen: Kurven kosten dadurch keinen Schwung.
	var direction := (current / speed).lerp(wish.normalized(),
			1.0 - exp(-movement.steering * delta)).normalized()
	var rate := movement.acceleration
	if speed > target.length():
		rate = movement.deceleration if target.length() < movement.run_speed * 0.9 \
				else movement.overspeed_deceleration
	return direction * move_toward(speed, target.length(), rate * delta)


func _get_air_velocity(wish: Vector3, max_speed: float, delta: float) -> Vector3:
	var current := _get_horizontal()
	if wish.is_zero_approx():
		return current.move_toward(Vector3.ZERO, movement.air_deceleration * delta)
	# Mitgenommener Schwung in Stickrichtung bleibt in der Luft erhalten.
	var direction := wish.normalized()
	var speed := maxf(max_speed * wish.length(), minf(current.dot(direction), movement.dodge_speed))
	return current.move_toward(direction * speed, movement.air_acceleration * delta)


func _apply_gravity(delta: float) -> void:
	var gravity := movement.get_gravity()
	var is_held := Input.is_action_pressed(InputActions.JUMP)
	if velocity.y <= 0.0:
		_is_jump_rising = false
	if _is_jump_rising and not is_held:
		gravity *= movement.short_jump_gravity_scale
	elif is_held and absf(velocity.y) < movement.apex_speed:
		gravity *= movement.apex_gravity_scale
	elif velocity.y < 0.0:
		gravity *= movement.fall_gravity_scale
	velocity.y = maxf(velocity.y - gravity * delta, -movement.max_fall_speed)


func _try_start_jump() -> void:
	if _jump_buffer <= 0.0 or _coyote <= 0.0:
		return
	if state == State.DODGE and get_dodge_progress() < movement.dodge_cancel_point:
		return
	velocity.y = movement.get_jump_velocity()
	state = State.AIR
	_is_grounded = false
	_is_jump_rising = true
	_jump_buffer = 0.0
	_coyote = 0.0
	jumped.emit()


func _try_start_dodge(wish: Vector3) -> void:
	if _dodge_buffer <= 0.0 or _dodge_cooldown > 0.0 or state != State.GROUND:
		return
	_dodge_direction = Vector3.FORWARD.rotated(Vector3.UP, facing) \
			if wish.is_zero_approx() else wish.normalized()
	_dodge_buffer = 0.0
	_dodge_time = 0.0
	state = State.DODGE
	dodged.emit()


func _process_dodge(wish: Vector3, delta: float) -> void:
	_dodge_time += delta
	var exit_speed := movement.run_speed * wish.length()
	var speed := lerpf(movement.dodge_speed, exit_speed,
			smoothstep(0.55, 1.0, get_dodge_progress()))
	_set_horizontal(_dodge_direction * speed)
	_turn_towards(_yaw_of(_dodge_direction), 30.0, delta)
	if not _is_grounded:
		_apply_gravity(delta)
	if _dodge_time >= movement.dodge_duration:
		_dodge_cooldown = movement.dodge_cooldown
		state = State.GROUND if _is_grounded else State.AIR


func _move(delta: float) -> void:
	var was_grounded := _is_grounded
	var fall_speed := -velocity.y
	var start_height := global_position.y
	if velocity.y <= 0.0:
		_try_step_up(delta)
	var stepped_height := global_position.y
	if state == State.GROUND:
		velocity.y = 0.0
	move_and_slide()

	_is_grounded = is_on_floor() and velocity.y <= 0.01
	if not _is_grounded and was_grounded and velocity.y <= 0.0:
		_is_grounded = _snap_to_floor()
	if _is_grounded:
		_coyote = movement.coyote_time
		if state == State.AIR:
			state = State.GROUND
			landed.emit(fall_speed)
		elif was_grounded:
			_absorb_step_down(global_position.y - stepped_height, delta)
	elif state == State.GROUND:
		state = State.AIR
	_step_offset -= stepped_height - start_height


## Hebt die Figur auf Stufen und knapp verfehlte Kanten, statt sie anstoßen zu lassen.
func _try_step_up(delta: float) -> void:
	var motion := _get_horizontal() * delta
	if motion.length() < 0.001:
		return
	var collision := KinematicCollision3D.new()
	if not test_move(global_transform, motion, collision) \
			or collision.get_normal().angle_to(Vector3.UP) <= floor_max_angle:
		return
	var raise := Vector3.UP * movement.step_height
	if test_move(global_transform, raise):
		return
	var above := global_transform.translated(raise)
	if test_move(above, motion):
		return
	var drop := _find_floor(above.translated(motion), motion.normalized())
	if drop >= 0.0:
		global_position.y += movement.step_height - drop + 0.002


## Hält die Figur beim Hinabgehen am Boden, wo Godots Einrasten an Kanten aussetzt.
func _snap_to_floor() -> bool:
	var drop := _find_floor(global_transform, _get_horizontal().normalized())
	if drop < 0.0:
		return false
	global_position.y -= drop
	velocity.y = 0.0
	return true


## Abstand zum begehbaren Boden unter [param from] oder -1.
##
## Genau auf einer Kante ist die Kontaktrichtung zufällig schräg. Deshalb zählt auch
## Boden, der erst knapp voraus in [param direction] eindeutig ist.
func _find_floor(from: Transform3D, direction: Vector3) -> float:
	var collision := KinematicCollision3D.new()
	var down := Vector3.DOWN * movement.step_height
	if not test_move(from, down, collision):
		return -1.0
	var drop := collision.get_travel().length()
	for ahead: float in [0.0, 0.04, 0.1]:
		var probe := from.translated(direction * ahead)
		if test_move(probe, down, collision) \
				and collision.get_normal().angle_to(Vector3.UP) <= floor_max_angle:
			return drop
	return -1.0


## Das Einrasten am Boden springt an Stufenkanten. Den Sprung fängt die Darstellung ab.
func _absorb_step_down(height_change: float, delta: float) -> void:
	var slope_limit := _get_horizontal().length() * delta * tan(floor_max_angle) + 0.02
	if height_change < -slope_limit:
		_step_offset -= height_change


func _on_landed(impact_speed: float) -> void:
	if impact_speed > HARD_LANDING_SPEED:
		var strength := remap(impact_speed, HARD_LANDING_SPEED, movement.max_fall_speed, 0.3, 0.9)
		GameInput.rumble(strength * 0.5, strength, 0.16)


func _turn_towards(yaw: float, rate: float, delta: float) -> void:
	facing = lerp_angle(facing, yaw, 1.0 - exp(-rate * delta))


func _get_horizontal() -> Vector3:
	return Vector3(velocity.x, 0.0, velocity.z)


func _set_horizontal(value: Vector3) -> void:
	velocity.x = value.x
	velocity.z = value.z


func _get_camera_yaw() -> float:
	var camera := get_viewport().get_camera_3d()
	return camera.global_rotation.y if camera else 0.0


static func _yaw_of(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)

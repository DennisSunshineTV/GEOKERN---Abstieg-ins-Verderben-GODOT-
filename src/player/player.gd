class_name Player
extends CharacterBody3D
## Spielfigur: Eingabe, Bewegung und Zustände. Das Aussehen liegt in [TavenModel].
##
## Der Körper selbst dreht sich nie. Die Blickrichtung steht in [member facing],
## damit Kollision und Bewegung unabhängig von der Darstellung bleiben.

signal jumped
signal landed(impact_speed: float)
signal dodged
## [param local] ist die Richtung des Treffers aus Sicht der Figur.
signal hurt(local: Vector3, strength: float)

enum State { GROUND, AIR, DODGE }
## Ganzkörperanimationen, die Kampf und Laufen unterbrechen.
enum Action { NONE, INTERACT, VICTORY }

## In diesem Abschnitt der Rolle gehen Treffer ins Leere.
const DODGE_SAFE := Vector2(0.02, 0.78)
## Unverwundbar nach einem Treffer, damit Salven nicht auf einmal zählen.
const HURT_PAUSE := 0.22

## Ab dieser Aufprallgeschwindigkeit vibriert das Gamepad. Normale Sprünge bleiben still.
const HARD_LANDING_SPEED := 17.0

@export var movement: PlayerMovement
@export var model: TavenModel
@export var health: Health
@export var combat: PlayerCombat

var state := State.GROUND
## Blickrichtung als Gierwinkel. 0 = Richtung -Z.
var facing := 0.0
var is_sprinting := false
## Einmal drücken schaltet ein, noch einmal wieder aus. Rennen beendet es auch.
var is_sneaking := false
var is_aiming := false
## Die Kamera sitzt gerade in den Augen der Figur (siehe [PlayerCamera]).
var is_first_person := false
var action := Action.NONE
## Aus während Zwischensequenzen und nach einer Niederlage.
var is_controllable := true
## Am Boden nach einer Niederlage.
var is_down := false
## Nach dem Sieg über den Boss kann der Figur nichts mehr passieren.
var is_protected := false
## Von Verbesserungen und dem Schwierigkeitsgrad gesetzt.
var damage_taken_scale := 1.0
## Hilfe nach mehreren Niederlagen im selben Level, siehe [LevelDirector].
var assist_scale := 1.0
## Ab hier von Verbesserungen gesetzt (siehe [Upgrades]).
var dodge_cooldown_scale := 1.0
var fall_damage_scale := 1.0
## Zusätzliche Reichweite des Kernmagneten in Metern.
var pickup_range := 0.0
## Anteil zusätzlicher Energiekerne.
var core_bonus := 0.0
var crate_bonus := 0
var healing_scale := 1.0
var healing_luck := 1.0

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
var _hurt_pause := 0.0
var _push := Vector3.ZERO
var _was_holding := false
## Vor diesem Objekt wurde die Taste gedrückt. Treffer oder eine Landung unterbrechen das
## Halten nur, neu drücken muss man nicht.
var _held_item: Interactable


func _ready() -> void:
	floor_snap_length = movement.step_height
	facing = rotation.y
	rotation = Vector3.ZERO
	_previous_facing = facing
	landed.connect(_on_landed)
	health.rescued.connect(_on_rescued)
	dodged.connect(GameInput.rumble.bind(0.25, 0.0, 0.09))
	dodged.connect(func() -> void:
		Sound.play_ui(&"dodge", -9.0, 0.08)
		_raise_dust(0.45))
	jumped.connect(Sound.play_ui.bind(&"jump", -13.0, 0.08))
	health.died.connect(_on_died)


# Ereignisse statt Abfrage: Kein Tastendruck geht zwischen zwei Physikschritten
# verloren, und was ein Menü verbraucht, löst hier nichts aus.
func _unhandled_input(event: InputEvent) -> void:
	if not is_controllable:
		return
	if event.is_action_pressed(InputActions.JUMP):
		_jump_buffer = movement.input_buffer
	elif event.is_action_pressed(InputActions.DODGE):
		_dodge_buffer = movement.input_buffer
	elif event.is_action_pressed(InputActions.SPRINT):
		is_sprinting = true
		is_sneaking = false
	elif event.is_action_pressed(InputActions.SNEAK):
		is_sneaking = not is_sneaking
		is_sprinting = false


func _physics_process(delta: float) -> void:
	_previous_facing = facing
	_previous_step_offset = _step_offset
	_step_offset *= exp(-16.0 * delta)
	_update_timers(delta)

	_update_interaction(delta)
	var stick := GameInput.get_move_vector() if is_controllable and action == Action.NONE else Vector2.ZERO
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
	is_sneaking = false
	_jump_buffer = 0.0
	_dodge_buffer = 0.0
	_step_offset = 0.0
	_previous_step_offset = 0.0
	_teleport_tick = Engine.get_physics_frames()
	reset_physics_interpolation()


## Nimmt einen Treffer entgegen. Liefert false, wenn die Figur ihm entgeht.
func take_hit(hit: Hit) -> bool:
	if is_down or is_protected or not is_controllable or _hurt_pause > 0.0:
		return false
	if state == State.DODGE and get_dodge_progress() > DODGE_SAFE.x and get_dodge_progress() < DODGE_SAFE.y:
		return false
	if combat.shield_time > 0.0:
		Sound.play_ui(&"shield_hit", -6.0, 0.1)
		Battle.current.effects.flare(hit.position, 0.7, Color(0.2, 0.95, 0.9), 0.15)
		return true
	if hit.damage <= 0.0:
		return true
	var amount := hit.damage * damage_taken_scale * assist_scale
	_hurt_pause = HURT_PAUSE
	var strength := clampf(amount / 30.0, 0.15, 1.0)
	push(Vector3(hit.direction.x, 0.0, hit.direction.z).normalized() * hit.force)
	Battle.current.camera.add_shake(0.15 + strength * 0.4)
	GameInput.rumble(0.3 + strength * 0.5, 0.2 + strength * 0.7, 0.12 + strength * 0.15)
	Sound.play_ui(&"hurt", -4.0 + strength * 3.0, 0.08)
	hurt.emit(hit.direction.rotated(Vector3.UP, -facing), strength)
	health.hurt(amount)
	return true


## Der Notfallkern zündet: kurzer Schutz und Luft zum Atmen.
func _on_rescued() -> void:
	_hurt_pause = 1.2
	combat.burst(5.0, 30.0)
	Sound.play_ui(&"shield_on")
	GameInput.rumble(0.8, 1.0, 0.4)


## Stößt die Figur weg. Der Schwung klingt von selbst ab.
func push(impulse: Vector3) -> void:
	if state != State.DODGE:
		velocity += impulse


## Schiebt die Figur sanft aus einem Gegner heraus.
func separate(center: Vector3, distance: float) -> void:
	var offset := global_position - center
	offset.y = 0.0
	var overlap := distance - offset.length()
	if overlap > 0.0:
		_push += (offset.normalized() if offset.length() > 0.01 else Vector3.BACK) * overlap


## Zieht die Figur ein Stück mit, zum Beispiel durch Sog. Gilt für einen Physikschritt.
func drag(shift: Vector3) -> void:
	if state != State.DODGE:
		_push += shift


## Katapultiert die Figur, zum Beispiel von einem Sprungfeld.
func launch(new_velocity: Vector3) -> void:
	velocity = new_velocity
	state = State.AIR
	_is_grounded = false
	_is_jump_rising = false
	_coyote = 0.0
	jumped.emit()


## Bringt die Figur nach einer Niederlage zurück ins Spiel.
func revive() -> void:
	is_down = false
	is_controllable = true
	action = Action.NONE
	health.refill()
	combat.refill()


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
## Steht die Figur auf dem Boden? is_on_floor() allein genügt nicht, weil die Figur
## Stufen und Kanten selbst ausgleicht.
func is_grounded() -> bool:
	return _is_grounded


func get_visual_step_offset() -> float:
	return lerpf(_previous_step_offset, _step_offset, Engine.get_physics_interpolation_fraction())


## Fortschritt der Rolle von 0 bis 1.
func get_dodge_progress() -> float:
	return clampf(_dodge_time / movement.dodge_duration, 0.0, 1.0)


## Hört man die Schritte? Schleichen und Stehen sind lautlos.
func is_loud() -> bool:
	return not is_sneaking and _get_horizontal().length() > 0.8


func _update_timers(delta: float) -> void:
	_jump_buffer -= delta
	_dodge_buffer -= delta
	_coyote -= delta
	_dodge_cooldown -= delta
	_hurt_pause -= delta


func _update_modes(wish: Vector3) -> void:
	is_aiming = is_controllable and action == Action.NONE and state != State.DODGE \
			and Input.is_action_pressed(InputActions.AIM)
	# Tastatur: halten. Gamepad: einmal drücken, gilt bis der Stick losgelassen wird.
	var is_held := Input.is_action_pressed(InputActions.SPRINT)
	if is_aiming or wish.length() < 0.5 \
			or (GameInput.device == GameInput.Device.KEYBOARD and not is_held):
		is_sprinting = false


func _process_move(wish: Vector3, delta: float) -> void:
	var speed := movement.run_speed
	if is_sneaking and state == State.GROUND:
		speed = movement.sneak_speed
	elif is_aiming:
		speed = movement.aim_speed
	elif is_sprinting:
		speed = movement.sprint_speed
	if state == State.GROUND:
		_set_horizontal(_get_ground_velocity(wish, speed, delta))
	else:
		_set_horizontal(_get_air_velocity(wish, speed, delta))
		_apply_gravity(delta)

	if is_aiming or is_first_person or combat.is_in_stance():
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
		_dodge_cooldown = movement.dodge_cooldown * dodge_cooldown_scale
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
	if not _push.is_zero_approx():
		move_and_collide(_push.limit_length(0.12))
		_push = Vector3.ZERO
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


## Bedienen: Taste halten, die Figur bleibt dabei stehen.
func _update_interaction(delta: float) -> void:
	Interactable.update_focus(global_position)
	var item := Interactable.focused
	var is_pressed := Input.is_action_pressed(InputActions.INTERACT)
	if not is_pressed:
		_held_item = null
	elif not _was_holding:
		_held_item = item
	_was_holding = is_pressed
	if item and item == _held_item and is_controllable and state == State.GROUND:
		action = Action.INTERACT
		var offset := item.global_position - global_position
		_turn_towards(_yaw_of(offset), 14.0, delta)
		if not item.hold(delta):
			action = Action.NONE
			_held_item = null
	elif action == Action.INTERACT:
		action = Action.NONE
		if item:
			item.progress = 0.0


func _on_died() -> void:
	is_down = true
	is_controllable = false
	action = Action.NONE


func _on_landed(impact_speed: float) -> void:
	if impact_speed > 3.0:
		Sound.play_ui(&"land", remap(minf(impact_speed, 14.0), 3.0, 14.0, -20.0, -6.0), 0.08)
		_raise_dust(0.35 + impact_speed * 0.03)
	if impact_speed > HARD_LANDING_SPEED:
		var strength := remap(impact_speed, HARD_LANDING_SPEED, movement.max_fall_speed, 0.3, 0.9)
		GameInput.rumble(strength * 0.5, strength, 0.16)


func _raise_dust(dust_size: float) -> void:
	if Battle.current:
		Battle.current.effects.dust(global_position, dust_size)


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

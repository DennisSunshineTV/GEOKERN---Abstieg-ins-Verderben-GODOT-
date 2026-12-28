class_name PlayerCamera
extends Camera3D
## Dynamische Verfolgerkamera.
##
## Reihenfolge je Bild: Blickrichtung (Eingabe, Automatik), Drehpunkt (folgt der
## Figur), Entfernung (Kollision), Wirkung (Sichtfeld, Erschütterung).
## In der Ich-Ansicht ([constant Settings.CAMERA_VIEW]) sitzt sie stattdessen in Tavens Augen.

@export_group("Position")
@export var distance := 5.0
@export var pivot_height := 1.5
## Versatz nach rechts, damit die Figur nicht hinter dem Fadenkreuz steht.
@export var shoulder := 0.8
@export var default_pitch := -0.22
@export var pitch_limits := Vector2(-1.25, 0.7)

@export_group("Folgen")
## Alle Raten in 1/s: höher = direkter.
@export var follow_rate := 16.0
@export var ground_height_rate := 8.0
## Anteil der Sprunghöhe, den die Kamera mitgeht. Niedrig = ruhiges Bild.
@export_range(0.0, 1.0) var jump_follow := 0.3
## So viele Sekunden Laufweg blickt die Kamera voraus.
@export var look_ahead_time := 0.11

@export_group("Automatik")
## Pause nach manueller Drehung, bevor die Automatik wieder eingreift.
@export var auto_delay := 0.9
@export var auto_turn_speed := 1.05
@export var recenter_rate := 9.0

@export_group("Zielen")
@export var aim_distance := 2.4
@export var aim_shoulder := 0.55
@export var aim_fov := 50.0
@export var aim_sensitivity := 0.6
@export var aim_rate := 11.0

@export_group("Wirkung")
@export var base_fov := 65.0
@export var sprint_fov := 72.0
@export var shake_offset := 0.16
@export var shake_roll := 0.035

## Näher als der erste Wert ist die Figur ganz ausgeblendet, ab dem zweiten ganz sichtbar.
const FADE_RANGE := Vector2(0.65, 1.25)
const PULL_IN_RATE := 9.0
const EASE_OUT_RATE := 3.0
## So viele Sekunden Laufweg voraus wird geprüft, ob neben der Figur Platz ist.
const SHOULDER_LOOKOUT := 0.25
## Zielhilfe am Gamepad: Kegel, Verlangsamung und sanfter Zug zum Ziel.
const ASSIST_CONE := 0.13
const ASSIST_SLOWDOWN := 0.55
const ASSIST_PULL := 2.4
## Ich-Ansicht: Augenhöhe im Stand, am tiefsten Punkt der Rolle und nach einer Niederlage.
const EYE_HEIGHT := 1.66
const EYE_HEIGHT_DODGE := 0.95
const EYE_HEIGHT_DOWN := 0.6
const EYE_RATE := 18.0
const EYE_PITCH_LIMITS := Vector2(-1.45, 1.4)

var target: Player

var _probe := CameraProbe.new()
var _yaw := 0.0
var _pitch := 0.0
var _pivot := Vector3.ZERO
var _look_ahead := Vector3.ZERO
## Höhe des zuletzt betretenen Bodens. Bezug für ruhige Sprünge.
var _ground_height := 0.0
var _distance := 0.0
## Aktueller Versatz über die Schulter. Neben Wänden kleiner als gewünscht.
var _side := 0.0
var _aim := 0.0
var _since_manual := 0.0
var _is_recentering := false
var _trauma := 0.0
var _time := 0.0
var _recoil := 0.0
var _is_cinematic := false
var _is_first_person := false
var _eye_height := EYE_HEIGHT


func _ready() -> void:
	# Bewegt sich pro Bild und liest dafür die interpolierte Position der Figur.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	target.landed.connect(_on_target_landed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.CAMERA_RESET) and not target.is_aiming:
		_is_recentering = true


func _process(delta: float) -> void:
	_time += delta
	if _is_cinematic:
		return
	_aim = lerpf(_aim, 1.0 if target.is_aiming else 0.0, _blend(aim_rate, delta))
	_update_view()
	_update_manual_look(delta)
	if _is_recentering:
		_recenter(delta)
	elif _can_assist():
		_assist(delta)
	if _is_first_person:
		_update_eye(delta)
	else:
		_update_pivot(delta)
		_update_distance(delta)
	_update_effects(delta)


## Stellt die Kamera ohne Übergang hinter die Figur.
func snap_to_target() -> void:
	_update_view()
	_yaw = target.facing
	_pitch = _get_rest_pitch()
	_eye_height = EYE_HEIGHT
	_look_ahead = Vector3.ZERO
	_ground_height = target.global_position.y
	_pivot = target.global_position + Vector3.UP * pivot_height
	_distance = distance
	_side = shoulder
	_aim = 0.0
	_trauma = 0.0
	_is_recentering = false
	if _is_first_person:
		_update_eye(0.0)
	else:
		_update_distance(0.0)


## Rückstoß: hebt das Bild kurz an und kehrt zurück.
func add_recoil(strength: float) -> void:
	_recoil = minf(_recoil + strength * 0.02, 0.06)


## Während einer Zwischensequenz steuert diese die Kamera selbst.
func set_cinematic(active: bool) -> void:
	_is_cinematic = active
	if not active:
		fov = base_fov
		h_offset = 0.0
		v_offset = 0.0
		snap_to_target()


## Erschüttert das Bild. [param strength] von 0 bis 1, mehrere Stöße addieren sich.
func add_shake(strength: float) -> void:
	_trauma = minf(_trauma + strength, 1.0)


func _update_manual_look(delta: float) -> void:
	var look := GameInput.consume_look_delta(delta) * lerpf(1.0, aim_sensitivity, _aim)
	_since_manual += delta
	if GameInput.device != GameInput.Device.KEYBOARD:
		look = _assist_aim(look, delta)
	if look.length_squared() > 0.0000001:
		_since_manual = 0.0
		_is_recentering = false
	_yaw = wrapf(_yaw - look.x, -PI, PI)
	var limits := EYE_PITCH_LIMITS if _is_first_person else pitch_limits
	_pitch = clampf(_pitch - look.y, limits.x, limits.y)


## Bremst den Stick nahe an einem Ziel und zieht das Fadenkreuz sanft mit.
func _assist_aim(look: Vector2, delta: float) -> Vector2:
	if Battle.current == null or not Settings.get_bool(Settings.AIM_ASSIST) \
			or not (target.is_aiming or target.combat.is_in_stance()):
		return look
	var forward := -global_basis.z
	var goal := Battle.current.find_target(global_position, forward, ASSIST_CONE, 60.0)
	if goal == null:
		return look
	var offset: Vector3 = goal.get_aim_position() - global_position
	var yaw_error := angle_difference(_yaw, atan2(-offset.x, -offset.z))
	var pitch_error := atan2(offset.y, Vector2(offset.x, offset.z).length()) - _pitch
	var pull := ASSIST_PULL * delta * (1.0 if target.is_aiming else 0.6)
	return look * ASSIST_SLOWDOWN - Vector2(yaw_error, pitch_error) * pull


func _recenter(delta: float) -> void:
	_pitch = lerpf(_pitch, _get_rest_pitch(), _blend(recenter_rate, delta))
	if _is_first_person:
		# Die Figur blickt schon mit der Kamera, es bleibt nur die Neigung.
		_is_recentering = absf(_pitch - _get_rest_pitch()) > 0.01
		return
	_yaw = lerp_angle(_yaw, target.facing, _blend(recenter_rate, delta))
	_is_recentering = absf(angle_difference(_yaw, target.facing)) > 0.01


func _get_rest_pitch() -> float:
	return 0.0 if _is_first_person else default_pitch


## Mit der Maus lenkt man ständig selbst. Dort würde jede Automatik stören.
func _can_assist() -> bool:
	return Settings.get_bool(Settings.CAMERA_ASSIST) and not _is_first_person \
			and GameInput.device != GameInput.Device.KEYBOARD \
			and _since_manual > auto_delay and not target.is_aiming


## Dreht beim Laufen allmählich hinter die Figur und weg von nahen Wänden.
func _assist(delta: float) -> void:
	var velocity := Vector3(target.velocity.x, 0.0, target.velocity.z)
	var pace := clampf(velocity.length() / target.movement.run_speed, 0.0, 1.0)
	if pace < 0.1:
		return
	var ease_in := smoothstep(auto_delay, auto_delay + 0.6, _since_manual)
	# Der Sinus lässt die Kamera stehen, wenn die Figur gerade auf sie zuläuft.
	var side := sin(angle_difference(_yaw, atan2(-velocity.x, -velocity.z)))
	var turn := (side * auto_turn_speed + _probe.free_side * 0.8) \
			* Settings.get_float(Settings.LOOK_SENSITIVITY)
	_yaw += turn * pace * ease_in * delta
	_pitch = lerpf(_pitch, default_pitch, _blend(0.7 * pace * ease_in, delta))


## Übernimmt die eingestellte Ansicht, auch mitten im Spiel. Solange eine Zwischensequenz
## läuft, ist Taven auch bei Ich-Ansicht ganz zu sehen.
func _update_view() -> void:
	var wants_eye := Settings.get_int(Settings.CAMERA_VIEW) == Settings.View.FIRST_PERSON
	if _is_first_person and not wants_eye:
		# Aus dem Kopf heraus gleitet die Kamera zurück hinter die Figur.
		_pivot = target.get_visual_position() + Vector3.UP * pivot_height
		_ground_height = target.get_visual_position().y
		_look_ahead = Vector3.ZERO
		_distance = 0.0
		_side = 0.0
	_is_first_person = wants_eye
	target.is_first_person = wants_eye and is_current()
	target.model.set_first_person(target.is_first_person)


## Ich-Ansicht: ohne Verzögerung an der Figur. Nur Rolle und Niederlage senken den Blick.
func _update_eye(delta: float) -> void:
	_recoil *= exp(-11.0 * delta)
	var height := EYE_HEIGHT
	if target.is_down:
		height = EYE_HEIGHT_DOWN
	elif target.state == Player.State.DODGE:
		height = lerpf(EYE_HEIGHT, EYE_HEIGHT_DODGE, sin(PI * target.get_dodge_progress()))
	_eye_height = lerpf(_eye_height, height, _blend(EYE_RATE, delta))
	var feet := target.get_visual_position() + Vector3.UP * target.get_visual_step_offset()
	global_transform = Transform3D(Basis.from_euler(Vector3(_pitch + _recoil, _yaw, 0.0)),
			feet + Vector3.UP * _eye_height)

	# Der Übergang aus einer Zwischensequenz endet in Tavens Kopf.
	var view := get_viewport().get_camera_3d()
	var is_apart := view != null and view != self
	target.model.set_visibility(smoothstep(FADE_RANGE.x, FADE_RANGE.y,
			view.global_position.distance_to(global_position)) if is_apart else 1.0)


func _update_pivot(delta: float) -> void:
	var goal := target.get_visual_position()
	goal.y += target.get_visual_step_offset()
	var velocity := Vector3(target.velocity.x, 0.0, target.velocity.z)
	_look_ahead = _look_ahead.lerp(velocity * look_ahead_time * (1.0 - _aim), _blend(3.5, delta))

	var height_rate := ground_height_rate
	if target.state != Player.State.AIR:
		_ground_height = goal.y
	elif goal.y > _ground_height:
		goal.y = lerpf(_ground_height, goal.y, jump_follow)
	else:
		# Unterhalb der Absprunghöhe zählt Übersicht: schnell mitfallen.
		height_rate = remap(clampf(-target.velocity.y, 6.0, 26.0), 6.0, 26.0, 8.0, 20.0)
	goal.y += pivot_height
	_pivot.x = lerpf(_pivot.x, goal.x, _blend(follow_rate, delta))
	_pivot.z = lerpf(_pivot.z, goal.z, _blend(follow_rate, delta))
	_pivot.y = lerpf(_pivot.y, goal.y, _blend(height_rate, delta))


func _update_distance(delta: float) -> void:
	var space := get_world_3d().direct_space_state
	_recoil *= exp(-11.0 * delta)
	var orientation := Basis.from_euler(Vector3(_pitch + _recoil, _yaw, 0.0))
	# Vom Körper aus starten, der nie in einer Wand steckt. Nur so bleibt auch der
	# seitlich oder voraus verschobene Drehpunkt immer auf der richtigen Seite.
	var body := target.get_visual_position() + Vector3.UP * 1.4
	_update_side(space, body, orientation.x, delta)
	var pivot := _pivot + _look_ahead + orientation.x * _side
	pivot = _probe.slide(space, body, pivot - body)

	var wanted := lerpf(distance, aim_distance, _aim)
	_probe.update(space, body, pivot, orientation.z, wanted, delta)
	var rate := PULL_IN_RATE if _probe.soft_limit < _distance else EASE_OUT_RATE
	# Beim Zielen bestimmt der Übergang selbst das Tempo, sonst hinkt er nach.
	rate = lerpf(rate, 20.0, _aim)
	_distance = minf(lerpf(_distance, _probe.soft_limit, _blend(rate, delta)), _probe.hard_limit)
	global_transform = Transform3D(orientation, pivot + orientation.z * _distance)

	var head := body + Vector3.UP * 0.2
	target.model.set_visibility(smoothstep(FADE_RANGE.x, FADE_RANGE.y,
			global_position.distance_to(head)))


## Nimmt den Versatz zurück, bevor rechts eine Wand oder ein Türrahmen kommt. So springt
## das Bild nicht, wenn der Platz plötzlich fehlt.
func _update_side(space: PhysicsDirectSpaceState3D, body: Vector3, right: Vector3, delta: float) -> void:
	var wanted := lerpf(shoulder, aim_shoulder, _aim)
	var ahead := _probe.slide(space, body, Vector3(target.velocity.x, 0.0, target.velocity.z) * SHOULDER_LOOKOUT)
	var room := wanted
	for from: Vector3 in [body, ahead]:
		room = minf(room, _probe.slide(space, from, right * wanted).distance_to(from))
	_side = lerpf(_side, room, _blend(11.0 if room < _side or _aim > 0.1 else 4.0, delta))


func _update_effects(delta: float) -> void:
	var speed := Vector2(target.velocity.x, target.velocity.z).length()
	var rush := smoothstep(target.movement.run_speed * 1.05, target.movement.sprint_speed, speed)
	var wanted := lerpf(lerpf(base_fov, sprint_fov, rush), aim_fov, _aim)
	fov = lerpf(fov, wanted, _blend(lerpf(5.0, 14.0, _aim), delta))

	# Nur Versatz und Rollen: Die Laufrichtung hängt am Gierwinkel und bleibt ruhig.
	_trauma = maxf(_trauma - 1.7 * delta, 0.0)
	var power := _trauma * _trauma * Settings.get_float(Settings.CAMERA_SHAKE)
	h_offset = (sin(_time * 71.0) + sin(_time * 43.0 + 1.0)) * 0.5 * shake_offset * power
	v_offset = (sin(_time * 63.0 + 2.0) + sin(_time * 89.0)) * 0.5 * shake_offset * power
	if power > 0.0:
		rotate_object_local(Vector3.BACK, sin(_time * 53.0) * shake_roll * power)


func _on_target_landed(impact_speed: float) -> void:
	if impact_speed > Player.HARD_LANDING_SPEED:
		add_shake(remap(impact_speed, Player.HARD_LANDING_SPEED,
				target.movement.max_fall_speed, 0.35, 0.8))


## Anteil, um den sich ein Wert in diesem Bild annähert. Unabhängig von der Bildrate.
static func _blend(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)

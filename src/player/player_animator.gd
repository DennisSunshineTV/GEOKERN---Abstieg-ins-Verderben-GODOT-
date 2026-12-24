class_name PlayerAnimator
extends Node
## Berechnet Tavens Haltung in jedem Bild aus der tatsächlichen Bewegung.
##
## Der Schrittzyklus läuft über die zurückgelegte Strecke, nicht über die Zeit.
## Standfüße bewegen sich exakt gegen die Laufrichtung und rutschen deshalb nicht.

const FOOT_SPACING := 0.1
const ANKLE := TavenRig.ANKLE_HEIGHT
const GROUND_BLEND := 14.0
const AIR_BLEND := 11.0
const COLLIDER_RADIUS := 0.3

@export var player: Player
@export var model: TavenModel

var _time := 0.0
var _phase := 0.0
var _gait_weight := 0.0
var _air_weight := 0.0
var _tuck := 0.0
var _direction := Vector3.FORWARD
var _speed := 0.0
var _previous_velocity := Vector3.ZERO
var _ground_normal := Vector3.UP
var _previous_yaw := 0.0

var _pose := TavenPose.new()
var _gait := TavenPose.new()
var _air := TavenPose.new()
var _tucked := TavenPose.new()

var _landing := Spring.new(2.6, 0.5)
var _lean_forward := Spring.new(2.2, 0.75)
var _lean_side := Spring.new(2.2, 0.8)
var _coat_back := Spring.new(1.7, 0.45)
var _coat_left := Spring.new(1.9, 0.5)
var _coat_right := Spring.new(1.9, 0.5)
var _coat_spread := Spring.new(1.6, 0.5)
var _helmet_swing := Spring.new(1.5, 0.22)
var _helmet_side := Spring.new(1.7, 0.25)


func _ready() -> void:
	player.jumped.connect(_on_jumped)
	player.landed.connect(_on_landed)
	_build_tucked_pose()


func _process(delta: float) -> void:
	_time += delta
	var yaw := player.get_visual_facing()
	var local := player.velocity.rotated(Vector3.UP, -yaw)
	var horizontal := Vector3(local.x, 0.0, local.z)
	_update_motion(horizontal, delta)
	_update_weights(delta)
	_update_springs(yaw, local, delta)

	_build_idle_pose()
	_build_gait_pose()
	_pose.blend(_gait, _gait_weight)
	_apply_lean()
	_build_air_pose(local.y)
	_pose.blend(_air, _air_weight)
	_fit_to_ground()
	_pose.blend(_tucked, _tuck)

	var progress := player.get_dodge_progress()
	var tumble := 0.0
	if player.state == Player.State.DODGE:
		tumble = -TAU * smoothstep(0.02, 0.92, progress)
	var grounded := 1.0 - _air_weight
	model.set_root(yaw, player.get_visual_step_offset() - _get_slope_gap() * grounded, tumble, _tuck)
	# lerp statt slerp: Bei fast senkrechter Normale ist die Drehachse zu ungenau.
	model.apply_pose(_pose,
			Vector3.UP.lerp(_ground_normal, grounded * (1.0 - _tuck)).normalized())
	if player.state == Player.State.DODGE:
		model.rest_on_ground(smoothstep(0.0, 0.12, progress))
	_apply_cloth()


func _update_motion(horizontal: Vector3, delta: float) -> void:
	_speed = lerpf(_speed, horizontal.length(), 1.0 - exp(-18.0 * delta))
	if horizontal.length() > 0.3:
		# Über Winkel mischen, damit eine Kehrtwende nicht durch die Null läuft.
		var angle := lerp_angle(atan2(_direction.x, _direction.z),
				atan2(horizontal.x, horizontal.z), 1.0 - exp(-14.0 * delta))
		_direction = Vector3(sin(angle), 0.0, cos(angle))
	if player.state == Player.State.GROUND:
		_phase = fposmod(_phase + horizontal.length() * delta / _get_stride(_speed), 1.0)
	var normal := Vector3.UP
	if player.is_on_floor():
		normal = player.get_floor_normal().rotated(Vector3.UP, -player.get_visual_facing())
	_ground_normal = _ground_normal.lerp(normal, 1.0 - exp(-12.0 * delta)).normalized()


func _update_weights(delta: float) -> void:
	var ground_rate := 1.0 - exp(-GROUND_BLEND * delta)
	_gait_weight = lerpf(_gait_weight, smoothstep(0.15, 1.4, _speed), ground_rate)
	var is_airborne := player.state == Player.State.AIR
	_air_weight = lerpf(_air_weight, 1.0 if is_airborne else 0.0,
			1.0 - exp(-(AIR_BLEND if is_airborne else 20.0) * delta))
	if player.state == Player.State.DODGE:
		var progress := player.get_dodge_progress()
		_tuck = smoothstep(0.0, 0.16, progress) * (1.0 - smoothstep(0.72, 1.0, progress))
	else:
		_tuck = lerpf(_tuck, 0.0, 1.0 - exp(-22.0 * delta))


func _update_springs(yaw: float, local: Vector3, delta: float) -> void:
	var acceleration := (player.velocity - _previous_velocity) / maxf(delta, 0.0001)
	_previous_velocity = player.velocity
	acceleration = acceleration.rotated(Vector3.UP, -yaw).limit_length(60.0)
	var turn := clampf(angle_difference(_previous_yaw, yaw) / maxf(delta, 0.0001), -12.0, 12.0)
	_previous_yaw = yaw

	_landing.update(0.0, delta)
	_lean_forward.update(clampf(-acceleration.z * 0.006, -0.28, 0.24), delta)
	_lean_side.update(clampf(turn * _speed * 0.0042 - local.x * 0.012, -0.26, 0.26), delta)

	var flutter := sin(_time * 11.0) * 0.012 * _speed / 9.0
	var wind := clampf(-local.z * 0.075, -0.2, 0.75) + flutter
	var fall := clampf(-local.y * 0.05, -0.12, 0.75) * _air_weight
	_coat_back.update(0.05 + wind + fall, delta)
	# Seitliche Bahnen werden vom vorschwingenden Oberschenkel nach vorn geschoben.
	var left := model.get_thigh_pitch(TavenRig.Bone.THIGH_L)
	var right := model.get_thigh_pitch(TavenRig.Bone.THIGH_R)
	_coat_left.update(wind * 0.7 + fall * 0.5 - clampf(left, 0.0, 1.2) * 0.35, delta)
	_coat_right.update(wind * 0.7 + fall * 0.5 - clampf(right, 0.0, 1.2) * 0.35, delta)
	_coat_spread.update(0.04 + absf(turn) * 0.012 + fall * 0.7 + _speed * 0.008, delta)
	_helmet_swing.update(clampf(-local.z * 0.035 - acceleration.z * 0.006 + fall * 0.5, -0.5, 0.8), delta)
	_helmet_side.update(clampf(absf(turn) * 0.03 + 0.05, 0.0, 0.4), delta)


func _build_idle_pose() -> void:
	var breath := sin(_time * 1.7)
	var sway := sin(_time * 0.55)
	_pose.hips_offset = Vector3(0.012 * sway, -0.02 + breath * 0.003, 0.0)
	_pose.hips = Vector3(0.0, 0.06, -0.012 * sway)
	_pose.spine = Vector3(-0.02 + breath * 0.008, 0.03, 0.01 * sway)
	_pose.chest = Vector3(0.03 + breath * 0.014, 0.03, 0.0)
	_pose.head = Vector3(-0.02 - breath * 0.01, -0.12 + sin(_time * 0.37) * 0.07, 0.0)
	_pose.arm_left = Vector3(0.02, 0.0, 0.17 + breath * 0.012)
	_pose.arm_right = Vector3(-0.03, 0.0, 0.17 + breath * 0.012)
	_pose.elbow_left = 0.3
	_pose.elbow_right = 0.34
	_pose.foot_left = Vector3(-0.135, ANKLE, -0.05)
	_pose.foot_right = Vector3(0.135, ANKLE, 0.05)
	_pose.foot_pitch_left = 0.0
	_pose.foot_pitch_right = 0.0


## Strecke eines ganzen Zyklus aus zwei Schritten. Höheres Tempo = längere Schritte.
func _get_stride(speed: float) -> float:
	return 0.85 + 0.33 * speed


func _build_gait_pose() -> void:
	var run := smoothstep(2.0, 5.2, _speed)
	var sprint := smoothstep(player.movement.run_speed * 1.05, player.movement.sprint_speed * 0.98, _speed)
	var forward := -_direction.z
	var duty := lerpf(lerpf(0.62, 0.35, run), 0.28, sprint)
	var cycle := TAU * _phase
	var swing := cos(cycle)

	# Beim Gehen ist der Körper in Standmitte am höchsten, beim Rennen am tiefsten.
	var bob := -cos(2.0 * (cycle - PI * duty)) * lerpf(-0.016, 0.036, run)
	_gait.hips_offset = Vector3(0.0, lerpf(-0.03, -0.075, run) + bob, 0.0)
	var twist := lerpf(0.08, 0.17, run) * swing * forward
	_gait.hips = Vector3((lerpf(-0.02, -0.13, run) - 0.05 * sprint) * forward, -twist, sin(cycle) * 0.035)
	_gait.spine = Vector3(-(lerpf(0.02, 0.13, run) + 0.1 * sprint) * forward, twist * 0.9, 0.0)
	_gait.chest = Vector3(-(lerpf(0.0, 0.07, run) + 0.05 * sprint) * forward, twist * 1.0, 0.0)
	_gait.head = Vector3((lerpf(0.02, 0.25, run) + 0.15 * sprint) * forward, -twist * 0.9, 0.0)

	var reach := lerpf(lerpf(0.36, 0.8, run), 1.0, sprint) * lerpf(0.45, 1.0, absf(forward))
	var elbow := lerpf(0.32, 1.5, run)
	_gait.arm_left = Vector3(-swing * reach - 0.12 * run, 0.25 * run, 0.15)
	_gait.arm_right = Vector3(swing * reach - 0.12 * run, 0.25 * run, 0.15)
	_gait.elbow_left = elbow - swing * 0.28 * run
	_gait.elbow_right = elbow + swing * 0.28 * run

	var left := _get_foot(_phase, -1.0, duty, run)
	var right := _get_foot(fposmod(_phase + 0.5, 1.0), 1.0, duty, run)
	_gait.foot_left = Vector3(left.x, left.y, left.z)
	_gait.foot_pitch_left = left.w
	_gait.foot_right = Vector3(right.x, right.y, right.z)
	_gait.foot_pitch_right = right.w


## Knöchelposition (xyz) und Fußneigung (w) an der Stelle [param phase] des Zyklus.
func _get_foot(phase: float, side: float, duty: float, run: float) -> Vector4:
	var forward := -_direction.z
	var stance := _get_stride(_speed) * duty
	var along: float
	var height := 0.0
	var pitch := 0.0
	var toe_off := lerpf(0.05, 0.085, run) * maxf(forward, 0.25)
	if phase < duty:
		var t := phase / duty
		along = stance * (0.5 - t)
		var push := smoothstep(0.55, 1.0, t)
		height = toe_off * push
		pitch = lerpf(0.2 * (1.0 - smoothstep(0.0, 0.18, t)), -0.65, push) * forward
	else:
		var t := (phase - duty) / (1.0 - duty)
		along = stance * (smoothstep(0.0, 1.0, t) - 0.5)
		var lift := lerpf(0.09, 0.33, run) * lerpf(0.5, 1.0, maxf(forward, 0.0))
		height = lift * sin(PI * pow(t, 0.72)) + toe_off * (1.0 - smoothstep(0.0, 0.6, t))
		pitch = lerpf(lerpf(-0.65, -1.15, run * sin(PI * minf(t * 1.6, 1.0))), 0.2,
				smoothstep(0.25, 0.95, t)) * forward
	along -= 0.09 * run
	var lateral := side * FOOT_SPACING * lerpf(1.0, 0.62, run * absf(forward))
	return Vector4(lateral + _direction.x * along, ANKLE + height, _direction.z * along, pitch)


func _apply_lean() -> void:
	_pose.hips_offset.y += _landing.value
	# Eintauchen beugt den Oberkörper mit, sonst wirkt die Landung steif.
	var crouch := clampf(-_landing.value, -0.1, 0.3)
	_pose.hips += Vector3(-_lean_forward.value * 0.4 - crouch * 0.6, 0.0, _lean_side.value * 0.5)
	_pose.spine += Vector3(-_lean_forward.value * 0.6 - crouch * 0.9, 0.0, _lean_side.value * 0.5)
	_pose.head.x += _lean_forward.value * 0.6 + crouch * 1.1
	_pose.head.z -= _lean_side.value * 0.6
	_pose.arm_left += Vector3(crouch * 0.6, 0.0, crouch * 1.4)
	_pose.arm_right += Vector3(crouch * 0.6, 0.0, crouch * 1.4)


func _build_air_pose(vertical_speed: float) -> void:
	var fall := smoothstep(5.0, -7.0, vertical_speed)
	var forward := clampf(_speed / player.movement.run_speed, 0.0, 1.0)
	var paddle := sin(_time * 9.0) * 0.12 * fall
	_air.hips_offset = Vector3(0, 0.02, 0)
	_air.hips = Vector3(lerpf(-0.08, 0.05, fall) - 0.1 * forward, 0.0, 0.0)
	_air.spine = Vector3(lerpf(0.02, -0.16, fall), 0.0, 0.0)
	_air.chest = Vector3(lerpf(0.06, -0.06, fall), 0.0, 0.0)
	_air.head = Vector3(lerpf(0.12, -0.14, fall), 0.0, 0.0)
	_air.arm_left = Vector3(lerpf(0.95, 0.3, fall) + paddle, 0.0, lerpf(0.3, 1.15, fall))
	_air.arm_right = Vector3(lerpf(-0.5, 0.2, fall) - paddle, 0.0, lerpf(0.4, 1.2, fall))
	_air.elbow_left = lerpf(1.25, 0.6, fall)
	_air.elbow_right = lerpf(0.8, 0.6, fall)
	_air.foot_left = Vector3(-0.11, lerpf(0.16, 0.2, fall), lerpf(0.32, 0.12, fall) * lerpf(0.5, 1.0, forward))
	_air.foot_right = Vector3(0.11, lerpf(0.34, 0.13, fall), lerpf(-0.2, -0.24, fall) * lerpf(0.7, 1.0, forward))
	_air.foot_pitch_left = lerpf(-0.9, -0.35, fall)
	_air.foot_pitch_right = lerpf(-0.35, 0.1, fall)


func _build_tucked_pose() -> void:
	_tucked.hips_offset = Vector3(0, -0.02, 0)
	_tucked.hips = Vector3(-0.1, 0, 0)
	_tucked.spine = Vector3(-0.55, 0, 0)
	_tucked.chest = Vector3(-0.5, 0, 0)
	_tucked.head = Vector3(-0.75, 0, 0)
	_tucked.arm_left = Vector3(1.05, 0, 0.12)
	_tucked.arm_right = Vector3(1.05, 0, 0.12)
	_tucked.elbow_left = 1.7
	_tucked.elbow_right = 1.7
	_tucked.foot_left = Vector3(-0.1, 0.62, -0.2)
	_tucked.foot_right = Vector3(0.1, 0.66, -0.17)
	_tucked.foot_pitch_left = -0.5
	_tucked.foot_pitch_right = -0.5


## Hebt oder senkt jeden Fuß auf die geneigte Bodenebene.
func _fit_to_ground() -> void:
	var weight := 1.0 - _air_weight
	_pose.foot_left.y += _get_plane_height(_pose.foot_left) * weight
	_pose.foot_right.y += _get_plane_height(_pose.foot_right) * weight
	var steepness := sqrt(maxf(1.0 - _ground_normal.y * _ground_normal.y, 0.0))
	_pose.hips_offset.y -= steepness * 0.09 * weight


func _get_plane_height(point: Vector3) -> float:
	return -(_ground_normal.x * point.x + _ground_normal.z * point.z) / _ground_normal.y


## Der Zylinder steht am Hang auf seiner Kante. So weit schwebt seine Mitte.
func _get_slope_gap() -> float:
	var steepness := sqrt(maxf(1.0 - _ground_normal.y * _ground_normal.y, 0.0))
	return COLLIDER_RADIUS * steepness / _ground_normal.y


func _apply_cloth() -> void:
	var bend := clampf(_coat_back.velocity * -0.05 + _coat_back.value * 0.35, -0.3, 0.6)
	var tucked := 1.0 - _tuck * 0.6
	model.set_coat(_coat_left.value * tucked, _coat_right.value * tucked,
			maxf(_coat_back.value, -0.05) * tucked, bend, _coat_spread.value)
	model.set_helmet(_helmet_swing.value, _helmet_side.value)


func _on_jumped() -> void:
	_landing.velocity += 1.4


func _on_landed(impact_speed: float) -> void:
	_landing.velocity -= clampf(impact_speed * 0.17, 0.3, 3.6)

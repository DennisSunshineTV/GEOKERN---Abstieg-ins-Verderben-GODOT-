class_name MechBoss
extends Boss
## Zweibeinige Maschine mit zwei Armen. Fäuste folgen Zielpunkten im Raum des Modells.

var hip_height := 3.0
var torso_height := 0.0
var shoulder := Vector3(1.9, 1.9, 0.0)
var arms: Array[Limb] = []
var arm_goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var arm_rate := 5.0
## Neigung und Drehung des Oberkörpers, positiv = nach hinten beziehungsweise links.
var lean := 0.0
var twist := 0.0
var crouch := 0.0
var rest_pose := Vector3(2.5, 1.7, -0.7)

var _arm_now: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _lean_now := 0.0
var _twist_now := 0.0
var _crouch_now := 0.0


## Legt Beine und Arme an. Längen wie im Modell.
func build_rig(legs: Vector2, arm_lengths: Vector2, hip_width: float, stance: float, ankle: float) -> void:
	walker = Walker.new()
	walker.step_length = hip_height * 0.62
	walker.step_time = 0.55
	walker.step_height = 0.55
	walker.ankle = ankle
	walker.bob = 0.12
	walker.sway = 0.16
	walker.stepped.connect(_on_step)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		walker.add_leg(Limb.new(model, "Leg%d" % k, legs.x, legs.y), Vector3(side * hip_width, 0, 0),
				Vector3(side * stance, 0, 0), Vector3(side * 0.25, 0.1, -1.0), k)
		arms.append(Limb.new(model, "Arm%d" % k, arm_lengths.x, arm_lengths.y))
		_arm_now[k] = _mirror(rest_pose, k)
	rest_arms()


func rest_arms(rate := 4.0) -> void:
	set_arms(_mirror(rest_pose, 0), _mirror(rest_pose, 1), rate)
	lean = 0.0
	twist = 0.0


func set_arms(left: Vector3, right: Vector3, rate := 6.0) -> void:
	arm_goal[0] = left
	arm_goal[1] = right
	arm_rate = rate


## Beide Fäuste heben und auf den Boden schlagen. Löst eine Druckwelle aus.
func slam(waves := 1, damage := 24.0, windup := 0.8) -> void:
	stop()
	var top := hip_height + 4.3
	set_arms(Vector3(-1.4, top, 0.5), Vector3(1.4, top, 0.5), 7.0)
	lean = 0.22
	var until := _time + windup
	Sound.play(&"charge", global_position)
	while _time < until:
		turn_to(get_player_direction(), 4.0)
		model.set_charge((1.0 - (until - _time) / windup) * 2.5)
		await ticked
	set_arms(Vector3(-0.9, 0.5, -3.4), Vector3(0.9, 0.5, -3.4), 26.0)
	lean = -0.55
	crouch = 0.7
	await wait(0.13)
	var at := global_position + get_forward() * 3.4
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 3.2, damage, 11.0)
	for k in waves:
		quake(at, damage * 0.7)
		await wait(0.5)
	model.set_charge(0.0)
	crouch = 0.0
	rest_arms()
	await wait(0.35)


## Faustschlag auf die Stelle, an der die Figur gerade steht.
func punch(side: int, reach := 7.0, damage := 22.0, windup := 0.65) -> void:
	stop()
	var draw_back := _mirror(Vector3(2.4, hip_height + 2.4, 1.6), side)
	arm_goal[side] = draw_back
	arm_rate = 8.0
	twist = -0.55 if side == 1 else 0.55
	var until := _time + windup
	while _time < until:
		turn_to(get_player_direction(), 5.0)
		await ticked
	var offset := get_player_position() - global_position
	offset.y = 0.0
	var at := global_position + offset.limit_length(reach)
	Battle.current.effects.mark(at, 2.5, 0.3, glow)
	await wait(0.2)
	arm_goal[side] = model.global_transform.affine_inverse() * (at + Vector3.UP * 0.7)
	arm_rate = 28.0
	twist = -twist
	lean = -0.35
	Sound.play(&"swing", global_position)
	await wait(0.12)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.5, damage, 12.0)
	Battle.current.effects.debris(at, Color(0.3, 0.29, 0.28), 1.3)
	Battle.current.effects.sparks(at + Vector3.UP * 0.3, Vector3.UP, glow, 1.4)
	Battle.current.shake_at(at, 0.4)
	Sound.play(&"slam", at, -3.0)
	await wait(0.3)
	rest_arms()


## Streicht mit einem Arm durch einen weiten Bogen.
func arm_sweep(side: int, reach := 7.5, damage := 22.0) -> void:
	stop()
	arm_goal[side] = _mirror(Vector3(4.2, 2.6, 0.8), side)
	arm_rate = 6.0
	twist = -0.8 if side == 1 else 0.8
	await charge_up(0.6)
	arm_goal[side] = _mirror(Vector3(-2.6, 1.1, -4.0), side)
	arm_rate = 15.0
	twist = -twist
	await wait(0.16)
	swipe(reach, 2.6, damage)
	await wait(0.3)
	rest_arms()


func _calm() -> void:
	super()
	crouch = 0.0
	rest_arms()


func _mirror(point: Vector3, side: int) -> Vector3:
	return Vector3(-point.x if side == 0 else point.x, point.y, point.z)


func _on_step(at: Vector3) -> void:
	Sound.play(&"step_heavy", at, -4.0, 0.08)
	Battle.current.shake_at(at, 0.1)


func _animate(delta: float) -> void:
	var soft := 1.0 - exp(-7.0 * delta)
	_lean_now = lerpf(_lean_now, lean, soft * 1.3)
	_twist_now = lerpf(_twist_now, twist, soft * 1.3)
	_crouch_now = lerpf(_crouch_now, crouch, soft * 1.5)
	var body := model.part("Body")
	var torso := model.part("Torso")
	body.position = Vector3(0, hip_height - _crouch_now + sin(_time * 1.6) * 0.03, 0) + walker.get_body_offset()
	body.rotation.y = _twist_now * 0.25
	torso.rotation = Vector3(_lean_now, _twist_now * 0.75, 0)
	if model.has_part("Head"):
		var pitch := clampf(atan2(get_player_position().y + 1.0 - hip_height - 3.0, maxf(get_player_distance(), 3.0)), -0.7, 0.2)
		model.part("Head").rotation = Vector3(pitch * 0.7 - _lean_now * 0.6, -_twist_now * 0.6, 0)
	walker.apply(model.global_transform, body.transform)
	var frame := body.transform * torso.transform
	for k in 2:
		_arm_now[k] = _arm_now[k].lerp(arm_goal[k], 1.0 - exp(-arm_rate * delta))
		var side := -1.0 if k == 0 else 1.0
		arms[k].solve(frame * _mirror(shoulder, k), _arm_now[k], Vector3(side * 0.9, -0.25, 0.7))
		arms[k].align_foot()

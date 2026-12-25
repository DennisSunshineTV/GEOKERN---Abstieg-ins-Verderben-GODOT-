extends SpiderBoss
## Level 3: Schachtjäger. Schnell, springt zwischen den Wänden und schlägt mit zwei Armen.

var _arms: Array[Limb] = []
var _arm_goal: Array[Vector3] = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]
var _arm_now: Array[Vector3] = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]
var _arm_rate := 5.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/shaft_hunter.scn")


func _setup() -> void:
	display_name = "SCHACHTJÄGER"
	epithet = "Das Auge in der Dunkelheit"
	speed = 6.2
	acceleration = 18.0
	turn_rate = 4.0
	body_radius = 1.5
	aim_height = 2.2
	ride_height = 2.1
	build_legs(4, 1.45, 1.75, Vector2(0.9, 1.0), Vector2(2.3, 2.0), 0.16, 60, 145)
	for k in 2:
		_arms.append(Limb.new(model, "Arm%d" % k, 1.9, 2.1))
	add_weak_point("Head", 0.55, Vector3(0, 0, -0.65), 1.7)
	add_zone("Body", Vector3(2.2, 1.7, 2.8), Vector3(0, 0.1, 0.5))


func _calm() -> void:
	super()
	_arm_rate = 5.0
	_arm_goal = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]


func _fight() -> void:
	await circle(1.8, 10.0)
	for k in 1 + phase:
		await _claw(k % 2)
	await circle(1.0, 12.0)
	await leap_to_player(8.0, 0.95, 3.6)
	if phase > 0:
		await leap_to_player(9.0, 0.8, 3.6)
	await track(0.7)
	match randi() % 3:
		0:
			await volley(["Head"], 8 + phase * 4, 0.1, 24.0, 8.0)
		1:
			await sweep_beam("Head", 1.7, 1.5 - phase * 0.2)
		2:
			for k in 2 + phase:
				fan(_at("Head"), 8, 1.5, 17.0)
				await track(0.45)
	if phase == 1:
		await summon([DroneEnemy, DroneEnemy], 3)
	elif phase == 2:
		await _vanish()
	await track(0.5)


## Klettert blitzschnell nach oben und stürzt sich von anderer Stelle herab.
func _vanish() -> void:
	for k in 2:
		Battle.current.effects.warp(get_aim_position(), glow, 2.0)
		Sound.play(&"leap", global_position)
		model.visible = false
		is_invulnerable = true
		await wait(0.8)
		var spot := _in_arena(get_player_position() + get_player().velocity * 0.3)
		Battle.current.effects.mark(spot, 3.6, 0.8, glow)
		await wait(0.8)
		global_position = spot
		reset_physics_interpolation()
		walker.reset()
		model.visible = true
		is_invulnerable = false
		crouch = 0.9
		Battle.current.hurt_sphere(Hit.Team.ENEMY, spot + Vector3.UP * 0.5, 3.6, 24.0, 10.0)
		quake(spot, 14.0)
		await wait(0.4)
		crouch = 0.0


func _claw(side: int) -> void:
	await approach(5.0, 1.6, 1.2)
	_arm_rate = 9.0
	_arm_goal[side] = Vector3((-1.0 if side == 0 else 1.0) * 1.6, 4.4, 0.4)
	lean = 0.25
	await charge_up(0.45)
	var at := global_position + (get_player_position() - global_position).limit_length(5.5)
	_arm_rate = 26.0
	_arm_goal[side] = model.global_transform.affine_inverse() * (at + Vector3.UP * 0.3)
	lean = -0.25
	Sound.play(&"swing", global_position)
	await wait(0.12)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.4, 2.2, 19.0, 10.0)
	Battle.current.effects.sparks(at, Vector3.UP, glow, 1.2)
	Sound.play(&"slam", at, -6.0)
	await wait(0.25)
	lean = 0.0
	_arm_rate = 5.0
	_arm_goal[side] = Vector3((-1.0 if side == 0 else 1.0) * 1.9, 1.2, -2.4)


func _animate_body(delta: float, body: Node3D) -> void:
	model.part("Head").rotation = Vector3(sin(_time * 1.1) * 0.08, sin(_time * 0.7) * 0.25, sin(_time * 0.9) * 0.15)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var idle := Vector3(0, sin(_time * 2.0 + k * 2.0) * 0.25, 0)
		_arm_now[k] = _arm_now[k].lerp(_arm_goal[k] + idle, 1.0 - exp(-_arm_rate * delta))
		_arms[k].solve(body.transform * Vector3(side * 0.85, 0.4, -0.5), _arm_now[k], Vector3(side * 0.8, 1.0, 0.2))
		_arms[k].align_foot()

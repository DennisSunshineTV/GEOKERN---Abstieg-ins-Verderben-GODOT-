extends MechBoss
## Level 17: Kernwächter. Duellant hinter sechs kreisenden Wabensegmenten.

var _shield: OrbitShield


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/core_guardian.scn")


func _setup() -> void:
	display_name = "KERNWÄCHTER"
	epithet = "Die letzte Tür hat einen Willen"
	glow = Color(1.0, 0.68, 0.18)
	speed = 5.4
	acceleration = 20.0
	turn_rate = 4.0
	body_radius = 1.4
	aim_height = 4.6
	hip_height = 3.2
	shoulder = Vector3(1.6, 1.8, 0)
	rest_pose = Vector3(2.0, 2.3, -0.8)
	build_rig(Vector2(1.65, 1.7), Vector2(1.4, 1.4), 0.6, 0.9, 0.3)
	walker.step_time = 0.36
	add_weak_point("Torso", 0.6, Vector3(0, 1.6, -0.75), 1.6)
	add_zone("Torso", Vector3(2.6, 1.9, 1.4), Vector3(0, 1.4, 0), 0.7)
	add_zone("Head", Vector3(0.8, 1.0, 0.9), Vector3(0, 0.4, 0), 1.2)
	for k in 2:
		add_zone("Leg%dLower" % k, Vector3(0.8, 1.8, 0.8), Vector3(0, -0.85, 0), 0.5)
	_shield = OrbitShield.new(self, 4)
	_shield.radius = 5.4
	add_child(_shield)


func _fight() -> void:
	_shield.is_open = false
	_shield.spin_speed = 0.8 + phase * 0.35
	await circle(1.4, 12.0)
	for k in 2 + phase:
		await _dash_strike(k % 2)
	_shield.is_open = true
	await track(0.7)
	match randi() % 3:
		0:
			for k in 3 + phase:
				fan(_at("Torso") + Vector3.UP * 1.6, 8 + phase * 2, 1.5, 17.0, 10.0)
				await track(0.4)
		1:
			await slam(2 + phase, 25.0, 0.6)
		2:
			await sweep_beam("Head", 2.4, 1.6, 22.0)
	if phase > 0:
		for k in 2:
			burst(_at("Torso") + Vector3.UP * 1.6, 22, 12.0, 9.0, k * 0.14)
			await track(0.5)
	if phase == 2:
		await leap_to_player(9.0, 0.9, 4.2, 26.0)
		await spiral("Head", 5, 3.0, 0.13, 10.5)
	await track(0.6)


## Gleitet blitzschnell heran und schlägt zu.
func _dash_strike(side: int) -> void:
	await charge_up(0.4)
	var direction := get_player_direction()
	var from := global_position
	var length := maxf(get_player_distance() - 4.0, 0.0)
	Sound.play(&"leap", global_position)
	var until := _time + 0.5
	while _time < until and global_position.distance_to(from) < length:
		velocity.x = direction.x * 24.0
		velocity.z = direction.z * 24.0
		_wish = direction * 24.0
		await ticked
	stop()
	velocity = Vector3.ZERO
	await punch(side, 6.0, 21.0, 0.3)

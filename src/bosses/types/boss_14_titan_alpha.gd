extends SpiderBoss
## Level 14: Titan Alpha. Langsam und gewaltig, sein Reaktor ist Waffe und Schwachstelle.

var _core_spin := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/titan_alpha.scn")


func _setup() -> void:
	display_name = "TITAN ALPHA"
	epithet = "Prototyp einer vergessenen Armee"
	glow = Color(1.0, 0.7, 0.15)
	speed = 2.6
	turn_rate = 1.5
	body_radius = 3.0
	aim_height = 3.6
	ride_height = 3.7
	build_legs(4, 2.1, 2.4, Vector2(2.4, 2.0), Vector2(4.0, 3.2), 0.6, 50, 130)
	walker.step_time = 0.6
	add_weak_point("Core", 1.3, Vector3(0, 0, -0.1), 1.35)
	add_zone("Body", Vector3(5.6, 3.0, 5.0), Vector3(0, 0.4, 0.4), 0.4)
	for k in 4:
		add_zone("Leg%dLower" % k, Vector3(1.2, 2.4, 1.2), Vector3(0, -1.1, 0), 0.35)


func _get_toughness() -> float:
	return 1.1


func _fight() -> void:
	await approach(9.0, 2.4)
	if phase == 1:
		await eruption(_on_ground(global_position), 10, 2.0)
	elif phase == 2:
		for k in 3:
			await impulse("Core")
	await stomp(1 + phase, 20.0)
	await track(0.6, 2.4)
	match randi() % 3:
		0:
			await sweep_beam("Core", 2.2, 2.0 - phase * 0.25, 24.0)
		1:
			await spiral("Core", 3 + phase, 3.2)
		2:
			for k in 3 + phase:
				fan(_at("Core"), 9 + phase * 2, 1.7, 14.0, 10.0)
				await track(0.55, 2.4)
	await track(0.8, 2.4)
	if get_player_distance() < 9.0:
		await rush(14.0, 28.0, 0.9, 22.0)
	else:
		await bombard(3 + phase, 4 + phase, 2.4, 1.15, 0.5, 18.0)
	if phase > 0:
		if phase == 1:
			await summon([TrooperEnemy, BulwarkEnemy], 2)
		else:
			await summon([TurretEnemy, TurretEnemy], 2)
	await track(0.9, 2.4)


func _animate_body(delta: float, _body: Node3D) -> void:
	_core_spin += delta * (1.0 + model._charge * 2.0)
	model.part("Core").rotation.z = _core_spin

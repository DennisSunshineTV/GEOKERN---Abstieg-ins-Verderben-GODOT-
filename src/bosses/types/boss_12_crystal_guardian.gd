extends MechBoss
## Level 12: Kristallwächter. Lässt Kristalle aus dem Boden brechen und Splitter regnen.


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/crystal_guardian.scn")


func _setup() -> void:
	display_name = "KRISTALLWÄCHTER"
	epithet = "Älter als jede Stadt über ihm"
	glow = Color(0.72, 0.35, 1.0)
	speed = 3.4
	turn_rate = 2.8
	body_radius = 1.7
	aim_height = 4.6
	hip_height = 3.0
	shoulder = Vector3(1.9, 1.9, 0)
	build_rig(Vector2(1.6, 1.6), Vector2(1.7, 1.75), 0.75, 1.15, 0.3)
	add_weak_point("Torso", 0.7, Vector3(0, 1.4, -0.95))
	add_zone("Torso", Vector3(3.0, 2.0, 1.7), Vector3(0, 1.4, 0.1))
	add_zone("Head", Vector3(0.8, 1.0, 1.0), Vector3(0, 0.3, 0), 1.0)
	for k in 2:
		add_zone("Leg%dLower" % k, Vector3(0.9, 1.7, 0.9), Vector3(0, -0.8, 0), 0.4)


func _fight() -> void:
	await approach(7.0, 2.0)
	await arm_sweep(randi() % 2)
	if phase > 0:
		await encircle(1)
	await _shard_lines(1 + phase)
	await track(0.6)
	match randi() % 3:
		0:
			for k in 2 + phase:
				burst(_at("Torso") + Vector3.UP * 1.3, 16 + phase * 4, 10.0, 9.0, k * 0.2)
				await track(0.6)
		1:
			await minefield(8 + phase * 4, 9.0)
		2:
			await bombard(3 + phase, 4, 1.8, 1.0, 0.45, 16.0)
	await slam(1 + mini(phase, 1))
	if phase == 2:
		await spiral("Head", 4, 3.4, 0.13, 10.0)
	elif phase == 1:
		await summon([StalkerEnemy], 1)
	await track(0.7)


## Rammt die Arme in den Boden: Kristalle laufen in Reihen auf die Figur zu.
func _shard_lines(rows: int) -> void:
	set_arms(Vector3(-1.2, 7.0, 0), Vector3(1.2, 7.0, 0), 7.0)
	await charge_up(0.6)
	set_arms(Vector3(-1.2, 0.4, -2.8), Vector3(1.2, 0.4, -2.8), 24.0)
	lean = -0.5
	await wait(0.15)
	Sound.play(&"slam", global_position)
	Battle.current.shake_at(global_position, 0.4)
	for k in rows:
		eruption(global_position + get_forward() * 2.0, 9, 1.8, 18.0, 0.0, (k - (rows - 1) * 0.5) * 0.45)
	await wait(1.1)
	rest_arms()

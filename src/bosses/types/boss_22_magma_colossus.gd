extends MechBoss
## Level 22: Magmakoloss. Läuft auf den Fäusten, schleudert Lava und spaltet den Boden.


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/magma_colossus.scn")


func _setup() -> void:
	display_name = "MAGMAKOLOSS"
	epithet = "Der Strom trägt seinen Namen"
	glow = Color(1.0, 0.45, 0.08)
	speed = 4.2
	turn_rate = 2.6
	body_radius = 2.0
	aim_height = 3.8
	hip_height = 1.95
	shoulder = Vector3(1.85, 1.35, -0.6)
	rest_pose = Vector3(2.7, 0.9, -2.2)
	build_rig(Vector2(1.0, 1.05), Vector2(1.65, 1.6), 0.85, 1.2, 0.36)
	walker.step_length = 1.6
	walker.step_time = 0.4
	add_weak_point("Torso", 0.95, Vector3(0, 2.75, 0.2), 1.6)
	add_weak_point("Head", 0.6, Vector3(0, -0.1, -0.4), 1.3)
	add_zone("Torso", Vector3(3.8, 2.6, 3.0), Vector3(0, 1.1, -0.4), 0.55)


func _get_toughness() -> float:
	return 0.85


func _fight() -> void:
	await approach(6.5, 2.2, 1.3)
	await punch(0, 7.0, 22.0, 0.55)
	await punch(1, 7.0, 22.0, 0.4)
	await slam(1 + phase, 26.0)
	await track(0.5)
	match randi() % 3:
		0:
			await _lava_spit()
		1:
			set_arms(Vector3(-1.4, 5.6, -0.4), Vector3(1.4, 5.6, -0.4), 7.0)
			await charge_up(0.55)
			set_arms(Vector3(-1.4, 0.6, -3.0), Vector3(1.4, 0.6, -3.0), 25.0)
			for k in 3:
				eruption(global_position + get_forward() * 2.5, 10, 2.0, 18.0, 3.0, (k - 1) * 0.5)
			await wait(1.2)
			rest_arms()
		2:
			await leap_to_player(8.0, 1.0, 4.4, 28.0)
	if phase > 0:
		await bombard(2 + phase, 4, 2.3, 1.1, 0.45, 17.0, 3.5)
	if phase == 2:
		await rush(16.0, 28.0, 0.7)
	await track(1.5)


func _lava_spit() -> void:
	for k in 4 + phase * 2:
		var from := _at("Muzzle")
		var to := get_player_position() + get_player().velocity * 0.6
		var flight := clampf(from.distance_to(to) / 16.0, 0.6, 1.5)
		var lob := (to - from) / flight + Vector3.UP * 9.0 * flight
		var blob := Battle.current.projectiles.fire(Hit.Team.ENEMY, from, lob, 16.0, 0.5, glow)
		blob.gravity = 18.0
		blob.blast_radius = 2.4
		var spot := Vector3(to.x, arena.y, to.z)
		Battle.current.effects.mark(spot, 2.4, flight, glow)
		get_tree().create_timer(flight, false, true).timeout.connect(GroundFire.spawn.bind(spot, 2.0, 4.0, 7.0, glow))
		Sound.play(&"enemy_burst", from, -3.0, 0.1)
		lean = 0.15
		await _aim_for(0.16)
		lean = 0.0
		await _aim_for(0.2)

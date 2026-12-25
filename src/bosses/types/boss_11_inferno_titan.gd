extends MechBoss
## Level 11: Infernotitan. Hammerpresse rechts, Greifzange links, Ofen in der Brust.


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/inferno_titan.scn")


func _setup() -> void:
	display_name = "INFERNOTITAN"
	epithet = "Meister der Höllenschmiede"
	glow = Color(1.0, 0.42, 0.06)
	speed = 3.0
	turn_rate = 2.3
	body_radius = 1.9
	aim_height = 4.7
	hip_height = 3.05
	shoulder = Vector3(1.95, 1.9, 0)
	rest_pose = Vector3(2.7, 2.7, -0.9)
	build_rig(Vector2(1.6, 1.65), Vector2(1.6, 1.3), 0.85, 1.2, 0.42)
	add_weak_point("Torso", 0.85, Vector3(0, 1.5, -1.0), 1.5)
	add_zone("Torso", Vector3(3.2, 2.1, 1.9), Vector3(0, 1.5, 0.1))
	add_zone("Head", Vector3(1.0, 1.0, 1.0), Vector3(0, 0.3, 0), 0.9)
	for k in 2:
		add_zone("Leg%dLower" % k, Vector3(1.0, 1.7, 1.0), Vector3(0, -0.8, 0), 0.4)


func _fight() -> void:
	await approach(6.5, 2.4)
	for k in 1 + phase:
		await _hammer()
	await arm_sweep(0)
	await track(0.4)
	match randi() % 3:
		0:
			await _furnace_blast()
		1:
			await sweep_beam("Head", 1.8, 1.7, 22.0)
		2:
			await _forge_rows()
	if phase > 0:
		await summon([TrooperEnemy, RollerEnemy, RollerEnemy], 3)
	if phase == 2:
		await spiral("Head", 4, 3.0, 0.12, 11.0)
	await track(0.8)


## Hammerschlag: zündet einen Feuerring rund um den Einschlag.
func _hammer() -> void:
	stop()
	set_arms(_mirror(rest_pose, 0), Vector3(1.6, 8.2, 0.6), 6.0)
	lean = 0.2
	await charge_up(0.8 - phase * 0.1)
	var at := global_position + get_forward() * 4.2
	Battle.current.effects.mark(at, 3.4, 0.3, glow)
	await wait(0.18)
	set_arms(_mirror(rest_pose, 0), Vector3(0.3, 2.0, -4.2), 27.0)
	lean = -0.45
	await wait(0.13)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 3.4, 30.0, 13.0)
	quake(at, 17.0, 14.0)
	for k in 5:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 5.0) * 3.4
		GroundFire.spawn(_in_arena(at + out), 1.5, 4.0, 7.0, glow)
	await wait(0.5)
	rest_arms()


func _furnace_blast() -> void:
	lean = 0.2
	await charge_up(0.7)
	lean = -0.15
	for k in 5 + phase * 2:
		fan(_at("Torso") + Vector3.UP * 1.5 + get_forward() * 1.2, 5, 0.8, 18.0, 9.0, 0.28)
		await track(0.22, 2.0)
	lean = 0.0


## Brennende Bahnen quer durch die Arena. Dazwischen bleibt Platz.
func _forge_rows() -> void:
	var turn := randf() * PI
	var across := Vector3.RIGHT.rotated(Vector3.UP, turn)
	var along := across.cross(Vector3.UP)
	var offset := randf_range(-2.0, 2.0)
	for row in range(-3, 4):
		for k in range(-6, 7):
			var spot := arena + across * (row * 7.0 + offset) + along * k * 4.2
			if spot.distance_to(arena) < arena_radius - 1.0:
				strike(spot, 2.1, 1.3 + absf(k) * 0.05, 17.0, 2.0)
	await track(2.0)

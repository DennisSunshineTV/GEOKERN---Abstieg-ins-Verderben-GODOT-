extends MechBoss
## Level 1: Stahlwächter. Lehrmeister für Rollen, Springen und Schwachstellen.


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/steel_warden.scn")


func _setup() -> void:
	display_name = "STAHLWÄCHTER"
	epithet = "Torhüter der Oberfläche"
	speed = 4.6
	turn_rate = 2.4
	body_radius = 1.7
	aim_height = 4.6
	hip_height = 3.0
	shoulder = Vector3(1.95, 1.75, 0)
	build_rig(Vector2(1.55, 1.65), Vector2(1.55, 1.5), 0.75, 1.05, 0.38)
	add_weak_point("Torso", 0.75, Vector3(0, 1.25, -0.9))
	add_zone("Torso", Vector3(3.0, 2.0, 1.7), Vector3(0, 1.4, 0.1))
	add_zone("Head", Vector3(0.8, 0.9, 0.9), Vector3(0, 0.3, 0), 1.0)
	for k in 2:
		add_zone("Leg%dLower" % k, Vector3(0.9, 1.7, 0.9), Vector3(0, -0.8, 0), 0.4)


func _get_toughness() -> float:
	return 1.7


func _fight() -> void:
	if phase == 1:
		await leap_to_player(6.0, 0.95, 3.6, 22.0)
	elif phase == 2:
		await encircle(3)
	await approach(6.0, 2.2, 1.0 + phase * 0.15)
	if get_player_distance() < 8.0:
		await punch(randi() % 2)
		await punch(randi() % 2, 7.0, 20.0, 0.45 - phase * 0.05)
		if phase == 2:
			await punch(randi() % 2, 7.0, 20.0, 0.35)
	else:
		await volley(["Head"], 9 + phase * 4, 0.13, 21.0, 9.0)
	await track(0.4)
	await slam(2 if phase < 2 else 4)
	await track(0.4)
	if phase == 0:
		fan(_at("Torso") + Vector3.UP * 1.2, 9, 1.5)
		await track(0.6)
		fan(_at("Torso") + Vector3.UP * 1.2, 8, 1.5)
		await track(0.6)
	elif phase == 1:
		await summon([CrawlerEnemy, CrawlerEnemy], 3)
		await volley(["Head"], 12, 0.11, 21.0, 8.0, 0.08)
	else:
		await spiral("Head", 3, 3.0)
		await missiles(["Head"], 4)
	await track(0.8)

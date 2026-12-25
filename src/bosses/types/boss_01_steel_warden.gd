extends MechBoss
## Level 1: Stahlwächter. Lehrmeister für Rollen, Springen und Schwachstellen.


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/steel_warden.scn")


func _setup() -> void:
	display_name = "STAHLWÄCHTER"
	epithet = "Torhüter der Oberfläche"
	speed = 3.0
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


func _fight() -> void:
	await approach(6.0, 2.2)
	if get_player_distance() < 8.0:
		await punch(randi() % 2)
		if phase > 0:
			await punch(randi() % 2, 7.0, 20.0, 0.4)
	else:
		await volley(["Head"], 6 + phase * 4, 0.16, 20.0, 9.0)
	await track(0.6)
	await slam(1 + phase)
	await track(0.7)
	if phase == 0:
		fan(_at("Torso") + Vector3.UP * 1.2, 7, 1.4)
		await track(0.9)
	elif phase == 1:
		await summon([CrawlerEnemy, CrawlerEnemy], 3)
		await volley(["Head"], 12, 0.11, 21.0, 8.0, 0.08)
	else:
		await spiral("Head", 3, 3.0)
		await missiles(["Head"], 4)
	await track(0.8)

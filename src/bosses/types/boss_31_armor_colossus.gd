extends SpiderBoss
## Level 31: Panzerkoloss. Rollende Artillerie; vorn dick gepanzert, hinten offen.

var _recoil := Vector2.ZERO


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/armor_colossus.scn")


func _setup() -> void:
	display_name = "PANZERKOLOSS"
	epithet = "Zehntausend Tonnen Druck"
	glow = Color(1.0, 0.66, 0.16)
	speed = 2.6
	turn_rate = 1.35
	body_radius = 2.4
	aim_height = 3.2
	ride_height = 2.6
	build_legs(4, 1.45, 1.6, Vector2(1.7, 1.4), Vector2(2.9, 2.4), 0.5)
	walker.step_time = 0.5
	add_weak_point("Body", 0.7, Vector3(0, 0.6, 1.6), 2.0)
	add_weak_point("Body", 0.55, Vector3(0, -0.35, -1.45), 1.3)
	add_zone("Body", Vector3(3.6, 2.2, 3.0), Vector3(0, 0.5, -0.1), 0.6)
	for id: String in ["PodL", "PodR"]:
		add_zone(id, Vector3(1.6, 1.3, 2.0), Vector3(-0.3 if id == "PodL" else 0.3, 0.35, 0), 0.8)


func get_aim_position() -> Vector3:
	if get_forward().dot(get_player_direction()) > 0.0:
		return model.part("Body").to_global(Vector3(0, -0.35, -1.45))
	return super()


func _get_toughness() -> float:
	return 0.85


func _fight() -> void:
	await approach(12.0, 1.8)
	if phase == 2:
		await encircle(2)
	await missiles(["PodLMuzzle", "PodRMuzzle"], 6 + phase * 2)
	await track(0.7)
	await volley(["GunLMuzzle", "GunRMuzzle"], 12 + phase * 4, 0.13, 25.0, 9.0, 0.05, 0.18)
	await track(0.6)
	if get_player_distance() < 10.0:
		await stomp(1 + phase, 20.0)
	else:
		await _cannonade()
	if phase > 0:
		await rush(13.0, 30.0, 1.0, 30.0)
		await wait(1.8 - phase * 0.4)
		await summon([ChargerEnemy, TrooperEnemy], 2)
	await track(1.7)


## Zwei schwere Granaten zugleich, danach Brandflächen.
func _cannonade() -> void:
	for k in 3 + phase:
		await charge_up(0.35)
		for side: float in [-1.0, 1.0]:
			strike(_in_arena(get_player_position() + get_player().velocity * 0.7 + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (0.5 if side < 0 else 6.0)), 3.0, 0.9, 22.0, 2.5)
			_on_shot("Gun%sMuzzle" % ("L" if side < 0 else "R"))
		Sound.play(&"enemy_burst", global_position)
		await track(0.3)


func _on_shot(muzzle: String) -> void:
	if muzzle.begins_with("GunL"):
		_recoil.x = 1.0
	elif muzzle.begins_with("GunR"):
		_recoil.y = 1.0


func _animate_body(delta: float, _body: Node3D) -> void:
	_recoil = _recoil.move_toward(Vector2.ZERO, delta * 7.0)
	var pitch := clampf(atan2(get_player_position().y + 1.0 - arena.y - 3.0, maxf(get_player_distance(), 3.0)), -0.5, 0.3)
	model.part("GunL").rotation.x = pitch
	model.part("GunR").rotation.x = pitch
	model.part("GunL").position.z = -0.4 + _recoil.x * 0.35
	model.part("GunR").position.z = -0.4 + _recoil.y * 0.35
	model.part("PodL").rotation.x = 0.25 + sin(_time * 0.8) * 0.05
	model.part("PodR").rotation.x = 0.25 + sin(_time * 0.8 + 1.0) * 0.05

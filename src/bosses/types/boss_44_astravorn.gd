extends SpiderBoss
## Level 44: ASTRAVORN. Letzter Endgegner. Vereint die Angriffe aller vor ihm.

var _rage := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/astravorn.scn")


func _setup() -> void:
	display_name = "ASTRAVORN"
	epithet = "Das Herz, das die Erde verschlingt"
	glow = Color(1.0, 0.68, 0.14)
	speed = 4.6
	acceleration = 16.0
	turn_rate = 2.4
	body_radius = 2.8
	aim_height = 4.0
	ride_height = 4.0
	build_legs(8, 3.0, 3.8, Vector2(1.9, 2.4), Vector2(6.0, 5.6), 0.35, 28, 152)
	walker.step_time = 0.34
	walker.step_length = 2.6
	add_weak_point("Head", 0.85, Vector3(0, 0.05, -0.75), 1.5)
	add_zone("Head", Vector3(3.2, 2.6, 1.3), Vector3(0, -0.1, 0.2), 0.7)
	add_zone("Body", Vector3(4.6, 2.6, 5.4), Vector3(0, 0.2, 0.7), 0.45)


func _get_toughness() -> float:
	return 1.3


func _fight() -> void:
	match phase:
		0:
			await _hunt()
		1:
			await _siege()
		2:
			await _collapse()


func _enter_phase() -> void:
	await roar()
	if phase == 1:
		await summon([TrooperEnemy, BulwarkEnemy, DroneEnemy, DroneEnemy], 4)
	else:
		_rage = 1.0
		speed *= 1.25
		await _core_storm(3)


## Phase 1: Verfolgung mit Beinstößen, Sprung und Strahl.
func _hunt() -> void:
	await approach(8.0, 2.4)
	for k in 3:
		await _leg_strike()
	await leap_to_player(7.0, 1.0, 5.0, 28.0)
	await track(0.6)
	if randf() < 0.5:
		await sweep_beam("Muzzle", 2.2, 1.8, 24.0)
	else:
		for k in 3:
			fan(_at("Muzzle"), 11, 1.7, 17.0, 10.0)
			await track(0.45)
	await bombard(3, 4, 2.3, 1.1, 0.5, 18.0)
	await track(0.8)


## Phase 2: Belagerung mit Spiralen, Minen und Verstärkung.
func _siege() -> void:
	await circle(1.6, 14.0)
	await spiral("Muzzle", 5, 3.4, 0.13, 11.0)
	await stomp(3, 20.0)
	await minefield(12, 8.0)
	await missiles(["Muzzle"], 8)
	await approach(8.0, 1.8, 1.2)
	for k in 4:
		await _leg_strike()
	await summon([CrawlerEnemy, CrawlerEnemy, StalkerEnemy], 3)
	await track(0.7)


## Phase 3: Der Kern bricht auf. Pausen gibt es nur nach dem Sturm.
func _collapse() -> void:
	await leap_to_player(8.0, 0.9, 5.0, 28.0)
	await leap_to_player(8.0, 0.8, 5.0, 28.0)
	await sweep_beam("Muzzle", TAU * 0.5, 2.3, 24.0, 0.7)
	for k in 3:
		eruption(global_position + get_forward() * 4.0, 11, 2.1, 18.0, 2.5, (k - 1) * 0.55)
	await track(1.3)
	await rush(18.0, 30.0, 0.7, 30.0)
	await _core_storm(4)
	# Überhitzt: ASTRAVORN sackt zusammen und liegt offen.
	crouch = 2.2
	lean = -0.12
	Battle.current.effects.smoke(get_aim_position(), 3.0)
	Sound.play(&"shield_break", global_position)
	await wait(3.2)
	crouch = 0.0
	lean = 0.0


## Vorderes Bein stößt auf die Figur herab.
func _leg_strike() -> void:
	lean = 0.14
	await charge_up(0.38)
	var offset := get_player_position() - global_position
	offset.y = 0.0
	var at := global_position + offset.limit_length(11.0)
	Battle.current.effects.mark(at, 2.3, 0.4, glow)
	lean = -0.2
	Sound.play(&"swing", global_position)
	# Das nächste Vorderbein macht einen Schritt genau dorthin.
	var leg := walker.legs[0] if get_forward().cross(offset).y > 0.0 else walker.legs[1]
	leg.from = leg.foot
	leg.to = at
	leg.progress = 0.0
	await wait(0.38)
	leg.foot = at
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.3, 24.0, 11.0)
	Battle.current.effects.debris(at, Color(0.3, 0.29, 0.28), 1.3)
	Battle.current.shake_at(at, 0.35)
	Sound.play(&"slam", at, -4.0)
	lean = 0.0
	await wait(0.18)


func _core_storm(rings: int) -> void:
	for k in rings:
		burst(_at("Muzzle"), 26, 12.0, 10.0, k * 0.12)
		quake(global_position, 16.0, 15.0)
		await track(0.8)


func _animate_body(delta: float, _body: Node3D) -> void:
	model.part("Head").rotation = Vector3(sin(_time * 1.2) * 0.05 - lean * 0.5, sin(_time * 0.8) * 0.12, sin(_time * 0.6) * 0.06)
	if _rage > 0.0 and randf() < 0.1 * _rage:
		var spot := model.part("Body").to_global(Vector3(randf_range(-2, 2), 1.0, randf_range(-2, 2)))
		Battle.current.effects.lightning(spot, spot + Vector3(randf_range(-3, 3), randf_range(1, 4), randf_range(-3, 3)), glow, 0.04)

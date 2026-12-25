extends FloatBoss
## Level 12: Pyrowächter. Fliegt, stürzt sich herab und verschanzt sich hinter drei
## kreisenden Schildsegmenten.

var _shield: OrbitShield
var _wing := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/pyro_guardian.scn")


func _setup() -> void:
	display_name = "PYROWÄCHTER"
	epithet = "Wächter über dem brennenden Abgrund"
	glow = Color(1.0, 0.5, 0.06)
	speed = 7.0
	acceleration = 12.0
	turn_rate = 3.0
	body_radius = 1.5
	aim_height = 0.3
	hover = 5.0
	add_weak_point("Body", 0.8, Vector3(0, 0.3, -0.5), 1.5)
	add_zone("Body", Vector3(1.8, 2.8, 1.6), Vector3(0, -0.2, 0), 0.8)
	for id: String in ["UpperL", "UpperR"]:
		var side := -1.0 if id.ends_with("L") else 1.0
		add_zone("Wing" + id, Vector3(3.4, 0.9, 1.1), Vector3(side * 1.6, 0.5, 0.1), 0.6)
	_shield = OrbitShield.new(self, 3)
	add_child(_shield)


func _get_toughness() -> float:
	return 0.8


func _fight() -> void:
	_shield.is_open = false
	await circle(2.0, 13.0)
	match randi() % 3:
		0:
			await missiles(["MuzzleL", "MuzzleR"], 6 + phase * 2)
		1:
			await _bombing_run()
		2:
			for k in 3 + phase:
				fan(get_aim_position(), 9, 1.5, 17.0)
				await circle(0.55, 13.0)
	await _dive()
	await track(0.4)
	if phase > 0:
		await sweep_beam("Body", 2.2, 1.7, 20.0)
	if phase == 2:
		_shield.spin_speed = 1.6
		await summon([DroneEnemy, DroneEnemy, DroneEnemy], 3)
		await spiral("Body", 4, 3.2, 0.12)


## Sturzflug. Danach hängt er kurz tief und offen in der Luft.
func _dive() -> void:
	hover = 8.0
	_shield.is_open = true
	await charge_up(0.7)
	hover = 1.7
	acceleration = 60.0
	await rush(22.0, 25.0, 0.25, 26.0)
	acceleration = 12.0
	quake(global_position, 14.0)
	hover = 2.4
	tilt = Vector3(0.3, 0, 0)
	await wait(2.4 - phase * 0.4)
	tilt = Vector3.ZERO
	hover = 5.0


func _bombing_run() -> void:
	hover = 7.0
	var direction := get_player_direction()
	var until := _time + 2.6
	var next := 0.0
	while _time < until:
		turn_to(direction)
		move(direction, 1.8)
		if Vector2(global_position.x - arena.x, global_position.z - arena.z).length() > arena_radius - 4.0:
			direction = Vector3(arena.x - global_position.x, 0, arena.z - global_position.z).normalized().rotated(Vector3.UP, randf_range(-0.6, 0.6))
		if _time > next:
			next = _time + 0.24
			strike(_in_arena(global_position), 2.3, 0.8, 18.0, 2.5)
		await ticked
	stop()
	hover = 5.0


func _animate_parts(delta: float) -> void:
	_wing += delta * (3.0 + velocity.length() * 0.3)
	for side: float in [-1.0, 1.0]:
		var id := "L" if side < 0 else "R"
		model.part("WingUpper" + id).rotation = Vector3(0, side * 0.1, side * (sin(_wing) * 0.16 + (0.5 if hover < 3.0 else 0.0)))
		model.part("WingLower" + id).rotation = Vector3(0, side * 0.1, side * sin(_wing + 0.9) * -0.14)
		if randf() < 0.25:
			Battle.current.effects.flare(model.part("Body").to_global(Vector3(side * 0.5, -1.8, 0.3)), 0.6, glow, 0.12)

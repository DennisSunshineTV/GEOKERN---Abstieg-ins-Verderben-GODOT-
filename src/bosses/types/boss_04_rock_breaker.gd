extends SpiderBoss
## Level 4: Felsbrecher. Träge, aber seine Pranke erreicht die halbe Arena. Jeder Schlag
## schickt Druckwellen über den Boden, die man überspringt.

var _claw: Limb
var _claw_goal := Vector3(1.0, 2.6, -5.0)
var _claw_now := Vector3(1.0, 2.6, -5.0)
var _claw_rate := 3.0
var _spin := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/rock_breaker.scn")


func _setup() -> void:
	display_name = "FELSBRECHER"
	epithet = "Kein Stein bleibt auf dem anderen"
	speed = 2.0
	turn_rate = 1.6
	body_radius = 2.4
	aim_height = 3.4
	ride_height = 2.5
	build_legs(4, 1.3, 1.35, Vector2(1.5, 1.5), Vector2(2.6, 2.6), 0.4)
	_claw = Limb.new(model, "Arm0", 2.4, 2.4)
	add_weak_point("Upper", 0.75, Vector3(0.1, 1.0, -1.0), 1.6)
	add_weak_point("Body", 0.95, Vector3(0, -0.8, 0), 1.4)
	add_zone("Upper", Vector3(3.0, 2.2, 3.4), Vector3(0, 1.2, 0.6))
	add_zone("Arm0Foot", Vector3(2.0, 2.2, 1.6), Vector3(0, -1.0, 0), 0.4)


func _calm() -> void:
	super()
	_rest()


func _fight() -> void:
	if phase == 1:
		for turn: float in [-0.45, 0.0, 0.45]:
			eruption(_on_ground(global_position), 9, 1.9, 16.0, 0.0, turn)
		await track(1.5)
	elif phase == 2:
		await encircle(2)
	await approach(9.0, 2.0)
	for k in 2 + mini(phase, 1):
		await _smash()
	await track(0.6)
	match randi() % 3:
		0:
			await _throw_rocks()
		1:
			await _wide_sweep()
		2:
			await stomp(1 + phase)
	await bombard(2 + phase, 4 + phase, 2.0, 1.2, 0.6, 17.0)
	if phase > 0:
		await summon([ChargerEnemy], 1 if phase == 1 else 2)
	await track(1.0)


func _smash() -> void:
	_claw_rate = 5.0
	_claw_goal = Vector3(0.8, 7.0, -2.2)
	lean = 0.12
	var until := _time + 0.85 - phase * 0.12
	while _time < until:
		turn_to(get_player_direction(), 3.0)
		await ticked
	var offset := get_player_position() - global_position
	offset.y = 0.0
	var at := global_position + offset.limit_length(8.5)
	Battle.current.effects.mark(at, 3.2, 0.4, glow)
	await wait(0.28)
	_claw_rate = 22.0
	_claw_goal = model.global_transform.affine_inverse() * (at + Vector3.UP * 2.0)
	lean = -0.12
	await wait(0.14)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 3.2, 27.0, 12.0)
	# Eine Welle mehr je Phase, mit genug Abstand für je einen Sprung.
	for k in 1 + phase:
		quake(at, 14.0, 9.5)
		await wait(0.8)
	lean = 0.0


func _wide_sweep() -> void:
	_claw_rate = 6.0
	_claw_goal = Vector3(6.4, 1.9, -1.0)
	await charge_up(0.8)
	Sound.play(&"swing", global_position, 3.0)
	var start := _time
	while _time < start + 0.7:
		var angle := lerpf(-1.4, 1.6, (_time - start) / 0.7)
		_claw_rate = 30.0
		_claw_goal = Vector3(-sin(angle) * 6.8, 1.7, -cos(angle) * 6.8)
		var hand := model.part("Arm0Foot").global_position
		if get_player_position().distance_to(Vector3(hand.x, get_player_position().y, hand.z)) < 2.4 \
				and get_player_position().y < arena.y + 1.1:
			get_player().take_hit(Hit.create(Hit.Team.ENEMY, 24.0, get_player_position() + Vector3.UP, get_player_direction(), 14.0))
		await ticked
	_rest()


func _throw_rocks() -> void:
	for k in 3 + phase:
		_claw_rate = 9.0
		_claw_goal = Vector3(1.5, 0.9, -4.0)
		await _aim_for(0.35)
		_claw_goal = Vector3(1.0, 6.8, -1.5)
		await _aim_for(0.3)
		_claw_goal = Vector3(0.0, 4.6, -5.5)
		var from := model.part("Arm0Foot").global_position
		var to := get_player_position() + get_player().velocity * 0.5
		var flight := clampf(from.distance_to(to) / 17.0, 0.6, 1.5)
		var arc := (to - from) / flight + Vector3.UP * 9.0 * flight
		var rock := Battle.current.projectiles.fire(Hit.Team.ENEMY, from, arc, 20.0, 0.75, Color(0.75, 0.45, 0.2))
		rock.gravity = 18.0
		rock.blast_radius = 3.0
		Battle.current.effects.mark(Vector3(to.x, arena.y, to.z), 3.0, flight, glow)
		Sound.play(&"swing", from)
		await _aim_for(0.35)
	_rest()


func _rest() -> void:
	_claw_rate = 3.0
	_claw_goal = Vector3(1.0, 2.6, -5.0)


func _animate_body(delta: float, body: Node3D) -> void:
	var upper := model.part("Upper")
	_claw_now = _claw_now.lerp(_claw_goal, 1.0 - exp(-_claw_rate * delta))
	var yaw := atan2(-_claw_now.x, -_claw_now.z) * 0.7
	_spin = lerp_angle(_spin, yaw, 1.0 - exp(-6.0 * delta))
	upper.rotation.y = _spin
	_claw.solve(body.transform * upper.transform * Vector3(0.95, 1.6, -0.9), _claw_now, Vector3(0.3, 1.0, 0.2))
	_claw.align_foot()

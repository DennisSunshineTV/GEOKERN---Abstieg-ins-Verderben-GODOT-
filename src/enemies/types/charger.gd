class_name ChargerEnemy
extends Enemy
## Brecher: rammt in gerader Linie. Trifft er eine Wand oder das Ende seines Reviers,
## ist er betäubt und zeigt seinen verwundbaren Kühler am Heck.

const RAM_SPEED := 15.0

var _is_ramming := false
var _paw := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/charger.scn")


func _setup() -> void:
	max_health = 210.0
	speed = 2.6
	turn_rate = 3.4
	body_radius = 0.75
	body_height = 1.5
	aim_height = 0.85
	cores = 7
	weight = 5.0
	walker = Walker.new()
	walker.step_length = 0.8
	walker.step_time = 0.2
	walker.step_height = 0.22
	walker.ankle = 0.12
	walker.stepped.connect(func(at: Vector3) -> void:
		if _is_ramming:
			Battle.current.effects.sparks(at, Vector3.UP, Color(1.0, 0.6, 0.2), 0.5))
	for k in 4:
		var side := -1.0 if k % 2 == 0 else 1.0
		var front := -1.0 if k < 2 else 1.0
		walker.add_leg(Limb.new(model, "Leg%d" % k, 0.42, 0.46), Vector3(side * 0.42, -0.05, front * 0.45),
				Vector3(side * 0.6, 0, front * 0.6), Vector3(side * 0.8, 0.6, front * 0.5), 0 if (k == 0 or k == 3) else 1)
	var zone := HitZone.sphere(self, 0.3, 2.5, true)
	zone.position = Vector3(0, 0.12, 0.85)
	model.part("Body").add_child(zone)


func _behave() -> void:
	var next_attack := _time + randf_range(0.8, 1.6)
	while true:
		turn_to(get_player_direction())
		strafe(5.0, 10.0)
		if _time > next_attack and sees_player() and get_player_distance() > 3.0 and request_attack():
			await _ram()
			release_attack()
			next_attack = _time + randf_range(1.2, 2.2)
		await ticked


func _ram() -> void:
	stop()
	var start := _time
	Sound.play(&"charge", global_position, -3.0)
	while _time < start + 0.85:
		var t := (_time - start) / 0.85
		_paw = t
		model.set_charge(t * 3.0)
		if t < 0.75:
			turn_to(get_player_direction(), 8.0)
		await ticked
	model.set_charge(1.5)
	_paw = 0.0
	_is_ramming = true
	var direction := get_forward()
	var from := global_position
	var has_hit := false
	Sound.play(&"leap", global_position)
	while global_position.distance_to(from) < 18.0:
		var ahead := global_position + direction * 1.6
		var out := Vector2(ahead.x - territory.x, ahead.z - territory.z).length()
		if out > territory.w or is_nan(Battle.current.find_floor(ahead, 1.0, 1.2)) or is_on_wall():
			break
		velocity.x = direction.x * RAM_SPEED
		velocity.z = direction.z * RAM_SPEED
		_wish = direction * RAM_SPEED
		if not has_hit and get_player_position().distance_to(global_position + direction * 0.6) < 1.45:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 26.0, get_aim_position(), direction, 13.0))
		await ticked
	_is_ramming = false
	stop()
	velocity = Vector3.ZERO
	model.set_charge(0.0)
	Battle.current.shake_at(global_position, 0.3)
	Battle.current.effects.sparks(global_position + direction + Vector3.UP * 0.6, -direction, Color(1.0, 0.7, 0.3), 1.2)
	Sound.play(&"slam", global_position, -4.0)
	stun(1.5)
	await ticked


func _animate(delta: float) -> void:
	var body := model.part("Body")
	var shiver := randf_range(-1, 1) * 0.012 * _paw
	var droop := 0.16 if _stun > 0.0 else 0.0
	body.position = body.position.lerp(Vector3(shiver, 0.78 - _paw * 0.12 - droop, _paw * 0.2) + walker.get_body_offset(), 1.0 - exp(-14.0 * delta))
	body.rotation.x = lerpf(body.rotation.x, 0.1 * _paw - (0.12 if _is_ramming else 0.0) - droop, 1.0 - exp(-10.0 * delta))
	walker.apply(model.global_transform, body.transform)

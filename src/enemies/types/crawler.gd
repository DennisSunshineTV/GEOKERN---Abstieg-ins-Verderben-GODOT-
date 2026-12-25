class_name CrawlerEnemy
extends Enemy
## Läufer: rennt auf die Figur zu und springt sie an.

const LEAP_RANGE := 4.6

var _crouch := 0.0
var _is_leaping := false


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/crawler.scn")


func _setup() -> void:
	max_health = 42.0
	speed = 6.0
	acceleration = 26.0
	turn_rate = 10.0
	body_radius = 0.45
	body_height = 0.9
	aim_height = 0.45
	walker = Walker.new()
	walker.step_length = 0.55
	walker.step_time = 0.13
	walker.ankle = 0.05
	for k in 4:
		var side := -1.0 if k % 2 == 0 else 1.0
		var front := -1.0 if k < 2 else 1.0
		walker.add_leg(Limb.new(model, "Leg%d" % k, 0.36, 0.44), Vector3(side * 0.22, 0.0, front * 0.22),
				Vector3(side * 0.62, 0, front * 0.5), Vector3(side * 0.4, 1.0, front * 0.2), 0 if (k == 0 or k == 3) else 1)


func _behave() -> void:
	while true:
		var toward := get_player_direction()
		turn_to(toward)
		# Leichter Bogen, damit Gruppen nicht in einer Reihe laufen.
		move(toward.rotated(Vector3.UP, sin(_time * 1.3 + get_instance_id() % 7) * 0.5))
		if get_player_distance() < LEAP_RANGE and sees_player() and is_on_floor() and request_attack():
			await _leap()
			release_attack()
			await _retreat()
		await ticked


func _leap() -> void:
	stop()
	var start := _time
	Sound.play(&"charge", global_position, -10.0, 0.2)
	while _time < start + 0.42:
		_crouch = minf((_time - start) * 4.0, 1.0)
		model.set_charge(_crouch * 3.0)
		turn_to(get_player_direction())
		await ticked
	model.set_charge(0.0)
	_crouch = 0.0
	var direction := get_player_direction()
	velocity = direction * clampf(get_player_distance() * 2.1, 6.0, 10.0) + Vector3.UP * 5.2
	_is_leaping = true
	Sound.play(&"leap", global_position, -6.0)
	var has_hit := false
	await wait(0.08)
	while not is_on_floor():
		_wish = Vector3(velocity.x, 0, velocity.z)
		if not has_hit and get_player_position().distance_to(global_position) < 1.25:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 13.0, get_aim_position(), direction, 5.0))
		await ticked
	_is_leaping = false
	stop()


func _retreat() -> void:
	var until := _time + randf_range(0.7, 1.3)
	while _time < until:
		turn_to(get_player_direction())
		move(-get_player_direction().rotated(Vector3.UP, _strafe_side * 0.9), 0.6)
		await ticked


func _animate(delta: float) -> void:
	var body := model.part("Body")
	var height := 0.42 - _crouch * 0.16
	var tilt := clampf(-velocity.y * 0.06, -0.4, 0.4) if _is_leaping else 0.0
	body.position = body.position.lerp(Vector3(0, height, 0) + walker.get_body_offset(), 1.0 - exp(-18.0 * delta))
	body.rotation.x = lerpf(body.rotation.x, tilt - _crouch * 0.15, 1.0 - exp(-14.0 * delta))
	if _is_leaping:
		walker.reset()
	walker.apply(model.global_transform, body.transform)

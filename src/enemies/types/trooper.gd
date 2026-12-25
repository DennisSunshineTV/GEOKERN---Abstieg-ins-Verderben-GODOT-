class_name TrooperEnemy
extends Enemy
## Wächter: hält Abstand, weicht seitlich aus und schießt kurze Salven.

var _recoil := 0.0
var _torso_yaw := 0.0
var _aim_pitch := 0.0
var _walk := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/trooper.scn")


func _setup() -> void:
	max_health = 85.0
	speed = 3.3
	body_radius = 0.45
	body_height = 1.9
	aim_height = 1.35
	cores = 3
	weight = 1.5
	_add_legs()


func _add_legs() -> void:
	walker = Walker.new()
	walker.step_length = 0.75
	walker.step_time = 0.3
	walker.step_height = 0.2
	walker.ankle = 0.1
	walker.bob = 0.05
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		walker.add_leg(Limb.new(model, "Leg%d" % k, 0.44, 0.46), Vector3(side * 0.17, -0.04, 0),
				Vector3(side * 0.2, 0, 0), Vector3(side * 0.15, 0.1, -1.0), k)


func _behave() -> void:
	var next_attack := _time + randf_range(0.6, 1.8)
	while true:
		turn_to(get_player_direction())
		strafe(7.0, 13.0)
		if _time > next_attack and sees_player() and request_attack():
			await _attack()
			release_attack()
			next_attack = _time + randf_range(1.7, 3.0)
		await ticked


func _attack() -> void:
	stop()
	await charge_up(0.5, model.part("Muzzle"))
	for k in 3:
		shoot(model.part("Muzzle").global_position, 21.0, 9.0, 0.025, 0.35)
		_recoil = 1.0
		var until := _time + 0.13
		while _time < until:
			turn_to(get_player_direction())
			await ticked


func _animate(delta: float) -> void:
	_recoil = maxf(_recoil - delta * 7.0, 0.0)
	_walk += delta
	var body := model.part("Body")
	body.position = Vector3(0, 0.92, 0) + walker.get_body_offset()
	var torso := model.part("Torso")
	var distance := maxf(get_player_distance(), 1.0)
	_aim_pitch = lerpf(_aim_pitch, clampf((get_player_position().y + 1.0 - get_aim_position().y) / distance, -0.6, 0.6), 1.0 - exp(-8.0 * delta))
	var local := velocity.rotated(Vector3.UP, -facing)
	torso.rotation = Vector3(_aim_pitch * 0.5 + local.z * 0.03 + _recoil * 0.08, sin(_walk * 1.3) * 0.04, -local.x * 0.02)
	model.part("Gun").rotation.x = _aim_pitch * 0.5
	model.part("Gun").position.z = -0.08 + _recoil * 0.1
	model.part("Head").rotation = Vector3(_aim_pitch * 0.4, sin(_walk * 0.9) * 0.1, 0)
	walker.apply(model.global_transform, body.transform)

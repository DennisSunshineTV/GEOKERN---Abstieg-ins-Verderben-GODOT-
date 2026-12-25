class_name DroneEnemy
extends Enemy
## Späher: umkreist die Figur schwebend und schießt einzelne Kugeln.

const HEIGHT := 2.7

var _bank := Vector2.ZERO


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/drone.scn")


func _setup() -> void:
	max_health = 38.0
	speed = 4.6
	acceleration = 9.0
	body_radius = 0.45
	body_height = 0.9
	aim_height = 0.45
	is_flying = true
	weight = 0.7


func _behave() -> void:
	var next_shot := _time + randf_range(0.8, 2.2)
	while true:
		turn_to(get_player_position() + Vector3.UP - get_aim_position())
		strafe(6.0, 11.0)
		var floor_height := Battle.current.find_floor(global_position, 0.5, 12.0)
		var goal := (territory.y if is_nan(floor_height) else floor_height) + HEIGHT + sin(_time * 1.7) * 0.4
		_wish.y = clampf((goal - global_position.y) * 2.5, -3.0, 3.0)
		if _time > next_shot and sees_player() and request_attack():
			await charge_up(0.45, model.part("Muzzle"))
			for k in 2:
				shoot(model.part("Muzzle").global_position, 17.0, 8.0)
				await wait(0.18)
			release_attack()
			next_shot = _time + randf_range(1.8, 3.0)
		await ticked


func _animate(delta: float) -> void:
	var local := velocity.rotated(Vector3.UP, -facing)
	_bank = _bank.lerp(Vector2(local.z, -local.x) * 0.05, 1.0 - exp(-6.0 * delta))
	var pitch := clampf((get_player_position().y + 1.0 - get_aim_position().y) / maxf(get_player_distance(), 2.0), -0.6, 0.6)
	model.offset = Transform3D(Basis.from_euler(Vector3(pitch + _bank.x, 0, _bank.y)), Vector3(0, 0.45, 0))

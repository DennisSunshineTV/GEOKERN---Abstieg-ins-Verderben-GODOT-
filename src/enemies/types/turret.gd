class_name TurretEnemy
extends Enemy
## Geschütz: fährt aus dem Boden, verfolgt die Figur träge und feuert lange Salven.

var _pitch := 0.0
var _recoil := Vector2.ZERO


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/turret.scn")


func _setup() -> void:
	max_health = 125.0
	speed = 0.0
	turn_rate = 2.6
	body_radius = 0.6
	body_height = 1.3
	aim_height = 0.85
	cores = 4
	weight = 100.0


func _behave() -> void:
	var next_attack := _time + randf_range(0.5, 1.5)
	while true:
		turn_to(get_player_direction())
		if _time > next_attack and sees_player() and get_player_distance() < 26.0 and request_attack():
			await charge_up(0.7, model.part("MuzzleL"))
			for k in 8:
				turn_to(get_player_direction())
				var is_left := k % 2 == 0
				shoot(model.part("MuzzleL" if is_left else "MuzzleR").global_position, 23.0, 7.0, 0.03, 0.2)
				if is_left:
					_recoil.x = 1.0
				else:
					_recoil.y = 1.0
				var until := _time + 0.11
				while _time < until:
					turn_to(get_player_direction())
					await ticked
			release_attack()
			next_attack = _time + randf_range(1.6, 2.6)
		await ticked


func _animate(delta: float) -> void:
	var rise := smoothstep(0.0, 1.0, _spawn / SPAWN_TIME)
	model.part("Base").position.y = (rise - 1.0) * 0.8
	var head := model.part("Head")
	_recoil = _recoil.move_toward(Vector2.ZERO, delta * 8.0)
	_pitch = lerpf(_pitch, clampf((get_player_position().y + 1.0 - get_aim_position().y) / maxf(get_player_distance(), 1.0), -0.5, 0.7), 1.0 - exp(-7.0 * delta))
	head.position = Vector3(0, 0.82 * rise, (_recoil.x + _recoil.y) * 0.05)
	head.rotation = Vector3(_pitch, (_recoil.x - _recoil.y) * 0.03, 0)

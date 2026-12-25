extends Boss
## Level 2: Grabenkoloss. Rammt mit dem Schaufelrad, verwundbar am Motor im Heck.

var _boom_pitch := -0.15
var _boom_goal := -0.15
var _wheel_speed := 2.0
var _upper_yaw := 0.0
var _upper_goal := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/trench_colossus.scn")


func _setup() -> void:
	display_name = "GRABENKOLOSS"
	epithet = "Er gräbt, was andere begraben"
	speed = 3.4
	turn_rate = 1.1
	body_radius = 3.0
	aim_height = 3.6
	add_weak_point("Upper", 0.95, Vector3(0, 1.1, 2.6), 2.0)
	add_zone("Wheel", Vector3(1.4, 3.6, 3.6), Vector3.ZERO, 0.8)
	add_zone("Upper", Vector3(3.6, 2.0, 4.0), Vector3(0, 1.1, 0.5), 0.6)
	add_zone("Body", Vector3(5.6, 2.2, 5.4), Vector3(0, 1.5, 0.4), 0.35)


func get_aim_position() -> Vector3:
	# Von vorn auf die Kabine zielen, sonst auf den Motor.
	if get_forward().dot(get_player_direction()) > 0.1:
		return model.part("Upper").to_global(Vector3(0, 1.2, -1.2))
	return super()


func _calm() -> void:
	super()
	_upper_goal = 0.0
	_wheel_speed = 3.0


func _fight() -> void:
	_upper_goal = 0.0
	_boom_goal = 0.05
	await approach(11.0, 2.5)
	_wheel_speed = 11.0
	_boom_goal = -0.22
	await rush(13.0 + phase * 2.0, 28.0, 1.1)
	_wheel_speed = 0.0
	Battle.current.effects.smoke(_at("Upper"), 3.0)
	# Festgefahren: Jetzt liegt der Motor frei.
	await wait(2.6 - phase * 0.5)
	_wheel_speed = 3.0
	await track(0.8, 1.8)
	if get_player_distance() < 9.0:
		await _boom_sweep()
	_boom_goal = 0.35
	_wheel_speed = 14.0
	await bombard(3 + phase, 3 + phase, 2.2, 1.15, 0.6, 17.0)
	await track(1.0, 1.8)
	if phase > 0:
		await eruption(global_position + get_forward() * 4.0, 10, 2.0)
		await summon([RollerEnemy, RollerEnemy, RollerEnemy], 4)
	if phase > 1:
		for turn: float in [-0.5, 0.0, 0.5]:
			eruption(global_position + get_forward() * 4.0, 9, 1.9, 16.0, 0.0, turn)
		await track(1.6, 1.8)


func _boom_sweep() -> void:
	var side := 1.0 if get_forward().cross(get_player_direction()).y > 0.0 else -1.0
	_upper_goal = -side * 0.9
	await charge_up(0.7)
	_upper_goal = side * 1.3
	_wheel_speed = 16.0
	await wait(0.25)
	swipe(9.5, 3.6, 24.0)
	await wait(0.6)
	_upper_goal = 0.0


func _animate(delta: float) -> void:
	_boom_pitch = lerpf(_boom_pitch, _boom_goal, 1.0 - exp(-4.0 * delta))
	_upper_yaw = lerpf(_upper_yaw, _upper_goal, 1.0 - exp(-7.0 * delta))
	var shiver := randf_range(-1, 1) * 0.008 * velocity.length()
	model.part("Body").position = Vector3(shiver, absf(shiver), 0)
	model.part("Upper").rotation.y = _upper_yaw
	model.part("Boom").rotation.x = _boom_pitch
	model.part("Wheel").rotate_x(-_wheel_speed * delta)
	if _wheel_speed > 8.0 and randf() < 0.3:
		Battle.current.effects.sparks(_at("Wheel") + Vector3.DOWN * 1.8, Vector3.BACK, glow, 0.9)

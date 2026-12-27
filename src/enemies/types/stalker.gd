class_name StalkerEnemy
extends Enemy
## Jäger: Scharfschütze. Ein roter Strahl kündigt den Schuss an. Kommt die Figur zu
## nah, springt er per Energie an eine andere Stelle.

var _laser_width := 0.0
var _laser_end := Vector3.ZERO
var _pitch := 0.0
var _recoil := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/stalker.scn")


func _setup() -> void:
	max_health = 75.0
	speed = 2.2
	turn_rate = 5.0
	body_radius = 0.45
	body_height = 1.5
	aim_height = 1.15
	cores = 5
	color = Color(1.0, 0.2, 0.15)
	walker = Walker.new()
	walker.step_length = 0.9
	walker.step_time = 0.26
	walker.step_height = 0.3
	walker.ankle = 0.05
	for k in 3:
		var a := PI + TAU * k / 3.0
		var out := Vector3(sin(a), 0, cos(a))
		walker.add_leg(Limb.new(model, "Leg%d" % k, 0.68, 0.8), out * 0.16, out * 0.85, out * 0.6 + Vector3.UP, k)


func _behave() -> void:
	var next_attack := _time + randf_range(0.8, 2.0)
	while true:
		turn_to(get_player_direction())
		strafe(9.0, 20.0)
		if get_player_distance() < 4.5:
			await _blink()
		elif _time > next_attack and sees_player() and request_attack():
			await _snipe()
			release_attack()
			next_attack = _time + randf_range(1.8, 3.0)
		await ticked


func _snipe() -> void:
	stop()
	var start := _time
	Sound.play(&"charge", global_position, -5.0)
	var muzzle := model.part("Muzzle")
	while _time < start + 1.25 / Battle.current.difficulty.enemy_speed:
		turn_to(get_player_direction(), 9.0)
		_laser_end = get_player_position() + Vector3.UP * 1.1
		_laser_width = 0.012 + (_time - start) * 0.012
		model.set_charge((_time - start) * 2.0)
		await ticked
	# Kurzer Halt vor dem Schuss: Jetzt ist der Moment zum Ausweichen.
	_laser_width = 0.05
	await wait(0.16)
	_laser_width = 0.0
	model.set_charge(0.0)
	var from := muzzle.global_position
	var direction := (_laser_end - from).normalized()
	var battle := Battle.current
	var shot := battle.projectiles.fire(Hit.Team.ENEMY, from, direction * 75.0, 24.0, 0.13, _get_shot_color())
	shot.force = 7.0
	battle.effects.muzzle(from, direction, _get_shot_color(), 0.9)
	Sound.play(&"shot_lance", from, -5.0)
	_recoil = 1.0


func _blink() -> void:
	stop()
	var battle := Battle.current
	battle.effects.warp(get_aim_position(), color)
	Sound.play(&"warp", global_position, -4.0)
	for attempt in 10:
		var spot := Vector3(territory.x, territory.y, territory.z) + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * territory.w * randf_range(0.4, 0.85)
		var height := battle.find_floor(spot, 1.5, 3.0)
		if not is_nan(height) and spot.distance_to(get_player_position()) > 6.0:
			global_position = Vector3(spot.x, height + 0.05, spot.z)
			reset_physics_interpolation()
			walker.reset()
			break
	battle.effects.warp(get_aim_position(), color)
	await wait(0.6)


func _animate(delta: float) -> void:
	_recoil = maxf(_recoil - delta * 3.0, 0.0)
	var body := model.part("Body")
	body.position = Vector3(0, 0.95, _recoil * 0.15) + walker.get_body_offset()
	_pitch = lerpf(_pitch, atan2(get_player_position().y + 1.1 - get_aim_position().y, maxf(get_player_distance(), 1.0)), 1.0 - exp(-10.0 * delta))
	var head := model.part("Head")
	head.rotation.x = _pitch + _recoil * 0.25
	head.position.z = -0.05 + _recoil * 0.2
	walker.apply(model.global_transform, body.transform)
	if _laser_width > 0.0 and _stun <= 0.0:
		Battle.current.effects.beam(model.part("Muzzle").global_position, _laser_end, _get_shot_color(), _laser_width, 0.03)

extends FloatBoss
## Level 19: Omega-Wächter. Drei Kugeln wechseln sich ab. Nur die leuchtende greift an
## und nur sie ist verwundbar.

var _active := 0
var _roll := 0.0
var _roll_goal := 0.0
var _zones: Array[HitZone] = []
var _reach := 2.9


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/omega_guardian.scn")


func _setup() -> void:
	display_name = "OMEGA-WÄCHTER"
	epithet = "Drei Stimmen, ein Urteil"
	glow = Color(1.0, 0.62, 0.14)
	speed = 4.6
	turn_rate = 2.6
	body_radius = 2.6
	aim_height = 0.0
	hover = 5.2
	for k in 3:
		_zones.append(add_weak_point("Orb%d" % k, 1.15, Vector3(0, 0, -0.1), 1.3))
	add_zone("Body", Vector3(1.6, 1.6, 1.2), Vector3.ZERO, 0.5)
	_activate(0)


func get_aim_position() -> Vector3:
	return _at("Orb%d" % _active)


func _fight() -> void:
	_activate((_active + 1) % 3)
	await circle(1.4, 13.0)
	match _active:
		0:
			await sweep_beam("Orb0", 2.3, 1.9 - phase * 0.2, 23.0)
			if phase > 0:
				await sweep_beam("Orb0", 2.3, 1.5, 23.0, 0.6)
		1:
			await missiles(["Orb1"], 7 + phase * 3)
			await volley(["Orb1"], 14 + phase * 4, 0.09, 23.0, 8.0, 0.07)
		2:
			await spiral("Orb2", 3 + phase, 3.2, 0.12, 11.0)
			await bombard(3, 4 + phase, 2.3, 1.05, 0.45, 18.0)
	await track(0.7)
	if phase > 0:
		await _triangle_burst()
	if phase == 2:
		hover = 2.8
		_roll_goal += TAU
		await rush(18.0, 28.0, 0.7, 28.0)
		hover = 5.2
		await summon([BulwarkEnemy, StalkerEnemy], 2)
	await track(0.8)


## Alle drei Kugeln feuern versetzte Ringe.
func _triangle_burst() -> void:
	_roll_goal += TAU / 3.0
	for k in 3 + phase:
		burst(_at("Orb%d" % (k % 3)), 18, 11.5, 9.0, k * 0.12)
		await track(0.42)


func _activate(index: int) -> void:
	_active = index
	for k in 3:
		_zones[k].multiplier = 1.4 if k == index else 0.3
		_zones[k].is_weak_point = k == index
		var mesh: MeshInstance3D = model.part("Orb%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"glow_tint", Color(0, 0, 0, 0) if k == index else Color(0.1, 0.13, 0.13, 0.9))
	_roll_goal += TAU / 3.0
	Sound.play(&"warp", _at("Orb%d" % index))
	Battle.current.effects.flare(_at("Orb%d" % index), 2.0, glow, 0.3)


func _animate_parts(delta: float) -> void:
	_roll = lerpf(_roll, _roll_goal, 1.0 - exp(-3.0 * delta))
	model.part("Body").rotation.z = -_roll
	for k in 3:
		var a := TAU * k / 3.0 + _roll
		var node := model.part("Orb%d" % k)
		node.position = Vector3(sin(a), cos(a), 0) * (_reach + sin(_time * 1.6 + k * 2.0) * 0.12)
		node.rotation = Vector3(sin(_time * 0.9 + k) * 0.12, sin(_time * 0.7 + k * 2.0) * 0.15, _time * (0.9 if k == _active else 0.15))
	if randf() < 0.06:
		Battle.current.effects.lightning(_at("Orb0"), _at("Orb%d" % (1 + randi() % 2)), Color(0.15, 0.95, 0.9), 0.03)

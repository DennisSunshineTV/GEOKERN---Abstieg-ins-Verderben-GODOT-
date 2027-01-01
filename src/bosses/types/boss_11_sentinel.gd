extends MechBoss
## Level 11: Sentinel IX. Erst die drei Würfel zerstören, dann ist er verwundbar.

var _cubes: Array[SentinelCube] = []
var _bubble := MeshInstance3D.new()


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/sentinel.scn")


func _setup() -> void:
	display_name = "SENTINEL IX"
	epithet = "Letzter Befehl: niemand kommt vorbei"
	glow = Color(0.15, 0.95, 0.9)
	speed = 4.6
	turn_rate = 3.6
	body_radius = 1.3
	aim_height = 4.6
	hip_height = 3.2
	shoulder = Vector3(1.4, 1.95, 0)
	rest_pose = Vector3(1.9, 2.2, -0.6)
	build_rig(Vector2(1.65, 1.75), Vector2(1.35, 1.35), 0.55, 0.85, 0.28)
	walker.step_time = 0.42
	add_weak_point("Torso", 0.6, Vector3(0, 1.45, -0.6))
	add_zone("Torso", Vector3(2.4, 1.8, 1.3), Vector3(0, 1.4, 0), 0.7)
	add_zone("Head", Vector3(0.7, 0.9, 0.8), Vector3(0, 0.35, 0), 1.2)
	for k in 2:
		add_zone("Leg%dLower" % k, Vector3(0.7, 1.8, 0.7), Vector3(0, -0.85, 0), 0.5)
	var sphere := SphereMesh.new()
	sphere.radius = 3.4
	sphere.height = 7.4
	_bubble.mesh = sphere
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/combat/shaders/energy_shield.gdshader")
	material.set_shader_parameter(&"is_sphere", true)
	_bubble.material_override = material
	_bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bubble.set_instance_shader_parameter(&"shield_color", Color(0.1, 0.6, 0.6))
	_bubble.position.y = 3.6
	model.add_child(_bubble)


func _get_toughness() -> float:
	return 0.8


func _fight() -> void:
	await _call_cubes()
	if phase == 1:
		await minefield(7, 6.0)
	elif phase == 2:
		await encircle(2)
	while _cubes.any(func(cube: Variant) -> bool: return is_instance_valid(cube) and not cube._is_dead):
		await circle(1.2, 12.0)
		fan(_at("Torso") + Vector3.UP * 1.4, 7 + phase * 2, 1.3, 16.0)
		await track(0.8)
	is_invulnerable = false
	Battle.current.effects.explosion(get_aim_position(), 2.0, glow)
	Sound.play(&"shield_break", global_position)
	lean = -0.3
	await wait(1.6)
	lean = 0.0
	var until := _time + 17.0
	var known := phase
	while _time < until and phase == known:
		await _exposed_attack()


func _calm() -> void:
	super()
	for cube: Variant in _cubes:
		if is_instance_valid(cube) and not cube._is_dead:
			cube.health.hurt(INF)
	_cubes.clear()


func _exposed_attack() -> void:
	match randi() % 4:
		0:
			await approach(6.0, 1.6, 1.3)
			await punch(randi() % 2, 6.5, 20.0, 0.45)
		1:
			await sweep_beam("Head", 2.0, 1.6)
		2:
			for k in 2 + phase:
				burst(_at("Torso") + Vector3.UP * 1.4, 18, 11.0, 9.0, k * 0.17)
				await track(0.55)
		3:
			await spiral("Head", 2 + phase, 2.4)
	await track(0.6)


func _call_cubes() -> void:
	is_invulnerable = true
	_cubes.clear()
	set_arms(Vector3(-2.6, 5.4, -0.4), Vector3(2.6, 5.4, -0.4))
	Sound.play(&"charge", global_position)
	for k in 3:
		var cube := SentinelCube.new()
		cube.owner_boss = self
		cube.index = k
		cube.position = global_position + Vector3(sin(TAU * k / 3.0) * 4.0, 3.0, cos(TAU * k / 3.0) * 4.0)
		get_parent().add_child(cube)
		_cubes.append(cube)
		_minions.append(cube)
		await wait(0.3)
	rest_arms()


func _animate(delta: float) -> void:
	super(delta)
	_bubble.visible = is_invulnerable and _dying < 0.0

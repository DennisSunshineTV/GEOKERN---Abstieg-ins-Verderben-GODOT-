extends TestCase
## Prüft die Kamera im echten Testgelände: Kollision, Ruhe, Automatik und Übergänge.

const SANDBOX := preload("res://src/levels/sandbox/sandbox.tscn")

var _level: Level
var _player: Player
var _camera: PlayerCamera


func before_each() -> void:
	if get_tree().current_scene:
		get_tree().unload_current_scene()
	_level = SANDBOX.instantiate()
	add_child(_level)
	_player = _level.player
	_camera = _level.camera
	GameInput.device = GameInput.Device.XBOX
	await _frames(20)


func after_each() -> void:
	for action: StringName in [InputActions.MOVE_FORWARD, InputActions.MOVE_RIGHT,
			InputActions.LOOK_LEFT, InputActions.LOOK_RIGHT, InputActions.LOOK_UP,
			InputActions.LOOK_DOWN, InputActions.AIM, InputActions.JUMP]:
		Input.action_release(action)
	Settings.reset_to_defaults()
	GameInput.device = GameInput.Device.KEYBOARD
	GameInput.gameplay_active = false
	_level.queue_free()
	await _frames(2)


func test_never_enters_walls() -> void:
	# Raummitte, Ecke, enger Gang, unter der Decke am Rand
	for spot: Vector3 in [Vector3(0, 0, 20), Vector3(4.3, 0, 24.3), Vector3(14.3, 0, 20), Vector3(-4.4, 0, 16)]:
		_place(spot)
		for look: StringName in [InputActions.LOOK_RIGHT, InputActions.LOOK_UP, InputActions.LOOK_DOWN]:
			Input.action_press(look)
			Input.action_press(InputActions.LOOK_LEFT, 0.6)
			await _check_view(70, "bei %s" % spot)
			Input.action_release(look)
			Input.action_release(InputActions.LOOK_LEFT)


func test_running_through_door_stays_clear() -> void:
	_place(Vector3(0, 0, 9), PI)
	Input.action_press(InputActions.MOVE_FORWARD)
	await _check_view(130, "in der Tür")


func test_aiming_against_wall_stays_clear() -> void:
	_place(Vector3(4.4, 0, 20))
	Input.action_press(InputActions.AIM)
	await _check_view(60, "beim Zielen an der Wand")


## Steht Taven mit dem Rücken an der Wand, verschwindet die Waffe mit ihm aus dem Bild.
func test_weapon_fades_with_figure() -> void:
	var rig := _player.combat.rig
	var meshes := rig.find_children("*", "MeshInstance3D", true, false)
	check(meshes.size() >= PlayerCombat.WEAPONS.size(), "Alle Waffen haben sichtbare Teile")
	for gap: float in [0.45, 3.0]:
		_place(Vector3(0, 0, 25.0 - gap))
		Input.action_press(InputActions.AIM)
		await _frames(60)
		var shown := _player.model.visibility
		check(shown < 0.1 if gap < 1.0 else shown > 0.99, "%.2f m vor der Wand: Taven zu %.2f sichtbar" % [gap, shown])
		for mesh: MeshInstance3D in meshes:
			var amount: Variant = mesh.get_instance_shader_parameter(&"visibility")
			check(absf((1.0 if amount == null else amount) - shown) < 0.05, "%s ist so sichtbar wie Taven" % mesh.name)


## Ich-Ansicht: Kamera in den Augen, vom Körper nur der Schatten, dazu Arme und Waffe.
func test_first_person_looks_through_the_eyes() -> void:
	Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
	_place(Vector3(0, 0, 8))
	await _frames(60)
	var model := _player.model
	check(_player.is_first_person, "Ich-Ansicht ist aktiv")
	check_close(_camera.global_position.y, _player.position.y + PlayerCamera.EYE_HEIGHT, "Augenhöhe")
	check_equal(model._body.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "Körper wirft nur Schatten")
	check_equal(model._head.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "Kopf wirft nur Schatten")
	check(not model._arms.is_empty() and model._arms[0].visible, "Die Arme sind zu sehen")
	check(_player.combat.rig._current.visible and _player.combat.rig.get_raise() > 0.9, "Die Waffe ist ohne Zielen oben")
	var muzzle := _camera.global_transform.affine_inverse() * _player.combat.rig.get_muzzle()
	check(muzzle.z < -0.7 and muzzle.x > 0.05 and muzzle.y < 0.0, "Die Mündung liegt rechts unten im Bild: %.2v" % muzzle)
	# Seitlich laufen dreht weder Kamera noch Figur, auch nicht mit „Mitdrehen“.
	check(absf(await _get_turn_while_strafing()) < 0.01, "Seitlich laufen dreht die Kamera nicht")
	check(absf(angle_difference(_player.facing, _camera.global_rotation.y)) < 0.05, "Die Figur blickt mit der Kamera")
	_tap(InputActions.JUMP)
	var peak := 0.0
	var top := 0.0
	for i in 60:
		await get_tree().process_frame
		top = maxf(top, _camera.global_position.y - PlayerCamera.EYE_HEIGHT)
		peak = maxf(peak, _player.position.y)
	check(peak > 0.5 and absf(top - peak) < 0.1, "Der Blick springt voll mit: %.2f von %.2f m" % [top, peak])


func test_first_person_never_enters_walls() -> void:
	Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
	for spot: Vector3 in [Vector3(4.6, 0, 24.6), Vector3(14.3, 0, 20)]:
		_place(spot)
		Input.action_press(InputActions.MOVE_FORWARD)
		var deepest := 0.0
		var eye_ray := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, CameraProbe.WORLD_LAYER)
		for i in 9:
			_camera._yaw = TAU * i / 9.0
			await _check_view(30, "in der Ich-Ansicht bei %s" % spot)
			eye_ray.from = _camera.global_position
			eye_ray.to = _player.combat.rig.get_muzzle()
			var hit := _level.get_world_3d().direct_space_state.intersect_ray(eye_ray)
			if not hit.is_empty():
				deepest = maxf(deepest, eye_ray.to.distance_to(hit.position))
		check(deepest < 0.05, "Die Waffe weicht vor der Wand zurück, sie ragt %.2f m hinein" % deepest)
		Input.action_release(InputActions.MOVE_FORWARD)


func test_view_can_change_while_playing() -> void:
	_place(Vector3(0, 0, 8))
	for round_index in 2:
		Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
		await _frames(20)
		check(_player.is_first_person and _distance() < 0.4, "Wechsel in die Ich-Ansicht: %.2f m" % _distance())
		Settings.set_value(Settings.CAMERA_VIEW, Settings.View.THIRD_PERSON)
		await _frames(150)
		check(not _player.is_first_person and _distance() > 4.3, "Zurück hinter die Figur: %.2f m" % _distance())
		check_equal(_player.model._body.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "Der Körper ist wieder da")
		check(not _player.model._arms[0].visible, "Die Arme der Ich-Ansicht sind weg")
		check(_player.model.get_bone_pose_position(TavenRig.Bone.CHEST).is_equal_approx(
				TavenRig.get_offset(TavenRig.Bone.CHEST)), "Die Brust sitzt wieder richtig")


## In einer Zwischensequenz ist Taven ganz zu sehen, danach geht es in die Ich-Ansicht zurück.
func test_first_person_shows_figure_in_cinematics() -> void:
	Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
	_place(Vector3(0, 0, 8))
	await _frames(10)
	var film := Camera3D.new()
	_level.add_child(film)
	film.global_position = _player.global_position + Vector3(0, 1.5, -3)
	film.make_current()
	await _frames(5)
	check(not _player.is_first_person and _player.model.visibility > 0.99, "Taven ist im Film zu sehen")
	_camera.make_current()
	await _frames(5)
	check(_player.is_first_person, "Danach wieder Ich-Ansicht")
	film.queue_free()


func test_distance_recovers_smoothly() -> void:
	_place(Vector3(3, 0, 14.2))
	await _frames(40)
	check(_distance() < 3.0, "Wand im Rücken holt die Kamera heran: %.2f m" % _distance())
	Input.action_press(InputActions.MOVE_FORWARD)
	var last := _distance()
	var worst := 0.0
	for i in 150:
		await get_tree().process_frame
		worst = maxf(worst, _distance() - last)
		last = _distance()
	check(last > 4.3, "Entfernung kehrt zurück: %.2f m" % last)
	check(worst < 0.2, "Ruckfrei zurück, größter Sprung %.2f m" % worst)


func test_respawn_does_not_sweep_through_level() -> void:
	_player.teleport(Transform3D(Basis.IDENTITY, Vector3(-30, -20, -30)))
	_level.respawn_player()
	for i in 20:
		await get_tree().process_frame
		var gap := _camera.global_position.distance_to(_player.global_position)
		check(gap < 6.5, "Bild %d nach dem Neustart: Kamera %.1f m entfernt" % [i, gap])


func test_pillars_are_ignored_in_passing() -> void:
	Settings.set_value(Settings.CAMERA_ASSIST, false)
	_place(Vector3(-26, 0, 17.5))
	Input.action_press(InputActions.MOVE_RIGHT)
	var nearest := INF
	for i in 170:
		await get_tree().process_frame
		nearest = minf(nearest, _camera._distance)
	check(_player.position.x > -13.0, "An den Säulen vorbei: x = %.1f" % _player.position.x)
	check(nearest > 4.2, "Kleinste Entfernung %.2f m" % nearest)


func test_pillar_does_not_hide_standing_player() -> void:
	for x: float in [-16.0, -15.7, -15.4, -15.2, -15.0, -14.6]:
		_place(Vector3(x, 0, 17.5))
		await _frames(150)
		var ray := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP * 1.2,
				_camera.global_position, CameraProbe.WORLD_LAYER)
		check(_level.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), "Figur ist zu sehen, x = %.1f" % x)


func test_jump_keeps_image_calm() -> void:
	await _frames(30)
	var start := _camera.global_position.y
	_tap(InputActions.JUMP)
	var peak := 0.0
	var player_peak := 0.0
	for i in 60:
		await get_tree().process_frame
		peak = maxf(peak, _camera.global_position.y - start)
		player_peak = maxf(player_peak, _player.position.y)
	check(player_peak > 0.5, "Figur ist gesprungen")
	check(peak < player_peak * 0.4, "Kamera steigt %.2f m bei %.2f m Sprung" % [peak, player_peak])


func test_recenter_turns_behind_player() -> void:
	_camera._yaw = 2.5
	_tap(InputActions.CAMERA_RESET)
	await _frames(60)
	check(absf(angle_difference(_camera.global_rotation.y, _player.facing)) < 0.05, "Hinter der Figur")


func test_assist_follows_only_when_wanted() -> void:
	check(await _get_turn_while_strafing() < -0.5, "Gamepad: Kamera dreht mit")
	Settings.set_value(Settings.CAMERA_ASSIST, false)
	check(absf(await _get_turn_while_strafing()) < 0.01, "Abgeschaltet: Kamera bleibt")
	Settings.set_value(Settings.CAMERA_ASSIST, true)
	GameInput.device = GameInput.Device.KEYBOARD
	check(absf(await _get_turn_while_strafing()) < 0.01, "Maus: Kamera bleibt")


func test_turn_speed_setting_affects_stick_and_assist() -> void:
	var assisted: Array[float] = []
	var manual: Array[float] = []
	for sensitivity: float in [1.0, 0.5]:
		Settings.set_value(Settings.LOOK_SENSITIVITY, sensitivity)
		assisted.append(absf(await _get_turn_while_strafing()))
		_place(Vector3(0, 0, 8))
		Input.action_press(InputActions.LOOK_RIGHT)
		await _frames(30)
		Input.action_release(InputActions.LOOK_RIGHT)
		manual.append(absf(_camera.global_rotation.y))
	check(assisted[1] < assisted[0] * 0.7, "Mitdrehen: %.2f statt %.2f" % [assisted[1], assisted[0]])
	check(absf(manual[1] - manual[0] * 0.5) < 0.05, "Stick: %.2f statt %.2f" % [manual[1], manual[0]])


func test_aim_moves_over_shoulder_and_back() -> void:
	Input.action_press(InputActions.AIM)
	await _frames(50)
	check(_distance() < 2.9, "Näher heran: %.2f m" % _distance())
	check(_camera.fov < 52.0, "Engeres Sichtfeld: %.1f" % _camera.fov)
	var local := _camera.global_transform.affine_inverse() * (_player.global_position + Vector3.UP)
	check(local.x < -0.4, "Figur steht links im Bild: %.2f" % local.x)
	Input.action_release(InputActions.AIM)
	await _frames(110)
	check(_distance() > 4.6 and _camera.fov > 63.0, "Zurück zur Übersicht")


func test_player_stands_beside_the_crosshair() -> void:
	for device: GameInput.Device in [GameInput.Device.KEYBOARD, GameInput.Device.XBOX]:
		GameInput.device = device
		_place(Vector3(0, 0, 8))
		await _frames(60)
		var local := _camera.global_transform.affine_inverse() * (_player.global_position + Vector3.UP * 1.4)
		check(local.x < -0.7, "Figur steht links vom Fadenkreuz: %.2f" % local.x)


func test_shoulder_moves_smoothly_through_door() -> void:
	# Dicht am rechten Rahmen vorbei, dort fehlt der Platz neben der Figur.
	_place(Vector3(-0.5, 0, 9), PI)
	Input.action_press(InputActions.MOVE_FORWARD)
	await _frames(10)
	var last := _camera.global_position.x
	var worst := 0.0
	for i in 130:
		await get_tree().process_frame
		worst = maxf(worst, absf(_camera.global_position.x - last))
		last = _camera.global_position.x
	check(worst < 0.12, "Größter seitlicher Sprung %.2f m" % worst)


func test_shake_fades_and_can_be_disabled() -> void:
	_camera.add_shake(1.0)
	await _frames(3)
	check(absf(_camera.h_offset) + absf(_camera.v_offset) > 0.001, "Erschütterung sichtbar")
	await _frames(60)
	check_equal(_camera.h_offset, 0.0, "Klingt aus")
	Settings.set_value(Settings.CAMERA_SHAKE, 0.0)
	_camera.add_shake(1.0)
	await _frames(3)
	check_equal(_camera.h_offset, 0.0, "Abschaltbar")


## Kein Bild darf in einer Wand stehen oder durch eine Wand auf die Figur blicken.
func _check_view(frames: int, place: String) -> void:
	var space := _level.get_world_3d().direct_space_state
	var sphere := PhysicsShapeQueryParameters3D.new()
	sphere.shape = SphereShape3D.new()
	(sphere.shape as SphereShape3D).radius = CameraProbe.RADIUS * 0.8
	sphere.collision_mask = CameraProbe.WORLD_LAYER
	var inside := 0
	var hidden := 0
	for i in frames:
		await get_tree().process_frame
		sphere.transform = Transform3D(Basis.IDENTITY, _camera.global_position)
		if not space.intersect_shape(sphere, 1).is_empty():
			inside += 1
		var head := _player.get_global_transform_interpolated().origin + Vector3.UP * 1.4
		var ray := PhysicsRayQueryParameters3D.create(head, _camera.global_position, CameraProbe.WORLD_LAYER)
		if not space.intersect_ray(ray).is_empty():
			hidden += 1
	check_equal(inside, 0, "Bilder in der Wand %s" % place)
	# Die Kamera zieht um Ecken weich nach, einzelne Streifer sind erlaubt.
	check(hidden <= frames / 20, "Verdeckte Bilder %s: %d von %d" % [place, hidden, frames])


func _get_turn_while_strafing() -> float:
	_place(Vector3(0, 0, 8))
	Input.action_press(InputActions.MOVE_RIGHT)
	await _frames(110)
	Input.action_release(InputActions.MOVE_RIGHT)
	return angle_difference(0.0, _camera.global_rotation.y)


func _place(position: Vector3, yaw := 0.0) -> void:
	_player.teleport(Transform3D(Basis(Vector3.UP, yaw), position))
	_camera.snap_to_target()
	_camera._since_manual = 0.0


func _distance() -> float:
	return _camera.global_position.distance_to(
			_player.get_global_transform_interpolated().origin + Vector3.UP * 1.5)


func _tap(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(1)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

class_name WeaponRig
extends Node3D
## Zeigt die Waffe und legt Tavens Hände an sie an.
##
## Hängt am Skelett und rechnet in dessen Raum. Drei Lagen gehen ineinander über:
## auf dem Rücken, locker vor dem Körper und im Anschlag. In der Ich-Ansicht hängt die
## Waffe dagegen an der Kamera.

const Bone := TavenRig.Bone
const HAND_LENGTH := 0.075
## So weit gleitet der Vorderschaft beim Durchladen nach hinten.
const PUMP_TRAVEL := 0.055
## Ich-Ansicht, gemessen vom Auge: Griff in der Hüfte und beim Zielen (dort liegt die
## Oberkante der Waffe um [constant SIGHT_GAP] unter dem Fadenkreuz) sowie die Brust.
const VIEW_HIP := Vector3(0.16, -0.225, -0.44)
const VIEW_AIM_DEPTH := -0.45
const SIGHT_GAP := 0.035
const VIEW_CHEST := Vector3(0.04, -0.49, -0.2)
const VIEW_CHEST_TWIST := -0.8
## So weit weicht die Waffe vor einer Wand zurück.
const VIEW_RETREAT := 0.5

var combat: PlayerCombat
var model: TavenModel

var _models: Dictionary[StringName, Node3D] = {}
var _meshes: Array[MeshInstance3D] = []
var _visibility := 1.0
var _current: Node3D
var _muzzle: Marker3D
var _support: Marker3D
var _magazine: Node3D
var _magazine_rest := Vector3.ZERO
## Vorderschaft, den die linke Hand nach jedem Schuss durchzieht. Hat nur die Shotgun.
var _pump: Node3D
var _pump_rest := Vector3.ZERO
var _drawn := 0.0
var _raise := 0.0
var _pitch := 0.0
var _yaw := 0.0
var _kick := Spring.new(5.5, 0.55)
var _bob := 0.0
## Geste des linken Arms: 1 = ausgestreckt für eine Fähigkeit.
var _cast := 0.0
## Ich-Ansicht: Übergang zum Zielen, Nachziehen beim Drehen und Zurückweichen vor Wänden.
var _view_aim := 0.0
var _sway_yaw := Spring.new(3.2, 0.7)
var _sway_pitch := Spring.new(3.2, 0.7)
var _sink := Spring.new(2.6, 0.5)
var _last_look := Vector2.ZERO
var _retreat := 0.0
## Oberkante je Waffe, gemessen vom Griff.
var _tops: Dictionary[StringName, float] = {}
var _holds_chest := false


func _init(p_combat: PlayerCombat, p_model: TavenModel) -> void:
	combat = p_combat
	model = p_model
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	for data in PlayerCombat.WEAPONS:
		var node: Node3D = data.model.instantiate()
		node.visible = false
		add_child(node)
		_models[data.id] = node
		var top := 0.0
		for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			_meshes.append(mesh)
			top = maxf(top, (node.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()).end.y)
		_tops[data.id] = top
	combat.weapon_changed.connect(_show_weapon)
	combat.fired.connect(func(data: WeaponData) -> void: _kick.velocity += data.kick * 16.0)
	combat.ability_used.connect(func(_id: StringName) -> void: _cast = 1.0)
	combat.player.landed.connect(func(speed: float) -> void: _sink.velocity -= clampf(speed * 0.05, 0.05, 0.7))
	if combat.weapon:
		_show_weapon()


## 1 = im Anschlag, 0 = locker oder auf dem Rücken.
func get_raise() -> float:
	return _raise * _drawn


func get_drawn() -> float:
	return _drawn


func get_muzzle() -> Vector3:
	return _muzzle.global_position


## Vor [method TavenModel.apply_pose]: dreht den Oberkörper in den Anschlag.
func prepare(pose: TavenPose, delta: float) -> void:
	if _current == null:
		return
	var player := combat.player
	var switching := combat.switch_progress >= 0.0 and combat.switch_progress < 0.5
	var allowed := player.state != Player.State.DODGE and not player.is_down \
			and player.action == Player.Action.NONE and not switching
	_drawn = move_toward(_drawn, 1.0 if combat.is_drawn() and allowed else 0.0, delta * 9.0)
	var aims := combat.is_in_stance() or player.is_aiming or player.is_first_person
	_raise = move_toward(_raise, 1.0 if aims and combat.reload_progress < 0.0 else 0.0,
			delta * (10.0 if aims else 4.5))
	_kick.update(0.0, delta)
	_cast = maxf(_cast - delta * 2.6, 0.0)
	_bob += delta * (1.6 + player.velocity.length() * 1.7)

	var camera := Battle.current.camera if Battle.current else null
	if camera:
		var rate := 1.0 - exp(-22.0 * delta)
		_pitch = lerpf(_pitch, camera.rotation.x, rate)
		_yaw = lerp_angle(_yaw, clampf(angle_difference(player.get_visual_facing(),
				camera.global_rotation.y), -1.1, 1.1), rate)
		if player.is_first_person:
			_prepare_view(camera, delta)
	var weight := _drawn * _raise
	pose.spine += Vector3(_pitch * 0.3, _yaw * 0.4 - 0.1, 0.0) * weight
	pose.chest += Vector3(_pitch * 0.4, _yaw * 0.45 - 0.28, 0.0) * weight
	pose.head += Vector3(_pitch * 0.25, _yaw * 0.1 + 0.36, -0.06) * weight
	pose.hips = pose.hips.lerp(Vector3(pose.hips.x * 0.4, pose.hips.y, pose.hips.z), weight)


## Nach [method TavenModel.apply_pose]: setzt Waffe und Hände.
func apply() -> void:
	if _current == null:
		return
	var in_view := combat.player.is_first_person
	_hold_chest(in_view)
	var chest := model.get_bone_global_pose(Bone.CHEST)
	var ready := smoothstep(0.0, 1.0, _drawn)
	var raise := smoothstep(0.0, 1.0, _raise)
	var back := chest * Transform3D(Basis.from_euler(Vector3(1.75, 0.35, 0.5)), Vector3(0.1, 0.0, 0.27))
	var frame := back
	if in_view:
		frame = _get_view_frame(ready)
	elif ready > 0.0:
		var aim := Basis.from_euler(Vector3(_pitch, _yaw, 0.0))
		var root := model.get_bone_global_pose(Bone.ROOT).basis
		aim = root * aim
		var pivot := chest * Vector3(0.14, 0.2, -0.04)
		var recoil := _kick.value
		var raised := Transform3D(aim * Basis.from_euler(Vector3(recoil * 0.1, 0, 0)),
				pivot + aim * Vector3(0.0, -0.02, -0.29 + recoil * 0.05))
		var low := chest * Transform3D(Basis.from_euler(Vector3(-0.55, 0.95, 0.15)),
				Vector3(0.13, -0.14 + sin(_bob) * 0.008, -0.27))
		var tilt := _get_reload_tilt()
		low = low * Transform3D(Basis.from_euler(Vector3(0.75, -0.55, 0.45) * tilt), Vector3(0.0, 0.08, -0.03) * tilt)
		frame = back.interpolate_with(low.interpolate_with(raised, raise), ready)
	transform = frame
	_current.visible = not in_view or _drawn > 0.0
	_fade_with_figure()

	var grip := smoothstep(0.35, 0.95, _drawn)
	if in_view:
		# Die Hände bleiben an der Waffe, auch während sie aus dem Bild sinkt.
		grip = 1.0 if _drawn > 0.0 else 0.0
		model.show_arms(_holds_chest)
	if grip > 0.0:
		var hand := frame.basis * Basis(Vector3.RIGHT, 1.25)
		model.solve_arm(Bone.UPPER_ARM_R, Transform3D(hand,
				frame.origin + hand.y * HAND_LENGTH), chest.basis * Vector3(0.75, -1.0, 0.45), grip)
		var hold := frame * (_support.position + _slide_pump())
		var reach := 1.0 - smoothstep(0.1, 0.3, _cast)
		if combat.reload_progress >= 0.0:
			hold = _get_reload_hand(frame, chest)
		var palm := frame.basis * Basis.from_euler(Vector3(0.5, 0.35, 1.45))
		model.solve_arm(Bone.UPPER_ARM_L, Transform3D(palm, hold + palm.y * HAND_LENGTH),
				chest.basis * Vector3(-0.8, -1.0, 0.25), grip * reach)
	if _cast > 0.0:
		var amount := smoothstep(0.0, 0.35, _cast)
		var out := chest.basis.orthonormalized() * Basis(Vector3.RIGHT, 1.5)
		var palm_at := _get_eye() * Vector3(-0.17, -0.13, -0.5) if in_view else chest * Vector3(-0.14, 0.16, -0.46)
		model.solve_arm(Bone.UPPER_ARM_L, Transform3D(out, palm_at),
				chest.basis * Vector3(-1.0, -0.6, 0.2), amount)


# --- Ich-Ansicht ---------------------------------------------------------------

func _prepare_view(camera: PlayerCamera, delta: float) -> void:
	_view_aim = lerpf(_view_aim, 1.0 if combat.player.is_aiming else 0.0, 1.0 - exp(-14.0 * delta))
	var look := Vector2(camera.global_rotation.y, camera.global_rotation.x)
	var rate := Vector2(angle_difference(_last_look.x, look.x), look.y - _last_look.y) / maxf(delta, 0.001)
	_last_look = look
	_sway_yaw.update(clampf(-rate.x * 0.018, -0.09, 0.09), delta)
	_sway_pitch.update(clampf(-rate.y * 0.018, -0.07, 0.07), delta)
	_sink.update(0.0, delta)

	# Vor einer Wand weicht die Waffe zurück, statt hineinzuragen.
	var space := get_world_3d().direct_space_state
	var tip := VIEW_HIP + _muzzle.position + Vector3.FORWARD * 0.08
	var gap := 0.0
	# Geradeaus und zur Mündung: Sie liegt weiter rechts und erreicht schräge Wände früher.
	for reach: Vector3 in [tip, Vector3(0.0, 0.0, tip.z)]:
		var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(
				camera.global_position, camera.global_transform * reach, 1))
		if not wall.is_empty():
			gap = maxf(gap, reach.length() - camera.global_position.distance_to(wall.position))
	_retreat = lerpf(_retreat, clampf(gap / VIEW_RETREAT, 0.0, 1.0), 1.0 - exp(-22.0 * delta))


## Lage der Kamera im Raum des Skeletts.
func _get_eye() -> Transform3D:
	var camera := Battle.current.camera
	return Transform3D(camera.global_basis, camera.global_position - combat.player.get_visual_position())


func _hold_chest(in_view: bool) -> void:
	if in_view and (_drawn > 0.0 or _cast > 0.0):
		_holds_chest = true
		model.hold_chest(_get_eye() * Transform3D(Basis(Vector3.UP, VIEW_CHEST_TWIST), VIEW_CHEST))
	elif _holds_chest:
		_holds_chest = false
		model.release_chest()


## Lage der Waffe im Bild. [param ready] 0 = unter dem Bildrand, 1 = in der Hand.
func _get_view_frame(ready: float) -> Transform3D:
	var pace := clampf(combat.player.velocity.length() / combat.player.movement.run_speed, 0.0, 1.2) \
			* float(combat.player.is_grounded())
	var calm := 1.0 - _view_aim * 0.8
	var at := VIEW_HIP.lerp(Vector3(0.0, -_tops[combat.weapon.id] - SIGHT_GAP, VIEW_AIM_DEPTH), _view_aim)
	at += Vector3(cos(_bob * 0.5) * 0.010, -absf(sin(_bob * 0.5)) * 0.012, 0.0) * pace * calm
	at.y += sin(_bob * 0.4) * 0.002 * calm + _sink.value * calm
	var turn := Vector3(0.015, 0.03, 0.0) * calm
	turn += Vector3(_sway_pitch.value, _sway_yaw.value, _sway_yaw.value * 0.6) * calm
	var recoil := _kick.value
	at.z += recoil * 0.05
	turn.x += recoil * lerpf(0.08, 0.03, _view_aim)
	var tilt := _get_reload_tilt()
	at += Vector3(-0.03, 0.02, 0.02) * tilt
	turn += Vector3(0.5, 0.25, 0.35) * tilt
	# Vor einer Wand zeigt der Lauf nach oben, der Rest der Waffe sinkt aus dem Bild.
	at += Vector3(0.05, -0.24, 0.23) * _retreat
	turn += Vector3(1.4, 0.0, 0.12) * _retreat
	at.y -= 0.4 * (1.0 - ready)
	turn.x -= 0.6 * (1.0 - ready)
	return _get_eye() * Transform3D(Basis.from_euler(turn), at)


## Blendet die Waffe zusammen mit Taven aus. Sonst steht sie riesig im Bild, wenn eine Wand
## im Rücken die Kamera ganz nah heranholt.
func _fade_with_figure() -> void:
	if is_equal_approx(_visibility, model.visibility):
		return
	_visibility = model.visibility
	for mesh in _meshes:
		mesh.set_instance_shader_parameter(&"visibility", _visibility)


func _show_weapon() -> void:
	if _current:
		_current.visible = false
		_magazine.position = _magazine_rest
	_current = _models[combat.weapon.id]
	_current.visible = true
	_muzzle = _current.get_node(^"%Muzzle")
	_support = _current.get_node(^"%Support")
	_magazine = _current.get_node(^"%Magazine")
	_magazine_rest = _magazine.position
	if _pump:
		_pump.position = _pump_rest
	_pump = _current.get_node_or_null(^"%Pump")
	if _pump:
		_pump_rest = _pump.position


## Durchladen in der Pause nach dem Schuss. Liefert den Weg für die linke Hand.
func _slide_pump() -> Vector3:
	if _pump == null:
		return Vector3.ZERO
	var t := combat.get_cooldown_progress()
	var slide := Vector3(0, 0, PUMP_TRAVEL * smoothstep(0.32, 0.46, t) * (1.0 - smoothstep(0.56, 0.7, t)))
	_pump.position = _pump_rest + slide
	return slide


## Waffe zum Nachladen schräg halten.
func _get_reload_tilt() -> float:
	var t := combat.reload_progress
	return 0.0 if t < 0.0 else smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(0.82, 1.0, t))


## Die linke Hand holt das Magazin, führt es zum Gürtel und setzt ein neues ein.
func _get_reload_hand(frame: Transform3D, chest: Transform3D) -> Vector3:
	var t := combat.reload_progress
	var slot := frame * (_magazine_rest + Vector3(0, -0.05, 0))
	var belt := chest * Vector3(-0.2, -0.42, -0.08)
	var away := smoothstep(0.24, 0.42, t) * (1.0 - smoothstep(0.5, 0.7, t))
	var hand := slot.lerp(belt, away)
	_magazine.global_transform = model.global_transform * Transform3D(frame.basis, hand + frame.basis * Vector3(0, 0.05, 0))
	_magazine.visible = t < 0.4 or t > 0.52
	if t > 0.72 or t < 0.2:
		_magazine.position = _magazine_rest
		_magazine.rotation = Vector3.ZERO
	var support := frame * _support.position
	return support.lerp(hand, smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(0.78, 0.96, t)))

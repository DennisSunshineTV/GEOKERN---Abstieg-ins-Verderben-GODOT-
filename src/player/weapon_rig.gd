class_name WeaponRig
extends Node3D
## Zeigt die Waffe und legt Tavens Hände an sie an.
##
## Hängt am Skelett und rechnet in dessen Raum. Drei Lagen gehen ineinander über:
## auf dem Rücken, locker vor dem Körper und im Anschlag.

const Bone := TavenRig.Bone
const HAND_LENGTH := 0.075
## So weit gleitet der Vorderschaft beim Durchladen nach hinten.
const PUMP_TRAVEL := 0.055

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
		_meshes.append_array(node.find_children("*", "MeshInstance3D", true, false))
	combat.weapon_changed.connect(_show_weapon)
	combat.fired.connect(func(data: WeaponData) -> void: _kick.velocity += data.kick * 16.0)
	combat.ability_used.connect(func(_id: StringName) -> void: _cast = 1.0)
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
	var aims := combat.is_in_stance() or player.is_aiming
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
	var weight := _drawn * _raise
	pose.spine += Vector3(_pitch * 0.3, _yaw * 0.4 - 0.1, 0.0) * weight
	pose.chest += Vector3(_pitch * 0.4, _yaw * 0.45 - 0.28, 0.0) * weight
	pose.head += Vector3(_pitch * 0.25, _yaw * 0.1 + 0.36, -0.06) * weight
	pose.hips = pose.hips.lerp(Vector3(pose.hips.x * 0.4, pose.hips.y, pose.hips.z), weight)


## Nach [method TavenModel.apply_pose]: setzt Waffe und Hände.
func apply() -> void:
	if _current == null:
		return
	var chest := model.get_bone_global_pose(Bone.CHEST)
	var ready := smoothstep(0.0, 1.0, _drawn)
	var raise := smoothstep(0.0, 1.0, _raise)
	var back := chest * Transform3D(Basis.from_euler(Vector3(1.75, 0.35, 0.5)), Vector3(0.1, 0.0, 0.27))
	var frame := back
	if ready > 0.0:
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
	_current.visible = true
	_fade_with_figure()

	var grip := smoothstep(0.35, 0.95, _drawn)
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
		model.solve_arm(Bone.UPPER_ARM_L, Transform3D(out, chest * Vector3(-0.14, 0.16, -0.46)),
				chest.basis * Vector3(-1.0, -0.6, 0.2), amount)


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

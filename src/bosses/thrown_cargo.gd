class_name ThrownCargo
extends Node3D
## Schwere Last, die ein Boss greift und wirft: Güterwagen oder Container. Nach dem
## Aufprall bleibt sie eine Weile liegen und gibt Deckung, bis der Boss sie zertritt.

const REST_TIME := 7.0
const FADE_TIME := 0.7

var _model: MachineModel
var _size := Vector3.ONE
var _boss: Boss
var _carrier: Node3D
var _hold := Transform3D.IDENTITY
var _from := Transform3D.IDENTITY
var _goal := Transform3D.IDENTITY
var _spin_axis := Vector3.RIGHT
var _flight := 1.0
var _arc := 4.0
var _radius := 3.0
var _damage := 20.0
## Zeit seit dem Abwurf. Negativ = hängt noch am Greifer.
var _time := -1.0
var _has_landed := false
var _body: StaticBody3D


## [param carrier] ist das Greiferteil, an dem die Last hängt. Ohne Greifer fällt sie
## vom Ort, den [method drop] angibt.
static func create(boss: Boss, packed: PackedScene, size: Vector3, carrier: Node3D = null, hold := Transform3D.IDENTITY) -> ThrownCargo:
	var cargo := ThrownCargo.new()
	cargo.top_level = true
	cargo.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	cargo._boss = boss
	cargo._size = size
	cargo._carrier = carrier
	cargo._hold = hold
	cargo._model = MachineModel.new(packed)
	cargo.add_child(cargo._model)
	boss.add_child(cargo)
	cargo._process(0.0)
	return cargo


## Wirft die Last in hohem Bogen auf [param goal].
func throw_to(goal: Vector3, flight: float, radius: float, damage: float, arc := 4.0) -> void:
	_from = _model.global_transform.orthonormalized()
	_launch(goal, flight, radius, damage, arc)


## Lässt die Last aus [param height] Metern fallen.
func drop(goal: Vector3, height: float, flight: float, radius: float, damage: float) -> void:
	_from = Transform3D(Basis(Vector3.UP, randf() * TAU), goal + Vector3.UP * height)
	_launch(goal, flight, radius, damage, 0.0)


func _launch(goal: Vector3, flight: float, radius: float, damage: float, arc: float) -> void:
	_carrier = null
	_flight = flight
	_radius = radius
	_damage = damage
	_arc = arc
	_time = 0.0
	var way := (goal - _from.origin) * Vector3(1, 0, 1)
	var yaw := atan2(way.x, way.z) + randf_range(0.7, 1.3) if arc > 0.0 else randf() * TAU
	_goal = Transform3D(Basis(Vector3.UP, yaw), goal + Vector3.UP * _size.y * 0.5)
	_spin_axis = Vector3.UP.cross(way).normalized() if way.length() > 1.0 else Vector3.RIGHT
	Battle.current.effects.mark(goal, radius, flight, _boss.glow)


## Bricht auseinander, etwa unter den Füßen des Bosses.
func shatter() -> void:
	if not _has_landed or _time > _flight + REST_TIME:
		return
	_time = _flight + REST_TIME
	_remove_body()
	for k in 3:
		Battle.current.effects.debris(_goal.origin + _goal.basis.z * (k - 1) * _size.z * 0.3, Color(0.3, 0.2, 0.18), 1.6)
	Sound.play(&"crate_break", _goal.origin, 2.0)
	Battle.current.shake_at(_goal.origin, 0.25)


func _process(delta: float) -> void:
	_model.update(delta)
	if _time < 0.0:
		if _carrier:
			_model.global_transform = _carrier.global_transform.orthonormalized() * _hold
		return
	_time += delta
	var t := clampf(_time / _flight, 0.0, 1.0)
	if not _has_landed:
		var place := _from.origin.lerp(_goal.origin, t if _arc > 0.0 else t * t)
		place.y += 4.0 * _arc * t * (1.0 - t)
		var spin := Basis(_spin_axis, TAU * (1.0 - t)) if _arc > 0.0 else Basis.IDENTITY
		var turn := Basis(_from.basis.get_rotation_quaternion().slerp(_goal.basis.get_rotation_quaternion(), t))
		_model.global_transform = Transform3D(spin * turn, place)
	elif _time > _flight + REST_TIME:
		_remove_body()
		_model.set_dissolve((_time - _flight - REST_TIME) / FADE_TIME)
		if _time > _flight + REST_TIME + FADE_TIME:
			queue_free()


func _physics_process(_delta: float) -> void:
	if _time < _flight:
		return
	if not _has_landed:
		_land()
	elif _body == null and _time < _flight + REST_TIME and _is_clear():
		_add_body()
	if _has_landed and is_instance_valid(_boss):
		var gap := (_boss.global_position - _goal.origin) * Vector3(1, 0, 1)
		if gap.length() < _boss.body_radius + _size.x * 0.6 and not _boss.is_flying:
			shatter()


func _land() -> void:
	_has_landed = true
	_model.global_transform = _goal
	var at := _goal.origin
	var battle := Battle.current
	battle.hurt_sphere(Hit.Team.ENEMY, at, _radius, _damage, 13.0)
	battle.effects.debris(at, Color(0.32, 0.26, 0.22), 2.0)
	battle.effects.smoke(at, 3.4, Color(0.34, 0.31, 0.29, 0.65))
	battle.effects.sparks(at + Vector3.DOWN * _size.y * 0.4, Vector3.UP, Color(1.0, 0.7, 0.3), 1.8)
	battle.effects.wave(at + Vector3.DOWN * (_size.y * 0.5 - 0.1), _radius * 1.3, 0.4, _boss.glow)
	battle.shake_at(at, 0.6)
	Sound.play(&"slam", at, 2.0)


## Wird erst fest, wenn die Figur nicht darin steht.
func _is_clear() -> bool:
	var local := _goal.affine_inverse() * (Battle.current.player.global_position + Vector3.UP * 0.9)
	return absf(local.x) > _size.x * 0.5 + 0.5 or absf(local.z) > _size.z * 0.5 + 0.5 or absf(local.y) > _size.y * 0.5 + 1.0


func _add_body() -> void:
	_body = StaticBody3D.new()
	_body.collision_layer = 1
	_body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = _size
	shape.shape = box
	_body.add_child(shape)
	add_child(_body)
	_body.global_transform = _goal


func _remove_body() -> void:
	if _body:
		_body.queue_free()
		_body = null

class_name HeatSector
extends Node3D
## Ausschnitt des Arenabodens über den Kühlrohren. Heiß verbrennt er die Füße, kalt
## bremst er ein wenig und macht glühende Panzerung spröde.

enum State { CALM, WARNED, HOT, COLD }

const PULSE := 0.55
const DAMAGE := 8.0

var state := State.CALM
var yaw := 0.0

var _inner := 5.0
var _outer := 30.0
var _half := PI * 0.25
var _view := MeshInstance3D.new()
var _time := 0.0
var _changes_at := INF
var _hot_time := 0.0
var _next_burn := 0.0
var _heat := 0.0
var _frost := 0.0


static func create(center: Vector3, p_yaw: float, inner: float, outer: float, half: float) -> HeatSector:
	var sector := HeatSector.new()
	sector.position = center + Vector3.UP * 0.05
	sector.rotation.y = p_yaw
	sector.yaw = p_yaw
	sector._inner = inner
	sector._outer = outer
	sector._half = half
	return sector


func _ready() -> void:
	_view.mesh = FrostPatch.build_floor(_inner, _outer, _half)
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/heat_sector.gdshader")
	material.set_shader_parameter(&"noise_map", preload("res://src/levels/environment/textures/noise.png"))
	_view.material_override = material
	add_child(_view)


## Wird nach der Vorwarnung heiß.
func heat_up(warn: float, seconds: float) -> void:
	if state == State.COLD:
		return
	state = State.WARNED
	_changes_at = _time + warn
	_hot_time = seconds
	Sound.play(&"beep", get_middle(), 0.0)


func cool_down(seconds: float) -> void:
	state = State.COLD
	_changes_at = _time + seconds
	Sound.play(&"crate_break", get_middle(), 0.0, 0.2)
	for k in 6:
		Battle.current.effects.smoke(_random_spot() + Vector3.UP * 0.5, 3.0, Color(0.78, 0.9, 1.0, 0.45))


func calm_down() -> void:
	state = State.CALM
	_changes_at = INF


func contains(point: Vector3) -> bool:
	var local := global_transform.affine_inverse() * point
	var reach := Vector2(local.x, local.z).length()
	return reach > _inner and reach < _outer and absf(atan2(-local.x, -local.z)) < _half


## Mitte der Fläche, [param at] von innen (0) nach außen (1).
func get_middle(at := 0.55) -> Vector3:
	return global_transform * (Vector3.FORWARD * lerpf(_inner, _outer, at))


func _physics_process(delta: float) -> void:
	_time += delta
	if _time > _changes_at:
		if state == State.WARNED:
			state = State.HOT
			_changes_at = _time + _hot_time
			Sound.play(&"flame", get_middle(), 1.0)
			for k in 5:
				Battle.current.effects.flare(_random_spot(), 2.4, Color(1.0, 0.45, 0.1), 0.4)
		else:
			calm_down()
	_heat = move_toward(_heat, 1.0 if state == State.HOT else 0.0, delta * 2.5)
	_frost = move_toward(_frost, 1.0 if state == State.COLD else 0.0, delta * 2.0)
	_view.visible = _heat + _frost > 0.0 or state == State.WARNED
	_view.set_instance_shader_parameter(&"heat", _heat)
	_view.set_instance_shader_parameter(&"frost", _frost)
	_view.set_instance_shader_parameter(&"warning", 1.0 if state == State.WARNED else 0.0)
	if state == State.HOT and randf() < 0.18:
		Battle.current.effects.flare(_random_spot() + Vector3.UP * 0.2, randf_range(0.5, 1.1), Color(1.0, 0.45, 0.1), 0.35)
	elif state == State.COLD and randf() < 0.04:
		Battle.current.effects.smoke(_random_spot() + Vector3.UP * 0.3, 2.0, Color(0.78, 0.9, 1.0, 0.3))
	_touch_player(delta)


func _touch_player(delta: float) -> void:
	var player := Battle.current.player
	if absf(player.global_position.y - global_position.y) > 0.7 or not contains(player.global_position):
		return
	if state == State.COLD and player.is_grounded():
		player.push(-player.velocity * Vector3(1, 0, 1) * minf(1.6 * delta, 0.5))
	elif state == State.HOT and _time > _next_burn:
		_next_burn = _time + PULSE
		player.take_hit(Hit.create(Hit.Team.HAZARD, DAMAGE, player.global_position, Vector3.UP))


func _random_spot() -> Vector3:
	var angle := randf_range(-_half, _half) * 0.92
	var reach := sqrt(lerpf(_inner * _inner, _outer * _outer, randf()))
	return global_transform * (Vector3(-sin(angle), 0, -cos(angle)) * reach)

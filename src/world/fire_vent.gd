class_name FireVent
extends Node3D
## Bodendüse, die im Takt eine Säule ausstößt: Feuer, Dampf oder Strom.

const MODEL := preload("res://src/world/models/vent.scn")
const RADIUS := 0.85
const HEIGHT := 2.6

var color := Color(1.0, 0.42, 0.08)
var on_time := 1.4
var off_time := 1.9
var damage := 13.0

var _time := 0.0
var _model: MachineModel
var _next_puff := 0.0


static func create(at: Vector3, p_color: Color, phase: float) -> FireVent:
	var vent := FireVent.new()
	vent.position = at
	vent.color = p_color
	vent._time = phase
	return vent


func _ready() -> void:
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	_model.set_shadows(false)
	_model.set_reach(70.0)
	_model.set_tint(Color(color, 1.0))


func _physics_process(delta: float) -> void:
	_time += delta
	if Battle.current == null:
		return
	var player := Battle.current.player
	var offset := player.global_position - global_position
	if offset.length() > 40.0:
		return
	var cycle := on_time + off_time
	var t := fmod(_time, cycle)
	var is_on := t < on_time
	_model.set_charge(3.0 if is_on else maxf(1.0 - (cycle - t) / 0.6, 0.0) * 2.5)
	if not is_on:
		return
	if _time > _next_puff:
		_next_puff = _time + 0.035
		var rise := randf()
		var spot := global_position + Vector3(randf_range(-0.4, 0.4), rise * HEIGHT, randf_range(-0.4, 0.4))
		Battle.current.effects.flare(spot, lerpf(0.95, 0.45, rise), color, 0.16)
		if offset.length() < 16.0 and randf() < 0.08:
			Sound.play(&"flame", global_position, -10.0, 0.1)
	if Vector2(offset.x, offset.z).length() < RADIUS and offset.y > -0.5 and offset.y < HEIGHT:
		player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position, offset.normalized(), 5.0))

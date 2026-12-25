class_name GroundFire
extends Node3D
## Brennende oder unter Strom stehende Fläche, die eine Weile Schaden anrichtet.

const PULSE := 0.45

var _radius := 2.0
var _life := 5.0
var _damage := 7.0
var _color := Color(1.0, 0.4, 0.1)
var _age := 0.0
var _next_pulse := 0.4
var _next_flame := 0.0


static func spawn(at: Vector3, radius: float, life: float, damage: float, color: Color) -> void:
	if Battle.current == null:
		return
	var fire := GroundFire.new()
	fire._radius = radius
	fire._life = life
	fire._damage = damage
	fire._color = color
	fire.position = at
	Battle.current.add_child(fire)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age > _life:
		queue_free()
		return
	var battle := Battle.current
	if _age > _next_flame:
		_next_flame = _age + 0.07
		var spot := global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1.0) * _radius
		battle.effects.flare(spot + Vector3.UP * randf_range(0.1, 0.7), randf_range(0.5, 1.1) * minf(_radius * 0.5, 1.0), _color, 0.3)
	if _age < _next_pulse:
		return
	_next_pulse = _age + PULSE
	battle.effects.mark(global_position, _radius, PULSE * 1.1, _color * 0.6)
	var offset := battle.player.global_position - global_position
	if Vector2(offset.x, offset.z).length() < _radius and absf(offset.y) < 0.9:
		battle.player.take_hit(Hit.create(Hit.Team.HAZARD, _damage, battle.player.global_position, Vector3.UP))

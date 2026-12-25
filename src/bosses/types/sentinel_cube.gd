class_name SentinelCube
extends Enemy
## Einer der drei Würfel von Sentinel IX. Solange einer lebt, ist der Boss geschützt.

var owner_boss: Boss
var index := 0

var _roll := Vector3.ZERO


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/sentinel_cube.scn")


func _setup() -> void:
	max_health = 190.0
	speed = 7.0
	acceleration = 20.0
	body_radius = 0.7
	body_height = 1.4
	aim_height = 0.7
	cores = 0
	is_flying = true
	weight = 6.0
	color = Color(0.15, 0.95, 0.9)


func _behave() -> void:
	var next_shot := _time + 1.0 + index * 0.7
	while true:
		var center := owner_boss.global_position
		var angle := _time * 0.7 + TAU * index / 3.0
		var goal := center + Vector3(sin(angle) * 5.2, 2.6 + sin(_time * 1.4 + index) * 1.0, cos(angle) * 5.2)
		var offset := goal - global_position
		_wish = (offset * 3.0).limit_length(speed)
		if _time > next_shot:
			await charge_up(0.4, model.part("Body"))
			shoot(get_aim_position(), 19.0, 9.0, 0.01, 0.5, 0.17)
			next_shot = _time + 2.1
		await ticked


func _process(delta: float) -> void:
	super(delta)
	if owner_boss and is_instance_valid(owner_boss) and _spawn >= SPAWN_TIME:
		Battle.current.effects.beam(get_aim_position(), owner_boss.get_aim_position(), color, 0.03, 0.03)


func _animate(delta: float) -> void:
	_roll += Vector3(0.7, 1.1, 0.4) * delta
	model.part("Body").position = Vector3(0, 0.7, 0)
	model.part("Body").rotation = _roll

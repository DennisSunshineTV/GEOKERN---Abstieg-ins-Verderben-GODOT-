class_name Tremors
extends Node
## Leichte Erdstöße in unregelmäßigen Abständen: Kamera, Grollen und rieselnder Staub.
## Während eines Dialogs oder in der Pause ruht die Erde.

@export var pause := Vector2(13.0, 24.0)
@export var strength := 0.32

var _next := 9.0
var _time := 0.0
var _until := 0.0


func _physics_process(delta: float) -> void:
	_time += delta
	var battle := Battle.current
	if battle == null or battle.player == null or not battle.player.is_controllable:
		return
	if _time > _next:
		_next = _time + randf_range(pause.x, pause.y)
		_until = _time + 1.3
		Sound.play(&"slam", battle.player.global_position + Vector3.DOWN * 8.0, -9.0, 0.2)
	if _time < _until:
		battle.camera.add_shake(strength * delta * 5.0)
		if randf() < 0.22:
			var out := Vector3(randf_range(-9, 9), randf_range(4.0, 7.0), randf_range(-9, 9))
			battle.effects.dust(battle.player.global_position + out, 1.6)

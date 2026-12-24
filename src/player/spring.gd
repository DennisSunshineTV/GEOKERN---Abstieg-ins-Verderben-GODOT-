class_name Spring
extends RefCounted
## Gedämpfte Feder für Nachschwingen. Stabil auch bei niedriger Bildrate.

const MAX_STEP := 1.0 / 60.0

var value := 0.0
var velocity := 0.0
var _stiffness: float
var _damping: float


## [param damping_ratio] unter 1 schwingt nach, 1 kommt ohne Überschwingen zur Ruhe.
func _init(frequency: float, damping_ratio: float) -> void:
	var omega := TAU * frequency
	_stiffness = omega * omega
	_damping = 2.0 * damping_ratio * omega


func update(target: float, delta: float) -> float:
	var remaining := minf(delta, 0.1)
	while remaining > 0.0:
		var step := minf(remaining, MAX_STEP)
		velocity += ((target - value) * _stiffness - velocity * _damping) * step
		value += velocity * step
		remaining -= step
	return value


func reset(to := 0.0) -> void:
	value = to
	velocity = 0.0

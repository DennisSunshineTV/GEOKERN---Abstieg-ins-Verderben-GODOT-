class_name FloatBoss
extends Boss
## Schwebende Maschine. Hält ihre Höhe selbst und neigt sich in Kurven.

var hover := 4.5
var tilt := Vector3.ZERO

var _tilt_now := Vector3.ZERO
var _calm_hover := 0.0


func _ready() -> void:
	is_flying = true
	super()
	_calm_hover = hover


func _calm() -> void:
	super()
	hover = _calm_hover
	tilt = Vector3.ZERO


func _physics_process(delta: float) -> void:
	_wish.y = clampf((arena.y + hover - global_position.y) * 2.2, -9.0, 9.0)
	super(delta)


func _animate(delta: float) -> void:
	var local := velocity.rotated(Vector3.UP, -facing)
	var goal := Vector3(clampf(local.z * 0.03, -0.35, 0.35), 0, clampf(-local.x * 0.035, -0.4, 0.4)) + tilt
	_tilt_now = _tilt_now.lerp(goal, 1.0 - exp(-5.0 * delta))
	model.offset = Transform3D(Basis.from_euler(_tilt_now), Vector3.UP * sin(_time * 1.3) * 0.18)
	_animate_parts(delta)


func _animate_parts(_delta: float) -> void:
	pass

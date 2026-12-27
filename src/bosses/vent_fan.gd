class_name VentFan
extends BossDevice
## Verstopfter Grubenlüfter. Freigeschossen bläst er eine Weile und vertreibt die Asche.

const MODEL := preload("res://src/bosses/models/fan_unit.scn")
const BLOW_TIME := 9.0
const COOLDOWN := 5.0

var is_blowing := false

var _spin := 0.0
var _time := 0.0
var _until := 0.0
var _next_puff := 0.0


## Steht am Rand und bläst zur Mitte [param center].
static func create_fan(boss: Boss, at: Vector3, center: Vector3, life: float, p_color: Color) -> VentFan:
	var fan := VentFan.new()
	fan._boss = boss
	fan._model = MachineModel.new(MODEL)
	fan.position = at
	var toward := center - at
	fan.rotation.y = atan2(-toward.x, -toward.z)
	fan.body_radius = 1.9
	fan.top = 5.4
	fan.aim_height = 3.0
	fan._life = life
	fan.color = p_color
	return fan


func _process(delta: float) -> void:
	_time += delta
	_model.update(delta)
	_spin = move_toward(_spin, 16.0 if is_blowing else 0.0, delta * (14.0 if is_blowing else 6.0))
	_model.part("Ring").rotate_object_local(Vector3.BACK, _spin * delta)
	if is_active:
		_model.set_charge(0.5 + 0.5 * sin(_time * 5.0))
		if _time > _next_puff:
			_next_puff = _time + 0.5
			Battle.current.effects.smoke(get_aim_position() - global_basis.z * 1.4, 1.0, Color(0.09, 0.085, 0.085, 0.6))
	elif is_blowing:
		if _time > _next_puff:
			_next_puff = _time + 0.09
			var out := -global_basis.z * randf_range(2.0, 11.0) + global_basis.x * randf_range(-2.0, 2.0)
			Battle.current.effects.smoke(get_aim_position() + out + Vector3.DOWN * randf_range(0.0, 2.0), 1.5, Color(0.5, 0.47, 0.44, 0.16))
		if _time > _until:
			is_blowing = false
			_until = _time + COOLDOWN
	elif _until > 0.0 and _time > _until and not _is_left:
		_until = 0.0
		restore()


func _on_died() -> void:
	shut_down()
	is_blowing = true
	_until = _time + BLOW_TIME
	_model.set_tint(Color(0.35, 0.95, 0.75, 1.0))
	_model.set_charge(1.5)
	Sound.play(&"hack_done", global_position, 4.0)
	Sound.play(&"flame", global_position, 2.0)
	Battle.current.effects.debris(get_aim_position() - global_basis.z, Color(0.12, 0.11, 0.11), 2.0)
	broken.emit(self)


func _on_boss_defeated(enemy: Enemy) -> void:
	super(enemy)
	is_blowing = false

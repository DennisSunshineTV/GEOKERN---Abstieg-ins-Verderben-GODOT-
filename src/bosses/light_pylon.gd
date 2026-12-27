class_name LightPylon
extends BossSwitch
## Lichtsender in der dunklen Arena. Eingeschaltet leuchtet er eine Weile einen Kreis aus.

const MODEL := preload("res://src/bosses/models/light_pylon.scn")
const COLOR := Color(0.72, 0.95, 1.0)
const REACH := 11.0
const COOLDOWN := 6.0

var is_lit := false

var _left := 0.0
var _rest := 0.0
var _power := 0.0
var _pool := MeshInstance3D.new()
var _lamp := OmniLight3D.new()


static func create(boss: Boss, at: Vector3, center: Vector3) -> LightPylon:
	var pylon := LightPylon.new()
	pylon.set_up(boss, MODEL, at, center, "Lichtsender einschalten")
	pylon.body_radius = 0.7
	pylon.top = 4.2
	return pylon


func _ready() -> void:
	super()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * REACH * 2.0
	_pool.mesh = plane
	_pool.position.y = 0.06
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pool.layers = 2
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/light_pool.gdshader")
	_pool.material_override = material
	_pool.set_instance_shader_parameter(&"tint", COLOR)
	add_child(_pool)
	_lamp.light_color = COLOR
	_lamp.omni_range = REACH * 1.5
	_lamp.omni_attenuation = 0.8
	_lamp.light_cull_mask = 3
	_lamp.position.y = 4.4
	_lamp.light_energy = 0.0
	add_child(_lamp)


func ignite(seconds: float) -> void:
	disarm(COLOR)
	is_lit = true
	_left = seconds
	Sound.play(&"hack_done", global_position, 0.0)
	Battle.current.effects.flare(get_top(), 3.0, COLOR, 0.4)


func switch_off() -> void:
	if is_lit:
		is_lit = false
		_rest = COOLDOWN
		disarm()
		Sound.play(&"barrier_off", global_position, -2.0)


## Liegt der Punkt im Lichtkreis?
func covers(point: Vector3) -> bool:
	return is_lit and Vector2(point.x - global_position.x, point.z - global_position.z).length() < REACH


func _process(delta: float) -> void:
	super(delta)
	_power = move_toward(_power, 1.0 if is_lit else 0.0, delta * 3.0)
	# Kurz vor dem Ende flackert er.
	var flicker := 1.0 if _left > 1.6 or not is_lit else 0.55 + 0.45 * signf(sin(_left * 31.0))
	_pool.visible = _power > 0.0
	_pool.set_instance_shader_parameter(&"power", _power * flicker)
	_lamp.light_energy = 5.0 * _power * flicker
	if is_lit:
		_left -= delta
		if _left <= 0.0:
			switch_off()
	elif _rest > 0.0 and not _is_left:
		_rest -= delta
		if _rest <= 0.0:
			arm(COLOR)

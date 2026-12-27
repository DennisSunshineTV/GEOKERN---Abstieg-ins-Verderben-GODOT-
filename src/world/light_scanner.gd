class_name LightScanner
extends Node3D
## Tragbarer Lichtscanner: ein Lichtkegel in Blickrichtung und alle paar Sekunden eine
## Welle, die ein Raster über die Umgebung zieht. Gegner verraten sich dabei mit einem
## Echo aus Licht und Ton. Er geht an, sobald der erste Auftrag des Levels erledigt ist.

const COLOR := Color(0.12, 0.85, 0.86)
## Helligkeit des Lichtkegels bei voller Leistung.
const CONE_ENERGY := 6.5
const PULSE_PAUSE := 4.6
const PULSE_SPEED := 21.0
const PULSE_REACH := 46.0

## Schwaches Licht vor dem Einschalten, damit niemand ins Leere läuft.
@export var standby := 0.35

var is_on := false

var _level: Level
var _is_bound := false
var _cone := SpotLight3D.new()
var _glow := OmniLight3D.new()
var _wave := MeshInstance3D.new()
var _material := ShaderMaterial.new()
var _front := INF
var _next := 1.0
var _power := 0.0
var _found: Array[Node3D] = []


func _ready() -> void:
	_level = get_parent()
	top_level = true
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_cone.light_color = Color(0.80, 0.97, 1.0)
	_cone.spot_range = 62.0
	_cone.spot_angle = 30.0
	_cone.spot_angle_attenuation = 1.1
	# Kaum Abfall mit der Entfernung, sonst blendet die Nähe und der Fels bleibt schwarz.
	_cone.spot_attenuation = 0.12
	_cone.light_cull_mask = 3
	_cone.light_specular = 0.35
	add_child(_cone)
	_glow.light_color = Color(0.55, 0.9, 0.95)
	_glow.omni_range = 9.0
	_glow.light_cull_mask = 3
	_glow.light_specular = 0.0
	add_child(_glow)
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	_wave.mesh = sphere
	_wave.scale = Vector3.ONE * 60.0
	_wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wave.layers = 2
	_material.shader = preload("res://src/world/shaders/scan_pulse.gdshader")
	_material.set_shader_parameter(&"tint", COLOR)
	_wave.material_override = _material
	_wave.visible = false
	add_child(_wave)


func switch_on(silent := false) -> void:
	is_on = true
	_next = 0.6
	if not silent:
		Sound.play_ui(&"hack_done", -4.0)


func _process(delta: float) -> void:
	if _level.player == null:
		return
	if not _is_bound:
		_bind()
	var view := _level.camera.global_transform
	var player := _level.player.get_visual_position()
	# Knapp vor der Figur, damit sie sich nicht selbst anstrahlt, in Blickrichtung der Kamera.
	var ahead := -view.basis.z
	global_position = player + Vector3.UP * 2.1 + view.basis.x * 0.35 + ahead * 0.7
	_cone.look_at(global_position + ahead * 10.0 + Vector3.DOWN * 0.6)
	_glow.global_position = player + Vector3.UP * 2.0
	_power = move_toward(_power, 1.0 if is_on else standby, delta * 1.6)
	_cone.light_energy = CONE_ENERGY * _power
	_glow.light_energy = 1.3 * _power
	_update_pulse(delta, player)


func _bind() -> void:
	var director := _level.director
	if director == null:
		# Ohne Regie (Laufwegtests, Vorschaubilder) leuchtet er immer.
		_is_bound = true
		switch_on(true)
		return
	if director.encounters.is_empty():
		return
	_is_bound = true
	var first := director.encounters[0]
	if first.state == Encounter.State.DONE:
		switch_on(true)
	else:
		first.finished.connect(func(_encounter: Encounter) -> void: switch_on())


func _update_pulse(delta: float, player: Vector3) -> void:
	if not is_on:
		return
	_next -= delta
	if _next <= 0.0:
		_next = PULSE_PAUSE
		_front = 0.0
		_found.clear()
		_material.set_shader_parameter(&"origin", player + Vector3.UP)
		Sound.play(&"beep", player, -15.0, 0.02)
	if _front > PULSE_REACH:
		_wave.visible = false
		return
	_front += PULSE_SPEED * delta
	_wave.visible = true
	_material.set_shader_parameter(&"front", _front)
	_material.set_shader_parameter(&"fade", 1.0 - smoothstep(0.55, 1.0, _front / PULSE_REACH))
	if Battle.current == null:
		return
	for target in Battle.current.targets:
		if target is Enemy and target not in _found and is_instance_valid(target):
			var at: Vector3 = target.get_aim_position()
			if at.distance_to(player) < _front:
				_found.append(target)
				Battle.current.effects.flare(at, 1.5, COLOR, 0.45)
				Battle.current.effects.wave(target.global_position + Vector3.UP * 0.1, 2.6, 0.5, COLOR)
				Sound.play(&"beep", at, -6.0, 0.25)

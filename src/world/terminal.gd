class_name Terminal
extends Interactable
## Pult zum Hacken oder ein anderes Gerät mit derselben Bedienung. Die Farbe zeigt den
## Zustand.

const MODEL := preload("res://src/world/models/terminal.scn")
## Geräte, die statt des Pults dastehen, siehe "device" in [Missions]. "moves" nennt die
## Teile, die beim Halten der Taste mitgehen: Teil, Drehung (Bogenmaß) am Anfang und am
## Ende, Weg am Anfang und am Ende. "spins" nennt Teile, die nach dem Einschalten laufen,
## und ihr Tempo.
const DEVICES: Dictionary[StringName, Dictionary] = {
	&"track_switch": {"model": "track_switch", "sound": &"step_heavy", "moves": [
		["Lever", Vector3(0, 0, 0.62), Vector3(0, 0, -0.62), Vector3.ZERO, Vector3.ZERO],
		["Tongue", Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3(0, 0, 0.1)],
		["Lantern", Vector3.ZERO, Vector3(0, PI * 0.5, 0), Vector3.ZERO, Vector3.ZERO]]},
	&"valve": {"model": "device_valve", "sound": &"step_heavy", "moves": [
		["Move", Vector3.ZERO, Vector3(0, 0, -TAU * 0.9), Vector3.ZERO, Vector3.ZERO]]},
	&"pressure": {"model": "device_pressure", "sound": &"step_heavy", "moves": [
		["Move", Vector3(0, 0, -1.9), Vector3(0, 0, 0.1), Vector3.ZERO, Vector3.ZERO],
		["Lift", Vector3.ZERO, Vector3.ZERO, Vector3(0, 0.14, 0), Vector3(0, -0.14, 0)]]},
	&"power_box": {"model": "device_power_box", "sound": &"barrier_on", "moves": [
		["Move", Vector3(1.0, 0, 0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]]},
	&"bolt_lock": {"model": "device_bolt_lock", "sound": &"step_heavy", "moves": [
		["Move", Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3(0.42, 0, 0)],
		["Lift", Vector3.ZERO, Vector3(0, 0.7, 0), Vector3.ZERO, Vector3(0, 0.14, 0)]]},
	&"data_rack": {"model": "device_data_rack", "sound": &"beep", "moves": [
		["Move", Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3(0, 0, 0.3)]]},
	&"probe": {"model": "device_probe", "sound": &"beep", "moves": [
		["Move", Vector3(0, 0, 1.9), Vector3(0, 0, -1.2), Vector3.ZERO, Vector3.ZERO],
		["Lift", Vector3.ZERO, Vector3(0, TAU, 0), Vector3.ZERO, Vector3(0, -0.14, 0)]]},
	&"transmitter": {"model": "device_transmitter", "sound": &"beep", "moves": [
		["Move", Vector3(0.55, -0.7, 0), Vector3(-0.35, 0, 0), Vector3.ZERO, Vector3.ZERO]]},
	&"shield_coil": {"model": "device_shield_coil", "sound": &"shield_on",
		"moves": [["Move", Vector3(0.9, 0, 0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]],
		"spins": [["Move", Vector3(0, 1.6, 0)], ["Spin", Vector3(0, -2.6, 0)]]},
	&"fan": {"model": "device_fan", "sound": &"barrier_on", "spins": [["Spin", Vector3(0, 0, -11.0)]]},
	&"cooler": {"model": "device_cooler", "sound": &"barrier_on", "spins": [["Spin", Vector3(0, 11.0, 0)]]},
	&"coupling": {"model": "device_coupling", "sound": &"slam", "moves": [
		["Move", Vector3.ZERO, Vector3.ZERO, Vector3(0.12, 0, 0), Vector3(-0.44, 0, 0)]]},
	&"charger": {"model": "device_charger", "sound": &"barrier_on", "moves": [
		["Move", Vector3.ZERO, Vector3(0, 1.57, 0), Vector3(0, 0.55, 0), Vector3.ZERO]]},
}
const DEVICE_PATH := "res://src/world/models/%s.scn"
const READY := Color(0.12, 0.92, 0.88)
const BUSY := Color(1.0, 0.55, 0.12)
const DONE := Color(0.3, 1.0, 0.45)

## Schlüssel aus [constant DEVICES], leer = Pult.
var device := &""
## Falsches Funksignal, siehe [method show_signal].
var is_forged := false

var _wave: MeshInstance3D
var _model: MachineModel
var _column: MeshInstance3D
var _is_done := false
## Stellung der beweglichen Teile von 0 bis 1.
var _throw := 0.0
## Anlauf der drehenden Teile von 0 bis 1 und ihr Drehwinkel als Zeit bei vollem Tempo.
var _run := 0.0
var _turned := 0.0
## Lage der beweglichen Teile im Modell.
var _rest: Dictionary[String, Transform3D] = {}


func _ready() -> void:
	_model = MachineModel.new(load(DEVICE_PATH % DEVICES[device].model) if device else MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	_column = Beacon.create_column(0.8, 5.0)
	add_child(_column)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 1.3, 0.7)
	collision.shape = shape
	collision.position.y = 0.65
	body.add_child(collision)
	add_child(body)
	set_process(device != &"")
	if device:
		for move: Array in DEVICES[device].get("moves", []) + DEVICES[device].get("spins", []):
			_rest[move[0]] = _model.part(move[0]).transform
	set_state(READY, true)


## Hebel, Rad oder Riegel folgt der gehaltenen Taste und bleibt danach in seiner Stellung.
func _process(delta: float) -> void:
	var held := progress if focused == self else 0.0
	_throw = move_toward(_throw, 1.0 if _is_done else held * 0.8, delta * (6.0 if _is_done else 2.5))
	_run = move_toward(_run, 1.0 if _is_done else held * 0.3, delta * 0.7)
	_turned += _run * delta
	for id in _rest:
		var turn := Vector3.ZERO
		var way := Vector3.ZERO
		for move: Array in DEVICES[device].get("moves", []):
			if move[0] == id:
				turn = (move[1] as Vector3).lerp(move[2], _throw)
				way = (move[3] as Vector3).lerp(move[4], _throw)
		for spin: Array in DEVICES[device].get("spins", []):
			if spin[0] == id:
				turn += spin[1] * _turned
		_model.part(id).transform = Transform3D(_rest[id].basis * Basis.from_euler(turn), _rest[id].origin + way)


## Zeigt über dem Pult ein Funksignal, das echt oder gefälscht aussieht.
func show_signal(forged: bool) -> void:
	is_forged = forged
	_wave = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.7, 0.9)
	_wave.mesh = quad
	_wave.position.y = 2.25
	_wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/signal_wave.gdshader")
	_wave.material_override = material
	_wave.set_instance_shader_parameter(&"forgery", 1.0 if forged else 0.0)
	add_child(_wave)


func set_state(color: Color, enabled: bool) -> void:
	is_enabled = enabled
	_is_done = color == DONE
	# Technik von Hand leuchtet gelb, Türkis gehört den Rechnern.
	if device and color == READY:
		color = BUSY
	_model.set_tint(Color(color, 1.0))
	_column.set_instance_shader_parameter(&"tint", color)
	if _wave:
		_wave.set_instance_shader_parameter(&"tint", color)
		_wave.visible = color != DONE

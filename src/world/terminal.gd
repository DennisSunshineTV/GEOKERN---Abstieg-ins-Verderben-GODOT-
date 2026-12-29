class_name Terminal
extends Interactable
## Pult zum Hacken oder ein anderes Gerät mit derselben Bedienung. Die Farbe zeigt den
## Zustand.

const MODEL := preload("res://src/world/models/terminal.scn")
## Geräte, die statt des Pults dastehen, siehe "device" in [Missions].
const DEVICES: Dictionary[StringName, PackedScene] = {
	&"track_switch": preload("res://src/world/models/track_switch.scn"),
}
## Neigung des Weichenhebels zu jeder Seite.
const LEVER_ANGLE := 0.62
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
## Stellung des Hebels von 0 bis 1.
var _throw := 0.0


func _ready() -> void:
	_model = MachineModel.new(DEVICES.get(device, MODEL))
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
	set_process(device == &"track_switch")
	set_state(READY, true)


## Der Weichenhebel folgt der gehaltenen Taste und bleibt danach umgelegt.
func _process(delta: float) -> void:
	var goal := 1.0 if _is_done else progress * 0.8 if focused == self else 0.0
	_throw = move_toward(_throw, goal, delta * (6.0 if _is_done else 2.5))
	_model.part("Lever").rotation.z = lerpf(LEVER_ANGLE, -LEVER_ANGLE, _throw)
	_model.part("Tongue").position.z = 0.1 * _throw
	_model.part("Lantern").rotation.y = PI * 0.5 * _throw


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
	# Bahntechnik leuchtet gelb statt im Türkis der Rechner.
	if device == &"track_switch" and color == READY:
		color = BUSY
	_model.set_tint(Color(color, 1.0))
	_column.set_instance_shader_parameter(&"tint", color)
	if _wave:
		_wave.set_instance_shader_parameter(&"tint", color)
		_wave.visible = color != DONE

class_name MachineModel
extends Node3D
## Sichtbarer Teil eines Gegners. Folgt seinem Körper in jedem Bild geglättet und
## steuert Aufleuchten, Aufladen und Auflösen des gemeinsamen Materials.

const FLASH_FADE := 9.0

var scene: Node3D
## Verschiebung und Neigung gegenüber dem Körper, für Schweben und Rückstoß.
var offset := Transform3D.IDENTITY

var _meshes: Array[MeshInstance3D] = []
var _flash := 0.0
var _charge := 0.0
var _dissolve := 0.0


func _init(packed: PackedScene) -> void:
	top_level = true
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	scene = packed.instantiate()
	add_child(scene)
	for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)


func part(id: String) -> Node3D:
	return scene.get_node("%" + id)


func has_part(id: String) -> bool:
	return scene.has_node("%" + id)


func follow(body: Node3D) -> void:
	global_transform = body.get_global_transform_interpolated() * offset


func update(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - delta * FLASH_FADE, 0.0)
		_apply(&"flash", _flash)


func flash(strength := 1.0) -> void:
	_flash = maxf(_flash, strength)
	_apply(&"flash", _flash)


func set_charge(value: float) -> void:
	if not is_equal_approx(value, _charge):
		_charge = value
		_apply(&"charge", value)


func set_dissolve(value: float) -> void:
	if not is_equal_approx(value, _dissolve):
		_dissolve = value
		_apply(&"dissolve", value)


func set_tint(color: Color) -> void:
	_apply(&"glow_tint", color)


func set_shadows(enabled: bool) -> void:
	for mesh in _meshes:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if enabled \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Kleines verschwindet ab [param distance] Metern. Dort wäre es nur noch wenige Pixel groß.
func set_reach(distance: float) -> void:
	for mesh in _meshes:
		mesh.visibility_range_end = distance


func _apply(key: StringName, value: Variant) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter(key, value)

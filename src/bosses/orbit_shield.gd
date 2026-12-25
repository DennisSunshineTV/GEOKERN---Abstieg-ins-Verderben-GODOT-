class_name OrbitShield
extends Node3D
## Schildsegmente, die um einen Boss kreisen und Treffer abfangen. Zwischen ihnen
## bleiben Lücken.

const SEGMENT := preload("res://src/bosses/models/shield_segment.scn")

class Blocker extends HitZone:
	var segment: MachineModel

	func take_hit(hit: Hit) -> bool:
		segment.flash(0.8)
		Sound.play(&"shield_hit", hit.position, -8.0, 0.15)
		return false

var spin_speed := 0.8
var radius := 4.6
var is_open := false

var _boss: Boss
var _segments: Array[MachineModel] = []
var _angle := 0.0
var _spread := 1.0


func _init(boss: Boss, count: int) -> void:
	_boss = boss
	for k in count:
		var model := MachineModel.new(SEGMENT)
		var zone := Blocker.new()
		zone.setup(boss, _box(Vector3(4.0, 2.3, 0.7)))
		zone.segment = model
		zone.position = Vector3(0, 0, -3.3)
		model.part("Body").add_child(zone)
		model.set_tint(Color(boss.glow, 1.0))
		add_child(model)
		_segments.append(model)


func _process(delta: float) -> void:
	_angle += spin_speed * delta
	_spread = lerpf(_spread, 1.5 if is_open else 1.0, 1.0 - exp(-4.0 * delta))
	var center := _boss.get_global_transform_interpolated().origin + Vector3.UP * (_boss.aim_height if not _boss.is_flying else 0.0)
	for k in _segments.size():
		var model := _segments[k]
		model.update(delta)
		var yaw := _angle + TAU * k / _segments.size()
		var spin := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, sin(_angle * 0.7 + k) * 0.18)
		var out := spin * Vector3.FORWARD * (radius * _spread - 3.6)
		model.global_transform = Transform3D(spin, center + out)


static func _box(size: Vector3) -> BoxShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return shape

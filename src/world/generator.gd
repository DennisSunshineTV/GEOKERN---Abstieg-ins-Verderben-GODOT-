class_name FieldGenerator
extends Node3D
## Ziel einer Sabotage: ein Generator, der zerstört werden muss. Mit [member skin] auch
## Geröll, Eis oder ein Projektor.

signal destroyed

const MODEL := preload("res://src/world/models/generator.scn")
const COLOR := Color(1.0, 0.2, 0.08)
## "color" Leuchten und Explosion, "sparks" ob Blitze überspringen, "life" Haltbarkeit.
const SKINS: Dictionary[StringName, Dictionary] = {
	&"projector": {"model": preload("res://src/world/models/projector.scn"), "color": Color(0.15, 0.85, 1.0), "sparks": true, "life": 1.0},
	&"rubble": {"model": preload("res://src/world/models/rubble_block.scn"), "color": Color(1.0, 0.5, 0.15), "sparks": false, "life": 1.15},
	&"ice": {"model": preload("res://src/world/models/ice_block.scn"), "color": Color(0.55, 0.85, 1.0), "sparks": false, "life": 1.0},
	&"glass": {"model": preload("res://src/world/models/glass_block.scn"), "color": Color(1.0, 0.5, 0.2), "sparks": false, "life": 1.05},
	&"defense": {"model": preload("res://src/world/models/defense_core.scn"), "color": Color(1.0, 0.36, 0.08), "sparks": true, "life": 1.25},
}

var body_radius := 0.8
var skin := &""
## Eigener Körper, der die Zielerfassung nicht verdecken darf.
var obstacle := StaticBody3D.new()

var _health := Health.new()
var _model: MachineModel
var _zone: HitZone
var _next_arc := 0.5
var _color := COLOR
var _has_sparks := true


func _ready() -> void:
	add_child(_health)
	var look: Dictionary = SKINS.get(skin, {"model": MODEL, "color": COLOR, "sparks": true, "life": 1.0})
	_color = look.color
	_has_sparks = look.sparks
	_health.setup(130.0 * look.life * Battle.current.enemy_health_scale)
	_health.died.connect(_on_died)
	_model = MachineModel.new(look.model)
	add_child(_model)
	_model.global_transform = global_transform
	_zone = HitZone.box(self, Vector3(1.3, 2.2, 1.3))
	_zone.position.y = 1.1
	add_child(_zone)
	obstacle.collision_layer = 1
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.55
	shape.height = 2.2
	collision.shape = shape
	collision.position.y = 1.1
	obstacle.add_child(collision)
	add_child(obstacle)
	Battle.current.add_target(self)
	Battle.current.effects.warp(get_aim_position(), _color, 1.6)


func get_aim_position() -> Vector3:
	return global_position + Vector3.UP * 1.1


func take_hit(hit: Hit) -> bool:
	if hit.team != Hit.Team.PLAYER or _health.is_dead:
		return false
	_model.flash(0.5)
	_health.hurt(hit.damage)
	Battle.current.player.combat.report_hit(false, _health.is_dead)
	return true


func _process(delta: float) -> void:
	_model.update(delta)
	if _model.has_part("Ring"):
		_model.part("Ring").rotate_y(delta * 1.8)
	if not _has_sparks:
		return
	_next_arc -= delta
	if _next_arc < 0.0:
		_next_arc = randf_range(0.3, 1.1)
		var out := Vector3(randf_range(-1, 1), randf_range(0.2, 1.6), randf_range(-1, 1))
		Battle.current.effects.lightning(get_aim_position(), get_aim_position() + out * 1.4, _color, 0.02)


func _on_died() -> void:
	Battle.current.explode(Hit.Team.PLAYER, get_aim_position(), 3.2, 40.0, _color)
	if not _has_sparks:
		Battle.current.effects.debris(get_aim_position(), _color.lerp(Color(0.4, 0.4, 0.42), 0.7), 2.0)
		Sound.play(&"crate_break", global_position, 4.0, 0.1)
	destroyed.emit()
	queue_free()

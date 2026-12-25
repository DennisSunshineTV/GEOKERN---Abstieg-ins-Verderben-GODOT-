class_name HitZone
extends Area3D
## Trefferfläche an einem beweglichen Bauteil, zum Beispiel eine Schwachstelle.
## Leitet Treffer an [member target] weiter.

const LAYER := 4

## Bekommt den Treffer über [code]take_hit[/code].
var target: Node
var multiplier := 1.0
var is_weak_point := false


static func create(p_target: Node, shape: Shape3D, p_multiplier := 1.0, weak := false) -> HitZone:
	var zone := HitZone.new()
	zone.setup(p_target, shape)
	zone.multiplier = p_multiplier
	zone.is_weak_point = weak
	return zone


static func sphere(p_target: Node, radius: float, p_multiplier := 1.0, weak := false) -> HitZone:
	var shape := SphereShape3D.new()
	shape.radius = radius
	return create(p_target, shape, p_multiplier, weak)


static func box(p_target: Node, size: Vector3, p_multiplier := 1.0, weak := false) -> HitZone:
	var shape := BoxShape3D.new()
	shape.size = size
	return create(p_target, shape, p_multiplier, weak)


func setup(p_target: Node, shape: Shape3D) -> void:
	target = p_target
	collision_layer = LAYER
	collision_mask = 0
	monitoring = false
	var collision := CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)


func set_active(active: bool) -> void:
	collision_layer = LAYER if active else 0


func take_hit(hit: Hit) -> bool:
	hit.damage *= multiplier
	if is_weak_point and hit.team == Hit.Team.PLAYER and Battle.current:
		hit.damage *= Battle.current.player.combat.weak_point_scale
	hit.is_critical = hit.is_critical or is_weak_point
	return target.take_hit(hit)

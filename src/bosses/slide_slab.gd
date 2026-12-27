class_name SlideSlab
extends AnimatableBody3D
## Schwere Wartungsplattform, die ein Boss quer durch die Arena schiebt. Oben auf ihr
## ist man sicher vor Druckwellen, vor ihr nicht.

const MODEL := preload("res://src/bosses/models/slide_slab.scn")
const SIZE := Vector3(5.2, 1.0, 5.2)
## Abstand, den zwei Platten voneinander halten.
const SPACING := 6.4

var is_sliding := false

var _boss: Boss
var _model: MachineModel
var _way := Vector3.ZERO
var _left := 0.0
var _speed := 0.0
var _damage := 0.0
var _has_hit := false
var _is_done := false
var _next_spark := 0.0


static func create(boss: Boss, at: Vector3) -> SlideSlab:
	var slab := SlideSlab.new()
	slab._boss = boss
	slab.position = at
	return slab


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	var shape := BoxShape3D.new()
	shape.size = SIZE
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = SIZE.y * 0.5
	add_child(collision)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	_boss.defeated.connect(func(_enemy: Enemy) -> void: _is_done = true)
	_boss.tree_exited.connect(func() -> void:
		if not _is_done:
			queue_free())


## Wohin die Platte in Richtung [param goal] rutschen kann, ohne gegen den Rand oder eine
## andere Platte zu stoßen.
func find_end(goal: Vector3, others: Array[SlideSlab]) -> Vector3:
	var direction := _flat(goal - global_position).normalized()
	var out := _flat(global_position - _boss.arena)
	var limit := _boss.arena_radius - 5.0
	var along := out.dot(direction)
	var length := -along + sqrt(maxf(along * along - out.length_squared() + limit * limit, 0.0))
	for other in others:
		if other == self:
			continue
		var gap := _flat(other.global_position - global_position)
		var ahead := gap.dot(direction)
		if ahead > 0.0 and gap.slide(direction).length() < SPACING:
			length = minf(length, ahead - SPACING)
	return global_position + direction * maxf(length, 0.0)


func slide(end: Vector3, speed: float, damage: float) -> void:
	_way = _flat(end - global_position)
	_left = _way.length()
	if _left < 0.5:
		return
	_way = _way.normalized()
	_speed = speed
	_damage = damage
	_has_hit = false
	is_sliding = true
	_model.set_charge(2.5)
	Sound.play(&"leap", global_position, 2.0)


func is_on_top(point: Vector3) -> bool:
	var gap := (point - global_position).abs()
	return maxf(gap.x, gap.z) < SIZE.x * 0.5 + 0.4 and point.y > global_position.y + SIZE.y - 0.25


func _physics_process(delta: float) -> void:
	if not is_sliding:
		return
	# Zum Ende hin bremst die Reibung.
	var step := minf(_left, minf(_speed, 3.0 + _left * 3.2) * delta)
	global_position += _way * step
	_left -= step
	_strike_player()
	if _left <= 0.01:
		is_sliding = false
		_model.set_charge(0.0)
		Sound.play(&"slam", global_position, -2.0)
		Battle.current.shake_at(global_position, 0.35)


func _strike_player() -> void:
	var player := Battle.current.player
	var gap := player.global_position - global_position
	if gap.y > SIZE.y - 0.25 or gap.y < -1.0:
		return
	var side := _way.cross(Vector3.UP)
	var ahead := gap.dot(_way)
	if ahead < -1.0 or ahead > SIZE.x * 0.62 + 0.6 or absf(gap.dot(side)) > SIZE.x * 0.62:
		return
	# Aus dem Weg heben, sonst würde sie durch die Figur hindurchfahren.
	player.drag(_way * (SIZE.x * 0.62 + 0.6 - ahead) * 0.5)
	if not _has_hit:
		_has_hit = true
		player.push(_way * _speed * 0.8 + Vector3.UP * 5.5)
		player.take_hit(Hit.create(Hit.Team.ENEMY, _damage, player.global_position + Vector3.UP, _way, 4.0))


func _process(delta: float) -> void:
	_model.update(delta)
	_model.global_transform = get_global_transform_interpolated()
	_next_spark -= delta
	if is_sliding and _next_spark < 0.0 and Battle.current:
		_next_spark = 0.05
		var side := _way.cross(Vector3.UP) * randf_range(-2.4, 2.4)
		Battle.current.effects.sparks(global_position + _way * 2.5 + side + Vector3.UP * 0.1, -_way + Vector3.UP, Color(1.0, 0.6, 0.2), 0.8)
		if randf() < 0.35:
			Battle.current.effects.dust(global_position - _way * 2.6 + side, 1.8)


static func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0, offset.z)

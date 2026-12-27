class_name SinkingFloor
extends Node3D
## Ringförmiger Arenaboden aus sechs Segmenten, die einzeln absinken und wieder
## auftauchen. Unten ist es heiß. Der Boss findet ihn über die Gruppe [constant GROUP].

const GROUP := &"sinking_floor"
const MODEL := preload("res://src/bosses/models/floor_segment.scn")
const COUNT := 6
const INNER := 10.0
const OUTER := 31.6
## Tief genug für die Hitze, flach genug, um wieder hinauszuspringen.
const DEPTH := 1.15
const WARNING := Color(1.0, 0.42, 0.06)

class Segment extends AnimatableBody3D:
	var model: MachineModel
	var angle := 0.0
	var depth := 0.0
	## Zeitpunkte: Beginn des Absinkens und des Auftauchens.
	var sinks_at := INF
	var rises_at := INF
	var is_busy := false

var segments: Array[Segment] = []

var _time := 0.0
var _next_burn := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	for k in COUNT:
		var segment := Segment.new()
		segment.angle = TAU * k / COUNT
		segment.rotation.y = segment.angle
		segment.collision_layer = 1
		segment.collision_mask = 0
		segment.sync_to_physics = false
		_add_shapes(segment)
		add_child(segment)
		segment.model = MachineModel.new(MODEL)
		segment.add_child(segment.model)
		segment.model.global_transform = segment.global_transform
		segments.append(segment)


## Jedes Segment besteht aus vier Keilen, damit die Rundung stimmt.
func _add_shapes(segment: Segment) -> void:
	const PARTS := 4
	var half := PI / COUNT - 0.004
	for k in PARTS:
		var points := PackedVector3Array()
		for t: float in [float(k) / PARTS, float(k + 1) / PARTS]:
			var angle := lerpf(-half, half, t)
			for radius: float in [INNER, OUTER]:
				for y: float in [0.0, -1.0]:
					points.append(Vector3(sin(angle) * radius, y, -cos(angle) * radius))
		var shape := ConvexPolygonShape3D.new()
		shape.points = points
		var collision := CollisionShape3D.new()
		collision.shape = shape
		segment.add_child(collision)


## Senkt Segment [param index] nach [param delay] Sekunden Vorwarnung für eine Weile ab.
func sink(index: int, delay: float, seconds: float) -> void:
	var segment := segments[index]
	if segment.is_busy:
		return
	segment.is_busy = true
	segment.sinks_at = _time + delay
	segment.rises_at = _time + delay + seconds


func raise_all() -> void:
	for segment in segments:
		segment.sinks_at = INF
		segment.rises_at = minf(segment.rises_at, _time)


## Segment, über dem [param point] liegt. -1 in der Mitte.
func find_segment(point: Vector3) -> int:
	var offset := (point - global_position).rotated(Vector3.UP, -global_rotation.y)
	if Vector2(offset.x, offset.z).length() < INNER:
		return -1
	return posmod(roundi(atan2(-offset.x, -offset.z) / TAU * COUNT), COUNT)


func _physics_process(delta: float) -> void:
	_time += delta
	for segment in segments:
		if not segment.is_busy:
			continue
		var is_down := _time > segment.sinks_at and _time < segment.rises_at
		var goal := DEPTH if is_down else 0.0
		segment.depth = move_toward(segment.depth, goal, delta * (3.4 if is_down else 1.5))
		segment.position.y = -segment.depth
		if _time < segment.sinks_at and segment.sinks_at < INF:
			segment.model.set_tint(Color(WARNING, 1.0))
			segment.model.set_charge(1.2 + 1.2 * sin(_time * 16.0))
			if randf() < 0.25:
				Battle.current.effects.dust(_point_on(segment), 1.6)
		elif is_down:
			segment.model.set_charge(2.2)
			if randf() < 0.3:
				Battle.current.effects.flare(_point_on(segment) + Vector3.UP * 0.2, randf_range(0.5, 1.2), WARNING, 0.35)
		elif segment.depth <= 0.0:
			segment.is_busy = false
			segment.sinks_at = INF
			segment.rises_at = INF
			segment.model.set_tint(Color(0, 0, 0, 0))
			segment.model.set_charge(0.0)
	_burn()


func _process(_delta: float) -> void:
	for segment in segments:
		if segment.is_busy:
			segment.model.global_transform = segment.get_global_transform_interpolated()


## Wer unten steht, verbrennt sich die Füße.
func _burn() -> void:
	if _time < _next_burn or Battle.current == null:
		return
	var player := Battle.current.player
	var index := find_segment(player.global_position)
	if index < 0 or segments[index].depth < 0.5 or player.global_position.y > global_position.y - 0.45:
		return
	_next_burn = _time + 0.5
	player.take_hit(Hit.create(Hit.Team.HAZARD, 7.0, player.global_position + Vector3.UP, Vector3.UP, 0.0))


func _point_on(segment: Segment) -> Vector3:
	var angle := randf_range(-0.9, 0.9) * PI / COUNT
	return segment.global_transform * (Vector3(sin(angle), 0, -cos(angle)) * randf_range(INNER + 1.0, OUTER - 1.0))

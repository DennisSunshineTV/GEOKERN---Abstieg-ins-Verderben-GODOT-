class_name SegmentFloor
extends Node3D
## Ringförmiger Arenaboden aus acht Segmenten um eine feste Mitte. Einzelne Segmente
## lassen sich herausreißen ([method tear]) oder brechen für eine Weile weg
## ([method drop]). Darunter ist nichts. Der Boss findet ihn über [constant GROUP].

const GROUP := &"segment_floor"
const MODEL := preload("res://src/bosses/models/ring_segment.scn")
const COUNT := 8
const INNER := 12.0
const OUTER := 32.0
const WARNING := Color(1.0, 0.30, 0.06)
## So tief fällt ein Segment, bevor es verschwindet.
const FALL := 46.0

enum State { SOLID, WARNED, FALLING, GONE, HELD }

class Segment extends AnimatableBody3D:
	var model: MachineModel
	var angle := 0.0
	var state := State.SOLID
	var changes_at := INF
	## Dauer, nach der es von selbst zurückkehrt. INF = nie.
	var returns_after := INF
	var fall := 0.0
	var spin := Vector3.ZERO

var segments: Array[Segment] = []

var _time := 0.0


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


## Jedes Segment besteht aus Keilen, damit die Rundung stimmt.
func _add_shapes(segment: Segment) -> void:
	const PARTS := 3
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


## Kündigt an, dass Segment [param index] wegbricht. Nach [param seconds] kehrt es zurück.
func drop(index: int, delay: float, seconds := INF) -> void:
	var segment := segments[index]
	if segment.state != State.SOLID:
		return
	segment.state = State.WARNED
	segment.changes_at = _time + delay
	segment.returns_after = seconds
	Sound.play(&"beep", get_center(index), 2.0)


## Lässt ein Segment warnend blinken, bis der Boss es mit [method tear] herausreißt.
func warn(index: int) -> void:
	segments[index].state = State.WARNED
	segments[index].changes_at = INF


## Hebt die Warnung auf.
func spare(index: int) -> void:
	if segments[index].state == State.WARNED:
		_reset(segments[index])


## Nimmt ein Segment aus der Verankerung. Der Boss bewegt danach sein Modell selbst.
func tear(index: int) -> MachineModel:
	var segment := segments[index]
	segment.state = State.HELD
	_set_solid(segment, false)
	segment.model.set_tint(Color(0, 0, 0, 0))
	segment.model.set_charge(0.0)
	return segment.model


## Das herausgerissene Segment ist zerschellt.
func shatter(index: int) -> void:
	segments[index].state = State.GONE
	segments[index].model.visible = false


## Setzt den ganzen Boden wieder zusammen.
func restore() -> void:
	for segment in segments:
		_reset(segment)


func is_solid(index: int) -> bool:
	return segments[index].state <= State.WARNED


func count_solid() -> int:
	var count := 0
	for k in COUNT:
		if is_solid(k):
			count += 1
	return count


## Mitte der Oberseite von Segment [param index].
func get_center(index: int, radius := 22.0) -> Vector3:
	return global_transform * (Vector3.FORWARD.rotated(Vector3.UP, segments[index].angle) * radius)


## Segment, über dem [param point] liegt. -1 in der Mitte.
func find_segment(point: Vector3) -> int:
	var offset := (point - global_position).rotated(Vector3.UP, -global_rotation.y)
	if Vector2(offset.x, offset.z).length() < INNER:
		return -1
	return posmod(roundi(atan2(-offset.x, -offset.z) / TAU * COUNT), COUNT)


func _physics_process(delta: float) -> void:
	_time += delta
	for segment in segments:
		match segment.state:
			State.WARNED:
				segment.model.set_tint(Color(WARNING, 1.0))
				segment.model.set_charge(1.3 + 1.3 * sin(_time * 16.0))
				if randf() < 0.22 and Battle.current:
					Battle.current.effects.dust(_point_on(segment), 1.6)
				if _time > segment.changes_at:
					_let_go(segment)
			State.FALLING:
				segment.fall += delta * (4.0 + segment.fall * 1.3)
				segment.position.y = -segment.fall
				segment.model.global_transform = Transform3D(segment.global_basis * Basis.from_euler(segment.spin * segment.fall), segment.global_position)
				if segment.fall > FALL:
					segment.model.visible = false
				if _time > segment.changes_at:
					_reset(segment)


func _let_go(segment: Segment) -> void:
	segment.state = State.FALLING
	segment.changes_at = _time + segment.returns_after
	segment.spin = Vector3(randf_range(-0.03, 0.03), 0, randf_range(-0.03, 0.03))
	_set_solid(segment, false)
	segment.model.set_charge(0.0)
	var at := _point_on(segment)
	Sound.play(&"slam", at, 1.0)
	Sound.play(&"crate_break", at, 2.0)
	if Battle.current:
		Battle.current.shake_at(at, 0.6)
		for k in 4:
			Battle.current.effects.debris(_point_on(segment), Color(0.3, 0.29, 0.28), 2.0)


func _reset(segment: Segment) -> void:
	segment.state = State.SOLID
	segment.changes_at = INF
	segment.returns_after = INF
	segment.fall = 0.0
	segment.position.y = 0.0
	_set_solid(segment, true)
	segment.model.visible = true
	segment.model.global_transform = segment.global_transform
	segment.model.set_tint(Color(0, 0, 0, 0))
	segment.model.set_charge(0.0)


static func _set_solid(segment: Segment, solid: bool) -> void:
	segment.collision_layer = 1 if solid else 0


func _point_on(segment: Segment) -> Vector3:
	var angle := randf_range(-0.9, 0.9) * PI / COUNT
	return global_transform * (Vector3.FORWARD.rotated(Vector3.UP, segment.angle + angle) * randf_range(INNER + 1.0, OUTER - 1.0))

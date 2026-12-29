class_name CraneLoad
extends Node3D
## Container am Kranseil. Pendelt quer über den Weg und stößt weg, was im Weg steht.
## Bosse führen dieselbe Last selbst (siehe [method hang]).

const MODEL := preload("res://src/bosses/models/cargo_container.scn")
const SIZE := Vector3(2.3, 2.3, 4.6)
## Seillänge vom Aufhängepunkt bis zur Mitte des Containers.
const ROPE := 12.0
const PERIOD := 4.6
## Ausschlag zu jeder Seite im Bogenmaß.
const SWING := 0.62
## Freiraum unter dem Container am tiefsten Punkt.
const CLEARANCE := 0.45
const HIT_PAUSE := 0.8

var damage := 14.0
var phase := 0.0
## Aus, solange ein Boss die Last führt.
var is_swinging := true

var _model: MachineModel
var _rope: MeshInstance3D
var _time := 0.0
var _next_hit := 0.0
var _last_center := Vector3.ZERO
var _was_low := false


## [param at] liegt auf dem Weg, gependelt wird quer zur Blickrichtung [param yaw].
static func create(at: Vector3, yaw: float, p_phase: float) -> CraneLoad:
	var item := CraneLoad.new()
	item.position = at + Vector3.UP * (ROPE + SIZE.y * 0.5 + CLEARANCE)
	item.rotation.y = yaw
	item.phase = p_phase
	return item


func _ready() -> void:
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_rope = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.07
	mesh.bottom_radius = 0.07
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.09, 0.09, 0.1)
	material.roughness = 0.6
	mesh.material = material
	_rope.mesh = mesh
	_rope.top_level = true
	_rope.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_rope)
	if is_swinging:
		_swing()
		_last_center = _model.global_position


func _physics_process(delta: float) -> void:
	_time += delta
	if is_swinging:
		_swing()
		test_hit(delta)


## Ausschlag im Takt. Der Container bleibt am Seil ausgerichtet.
func _swing() -> void:
	var angle := SWING * sin(TAU * (_time / PERIOD + phase))
	var tilted := global_basis.orthonormalized() * Basis(Vector3.BACK, angle)
	hang(global_position, global_position - tilted.y * ROPE, tilted * Basis(Vector3.UP, PI * 0.5))
	var is_low := absf(angle) < 0.12
	if is_low and not _was_low and Battle.current and Battle.current.player \
			and global_position.distance_to(Battle.current.player.global_position) < 26.0:
		Sound.play(&"swing", _model.global_position, -5.0, 0.12)
	_was_low = is_low


## Hängt den Container mit der Mitte [param center] an den Punkt [param pivot].
func hang(pivot: Vector3, center: Vector3, turn: Basis) -> void:
	_model.global_transform = Transform3D(turn.orthonormalized(), center)
	var top := center + turn.orthonormalized().y * SIZE.y * 0.5
	var way := pivot - top
	var up := way.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	_rope.global_transform = Transform3D(Basis(side, up * way.length(), side.cross(up)), (pivot + top) * 0.5)


func get_center() -> Vector3:
	return _model.global_position


## Trifft die Figur, wenn sie den Container berührt. Liefert true bei einem Treffer.
func test_hit(delta: float) -> bool:
	var center := _model.global_position
	var speed := (center - _last_center) / maxf(delta, 0.001)
	_last_center = center
	if not Level.with_gameplay or Battle.current == null or Battle.current.player == null or _time < _next_hit:
		return false
	var body := Battle.current.player.global_position + Vector3.UP * 0.9
	var local := _model.global_transform.affine_inverse() * body
	var reach := SIZE * 0.5 + Vector3(0.35, 0.8, 0.35)
	if absf(local.x) > reach.x or absf(local.y) > reach.y or absf(local.z) > reach.z:
		return false
	_next_hit = _time + HIT_PAUSE
	var push := (speed * Vector3(1, 0, 1)).normalized()
	Sound.play(&"slam", center, -3.0)
	return Battle.current.player.take_hit(Hit.create(Hit.Team.HAZARD, damage, body, push, 5.0))

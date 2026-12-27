class_name BossSwitch
extends Interactable
## Bedienbares Gerät in der Bossarena, zum Beispiel ein Feldgenerator oder Lichtsender.
## Leuchtet, solange es sich benutzen lässt. Nach dem Sieg bleibt es dunkel stehen.

const IDLE := Color(0.02, 0.02, 0.025, 1.0)
const READY := Color(0.12, 0.92, 0.88)

var body_radius := 0.9
## Höhe der Spitze, dort sitzt das Teil "Ring".
var top := 3.7
var color := READY
var spin := 1.2

var _boss: Boss
var _model: MachineModel
var _column: MeshInstance3D
var _is_left := false


## Richtet das Gerät ein. Die Bedienseite zeigt zu [param center].
func set_up(boss: Boss, packed: PackedScene, at: Vector3, center: Vector3, label: String) -> void:
	_boss = boss
	_model = MachineModel.new(packed)
	position = at
	var toward := center - at
	rotation.y = atan2(toward.x, toward.z)
	prompt = label
	hold_time = 0.7
	reach = 2.7
	is_enabled = false
	boss.switches.append(self)


func _ready() -> void:
	add_child(_model)
	_model.global_transform = global_transform
	_model.set_tint(IDLE)
	_column = Beacon.create_column(0.9, 7.0)
	_column.visible = false
	add_child(_column)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CylinderShape3D.new()
	shape.radius = body_radius
	shape.height = top
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = top * 0.5
	body.add_child(collision)
	add_child(body)
	_boss.defeated.connect(_on_boss_defeated)
	_boss.tree_exited.connect(_on_boss_left)


## Gibt das Gerät zum Bedienen frei.
func arm(p_color := READY) -> void:
	is_enabled = true
	color = p_color
	_model.set_tint(Color(color, 1.0))
	_column.visible = true
	_column.set_instance_shader_parameter(&"tint", color)
	Sound.play(&"beep", global_position, -3.0)


## Sperrt es wieder. [param p_color] zeigt, was es gerade tut.
func disarm(p_color := IDLE) -> void:
	is_enabled = false
	_column.visible = false
	color = p_color
	_model.set_tint(Color(p_color, 1.0))


func get_top() -> Vector3:
	return global_position + Vector3.UP * top


func _process(delta: float) -> void:
	_model.update(delta)
	_model.part("Ring").rotate_y(delta * spin * (2.4 if is_enabled else 1.0))
	_model.set_charge(0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006 + global_position.x) if is_enabled else 0.0)


func _on_boss_defeated(_enemy: Enemy) -> void:
	_is_left = true
	disarm()


func _on_boss_left() -> void:
	if not _is_left:
		queue_free()

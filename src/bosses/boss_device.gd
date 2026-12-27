class_name BossDevice
extends Node3D
## Zerstörbares Gerät in der Arena, an dem ein Boss hängt: Datensäule oder Kupplungsmast.
## Kaputt bleibt es dunkel stehen, bis der Boss es mit [method restore] wieder hochfährt.

signal broken(device: BossDevice)

var body_radius := 1.0
## Eigener Körper, der die Zielerfassung nicht verdecken darf.
var obstacle := StaticBody3D.new()
var is_active := false
var color := Color.WHITE
## Höhe, auf die gezielt wird, und Höhe der Spitze.
var aim_height := 2.4
var top := 5.0

var _boss: Boss
var _health := Health.new()
var _model: MachineModel
var _zone: HitZone
var _life := 0.0
var _is_left := false


## [param life] in Lebenspunkten eines gewöhnlichen Generators.
static func create(boss: Boss, packed: PackedScene, at: Vector3, size: Vector2, life: float, p_color: Color) -> BossDevice:
	var device := BossDevice.new()
	device._boss = boss
	device._model = MachineModel.new(packed)
	device.position = at
	device.body_radius = size.x
	device.top = size.y
	device.aim_height = size.y * 0.45
	device._life = life
	device.color = p_color
	return device


func _ready() -> void:
	add_child(_health)
	_health.died.connect(_on_died)
	add_child(_model)
	_model.global_transform = global_transform
	_model.set_tint(Color(0.02, 0.02, 0.025, 1.0))
	_boss.defeated.connect(_on_boss_defeated)
	_boss.tree_exited.connect(_on_boss_left)
	_zone = HitZone.box(self, Vector3(body_radius * 2.0, top, body_radius * 2.0))
	_zone.position.y = top * 0.5
	add_child(_zone)
	_zone.set_active(false)
	obstacle.collision_layer = 1
	var shape := CylinderShape3D.new()
	shape.radius = body_radius
	shape.height = top
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = top * 0.5
	obstacle.add_child(collision)
	add_child(obstacle)


func restore() -> void:
	if is_active:
		return
	is_active = true
	# Ohne Schwierigkeitsgrad: Der Boss selbst hält schon länger durch, sonst zählte es doppelt.
	_health.setup(_life * Battle.current.enemy_health_scale)
	_zone.set_active(true)
	_model.set_tint(Color(color, 1.0))
	Battle.current.targets.append(self)
	Battle.current.effects.warp(get_top(), color, 2.2)
	Sound.play(&"hack_start", global_position, 2.0)


## Versetzt ein schwebendes Gerät. [param lift] hebt das Modell über den Fußpunkt.
func place(at: Vector3, lift := 0.0) -> void:
	global_position = at
	_model.global_transform = Transform3D(global_basis, at + Vector3.UP * lift)


## Schaltet ab, ohne dass es als zerstört gilt.
func shut_down() -> void:
	is_active = false
	_zone.set_active(false)
	_model.set_tint(Color(0.02, 0.02, 0.025, 1.0))
	_model.set_charge(0.0)
	if Battle.current:
		Battle.current.targets.erase(self)


func get_aim_position() -> Vector3:
	return global_position + Vector3.UP * aim_height


func get_top() -> Vector3:
	return global_position + Vector3.UP * top


func take_hit(hit: Hit) -> bool:
	if hit.team != Hit.Team.PLAYER or not is_active:
		return false
	_model.flash(0.35)
	_health.hurt(hit.damage)
	Battle.current.player.combat.report_hit(false, _health.is_dead)
	return true


func _exit_tree() -> void:
	if Battle.current:
		Battle.current.targets.erase(self)


func _process(delta: float) -> void:
	_model.update(delta)
	if is_active:
		_model.part("Ring").rotate_y(delta * 2.2)
		_model.set_charge(0.4 + 0.3 * sin(Time.get_ticks_msec() * 0.004 + global_position.x))


## Nach dem Sieg bleiben die Geräte dunkel stehen, nach einer Niederlage verschwinden sie.
func _on_boss_defeated(_enemy: Enemy) -> void:
	shut_down()
	_is_left = true


func _on_boss_left() -> void:
	if not _is_left:
		queue_free()


func _on_died() -> void:
	shut_down()
	Battle.current.explode(Hit.Team.PLAYER, get_aim_position(), 3.0, 0.0, color)
	Battle.current.effects.debris(get_aim_position(), Color(0.3, 0.3, 0.32), 1.6)
	Battle.current.effects.explosion(get_top(), 1.6, color)
	broken.emit(self)

class_name DebrisFall
extends Node3D
## Zone, in der Trümmer von der Decke stürzen, solange die Figur darin läuft. Jeder
## Einschlag kündigt sich am Boden an. Die Zonen stehen in [member LevelPath.debris].

const PAUSE := Vector2(0.9, 1.7)

var radius := 12.0
var damage := 16.0

var _next := 1.0


static func create(at: Vector3, p_radius: float) -> DebrisFall:
	var zone := DebrisFall.new()
	zone.position = at
	zone.radius = p_radius
	return zone


## Lässt ein einzelnes Trümmerstück auf den Boden bei [param at] stürzen.
static func drop(at: Vector3, delay := 1.15, p_damage := 16.0, size := 1.0) -> void:
	var battle := Battle.current
	var ground := battle.find_floor(at, 3.0, 5.0)
	if is_nan(ground):
		return
	var chunk := Chunk.new()
	chunk.position = Vector3(at.x, ground, at.z)
	chunk.delay = delay
	chunk.damage = p_damage
	chunk.size = size
	battle.add_child(chunk)


func _physics_process(delta: float) -> void:
	var battle := Battle.current
	if battle == null or battle.player == null or not battle.player.is_controllable or battle.player.is_down:
		return
	if battle.player.global_position.distance_to(global_position) > radius:
		return
	_next -= delta
	if _next > 0.0:
		return
	_next = randf_range(PAUSE.x, PAUSE.y)
	# Jedes dritte Stück zielt dorthin, wo die Figur gleich sein wird.
	var ahead := battle.player.velocity * Vector3(1, 0, 1) * 1.0
	var spread := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * (randf_range(0.0, 0.8) if randf() < 0.34 else randf_range(2.0, 5.0))
	drop(battle.player.global_position + ahead + spread, 1.15, damage, randf_range(0.8, 1.2))


## Ein stürzender Brocken. Zerspringt beim Aufprall.
class Chunk extends Node3D:
	const MODEL := preload("res://src/world/models/rubble_block.scn")
	const HEIGHT := 20.0
	const WARNING := Color(1.0, 0.34, 0.08)

	var delay := 1.15
	var damage := 16.0
	var size := 1.0

	var _age := 0.0
	var _spin := Vector3(randf_range(-3, 3), randf_range(-3, 3), randf_range(-3, 3))
	var _model: MachineModel

	func _ready() -> void:
		_model = MachineModel.new(MODEL)
		add_child(_model)
		_model.visible = false
		_model.set_shadows(false)
		Battle.current.effects.mark(global_position, 1.9 * size, delay, WARNING)

	func _physics_process(delta: float) -> void:
		_age += delta
		if _age < delay:
			return
		var battle := Battle.current
		var at := global_position + Vector3.UP * 0.4
		battle.hurt_sphere(Hit.Team.HAZARD, at, 1.9 * size, damage, 7.0)
		battle.effects.debris(at, Color(0.30, 0.27, 0.25), 1.5 * size)
		battle.effects.smoke(at, 2.0, Color(0.32, 0.28, 0.26, 0.6))
		battle.shake_at(at, 0.35)
		Sound.play(&"slam", at, -3.0, 0.15)
		queue_free()

	func _process(_delta: float) -> void:
		var t := clampf(_age / delay, 0.0, 1.0)
		_model.visible = t > 0.35
		var fall := (t - 0.35) / 0.65
		_model.global_transform = Transform3D(Basis.from_euler(_spin * t).scaled(Vector3.ONE * 0.5 * size), global_position + Vector3.UP * (HEIGHT * (1.0 - fall * fall) + 0.4))

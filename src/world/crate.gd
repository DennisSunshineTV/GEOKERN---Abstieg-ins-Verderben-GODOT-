class_name Crate
extends StaticBody3D
## Nachschubkiste. Zerbricht nach wenigen Treffern und gibt Kerne, manchmal Leben.

signal broken(crate: Crate)

const MODEL := preload("res://src/world/models/crate.scn")

var body_radius := 0.6
## Kennung für [method SaveData.claim_loot].
var loot_id := ""

var _health := 24.0
var _model: MachineModel


func _ready() -> void:
	collision_layer = 1 | 4
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.1, 1.1, 1.1)
	collision.shape = shape
	collision.position.y = 0.55
	add_child(collision)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	_model.global_transform = global_transform
	_model.set_reach(60.0)
	Battle.current.add_breakable(self)
	set_process(false)


func get_aim_position() -> Vector3:
	return global_position + Vector3.UP * 0.55


func take_hit(hit: Hit) -> bool:
	if _health <= 0.0 or hit.team == Hit.Team.ENEMY:
		return false
	_health -= hit.damage
	_model.flash()
	set_process(true)
	if hit.team == Hit.Team.PLAYER:
		Battle.current.player.combat.report_hit(false, _health <= 0.0)
	if _health <= 0.0:
		var battle := Battle.current
		battle.effects.debris(get_aim_position(), Color(0.45, 0.38, 0.26), 1.2)
		battle.effects.smoke(get_aim_position(), 0.9)
		battle.effects.flare(get_aim_position(), 0.9, Color(1.0, 0.6, 0.2), 0.12)
		Sound.play(&"crate_break", global_position)
		broken.emit(self)
		queue_free()
	return true


func _process(delta: float) -> void:
	_model.update(delta)

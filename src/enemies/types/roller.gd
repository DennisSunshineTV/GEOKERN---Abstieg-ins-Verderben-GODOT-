class_name RollerEnemy
extends Enemy
## Sprengling: rollt auf die Figur zu und explodiert. Wer ihn vorher trifft, kann
## damit andere Gegner sprengen.

const BLAST_RADIUS := 3.0

var _spin := Basis.IDENTITY
var _fuse := -1.0


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/roller.scn")


func _setup() -> void:
	max_health = 22.0
	speed = 7.4
	acceleration = 13.0
	body_radius = 0.38
	body_height = 0.76
	aim_height = 0.38
	cores = 1
	weight = 0.6
	color = Color(1.0, 0.25, 0.08)


func _behave() -> void:
	while true:
		move(get_player_direction())
		if get_player_distance() < 2.3 and absf(get_player_position().y - global_position.y) < 2.0:
			break
		await ticked
	stop()
	_fuse = 0.0
	Battle.current.effects.mark(global_position, BLAST_RADIUS, 0.6, color, self)
	Sound.play(&"beep", global_position)
	while _fuse < 0.6:
		_fuse += get_physics_process_delta_time()
		model.set_charge(2.0 + sin(_fuse * 60.0) * 2.0)
		await ticked
	health.hurt(INF)
	await ticked


func _die() -> void:
	var at := get_aim_position()
	var battle := Battle.current
	var was_shot := _fuse < 0.0
	super()
	battle.explode.call_deferred(Hit.Team.PLAYER if was_shot else Hit.Team.HAZARD, at, BLAST_RADIUS, 45.0 if was_shot else 24.0, color)


func _animate(delta: float) -> void:
	var flat := Vector3(velocity.x, 0, velocity.z)
	if flat.length() > 0.1:
		_spin = _spin.rotated(flat.cross(Vector3.DOWN).normalized(), flat.length() / 0.37 * delta).orthonormalized()
	model.part("Body").global_basis = _spin
	model.part("Body").position = Vector3(0, 0.38, 0)

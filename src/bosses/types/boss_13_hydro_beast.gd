extends Boss
## Level 13: Hydrobestie. Taucht am Rand der Arena auf, beißt zu und speit Druckwasser.

const SEGMENTS := 9
const RISE := 6.5

var _rim_angle := 0.0
var _height := 0.0
var _height_goal := 0.0
## Kopf im Raum des Modells: Ziel und aktueller Ort.
var _head_goal := Vector3(0, 5.0, -4.0)
var _head_now := Vector3(0, -4.0, 0)
var _head_rate := 3.0
var _jaw := 0.0
var _jaw_goal := 0.1


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/hydro_beast.scn")


func _setup() -> void:
	display_name = "HYDROBESTIE"
	epithet = "Sie war vor der Flut hier"
	glow = Color(0.15, 0.95, 0.9)
	speed = 0.0
	turn_rate = 2.2
	body_radius = 1.6
	is_flying = true
	add_weak_point("Head", 0.7, Vector3(0, 0.8, -1.3), 1.6)
	add_zone("Head", Vector3(1.8, 1.4, 3.0), Vector3(0, 0.4, -0.9), 0.75)
	for k in range(1, 6):
		add_zone("Neck%d" % k, Vector3(2.0, 2.0, 1.4), Vector3.ZERO, 0.4)


func begin_fight() -> void:
	_rim_angle = arena_angle()
	super()


## Winkel, in dem der Boss zu Beginn am Rand steht.
func arena_angle() -> float:
	var offset := global_position - arena
	return atan2(offset.x, offset.z) if offset.length() > 1.0 else PI


func _calm() -> void:
	super()
	_head_rate = 3.5
	_head_goal = Vector3(0, RISE, -2.5)
	_jaw_goal = 0.1


func _fight() -> void:
	await _surface()
	if phase == 1:
		await shot_wall(2)
	elif phase == 2:
		await spiral("Muzzle", 4, 2.6)
	for k in 2 + mini(phase, 1):
		match randi() % 4:
			0:
				await _bite()
			1:
				_jaw_goal = 0.6
				await sweep_beam("Muzzle", 1.9, 1.7 - phase * 0.2, 20.0)
				_jaw_goal = 0.1
			2:
				_jaw_goal = 0.6
				for n in 3 + phase:
					fan(_at("Muzzle"), 9, 1.4, 16.0, 9.0)
					await _aim_for(0.5)
				_jaw_goal = 0.1
			3:
				await bombard(3 + phase, 3, 2.3, 1.1, 0.5, 17.0)
		await _aim_for(0.7)
	if phase > 0 and randf() < 0.6:
		await summon([RollerEnemy, RollerEnemy, DroneEnemy], 4)
	await _dive()


func _surface() -> void:
	is_invulnerable = true
	var edge := arena + Vector3(sin(_rim_angle), 0, cos(_rim_angle)) * (arena_radius - 3.0)
	global_position = edge
	facing = atan2(-(arena.x - edge.x), -(arena.z - edge.z))
	reset_physics_interpolation()
	Battle.current.effects.mark(edge, 3.5, 1.0, glow)
	Battle.current.camera.add_shake(0.3)
	await wait(1.0)
	_height_goal = 1.0
	_head_rate = 4.0
	_head_goal = Vector3(0, RISE, -2.5)
	for k in 4:
		Battle.current.effects.explosion(edge + Vector3(randf_range(-2, 2), 0.5, randf_range(-2, 2)), 1.8, glow)
	Sound.play(&"roar", edge, 2.0)
	Battle.current.shake_at(edge, 0.7)
	is_invulnerable = false
	_jaw_goal = 0.7
	await _aim_for(1.0)
	_jaw_goal = 0.1


func _dive() -> void:
	_head_goal = Vector3(0, -4.0, 1.0)
	_height_goal = 0.0
	_head_rate = 3.5
	Sound.play(&"splash", global_position)
	Battle.current.effects.smoke(global_position + Vector3.UP, 4.0, Color(0.4, 0.8, 0.85, 0.5))
	await wait(1.1)
	# Unterwegs verraten Blasen am Rand die nächste Stelle.
	_rim_angle += randf_range(1.2, 2.6) * (1.0 if randf() < 0.5 else -1.0)
	await wait(0.5)


func _bite() -> void:
	_head_goal = Vector3(0, RISE + 1.5, 1.5)
	_head_rate = 5.0
	_jaw_goal = 0.8
	Sound.play(&"charge", global_position)
	await _aim_for(0.7)
	var offset := get_player_position() - global_position
	offset.y = 0.0
	var at := global_position + offset.limit_length(17.0)
	Battle.current.effects.mark(at, 2.8, 0.45, glow)
	await wait(0.3)
	_head_rate = 15.0
	_head_goal = model.global_transform.affine_inverse() * (at + Vector3.UP * 1.2)
	Sound.play(&"swing", global_position, 2.0)
	await wait(0.2)
	_jaw_goal = 0.0
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 2.8, 27.0, 12.0)
	Battle.current.shake_at(at, 0.5)
	Sound.play(&"slam", at)
	# Der Kopf liegt kurz am Boden: beste Gelegenheit für Treffer.
	await wait(1.3 - phase * 0.25)
	_head_rate = 3.5
	_head_goal = Vector3(0, RISE, -2.5)
	await _aim_for(0.7)


func _animate(delta: float) -> void:
	_height = lerpf(_height, _height_goal, 1.0 - exp(-4.0 * delta))
	_jaw = lerpf(_jaw, _jaw_goal, 1.0 - exp(-10.0 * delta))
	var sway := Vector3(sin(_time * 1.1) * 0.7, sin(_time * 1.7) * 0.35, 0) * _height
	_head_now = _head_now.lerp(_head_goal + sway, 1.0 - exp(-_head_rate * delta))
	var head := model.part("Head")
	head.position = _head_now
	var to_player := model.global_transform.affine_inverse() * (get_player_position() + Vector3.UP) - _head_now
	if to_player.length() > 1.0:
		var look := Basis.looking_at(to_player.normalized(), Vector3.UP)
		head.basis = head.basis.slerp(look, 1.0 - exp(-5.0 * delta)).orthonormalized()
	model.part("Jaw").rotation.x = -_jaw * 0.7
	# Der Hals folgt einer Kurve vom Becken unter dem Rand bis zum Kopf.
	var root := Vector3(0, -5.0, 2.0)
	var curl := Vector3(0, _head_now.y + 1.5, 3.0)
	var neck_end := head.transform * Vector3(0, 0.2, 0.9)
	var previous := neck_end
	for k in SEGMENTS:
		var t := (k + 0.6) / SEGMENTS
		var point := neck_end.bezier_interpolate(neck_end + head.basis.z * 2.5, curl, root, t)
		point += Vector3(sin(_time * 1.4 + k * 0.7), 0, 0) * 0.25 * t
		var node := model.part("Neck%d" % k)
		node.position = point
		var way := previous - point
		if way.length() > 0.01:
			node.basis = Basis.looking_at(way.normalized(), Vector3.UP if absf(way.normalized().y) < 0.97 else Vector3.BACK)
			# Gestreckt schließen die Glieder die Lücken.
			node.basis = node.basis * Basis.from_scale(Vector3(1, 1, clampf(way.length() / 0.9, 1.0, 2.0)))
		previous = point

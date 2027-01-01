extends SpiderBoss
## Level 9: Trassenhetzer. Krallt sich seitlich an den fahrenden Zug, feuert und springt
## auf die andere Seite. Verwundbar ist er, solange seine Scheren im Stahl stecken.

const SEGMENTS := 7
const ON_DECK := 0.5
const CLINGING := 1.7

var _claws: Array[Limb] = []
var _claw_goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _claw_now: Array[Vector3] = [Vector3(-1.2, 1.0, -2.6), Vector3(1.2, 1.0, -2.6)]
var _head: Array[HitZone] = []
## Stachel im Raum des Modells.
var _sting_goal := Vector3(0, 3.6, -1.2)
var _sting_now := Vector3(0, 3.6, -1.2)
var _sting_rate := 4.0
## Quer zur Fahrtrichtung und Seite, an der er gerade hängt (0 = auf dem Wagen).
var _across := Vector3.RIGHT
var _side := 0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/track_hunter.scn")


func _setup() -> void:
	display_name = "TRASSENHETZER"
	epithet = "Er fährt ohne Fahrkarte mit"
	glow = Color(1.0, 0.2, 0.1)
	speed = 6.4
	turn_rate = 4.0
	body_radius = 1.7
	aim_height = 1.4
	ride_height = 1.35
	build_legs(6, 1.15, 1.5, Vector2(0.95, 1.2), Vector2(2.1, 1.9), 0.2, 40.0, 140.0)
	for k in 2:
		_claws.append(Limb.new(model, "Arm%d" % k, 1.2, 1.3))
	_head.append(add_weak_point("Body", 0.95, Vector3(0, 0.1, -1.3), ON_DECK))
	add_zone("Body", Vector3(2.2, 1.4, 2.8), Vector3(0, 0, 0.6), ON_DECK * 0.8)
	_rest_claws()


func begin_fight() -> void:
	var out := (global_position - arena) * Vector3(1, 0, 1)
	_across = (out.normalized() if out.length() > 1.0 else Vector3.FORWARD).cross(Vector3.UP)
	territory.w = INF
	super()
	territory.w = INF


func _calm() -> void:
	super()
	set_open(_head, false, ON_DECK)
	_rest_claws()
	_sting_rate = 4.0
	_sting_goal = Vector3(0, 3.6, -1.2)
	if _side != 0:
		is_flying = true


func _fight() -> void:
	if _side != 0:
		await _spring(_in_arena(arena + _across * _side * 5.0, 4.0), 0)
	await _hunt()
	if phase == 1:
		await missiles(["Sting"], 4)
	elif phase == 2:
		await spiral("Sting", 3, 2.4)
	await _cling(1 if randf() < 0.5 else -1)
	for k in 1 + phase:
		await _leap_across()
	await _spring(_in_arena(get_player_position(), 3.0), 0)
	quake(global_position, 13.0, 12.0)
	await track(0.7)


## Jagt die Figur über das Deck und sticht zu.
func _hunt() -> void:
	for k in 2 + phase:
		await approach(4.6, 1.6, 1.0 + phase * 0.12)
		if k % 2 == 0:
			await _tail_stab()
		else:
			await _claw_snap()
	if phase > 0:
		await rush(19.0, 22.0, 0.55, 24.0)


func _tail_stab() -> void:
	stop()
	_sting_rate = 7.0
	_sting_goal = Vector3(0, 4.8, 1.0)
	await _aim_for(0.45)
	var at := global_position + (get_player_position() - global_position).limit_length(6.5)
	at.y = arena.y
	Battle.current.effects.mark(at, 1.8, 0.34, glow)
	await wait(0.26)
	_sting_rate = 26.0
	_sting_goal = model.global_transform.affine_inverse() * (at + Vector3.UP * 0.5)
	Sound.play(&"swing", global_position)
	await wait(0.1)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 1.8, 20.0, 9.0)
	Battle.current.effects.sparks(at, Vector3.UP, glow, 1.6)
	Battle.current.shake_at(at, 0.25)
	await wait(0.3)
	_sting_rate = 4.0
	_sting_goal = Vector3(0, 3.6, -1.2)


func _claw_snap() -> void:
	stop()
	_claw_goal[0] = Vector3(-2.4, 1.6, -1.4)
	_claw_goal[1] = Vector3(2.4, 1.6, -1.4)
	await charge_up(0.4)
	_claw_goal[0] = Vector3(-0.3, 0.8, -3.4)
	_claw_goal[1] = Vector3(0.3, 0.8, -3.4)
	swipe(5.2, 1.9, 19.0)
	await wait(0.35)
	_rest_claws()


## Hängt außen am Zug: Kopf und Scheren schauen über die Kante.
func _cling(side: int) -> void:
	var along := _across.cross(Vector3.UP) * randf_range(-6.0, 6.0)
	await _spring(arena + _across * side * (arena_radius + 0.2) + along + Vector3.DOWN * 0.5, side)
	_claw_goal[0] = Vector3(-1.3, 0.55, -2.3)
	_claw_goal[1] = Vector3(1.3, 0.55, -2.3)
	Battle.current.effects.sparks(global_position + get_forward() * 2.0 + Vector3.UP * 0.6, Vector3.UP, Color(1.0, 0.75, 0.4), 1.8)
	Battle.current.shake_at(global_position, 0.4)
	Sound.play(&"slam", global_position)
	set_open(_head, true, CLINGING)
	var until := _time + 4.2 - phase * 0.4
	while _time < until:
		match randi() % 3:
			0:
				await volley(["Sting"], 6 + phase * 2, 0.12, 22.0, 8.0, 0.05)
			1:
				fan(_at("Sting"), 7 + phase, 1.0, 15.0, 9.0)
				await _aim_for(0.55)
			2:
				await sweep_beam("Muzzle", 1.3, 1.1, 18.0, 0.7)
		await _aim_for(0.35)
	set_open(_head, false, ON_DECK)


## Springt über den Wagen auf die andere Seite. Unter der Bahn schlagen Ladungen ein.
func _leap_across() -> void:
	var from := global_position
	var goal := from - _across * _side * (arena_radius + 0.2) * 2.0
	var steps := 6
	for k in steps:
		strike(from.lerp(goal, (k + 1.0) / (steps + 1.0)), 2.2, 0.75 + k * 0.12, 17.0)
	await wait(0.35)
	await _cling_at(goal, -_side)


func _cling_at(goal: Vector3, side: int) -> void:
	await _spring(goal, side)
	set_open(_head, true, CLINGING)
	Sound.play(&"slam", global_position)
	Battle.current.effects.sparks(global_position + Vector3.UP * 0.6, Vector3.UP, Color(1.0, 0.75, 0.4), 1.8)
	await volley(["Sting"], 8 + phase * 3, 0.11, 22.0, 8.0, 0.05)
	await _aim_for(1.2)
	set_open(_head, false, ON_DECK)


## Sprung in hohem Bogen. [param side] ungleich 0 = Landung an der Außenwand.
func _spring(goal: Vector3, side: int) -> void:
	stop()
	crouch = 0.5
	await wait(0.3)
	crouch = -0.3
	Sound.play(&"leap", global_position, 2.0)
	if side == 0:
		Battle.current.effects.mark(goal, 3.0, 0.7, glow)
	is_flying = true
	var from := global_position
	var start := _time
	var seconds := 0.7
	while _time < start + seconds:
		var t := (_time - start) / seconds
		global_position = from.lerp(goal, t) + Vector3.UP * 4.0 * 5.0 * t * (1.0 - t)
		velocity = Vector3.ZERO
		turn_to(arena - goal if side != 0 else get_player_direction(), 9.0)
		walker.reset()
		await ticked
	global_position = goal
	_side = side
	is_flying = side != 0
	crouch = 0.0
	if side == 0:
		Battle.current.hurt_sphere(Hit.Team.ENEMY, goal + Vector3.UP * 0.5, 3.0, 20.0, 11.0)
	else:
		facing = atan2(-(arena.x - goal.x), -(arena.z - goal.z))


func _rest_claws() -> void:
	_claw_goal[0] = Vector3(-1.2, 1.0, -2.6)
	_claw_goal[1] = Vector3(1.2, 1.0, -2.6)


func _animate_body(delta: float, body: Node3D) -> void:
	var sway := Vector3(sin(_time * 1.9) * 0.3, sin(_time * 2.6) * 0.15, 0)
	_sting_now = _sting_now.lerp(_sting_goal + sway, 1.0 - exp(-_sting_rate * delta))
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		_claw_now[k] = _claw_now[k].lerp(_claw_goal[k], 1.0 - exp(-14.0 * delta))
		_claws[k].solve(body.transform * Vector3(side * 0.75, 0.05, -1.2), _claw_now[k], Vector3(side, 0.7, 0.2))
		_claws[k].align_foot()
	# Schwanz: Kurve vom Heck in hohem Bogen nach vorn bis zum Stachel.
	var root := body.transform * Vector3(0, 0.15, 1.6)
	var curl := body.transform * Vector3(0, 2.6, 4.6)
	var over := Vector3(_sting_now.x * 0.6, maxf(_sting_now.y + 1.6, 4.4), 2.2)
	var points := PackedVector3Array()
	for k in SEGMENTS + 1:
		points.append(root.bezier_interpolate(curl, over, _sting_now, float(k) / SEGMENTS))
	for k in SEGMENTS:
		var way := points[k + 1] - points[k]
		var node := model.part("Tail%d" % k)
		var up := Vector3.RIGHT.cross(way.normalized())
		node.transform = Transform3D(Basis.looking_at(way.normalized(), up if up.length() > 0.1 else Vector3.UP) * Basis.from_scale(Vector3(1, 1, clampf(way.length() / 0.78, 0.8, 2.2))), points[k])
	var sting := model.part("Sting")
	var to_player := model.global_transform.affine_inverse() * (get_player_position() + Vector3.UP) - _sting_now
	sting.transform = Transform3D(Basis.looking_at(to_player.normalized() if to_player.length() > 0.5 else Vector3.FORWARD, Vector3.UP if absf(to_player.normalized().y) < 0.97 else Vector3.BACK), _sting_now)

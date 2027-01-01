extends Boss
## Level 34: Tiefengigant. Steht jenseits des Rands und schlägt mit riesigen Händen zu.

const SHOULDER := Vector3(3.9, 4.0, 0.0)
const HEIGHT := 5.2
## So weit reicht er mit Armen und vorgeschobenem Rumpf.
const REACH := 21.0

var _arms: Array[Limb] = []
var _hand_goal: Array[Vector3] = [Vector3(-8, 1.2, -7), Vector3(8, 1.2, -7)]
var _hand_now: Array[Vector3] = [Vector3(-8, 1.2, -7), Vector3(8, 1.2, -7)]
var _hand_rate := 3.0
var _lean := 0.0
## Wie weit sich der Rumpf über die Arena schiebt.
var _advance := 0.0
var _advance_now := 0.0
var _lean_now := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/deep_giant.scn")


func _setup() -> void:
	display_name = "TIEFENGIGANT"
	epithet = "Er hält den letzten Aufzug fest"
	glow = Color(1.0, 0.58, 0.12)
	speed = 0.0
	turn_rate = 0.8
	body_radius = 3.0
	aim_height = 6.0
	is_flying = true
	add_weak_point("Torso", 1.15, Vector3(0, 2.2, -1.9), 1.6)
	add_weak_point("Head", 0.9, Vector3(0, 0.8, -0.7), 1.3)
	add_zone("Torso", Vector3(6.0, 4.0, 3.4), Vector3(0, 2.8, 0.2), 0.55)
	for k in 2:
		_arms.append(Limb.new(model, "Arm%d" % k, 6.0, 6.5))
		add_zone("Arm%dFoot" % k, Vector3(3.4, 1.6, 4.8), Vector3(0, -0.5, -1.8), 0.7)


func begin_fight() -> void:
	# Hinter den Rand der Arena, gegenüber vom Eingang.
	var out := (global_position - arena) * Vector3(1, 0, 1)
	out = out.normalized() if out.length() > 1.0 else Vector3.FORWARD
	global_position = arena + out * (arena_radius + 0.5) + Vector3.DOWN * 1.5
	territory.w = INF
	reset_physics_interpolation()
	super()


func _get_toughness() -> float:
	return 0.9


func _calm() -> void:
	super()
	_rest(0)
	_rest(1)


func _fight() -> void:
	if phase == 2:
		await strike_lanes(2)
	await track(0.6)
	for k in 2 + phase:
		await _hand_slam(k % 2)
	match randi() % 3:
		0:
			await sweep_beam("Muzzle", 1.5, 2.0 - phase * 0.2, 24.0)
		1:
			await _hand_sweep(randi() % 2)
		2:
			await _double_slam()
	await bombard(3 + phase, 4 + phase, 2.4, 1.1, 0.5, 18.0, 2.0)
	if phase > 0:
		await missiles(["Head"], 5 + phase * 2)
		await summon([CrawlerEnemy, TrooperEnemy], 2)
	await track(0.8)


func _to_model(point: Vector3) -> Vector3:
	return model.global_transform.affine_inverse() * point


func _hand_slam(side: int) -> void:
	_hand_rate = 5.0
	_lean = -0.1
	var until := _time + 0.75 - phase * 0.1
	while _time < until:
		_hand_goal[side] = _to_model(_reachable(get_player_position()) + Vector3.UP * 9.0)
		await ticked
	var at := _reachable(get_player_position())
	Battle.current.effects.mark(at, 3.8, 0.45, glow)
	await wait(0.32)
	_hand_rate = 20.0
	_hand_goal[side] = _to_model(at + Vector3.UP * 1.3)
	_lean = -0.3
	await wait(0.16)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 3.8, 28.0, 13.0)
	quake(at, 15.0, 12.0)
	# Die Hand bleibt liegen und ist angreifbar.
	await wait(0.9 - phase * 0.15)
	_rest(side)


func _double_slam() -> void:
	_hand_rate = 4.0
	_advance = 7.0
	_hand_goal[0] = Vector3(-4, 14.0, -12.0)
	_hand_goal[1] = Vector3(4, 14.0, -12.0)
	await charge_up(1.1)
	_hand_rate = 20.0
	_hand_goal[0] = Vector3(-3, 2.8, -16.0)
	_hand_goal[1] = Vector3(3, 2.8, -16.0)
	_lean = -0.35
	await wait(0.16)
	for k in 2 + phase:
		quake(model.global_transform * Vector3(0, 0, -16.0), 18.0, 14.0)
		await wait(0.6)
	_rest(0)
	_rest(1)


## Wischt mit der flachen Hand quer über die Arena. Darüberspringen reicht nicht: rollen
## oder rechtzeitig weg.
func _hand_sweep(side: int) -> void:
	var from := -1.0 if side == 0 else 1.0
	_hand_rate = 5.0
	_advance = 7.0
	_hand_goal[side] = Vector3(from * 9.0, 2.7, -10.0)
	await charge_up(0.9)
	Sound.play(&"swing", global_position, 5.0)
	var start := _time
	while _time < start + 1.0:
		var t := smoothstep(0.0, 1.0, _time - start)
		_hand_rate = 30.0
		_hand_goal[side] = Vector3(lerpf(from * 9.0, -from * 7.0, t), 2.7, -10.0 - sin(PI * t) * 6.0)
		var hand := model.global_transform * _hand_now[side]
		var gap := get_player_position() - hand
		if Vector2(gap.x, gap.z).length() < 3.0 and get_player_position().y < arena.y + 1.3:
			get_player().take_hit(Hit.create(Hit.Team.ENEMY, 24.0, get_player_position() + Vector3.UP,
					model.global_basis * Vector3(-from, 0, 0), 15.0))
		await ticked
	_rest(side)


## Zielpunkt in Reichweite. Der Rumpf schiebt sich so weit vor, wie nötig.
func _reachable(point: Vector3) -> Vector3:
	var offset := _in_arena(point) - global_position
	offset.y = 0.0
	_advance = clampf(offset.length() - 9.0, 0.0, REACH - 9.0)
	var at := global_position + offset.limit_length(REACH)
	return Vector3(at.x, arena.y, at.z)


func _rest(side: int) -> void:
	_hand_rate = 3.0
	_lean = 0.0
	_advance = 0.0
	_hand_goal[side] = Vector3((-1.0 if side == 0 else 1.0) * 8.0, 3.1, -7.0)


func _animate(delta: float) -> void:
	_lean_now = lerpf(_lean_now, _lean, 1.0 - exp(-6.0 * delta))
	var body := model.part("Body")
	_advance_now = lerpf(_advance_now, _advance, 1.0 - exp(-4.0 * delta))
	body.position = Vector3(0, HEIGHT + sin(_time * 1.1) * 0.12, -_advance_now)
	var torso := model.part("Torso")
	torso.rotation = Vector3(_lean_now, sin(_time * 0.5) * 0.06, 0)
	var head := model.part("Head")
	var look := clampf(angle_difference(facing, atan2(-get_player_direction().x, -get_player_direction().z)), -0.7, 0.7)
	head.rotation = Vector3(-0.3 - _lean_now, look, 0)
	var frame := body.transform * torso.transform
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		_hand_now[k] = _hand_now[k].lerp(_hand_goal[k], 1.0 - exp(-_hand_rate * delta))
		_arms[k].solve(frame * Vector3(side * SHOULDER.x, SHOULDER.y, 0), _hand_now[k], Vector3(side * 0.8, 1.0, 0.3))

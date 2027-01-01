extends SpiderBoss
## Level 3: Schachtjäger. Schnell, springt zwischen den Wänden und schlägt mit zwei Armen.
## Er ist fast blind und jagt nach Gehör: Alle Angriffe gelten der Stelle, an der er die Figur
## zuletzt gehört hat. Laufen, Springen, Rollen und Schießen sind laut, Schleichen ist lautlos.

## So lange nach dem letzten Geräusch ist er sich seiner Beute noch sicher.
const MEMORY := 1.1

var _arms: Array[Limb] = []
var _arm_goal: Array[Vector3] = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]
var _arm_now: Array[Vector3] = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]
var _arm_rate := 5.0
## Ort und Zeitpunkt des letzten Geräuschs.
var _heard := Vector3.ZERO
var _heard_at := 0.0
## Aus, wenn es darum geht, was wirklich getroffen wird.
var _uses_ears := false
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/shaft_hunter.scn")


func _setup() -> void:
	display_name = "SCHACHTJÄGER"
	epithet = "Das Auge in der Dunkelheit"
	speed = 7.0
	acceleration = 18.0
	turn_rate = 4.6
	body_radius = 1.5
	aim_height = 2.2
	ride_height = 2.1
	build_legs(4, 1.45, 1.75, Vector2(0.9, 1.0), Vector2(2.3, 2.0), 0.16, 60, 145)
	for k in 2:
		_arms.append(Limb.new(model, "Arm%d" % k, 1.9, 2.1))
	add_weak_point("Head", 0.55, Vector3(0, 0, -0.65), 1.7)
	add_zone("Body", Vector3(2.2, 1.7, 2.8), Vector3(0, 0.1, 0.5))


func _get_toughness() -> float:
	return 1.3


func begin_fight() -> void:
	var player := get_player()
	player.jumped.connect(_hear)
	player.dodged.connect(_hear)
	player.landed.connect(_hear.unbind(1))
	player.combat.fired.connect(_hear.unbind(1))
	player.combat.ability_used.connect(_hear.unbind(1))
	_hear()
	_uses_ears = true
	super()


func get_player_position() -> Vector3:
	return _heard if _uses_ears else super()


func can_hear() -> bool:
	return _time - _heard_at < MEMORY


func _hear() -> void:
	_heard = get_player().global_position
	_heard_at = _time


func _physics_process(delta: float) -> void:
	if get_player().is_loud():
		_hear()
	super(delta)


## Der Strahl trifft, wer wirklich darin steht.
func _burn_along(end: Vector3, from: Vector3, damage: float) -> void:
	_uses_ears = false
	super(end, from, damage)
	_uses_ears = true


func _calm() -> void:
	super()
	_arm_rate = 5.0
	_arm_goal = [Vector3(-1.9, 1.2, -2.4), Vector3(1.9, 1.2, -2.4)]


func _fight() -> void:
	if not _has_explained:
		_has_explained = true
		announce("Er jagt nach Gehör", "Schleiche, dann verliert er deine Spur")
	if not can_hear():
		await _search()
	await circle(1.5 - phase * 0.3, 10.0)
	for k in 2 + phase:
		await _claw(k % 2)
	await circle(0.8, 12.0)
	await leap_to_player(8.0, 0.95, 3.6)
	if phase > 0:
		await leap_to_player(9.0, 0.8, 3.6)
	await track(0.7)
	match randi() % 3:
		0:
			await volley(["Head"], 8 + phase * 4, 0.1, 24.0, 8.0)
		1:
			await sweep_beam("Head", 1.7, 1.5 - phase * 0.2)
		2:
			for k in 2 + phase:
				fan(_at("Head"), 8, 1.5, 17.0)
				await track(0.45)
	if phase == 1:
		await summon([DroneEnemy, DroneEnemy], 3)
	elif phase == 2:
		await _vanish()
	await track(0.5)


## Ohne Geräusch sucht er die letzte bekannte Stelle ab und lauscht. Ab der zweiten Phase
## stampft er auf: Wer über die Druckwelle springt, verrät sich. Dann setzt er sofort nach.
func _search() -> void:
	await approach(2.5, 2.2, 0.55)
	var until := _time + 3.0
	var side := 1.0 if randf() < 0.5 else -1.0
	while _time < until and not can_hear():
		turn_to(get_forward().rotated(Vector3.UP, side * 0.8), 1.4)
		await ticked
	if phase > 0 and not can_hear():
		await stomp(phase, 15.0)
	if can_hear():
		Sound.play(&"charge", global_position, 2.0)
		await leap_to_player(7.0, 0.8, 3.4, 24.0)


## Klettert blitzschnell nach oben und stürzt sich von anderer Stelle herab.
func _vanish() -> void:
	for k in 2:
		Battle.current.effects.warp(get_aim_position(), glow, 2.0)
		Sound.play(&"leap", global_position)
		model.visible = false
		is_invulnerable = true
		await wait(0.8)
		var spot := _in_arena(get_player_position() + get_player().velocity * 0.3)
		Battle.current.effects.mark(spot, 3.6, 0.8, glow)
		await wait(0.8)
		global_position = spot
		reset_physics_interpolation()
		walker.reset()
		model.visible = true
		is_invulnerable = false
		crouch = 0.9
		Battle.current.hurt_sphere(Hit.Team.ENEMY, spot + Vector3.UP * 0.5, 3.6, 24.0, 10.0)
		quake(spot, 14.0)
		await wait(0.4)
		crouch = 0.0


func _claw(side: int) -> void:
	await approach(5.0, 1.6, 1.2)
	_arm_rate = 9.0
	_arm_goal[side] = Vector3((-1.0 if side == 0 else 1.0) * 1.6, 4.4, 0.4)
	lean = 0.25
	await charge_up(0.38)
	var at := global_position + (get_player_position() - global_position).limit_length(5.5)
	_arm_rate = 26.0
	_arm_goal[side] = model.global_transform.affine_inverse() * (at + Vector3.UP * 0.3)
	lean = -0.25
	Sound.play(&"swing", global_position)
	await wait(0.12)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.4, 2.3, 21.0, 10.0)
	Battle.current.effects.sparks(at, Vector3.UP, glow, 1.2)
	Sound.play(&"slam", at, -6.0)
	await wait(0.25)
	lean = 0.0
	_arm_rate = 5.0
	_arm_goal[side] = Vector3((-1.0 if side == 0 else 1.0) * 1.9, 1.2, -2.4)


func _animate_body(delta: float, body: Node3D) -> void:
	model.part("Head").rotation = Vector3(sin(_time * 1.1) * 0.08, sin(_time * 0.7) * 0.25, sin(_time * 0.9) * 0.15)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var idle := Vector3(0, sin(_time * 2.0 + k * 2.0) * 0.25, 0)
		_arm_now[k] = _arm_now[k].lerp(_arm_goal[k] + idle, 1.0 - exp(-_arm_rate * delta))
		_arms[k].solve(body.transform * Vector3(side * 0.85, 0.4, -0.5), _arm_now[k], Vector3(side * 0.8, 1.0, 0.2))
		_arms[k].align_foot()

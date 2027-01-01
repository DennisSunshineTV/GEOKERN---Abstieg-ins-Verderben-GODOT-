extends SpiderBoss
## Level 26: Dampfweber. Jedes Bein hält für sich: Sind genug Kniegelenke zerschossen,
## bricht die Maschine zusammen und ihr Kessel liegt offen. Danach flickt sie sich selbst.
## Zwischendurch klettert sie auf die Ringleitung der Halle und webt Dampf von oben.

const ARMORED := 0.5
const EXPOSED := 2.1
const STEAM := Color(0.88, 0.86, 0.84, 0.5)
## Ringleitung der Arena, siehe tools/levels/level_26.gd.
const PIPE_RADIUS := 0.76
const PIPE_HEIGHT := 8.4

## Kniegelenk mit eigener Haltbarkeit.
class Knee extends HitZone:
	var index := 0
	var life := 0.0

	func take_hit(hit: Hit) -> bool:
		if life <= 0.0:
			return false
		var boss: Boss = target
		var was_hit := super(hit)
		if was_hit:
			life -= hit.damage
			if life <= 0.0:
				boss.call(&"_on_leg_broken", index)
		return was_hit

var _knees: Array[Knee] = []
var _kettle: Array[HitZone] = []
var _broken := 0
var _has_fallen := false
var _is_climbing := false
var _flap := 0.0
var _flap_goal := 0.0
var _roll := 0.0
var _next_puff := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/steam_weaver.scn")


func _setup() -> void:
	display_name = "DAMPFWEBER"
	epithet = "Sechs Beine, kein Feierabend"
	glow = Color(1.0, 0.62, 0.22)
	speed = 4.6
	turn_rate = 2.6
	body_radius = 2.3
	aim_height = 4.0
	ride_height = 3.4
	build_legs(6, 2.7, 3.3, Vector2(1.5, 1.5), Vector2(4.2, 4.3), 0.35, 32.0, 148.0)
	_kettle.append(add_weak_point("Kettle", 0.95, Vector3.ZERO, 0.0))
	_kettle[0].set_active(false)
	add_zone("Body", Vector3(3.5, 3.0, 3.5), Vector3(0, 0.9, 0), ARMORED)
	for k in 6:
		var knee := Knee.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.62
		knee.setup(self, shape)
		knee.index = k
		knee.multiplier = 0.9
		knee.is_weak_point = true
		model.part("Knee%d" % k).add_child(knee)
		_knees.append(knee)
	_mend()


func get_aim_position() -> Vector3:
	if not _open_zones.is_empty():
		return super()
	# Die Zielhilfe sucht das nächste heile Knie.
	var best := global_position + Vector3.UP * aim_height
	var nearest := INF
	for knee in _knees:
		var gap := knee.global_position.distance_to(get_player_position())
		if knee.life > 0.0 and gap < nearest:
			nearest = gap
			best = knee.global_position
	return best


func _calm() -> void:
	super()
	_is_climbing = false
	_close()


func _enter_phase() -> void:
	_mend()
	await super()


func _fight() -> void:
	if _has_fallen:
		await _collapse()
		return
	if phase == 1:
		await strike_lanes(1)
	elif phase == 2:
		for k in 3:
			burst(_at("Muzzle"), 20, 11.0, 9.0, k * 0.16)
			await track(0.5)
	match randi() % 4:
		0:
			await approach(8.0, 1.6)
			await stomp(1 + mini(phase, 1), 17.0)
		1:
			await _steam_web()
		2:
			await _rivets(3 + phase)
		3:
			await _leg_stabs(3 + phase)
	await track(0.35)
	if _has_fallen:
		return
	await _climb()
	if phase > 0 and not _has_fallen:
		await summon([CrawlerEnemy, DroneEnemy], 2 + phase)


# --- Beine --------------------------------------------------------------------

func _mend() -> void:
	_broken = 0
	_has_fallen = false
	var life := health.max_health * (0.05 + phase * 0.008)
	for knee in _knees:
		knee.life = life
		knee.set_active(true)
		knee.get_parent().visible = true
	speed = 4.6


func _on_leg_broken(index: int) -> void:
	var knee := _knees[index]
	knee.set_active(false)
	knee.get_parent().visible = false
	_broken += 1
	speed = 4.6 - _broken * 0.7
	var at := knee.global_position
	Battle.current.effects.explosion(at, 1.5, glow)
	Battle.current.effects.debris(at, Color(0.4, 0.38, 0.35), 1.8)
	Battle.current.effects.smoke(at, 2.0, STEAM)
	Battle.current.shake_at(at, 0.35)
	Sound.play(&"destroyed", at, 1.0)
	if _broken >= 3:
		_has_fallen = true


## Der Rumpf schlägt auf, die Klappen springen auf.
func _collapse() -> void:
	stop()
	if _is_climbing:
		await _drop(_in_arena(global_position + (arena - global_position).normalized() * 5.0, 4.0))
	crouch = 1.9
	lean = 0.1
	_roll = 0.12 if randf() < 0.5 else -0.12
	await wait(0.16)
	quake(global_position, 10.0, 12.0)
	Battle.current.effects.debris(global_position, Color(0.3, 0.29, 0.28), 2.0)
	_flap_goal = 1.0
	_kettle[0].set_active(true)
	set_open(_kettle, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 3.0)
	var until := _time + 6.2 - phase * 0.4
	while _time < until:
		twist = sin(_time * 8.0) * 0.04
		if randf() < 0.1:
			Battle.current.effects.smoke(_at("Kettle") + get_forward() * 0.8, 1.7, STEAM)
		await ticked
	_close()
	await charge_up(0.8)
	_mend()
	Sound.play(&"hack_start", global_position, 2.0)
	await wait(0.4)


func _close() -> void:
	_flap_goal = 0.0
	_roll = 0.0
	crouch = 0.0
	lean = 0.0
	twist = 0.0
	set_open(_kettle, false, 0.0)
	_kettle[0].set_active(false)


# --- Dampf --------------------------------------------------------------------

func _strike_steam(at: Vector3, radius: float, delay: float, stay := 0.0) -> void:
	strike(at, radius, delay, 15.0, stay)
	get_tree().create_timer(delay, false, true).timeout.connect(_puff.bind(at, radius))


func _puff(at: Vector3, radius: float) -> void:
	if Battle.current:
		for k in 3:
			Battle.current.effects.smoke(at + Vector3.UP * (0.6 + k * 1.3), radius * (1.2 - k * 0.15), STEAM)


## Speichen aus Dampf quer durch die Halle. Dazwischen bleiben Lücken.
func _steam_web() -> void:
	stop()
	crouch = 0.7
	await charge_up(0.8)
	crouch = -0.3
	Sound.play(&"flame", global_position, 3.0)
	var spokes := 5 + phase
	var turn := randf() * TAU
	var middle := _on_ground(global_position)
	for ring in range(1, 9):
		for k in spokes:
			var spot := middle + Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * k / spokes + ring * 0.06) * (2.0 + ring * 3.1)
			if spot.distance_to(arena) < arena_radius - 1.0:
				_strike_steam(spot, 1.6, 0.75, 2.4)
		await wait(0.09)
	await _aim_for(1.2)
	crouch = 0.0


func _rivets(count: int) -> void:
	stop()
	await charge_up(0.5)
	for k in count:
		fan(_at("Muzzle"), 6 + (k % 2), 1.0, 16.0, 9.0, 0.2)
		await _aim_for(0.42)


## Sticht mit den Vorderbeinen nach der Figur.
func _leg_stabs(count: int) -> void:
	await approach(10.0, 1.4)
	stop()
	for k in count:
		lean = -0.14
		var at := _in_arena(get_player_position() + get_player().velocity * 0.3)
		Battle.current.effects.lightning(_knees[k % 2].global_position, at, glow, 0.02, 0.2)
		strike(at, 2.0, 0.6, 18.0)
		await _aim_for(0.3)
		lean = 0.08
		await _aim_for(0.22)
	lean = 0.0


# --- Ringleitung --------------------------------------------------------------

func _perch(angle: float) -> Vector3:
	return arena + Vector3(sin(angle), 0, cos(angle)) * arena_radius * PIPE_RADIUS + Vector3.UP * PIPE_HEIGHT


## Springt auf die Leitung, läuft im Bogen darauf entlang und lässt Dampf herabschießen.
func _climb() -> void:
	stop()
	await charge_up(0.4)
	Sound.play(&"leap", global_position)
	var out := global_position - arena
	var angle := atan2(out.x, out.z)
	is_flying = true
	_is_climbing = true
	await _travel(global_position, _perch(angle), 0.8, 2.4)
	var way := 1.0 if randf() < 0.5 else -1.0
	var until := _time + 5.0 + phase
	var next := 0.0
	crouch = 1.6
	while _time < until and not _has_fallen:
		angle += way * (0.34 + phase * 0.06) * get_physics_process_delta_time()
		global_position = _perch(angle)
		velocity = Vector3.ZERO
		_wish = Vector3.ZERO
		turn_to(Vector3(cos(angle), 0, -sin(angle)) * way, 8.0)
		if _time > next:
			next = _time + 0.62 - phase * 0.08
			_strike_steam(_in_arena(get_player_position() + get_player().velocity * 0.45), 2.1, 0.85, 1.6)
			_strike_steam(_in_arena(arena + Vector3(sin(angle), 0, cos(angle)) * arena_radius * randf_range(0.2, 0.7)), 2.1, 0.7, 2.6)
			Battle.current.effects.beam(global_position, _on_ground(global_position), Color(0.9, 0.88, 0.85), 0.12, 0.2)
		await ticked
	crouch = 0.0
	if _has_fallen:
		return
	await _drop(_in_arena(get_player_position(), body_radius + 1.0), true)


func _drop(goal: Vector3, is_attack := false) -> void:
	if is_attack:
		Battle.current.effects.mark(goal, 4.0, 0.9, glow)
	await _travel(global_position, goal, 0.9 if is_attack else 0.6, 0.8)
	_is_climbing = false
	is_flying = false
	Battle.current.shake_at(goal, 0.6)
	Sound.play(&"slam", goal, 2.0)
	if is_attack:
		Battle.current.hurt_sphere(Hit.Team.ENEMY, goal + Vector3.UP * 0.5, 4.0, 24.0, 12.0)
		quake(goal, 15.0)
		await wait(0.5)


func _travel(from: Vector3, goal: Vector3, seconds: float, height: float) -> void:
	var start := _time
	while _time < start + seconds:
		var t := (_time - start) / seconds
		global_position = from.lerp(goal, t) + Vector3.UP * 4.0 * height * t * (1.0 - t)
		velocity = Vector3.ZERO
		walker.reset()
		await ticked
	global_position = goal


func _animate_body(delta: float, body: Node3D) -> void:
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-8.0 * delta))
	for k in 2:
		model.part("Flap%d" % k).rotation.y = (-1.0 if k == 0 else 1.0) * _flap * 2.0
	body.rotation.z += _roll
	if _time > _next_puff and _dying < 0.0:
		_next_puff = _time + 0.35
		Battle.current.effects.smoke(_at("Stack%d" % (randi() % 2)), 1.0, STEAM)
		for knee in _knees:
			if knee.life <= 0.0 and randf() < 0.5:
				Battle.current.effects.sparks(knee.global_position, Vector3.UP, glow, 0.8)

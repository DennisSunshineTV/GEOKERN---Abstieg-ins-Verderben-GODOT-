extends FloatBoss
## Level 40, Hauptboss: Abstiegshüter. Er kreist außen um die fahrende Kapsel, stößt quer
## über das Deck und krallt sich an ihre vier Schutzsysteme. Dabei öffnet sich der Reaktor
## in seinem Rücken: Nur dann kann man ihn schwer treffen und losreißen, bevor das System
## ausfällt.

const ARMORED := 0.45
const EXPOSED := 1.8
## Abstand der Kreisbahn vom Rand der Arena.
const ORBIT := 6.5
## So viel Schaden reißt ihn vom Schutzsystem los, als Anteil seiner Lebenspunkte.
const GRIP := 0.055
const DRAIN_TIME := 8.0

var _reactor: Array[HitZone] = []
var _modules: Array[WardModule] = []
var _spot := Vector3.ZERO
var _flight := Vector3.ZERO
var _flap := 0.0
var _flap_goal := 0.0
## 0 = Klauen weit offen, 1 = zugepackt.
var _grip := 0.3
var _grip_goal := 0.3
var _has_explained := false
var _next_puff := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/descent_keeper.scn")


func _setup() -> void:
	display_name = "ABSTIEGSHÜTER"
	epithet = "Was hinabfährt, gehört ihm"
	glow = Color(1.0, 0.34, 0.10)
	speed = 0.1
	turn_rate = 4.0
	body_radius = 2.2
	aim_height = 0.0
	hover = 4.6
	add_weak_point("Body", 0.85, Vector3(0, 0.05, -1.4), 1.0)
	add_zone("Body", Vector3(3.8, 2.6, 3.6), Vector3(0, 0.05, 0.1), ARMORED)
	_reactor.append(add_weak_point("Core", 0.95, Vector3.ZERO, 0.4))
	_spot = global_position + Vector3.UP * hover
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0 + facing) * (arena_radius - 3.8)
		var module := WardModule.create(self, _on_ground(arena + out), arena)
		Battle.current.add_child(module)
		_modules.append(module)


func begin_fight() -> void:
	super()
	# Er fliegt auch außerhalb der Arena.
	territory.w = INF


func _calm() -> void:
	super()
	_shut()
	_grip_goal = 0.3
	for module in _modules:
		if module.state == WardModule.State.ATTACKED:
			module.mend()


func _shut() -> void:
	_flap_goal = 0.0
	set_open(_reactor, false, 0.4)


func _enter_phase() -> void:
	await _fly_to(arena + Vector3.UP * 6.5, 16.0, 2.0)
	await roar()
	await summon([DroneEnemy, DroneEnemy, DroneEnemy], 1 + phase)


func _fight() -> void:
	await _patrol(3.4 + phase * 0.5)
	for k in 1 + phase:
		await _dive()
	await _assault()
	if phase > 0:
		await _sweep()
	if phase == 2:
		await _storm()
		await _dive()


# --- Fliegen --------------------------------------------------------------------

## Ein Schritt in Richtung [param goal], weich beschleunigt.
func _steer(goal: Vector3, rate: float) -> void:
	var delta := get_physics_process_delta_time()
	_flight = _flight.move_toward(((goal - _spot) * 3.0).limit_length(rate), 55.0 * delta)
	_spot += _flight * delta


func _fly_to(goal: Vector3, rate: float, limit: float) -> void:
	var until := _time + limit
	while _time < until and _spot.distance_to(goal) > 0.8:
		_steer(goal, rate)
		turn_to(get_player_direction())
		await ticked


func _physics_process(delta: float) -> void:
	super(delta)
	if _dying < 0.0:
		velocity = Vector3.ZERO
		global_position = _spot


func _angle_of(point: Vector3) -> float:
	return atan2(point.z - arena.z, point.x - arena.x)


func _on_orbit(angle: float, height: float) -> Vector3:
	return arena + Vector3(cos(angle), 0, sin(angle)) * (arena_radius + ORBIT) + Vector3.UP * height


# --- Angriffe -------------------------------------------------------------------

## Kreist um die Kapsel und feuert dabei.
func _patrol(seconds: float) -> void:
	var angle := _angle_of(_spot)
	var turn := 1.0 if randf() < 0.5 else -1.0
	await _fly_to(_on_orbit(angle, 4.5), 20.0, 1.6)
	var until := _time + seconds
	var next := _time + 0.4
	var salvo := 0
	while _time < until:
		angle += turn * (15.0 + phase * 2.0) / (arena_radius + ORBIT) * get_physics_process_delta_time()
		_steer(_on_orbit(angle, 4.5 + sin(_time * 1.4) * 2.2), 26.0)
		turn_to(get_player_direction(), 7.0)
		if _time > next:
			salvo += 1
			next = _time + (0.11 if salvo % 7 != 0 else 0.7)
			shoot(_at("Gun%d" % (salvo % 2)), 24.0, 8.0, 0.045, 0.5, 0.17)
		await ticked
	if phase > 0:
		await missiles(["Gun0", "Gun1"], 4 + phase * 2)


## Stößt mit offenen Klauen quer über das Deck.
func _dive() -> void:
	var angle := _angle_of(_spot)
	await _fly_to(_on_orbit(angle, 5.0), 24.0, 1.2)
	var line := (get_player_position() - _spot) * Vector3(1, 0, 1)
	line = line.normalized()
	_grip_goal = 0.0
	Sound.play(&"roar", global_position, 0.0)
	var enter := arena + (_spot - arena) * Vector3(1, 0, 1)
	for k in 14:
		var spot := enter + line * (4.0 + k * 4.4)
		if spot.distance_to(arena) < arena_radius:
			Battle.current.effects.mark(_on_ground(spot), 2.6, 0.95, glow)
	var until := _time + 0.95
	while _time < until:
		_steer(_spot - line * 0.6 + Vector3.UP * 0.1, 3.0)
		turn_to(line, 9.0)
		model.set_charge((1.0 - (until - _time)) * 3.0)
		await ticked
	Sound.play(&"leap", global_position, 4.0)
	var has_hit := false
	var length := 0.0
	while length < arena_radius * 2.0 + ORBIT * 2.0:
		var step := (27.0 + phase * 2.0) * get_physics_process_delta_time()
		length += step
		var low := 2.1 + 3.4 * pow(clampf(absf(length - arena_radius - ORBIT) / arena_radius, 0.0, 1.0), 2.0)
		_spot += line * step
		_spot.y = lerpf(_spot.y, arena.y + low, 1.0 - exp(-7.0 * get_physics_process_delta_time()))
		turn_to(line, 12.0)
		if not has_hit and get_player_position().distance_to(_spot + Vector3.DOWN * 1.2) < 2.9:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 26.0, get_player_position() + Vector3.UP, line, 15.0))
			_grip_goal = 1.0
		if randf() < 0.3:
			Battle.current.effects.dust(Vector3(_spot.x, arena.y + 0.2, _spot.z), 1.4)
		await ticked
	_flight = line * 14.0
	_grip_goal = 0.3
	model.set_charge(0.0)


## Krallt sich an ein Schutzsystem. Der Reaktor in seinem Rücken steht dabei offen.
func _assault() -> void:
	var module := _pick_module()
	if module == null:
		await _sweep()
		return
	module.attack()
	announce("Schutzsystem wird angegriffen", "Triff den offenen Reaktor, bevor es ausfällt")
	Sound.play_ui(&"ui_denied", 0.0)
	var out := ((module.global_position - arena) * Vector3(1, 0, 1)).normalized()
	var place := module.global_position - out * 2.9 + Vector3.UP * 2.3
	await _fly_to(arena + out * (arena_radius * 0.5) + Vector3.UP * 6.0, 22.0, 2.4)
	_grip_goal = 0.0
	var until := _time + 1.6
	while _time < until and _spot.distance_to(place) > 0.6:
		_steer(place, 16.0)
		turn_to(out, 9.0)
		await ticked
	_grip_goal = 1.0
	_flap_goal = 1.0
	set_open(_reactor, true, EXPOSED)
	Sound.play(&"slam", global_position, 1.0)
	var limit := health.health - health.max_health * GRIP
	until = _time + DRAIN_TIME - phase * 0.8
	while _time < until and health.health > limit:
		_steer(place + Vector3(sin(_time * 17.0), cos(_time * 13.0), 0) * 0.06, 8.0)
		facing = lerp_angle(facing, atan2(-out.x, -out.z), 0.1)
		model.set_charge(1.5 + sin(_time * 16.0))
		if randf() < 0.3:
			Battle.current.effects.lightning(module.get_aim_position(), _spot + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)), glow, 0.05, 0.1)
		if randf() < 0.012 + phase * 0.006:
			strike(_in_arena(get_player_position()), 2.1, 1.0, 15.0)
		await ticked
	model.set_charge(0.0)
	if health.health > limit:
		module.fail()
		Battle.current.shake_at(module.global_position, 0.8)
		if not _has_explained:
			_has_explained = true
			announce("Schutzsystem ausgefallen", "Stabilisiere es, sonst schlagen Trümmer ein")
		_shut()
	else:
		await _knock_off(module, out)
	_grip_goal = 0.3


## Losgerissen: Er trudelt über das Deck, der Reaktor bleibt noch offen.
func _knock_off(module: WardModule, out: Vector3) -> void:
	module.mend()
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.effects.explosion(_at("Core"), 2.6, glow)
	Battle.current.shake_at(global_position, 0.6)
	_flight = -out * 13.0 + Vector3.UP * 3.0
	var until := _time + 3.0
	while _time < until:
		_steer(arena + out * arena_radius * 0.25 + Vector3.UP * 2.6, 9.0)
		facing += get_physics_process_delta_time() * 1.7
		tilt = Vector3(sin(_time * 5.0) * 0.35, 0, cos(_time * 4.0) * 0.35)
		if randf() < 0.2:
			Battle.current.effects.smoke(_at("Core"), 1.4)
		await ticked
	tilt = Vector3.ZERO
	_shut()


func _pick_module() -> WardModule:
	var intact := _modules.filter(func(item: WardModule) -> bool: return item.state == WardModule.State.INTACT)
	return null if intact.is_empty() else intact.pick_random()


## Bleibt über dem Rand stehen und überstreicht das Deck mit einem Strahl.
func _sweep() -> void:
	await _fly_to(_on_orbit(_angle_of(_spot), 5.0), 20.0, 1.6)
	_flight = Vector3.ZERO
	await sweep_beam("Muzzle", 1.5, 2.2 - phase * 0.2, 22.0)


## Schwebt über der Mitte und wirft Geschosse in Spiralen.
func _storm() -> void:
	await _fly_to(arena + Vector3.UP * 7.0, 18.0, 2.4)
	_flight = Vector3.ZERO
	await spiral("Muzzle", 5, 3.2, 0.13, 11.0)
	for k in 2:
		burst(_at("Muzzle"), 20, 12.0, 10.0, k * 0.16)
		await _aim_for(0.55)


func _animate_parts(delta: float) -> void:
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-9.0 * delta))
	_grip = lerpf(_grip, _grip_goal, 1.0 - exp(-8.0 * delta))
	model.part("Flap0").rotation.y = _flap * 1.8
	model.part("Flap1").rotation.y = -_flap * 1.8
	for k in 4:
		var side := -1.0 if k % 2 == 0 else 1.0
		var up := 1.0 if k < 2 else -1.0
		var spread := lerpf(0.55, -0.16, _grip) + sin(_time * 1.8 + k) * 0.05
		model.part("Claw%d" % k).rotation = Vector3(up * spread * 0.7, -side * spread, 0)
	# In Kurven legt er sich in die Fahrtrichtung.
	var local := _flight.rotated(Vector3.UP, -facing)
	model.offset = Transform3D(Basis.from_euler(Vector3(clampf(local.z * 0.02, -0.4, 0.4), 0, clampf(-local.x * 0.028, -0.5, 0.5)) + tilt), Vector3.UP * sin(_time * 1.5) * 0.12)
	if _time > _next_puff:
		_next_puff = _time + 0.07
		var side := 1.0 if randf() < 0.5 else -1.0
		Battle.current.effects.sparks(model.global_transform * Vector3(side * 1.15, -0.7, 2.2), Vector3.DOWN, glow, 0.35)

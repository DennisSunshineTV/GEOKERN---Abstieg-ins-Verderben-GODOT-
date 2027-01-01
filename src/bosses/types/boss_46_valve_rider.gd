extends SpiderBoss
## Level 46: Ventilreiter. Er springt von Ventil zu Ventil und heizt ein Viertel der Arena
## nach dem anderen auf. Die Figur kann die Ventile selbst öffnen: Kaltes Kühlmittel macht
## seine glühende Panzerung spröde.

const VALVE := preload("res://src/bosses/models/valve_wheel.scn")
const GUARDED := 0.4
const BRITTLE := 1.45
const ICE := Color(0.55, 0.85, 1.0)
const HEAT := Color(1.0, 0.48, 0.12)
const CHILL_TIME := 1.3

var _armor: Array[HitZone] = []
var _sectors: Array[HeatSector] = []
var _chill := 0.0
var _is_brittle := false
var _wheel_rate := 0.6
var _has_explained := false
var _aim_pitch := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/valve_rider.scn")


func _setup() -> void:
	display_name = "VENTILREITER"
	epithet = "Er dreht an jeder Schraube"
	glow = HEAT
	speed = 5.6
	turn_rate = 3.2
	body_radius = 2.3
	aim_height = 3.0
	ride_height = 3.0
	build_legs(6, 2.3, 2.9, Vector2(1.4, 1.7), Vector2(4.2, 4.0), 0.3, 35, 145)
	add_weak_point("Core", 0.9, Vector3.ZERO, 1.1)
	_armor.append(add_zone("Body", Vector3(3.8, 2.8, 4.6), Vector3(0, 0.4, 0.2), GUARDED))
	for k in 4:
		var yaw := TAU * (k + 0.5) / 4.0 + facing
		var sector := HeatSector.create(arena, yaw, 5.0, arena_radius - 0.6, PI * 0.25 - 0.02)
		Battle.current.add_child(sector)
		_sectors.append(sector)
		var out := Vector3.FORWARD.rotated(Vector3.UP, yaw)
		var valve := BossSwitch.new()
		valve.set_up(self, VALVE, _on_ground(arena + out * arena_radius * 0.74), arena, "Kühlmittel öffnen")
		valve.body_radius = 1.0
		valve.top = 3.3
		valve.used.connect(_on_opened.bind(k))
		Battle.current.add_child(valve)
	tree_exited.connect(func() -> void:
		for sector in _sectors:
			if is_instance_valid(sector):
				sector.queue_free())


func begin_fight() -> void:
	super()
	for valve in switches:
		valve.arm(ICE)


func _calm() -> void:
	super()
	_wheel_rate = 0.6


func _enter_phase() -> void:
	await roar()
	await summon([CrawlerEnemy, DroneEnemy, CrawlerEnemy], 2 + phase)


func _fight() -> void:
	if _is_brittle:
		await _crack()
	if phase == 2:
		await spiral("Muzzle", 3, 2.6)
	await _ride(_find_sector(get_player_position()))
	await _attack()
	if phase > 0:
		await _ride(randi() % 4)
	await approach(6.5, 2.6)
	if get_player_distance() < 9.0:
		await stomp(1 + phase / 2, 16.0)
	await _attack()


func _attack() -> void:
	match randi() % 3:
		0:
			await _flame()
		1:
			await _frost_fan()
		2:
			await missiles(["Nozzle0", "Nozzle1"], 5 + phase * 2)


func _find_sector(point: Vector3) -> int:
	for k in _sectors.size():
		if _sectors[k].contains(point):
			return k
	return randi() % _sectors.size()


# --- Ventile ----------------------------------------------------------------------

func _on_opened(index: int) -> void:
	if _dying >= 0.0:
		return
	_sectors[index].cool_down(10.0)
	switches[index].disarm(ICE)
	Sound.play(&"hack_done", switches[index].global_position, 2.0)
	Battle.current.effects.wave(switches[index].global_position + Vector3.UP * 0.1, 11.0, 0.6, ICE)
	get_tree().create_timer(15.0, false, true).timeout.connect(_rearm.bind(switches[index]))
	if not _has_explained:
		_has_explained = true
		announce("Kühlmittel fließt", "Lock ihn auf das Eis, dann wird seine Panzerung spröde")


func _rearm(valve: BossSwitch) -> void:
	if is_instance_valid(valve) and _dying < 0.0:
		valve.arm(ICE)


## Springt über die Rohre zu einem Ventil und dreht es auf Hitze.
func _ride(index: int) -> void:
	var sector := _sectors[index]
	await _leap_to(_on_ground(sector.get_middle(0.42)))
	_wheel_rate = 9.0
	Sound.play(&"hack_start", global_position, 3.0)
	crouch = 0.5
	var hot: Array[HeatSector] = [sector]
	if phase > 0:
		hot.append(_sectors[(index + 2) % 4])
	if phase > 1:
		hot.append(_sectors[(index + 1) % 4])
	for item in hot:
		item.heat_up(1.5, 7.0 + phase)
	await track(1.2)
	crouch = 0.0
	_wheel_rate = 0.6


func _leap_to(goal: Vector3) -> void:
	var from := global_position
	model.set_charge(2.0)
	await wait(0.35)
	Battle.current.effects.mark(goal, 3.6, 0.8, glow)
	Sound.play(&"leap", global_position)
	is_flying = true
	var start := _time
	while _time < start + 0.8:
		var t := (_time - start) / 0.8
		global_position = from.lerp(goal, t) + Vector3.UP * 4.0 * 5.0 * t * (1.0 - t)
		velocity = Vector3.ZERO
		walker.reset()
		turn_to(goal - from + get_forward() * 0.1, 5.0)
		await ticked
	is_flying = false
	global_position = goal
	model.set_charge(0.0)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, goal + Vector3.UP * 0.5, 3.6, 22.0, 10.0)
	quake(goal, 14.0)


## Auf dem Eis kühlt die Panzerung aus. Erst knackt es, dann ist sie spröde.
func _physics_process(delta: float) -> void:
	super(delta)
	if _dying >= 0.0 or not _is_fighting:
		return
	var is_cold := false
	for sector in _sectors:
		if sector.state == HeatSector.State.COLD and sector.contains(global_position):
			is_cold = true
	_chill = move_toward(_chill, 1.0 if is_cold else 0.0, delta / (CHILL_TIME if is_cold else 5.0))
	model.set_tint(Color(glow.lerp(ICE, _chill), 1.0 if _chill > 0.05 else 0.0))
	if _chill >= 1.0 and not _is_brittle and not is_invulnerable:
		_is_brittle = true
		interrupt()


## Schockgefroren: Er steht zitternd auf dem Eis, jeder Treffer schlägt durch.
func _crack() -> void:
	stop()
	Sound.play(&"crate_break", global_position, 5.0)
	Battle.current.effects.debris(get_aim_position(), Color(0.7, 0.86, 0.96), 2.4)
	Battle.current.effects.flare(get_aim_position(), 4.0, ICE, 0.4)
	set_open(_armor, true, BRITTLE)
	crouch = 1.3
	var until := _time + 6.0 - phase * 0.6
	while _time < until:
		twist = sin(_time * 34.0) * 0.03
		if randf() < 0.12:
			Battle.current.effects.smoke(get_aim_position() + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5)), 1.6, Color(0.8, 0.92, 1.0, 0.5))
		await ticked
	twist = 0.0
	crouch = 0.0
	set_open(_armor, false, GUARDED)
	_is_brittle = false
	_chill = 0.0
	# Er heizt sofort nach und taut die Fläche auf.
	for sector in _sectors:
		if sector.state == HeatSector.State.COLD:
			sector.calm_down()
	Sound.play(&"flame", global_position, 3.0)
	await _nova()


func _nova() -> void:
	for k in 1 + phase:
		quake(global_position, 15.0, 14.0)
		burst(_at("Muzzle"), 16 + phase * 3, 12.0, 9.0, k * 0.2)
		await track(0.55)


# --- Lanzen -----------------------------------------------------------------------

## Feuerstoß aus der rechten Lanze, schwenkt hin und her.
func _flame() -> void:
	stop()
	await charge_up(0.6, model.part("Nozzle1"))
	Sound.play(&"flame", global_position, 4.0)
	var start := _time
	var next := 0.0
	while _time < start + 2.4:
		turn_to(get_player_direction(), 2.2)
		if _time > next:
			next = _time + 0.07
			var sway := sin((_time - start) * 3.4) * 0.5
			var from := _at("Nozzle1")
			var way := (get_player_position() + Vector3.UP * 0.8 - from).normalized().rotated(Vector3.UP, sway)
			var shot := _fire(from, way * 17.0, 7.0, 0.4)
			shot.life = 1.1
		await ticked


## Eisfächer aus der linken Lanze, dazu friert der Boden unter der Figur.
func _frost_fan() -> void:
	stop()
	await charge_up(0.5, model.part("Nozzle0"))
	var warm := glow
	glow = ICE
	for k in 3 + phase:
		fan(_at("Nozzle0"), 7 + phase, 1.2, 18.0, 9.0)
		if k % 2 == 0:
			FrostPatch.disc(_on_ground(get_player_position()), 3.0, 1.0, 4.0)
		await _aim_for(0.42)
	glow = warm


func _animate_body(delta: float, _body: Node3D) -> void:
	model.part("Wheel").rotate_y(delta * _wheel_rate)
	_aim_pitch = lerpf(_aim_pitch, clampf(-1.6 / maxf(get_player_distance(), 3.0), -0.5, 0.0), 1.0 - exp(-6.0 * delta))
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		model.part("Lance%d" % k).rotation = Vector3(_aim_pitch, side * -0.08 + sin(_time * 1.4 + k) * 0.05, 0)

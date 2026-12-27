extends SpiderBoss
## Level 50, letzter Endgegner: ASTRAVORN, der letzte Wächter von GEOKERN.
##
## Erwachen: geschlossene Panzerung, der Kern öffnet sich nur für seine Impulse.
## Überladung: Geschütze fahren aus, Bodenplatten brechen weg, die Energiemodule an den
## Seiten liegen frei. Letzte Direktive: Er wirft Panzerung ab, wird schneller, und der
## Kern bleibt offen.

const CLOSED := 0.35
const ARMORED := 0.42
const EXPOSED := 1.55
## Lebenspunkte eines Energiemoduls als Anteil des Bosses.
const MODULE_LIFE := 0.075
## So viele Bodensegmente bleiben immer stehen.
const KEEP := 4

## Energiemodul an der Seite. Zählt voll für den Boss und fällt einzeln aus.
class EnergyModule extends Node3D:
	var boss: Boss
	var side := 0
	var life := 1.0

	func take_hit(hit: Hit) -> bool:
		if hit.team != Hit.Team.PLAYER or life <= 0.0:
			return false
		life -= hit.damage
		var has_hit := boss.take_hit(hit)
		if life <= 0.0:
			boss.lose_module(side)
		return has_hit

var _core: Array[HitZone] = []
var _modules: Array[EnergyModule] = []
var _module_zones: Array[HitZone] = []
var _floor: SegmentFloor
var _safe := 0
var _lid := 0.0
var _lid_goal := 0.0
var _fan := 0.0
var _fan_goal := 0.3
var _guns := 0.0
var _has_guns: Array[bool] = [false, false]
var _is_staggered := false
var _last_move := -1


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/astravorn.scn")


func _setup() -> void:
	display_name = "ASTRAVORN"
	epithet = "Der letzte Wächter von GEOKERN"
	glow = Color(1.0, 0.50, 0.12)
	speed = 4.4
	acceleration = 15.0
	turn_rate = 2.4
	body_radius = 3.0
	aim_height = 5.0
	ride_height = 5.0
	build_legs(4, 3.4, 4.6, Vector2(3.4, 2.8), Vector2(8.2, 7.8), 0.52)
	walker.step_time = 0.42
	walker.step_length = 3.2
	_core.append(add_weak_point("Core", 1.0, Vector3(0, 0, 0.25), CLOSED))
	add_zone("Head", Vector3(3.2, 4.6, 1.5), Vector3(0, -0.2, 0.2), ARMORED)
	add_zone("Body", Vector3(4.0, 2.8, 5.8), Vector3(0, 0.3, 0.6), ARMORED)
	for side in 2:
		var part := EnergyModule.new()
		part.boss = self
		part.side = side
		model.part("Module%d" % side).add_child(part)
		var zone := HitZone.sphere(part, 1.05, 1.5, true)
		zone.position.x = -0.3 if side == 0 else 0.3
		part.add_child(zone)
		zone.set_active(false)
		_modules.append(part)
		_module_zones.append(zone)
	_floor = get_tree().get_first_node_in_group(SegmentFloor.GROUP)
	if _floor == null:
		_floor = SegmentFloor.new()
		_floor.position = arena
		Battle.current.add_child(_floor)
		tree_exited.connect(_floor.queue_free)
	_floor.restore()
	_safe = _floor.find_segment(arena - (global_position - arena) * 2.0)


func begin_fight() -> void:
	super()
	for part in _modules:
		part.life = health.max_health * MODULE_LIFE
	# Beim Einstieg in eine spätere Phase fehlt die Panzerung schon.
	if phase > 0:
		_open_sides()
	if phase > 1:
		for side in 2:
			_modules[side].life = 0.0
			_module_zones[side].set_active(false)
			model.part("Module%d" % side).visible = false


func _exit_tree() -> void:
	if _dying < 0.0 and is_instance_valid(_floor):
		_floor.restore()


func _get_toughness() -> float:
	return 1.25


func _calm() -> void:
	super()
	_set_lids(phase > 1)
	_aim_at_sides()


func _set_lids(open: bool) -> void:
	_lid_goal = 1.0 if open else 0.0
	set_open(_core, open, EXPOSED if open else CLOSED)
	if not open:
		_core[0].is_weak_point = false


## Punkte über einem Loch rücken nach innen auf die feste Mitte.
func _in_arena(point: Vector3, margin := 1.5) -> Vector3:
	var index := _floor.find_segment(point)
	if index >= 0 and not _floor.is_solid(index):
		var out := ((point - arena) * Vector3(1, 0, 1)).normalized()
		point = arena + out * (SegmentFloor.INNER - 3.0)
	return super(point, margin)


func _fight() -> void:
	if _is_staggered:
		await _stagger()
	match phase:
		0:
			await _awaken()
		1:
			await _overload()
		2:
			await _last_directive()


func _enter_phase() -> void:
	_fan_goal = 1.0
	if phase == 1:
		await roar()
		_open_sides()
		Sound.play(&"shield_break", global_position, 4.0)
		announce("Phase 2: Überladung", "Die Energiemodule an seinen Seiten liegen frei")
		await summon([DroneEnemy, DroneEnemy, DroneEnemy], 3)
		await _break_floor(2)
	else:
		crouch = 1.4
		await roar()
		await _shed()
		crouch = 0.0
		speed *= 1.3
		turn_rate *= 1.3
		announce("Phase 3: Letzte Direktive", "Seine Panzerung fällt, der Kern bleibt offen")
		await _core_storm(3)
	_fan_goal = 0.3


# --- Phase 1: Erwachen --------------------------------------------------------------

## Schwere Beinstöße und Sprünge. Für die Impulse muss er den Kern öffnen.
func _awaken() -> void:
	await approach(9.0, 2.6)
	for k in 3:
		await leg_strike(12.0, 2.6, 24.0, 0.42)
	await _open_fire(3)
	if randf() < 0.5:
		await leap_to_player(7.0, 1.05, 5.6, 28.0)
	else:
		await approach(8.0, 1.6)
		await stomp(2, 20.0)
	await track(0.8)


func _open_fire(count: int) -> void:
	stop()
	_set_lids(true)
	Sound.play(&"charge", global_position, 2.0)
	await charge_up(0.8, model.part("Core"))
	for k in count:
		await impulse("Muzzle", 0.72 - phase * 0.10, 2.8, 24.0)
	await wait(1.5)
	_set_lids(phase > 1)
	_aim_at_sides()


# --- Phase 2: Überladung --------------------------------------------------------------

func _overload() -> void:
	await _barrage()
	await _break_floor(2)
	match randi() % 3:
		0:
			await missiles(["GunTip0", "GunTip1"], 8)
		1:
			await spiral("Muzzle", 4, 3.0, 0.13, 11.0)
		2:
			await _open_fire(3)
	await approach(9.0, 1.8, 1.15)
	for k in 2:
		await leg_strike(12.0, 2.6, 24.0, 0.36)
	await leap_to_player(7.0, 1.0, 5.6, 28.0)
	await track(0.7)


## Umkreist die Figur und feuert aus den Zusatzgeschützen.
func _barrage() -> void:
	var tips: Array[String] = []
	for side in 2:
		if _has_guns[side]:
			tips.append("GunTip%d" % side)
	if tips.is_empty():
		await circle(1.2, 13.0)
		return
	var until := _time + 3.2
	var next := _time + 0.3
	var count := 0
	while _time < until:
		turn_to(get_player_direction())
		var gap := get_player_distance() - 13.0
		move((get_player_direction() * clampf(gap * 0.3, -1, 1) + get_player_direction().cross(Vector3.UP) * _strafe_side).normalized())
		if _time > next:
			count += 1
			next = _time + (0.1 if count % 6 != 0 else 0.55)
			shoot(_at(tips[count % tips.size()]), 24.0, 8.0, 0.04, 0.5, 0.18)
		await ticked
	stop()
	_strafe_side = -_strafe_side


## Lässt Bodensegmente wegbrechen. Sie schwingen nach einer Weile zurück.
func _break_floor(count: int) -> void:
	stop()
	crouch = -1.0
	await wait(0.35)
	crouch = 1.0
	quake(global_position, 16.0, 15.0)
	var here := _floor.find_segment(global_position)
	var free := range(SegmentFloor.COUNT).filter(func(k: int) -> bool: return k != _safe and k != here and _floor.is_solid(k))
	free.shuffle()
	# Eines davon ist möglichst das unter der Figur.
	var under := _floor.find_segment(get_player_position())
	if under in free:
		free.erase(under)
		free.push_front(under)
	for k in mini(count, _floor.count_solid() - KEEP):
		if k < free.size():
			_floor.drop(free[k], 1.7 + k * 0.25, 10.0)
	await wait(0.4)
	crouch = 0.0


func _open_sides() -> void:
	for side in 2:
		var cover := model.part("Cover%d" % side)
		_throw_off(cover)
		_module_zones[side].set_active(true)
		_has_guns[side] = true
	_aim_at_sides()


func _aim_at_sides() -> void:
	if phase != 1 or _lid_goal > 0.0:
		return
	_open_zones.clear()
	for side in 2:
		if _modules[side].life > 0.0:
			_open_zones.append(_module_zones[side])


## Ein Energiemodul ist zerstört: Das Geschütz fällt aus, er strauchelt.
func lose_module(side: int) -> void:
	if _dying >= 0.0:
		return
	_module_zones[side].set_active(false)
	_has_guns[side] = false
	var part := model.part("Module%d" % side)
	var at := part.global_position
	part.visible = false
	Battle.current.effects.explosion(at, 3.6, glow)
	Battle.current.effects.debris(at, Color(0.3, 0.28, 0.27), 2.6)
	Battle.current.shake_at(at, 0.8)
	Sound.play(&"blast", at, 5.0)
	_is_staggered = true
	if not is_invulnerable:
		interrupt()


func _stagger() -> void:
	_is_staggered = false
	stop()
	_set_lids(true)
	crouch = 2.4
	lean = -0.12
	var until := _time + 3.6
	while _time < until:
		if randf() < 0.14:
			Battle.current.effects.smoke(get_aim_position() + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), 2.0)
		await ticked
	crouch = 0.0
	lean = 0.0
	_set_lids(phase > 1)
	_aim_at_sides()


# --- Phase 3: Letzte Direktive ------------------------------------------------------------

## Schnelle, wechselnde Angriffe. Nie zweimal hintereinander derselbe.
func _last_directive() -> void:
	var next := randi() % 6
	while next == _last_move:
		next = randi() % 6
	_last_move = next
	match next:
		0:
			await approach(9.0, 1.6, 1.2)
			for k in 4:
				await leg_strike(12.5, 2.6, 24.0, 0.26)
		1:
			for k in 2:
				await leap_to_player(7.5, 0.85, 5.6, 26.0)
		2:
			await rush(17.0, 28.0, 0.8, 30.0)
			await stomp(1, 18.0)
		3:
			for k in 4:
				await impulse("Muzzle", 0.52, 2.8, 22.0)
		4:
			await sweep_beam("Muzzle", TAU * 0.42, 2.2, 22.0, 0.75)
		5:
			await _core_storm(3)
	if randf() < 0.55:
		await _break_floor(3)
	await track(0.75)


func _core_storm(rings: int) -> void:
	stop()
	for k in rings:
		burst(_at("Core"), 22, 13.0, 10.0, k * 0.14)
		quake(global_position, 16.0, 16.0)
		await track(0.72)


## Wirft Panzerplatten ab.
func _shed() -> void:
	for id: String in ["ShedShoulder0", "ShedShoulder1", "ShedBack0", "ShedBack1", "ShedCheek0", "ShedCheek1"]:
		_throw_off(model.part(id))
		await wait(0.16)
	for side in 2:
		_module_zones[side].set_active(false)
		_has_guns[side] = false
	_set_lids(true)


func _throw_off(part: Node3D) -> void:
	if not part.visible:
		return
	part.visible = false
	var at := part.global_position
	Battle.current.effects.debris(at, Color(0.27, 0.27, 0.28), 2.6)
	Battle.current.effects.sparks(at, Vector3.UP, glow, 2.0)
	Battle.current.shake_at(at, 0.4)
	Sound.play(&"crate_break", at, 3.0, 0.15)
	Sound.play(&"slam", at, -2.0)


## Der finale Treffer: ein Moment Zeitlupe, dann bricht er zusammen.
func _die() -> void:
	_floor.restore()
	crouch = 3.4
	lean = -0.2
	_lid_goal = 1.0
	_fan_goal = 0.0
	Battle.current.effects.flare(_at("Core"), 9.0, Color.WHITE, 0.5)
	if DisplayServer.get_name() != "headless":
		Engine.time_scale = 0.22
		get_tree().create_timer(1.3, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)
	super()


func _animate_body(delta: float, _body: Node3D) -> void:
	var soft := 1.0 - exp(-7.0 * delta)
	_lid = lerpf(_lid, _lid_goal, soft)
	_fan = lerpf(_fan, _fan_goal, soft * 0.6)
	_guns = lerpf(_guns, 1.0 if phase == 1 else 0.0, soft * 0.5)
	var pitch := clampf(-4.0 / maxf(get_player_distance(), 5.0), -0.5, 0.0) * 0.55
	model.part("Head").rotation = Vector3(pitch + sin(_time * 1.2) * 0.03 - _lean_now * 0.5, sin(_time * 0.7) * 0.10, sin(_time * 0.6) * 0.04)
	for side in 2:
		var x := -1.0 if side == 0 else 1.0
		model.part("Lid%d" % side).rotation.y = x * _lid * 2.0
		model.part("Fan%d" % side).rotation = Vector3(-_fan * 0.35 + sin(_time * 1.5 + side) * 0.04, 0, -x * (_fan - 0.3) * 0.45)
		var gun := model.part("Gun%d" % side)
		gun.visible = _guns > 0.05 and _has_guns[side]
		gun.scale = Vector3.ONE * maxf(_guns, 0.01)
		gun.rotation = Vector3(pitch * 1.4, sin(_time * 2.0 + side) * 0.08, 0)

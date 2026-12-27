extends FloatBoss
## Level 35, Hauptboss: Ringkran. Er hängt an der Ringschiene über der Arena, fährt an ihr
## entlang und schiebt schwere Plattformen auf die Figur zu. Der Rückstoß dreht ihn herum:
## Dann stehen die Klappen vor seinem Antriebskern offen. Auf den Plattformen ist man vor
## seinen Druckwellen sicher.

## Schiene über der Arena, siehe tools/levels/level_35.gd.
const RAIL := 17.0
const RAIL_HEIGHT := 13.2
const SLABS := 4
const ARMORED := 0.4
const EXPOSED := 1.9
const REACH := 7.0

var _angle := 0.0
var _pace := 0.0
var _slabs: Array[SlideSlab] = []
var _core: Array[HitZone] = []
var _claws: Array[HitZone] = []
var _rig: ArmRig
var _hatch := 0.0
var _hatch_goal := 0.0
var _next_spark := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/ring_crane.scn")


func _setup() -> void:
	display_name = "RINGKRAN"
	epithet = "Seit vierzig Jahren dieselbe Runde"
	glow = Color(1.0, 0.40, 0.12)
	speed = 0.1
	turn_rate = 2.8
	body_radius = 2.0
	hover = 6.2
	aim_height = 0.0
	add_weak_point("Body", 0.7, Vector3(0, -0.62, -1.45), 1.0)
	add_zone("Body", Vector3(3.4, 2.9, 3.0), Vector3(0, -0.4, 0.1), ARMORED)
	_core.append(add_weak_point("Core", 0.95, Vector3.ZERO, 0.3))
	_rig = ArmRig.new(model, 3.3, 3.5, Vector3(2.3, 0.4, -0.7), Vector3(3.0, -3.4, -2.2))
	_rig.pole = Vector3(1.0, 0.7, 0.4)
	for side in 2:
		_claws.append(add_weak_point("Arm%dFoot" % side, 0.85, Vector3(0, -1.2, 0), 0.5))
	_shut()
	_angle = _angle_to(global_position)
	global_position = _rail_point() + Vector3.UP * hover
	for k in SLABS:
		var a := _angle + TAU * (k + 0.5) / SLABS
		var spot := arena + Vector3(cos(a), 0, sin(a)) * (arena_radius - 8.5)
		var slab := SlideSlab.create(self, _on_ground(spot))
		Battle.current.add_child(slab)
		_slabs.append(slab)


func _calm() -> void:
	super()
	_pace = 0.0
	_shut()
	_rig.relax()


func _fight() -> void:
	await _shove(1 + mini(phase, 1))
	match randi() % 3:
		0:
			await _hook_strikes(2 + phase)
		1:
			await _carousel()
		2:
			await _rattle()
	if phase > 0:
		await _hook_strikes(1 + phase)
	if phase == 2:
		await missiles(["Muzzle"], 8)
		await summon([DroneEnemy, DroneEnemy], 2)
	await track(0.4)


func _enter_phase() -> void:
	await roar()
	await _carousel()


# --- Fahren -------------------------------------------------------------------

func _angle_to(point: Vector3) -> float:
	return atan2(point.z - arena.z, point.x - arena.x)


func _rail_point() -> Vector3:
	return arena + Vector3(cos(_angle), 0, sin(_angle)) * RAIL


## Rollt auf kürzestem Weg zum Winkel [param goal].
func _ride(goal: float, rate: float, limit: float) -> void:
	var until := _time + limit
	Sound.play(&"train", global_position + Vector3.UP * 6.0, -6.0, 0.1)
	while _time < until and absf(angle_difference(_angle, goal)) > 0.03:
		var gap := angle_difference(_angle, goal) * RAIL
		_roll(signf(gap) * minf(rate, absf(gap) * 1.8 + 1.0), 26.0)
		turn_to(get_player_direction())
		await ticked
	_pace = 0.0


func _roll(goal_pace: float, change: float) -> void:
	var delta := get_physics_process_delta_time()
	_pace = move_toward(_pace, goal_pace, change * delta)
	_angle += _pace / RAIL * delta


func _physics_process(delta: float) -> void:
	super(delta)
	if _dying < 0.0:
		var spot := _rail_point()
		global_position.x = spot.x
		global_position.z = spot.z
		velocity.x = 0.0
		velocity.z = 0.0


# --- Angriffe -----------------------------------------------------------------

## Packt Plattformen und stößt sie quer durch die Arena. Danach schwingt er herum.
func _shove(count: int) -> void:
	for k in count:
		var slab := _pick_slab()
		var end := slab.find_end(get_player_position(), _slabs)
		await _ride(_angle_to(slab.global_position), 15.0 + phase * 3.0, 3.0)
		hover = 4.6
		var way := end - slab.global_position
		var steps := ceili(way.length() / 3.6)
		for j in steps:
			Battle.current.effects.mark(_on_ground(slab.global_position + way * (j + 1.0) / steps), 2.5, 1.1, glow)
		Sound.play(&"charge", slab.global_position, 2.0)
		var until := _time + 1.0
		while _time < until:
			turn_to(slab.global_position - global_position, 5.0)
			_grab(slab, -way.normalized() * 1.6)
			model.set_charge((1.0 - (until - _time)) * 2.5)
			await ticked
		slab.slide(end, 17.0 + phase * 2.5, 24.0)
		tilt = Vector3(-0.22, 0, 0)
		for arm in 2:
			_rig.reach(arm, Vector3(1.5, -2.4, -5.0), 20.0)
		await wait(0.35)
	model.set_charge(0.0)
	hover = 5.2
	await _swing_open(3.6 - phase * 0.3)


func _pick_slab() -> SlideSlab:
	var best := _slabs[0]
	var best_score := -INF
	for slab in _slabs:
		if slab.is_sliding or slab.is_on_top(get_player_position()):
			continue
		var length := slab.global_position.distance_to(slab.find_end(get_player_position(), _slabs))
		var score := minf(length, 20.0) - absf(angle_difference(_angle, _angle_to(slab.global_position))) * 4.0
		if score > best_score:
			best_score = score
			best = slab
	return best


func _grab(slab: SlideSlab, back: Vector3) -> void:
	var frame := model.global_transform.affine_inverse()
	var side := get_forward().cross(Vector3.UP) * 2.4
	for arm in 2:
		_rig.aim(arm, frame * (slab.global_position + back + side * (1.0 if arm == 1 else -1.0) + Vector3.UP * 2.2), 9.0)


## Der Rückstoß dreht die Kanzel um, der offene Kern zeigt zur Figur.
func _swing_open(seconds: float) -> void:
	_rig.relax(3.0)
	tilt = Vector3(0.16, 0, 0)
	_hatch_goal = 1.0
	set_open(_core, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 0.0)
	var until := _time + seconds
	while _time < until:
		turn_to(-get_player_direction(), 5.0)
		tilt.z = sin(_time * 5.0) * 0.08
		if randf() < 0.1:
			Battle.current.effects.smoke(_at("Core") + Vector3.UP * 0.5, 1.0)
			Battle.current.effects.sparks(_at("Core"), Vector3.UP, glow, 0.7)
		await ticked
	_shut()
	hover = 6.2
	tilt = Vector3.ZERO


func _shut() -> void:
	_hatch_goal = 0.0
	set_open(_core, false, 0.3)
	set_open(_claws, false, 0.5)


## Fährt über die Figur und schlägt mit den Greifern zu. Der letzte bleibt stecken.
func _hook_strikes(count: int) -> void:
	for k in count:
		await _ride(_angle_to(get_player_position()), 17.0 + phase * 2.0, 1.6)
		hover = 5.0
		var side := k % 2
		_rig.reach(side, Vector3(2.6, 2.4, -1.4), 9.0)
		await charge_up(0.55)
		var offset := get_player_position() + get_player().velocity * 0.15 - global_position
		offset.y = 0.0
		if offset.length() > REACH + 2.5:
			# Zu weit weg: stattdessen eine Salve aus den Scheinwerfern.
			_rig.relax()
			await volley(["Muzzle"], 7 + phase * 2, 0.1, 22.0, 9.0, 0.05)
			continue
		var at := _on_ground(global_position + offset.limit_length(REACH))
		Battle.current.effects.mark(at, 2.6, 0.38, glow)
		await wait(0.26)
		_rig.aim(side, model.global_transform.affine_inverse() * (at + Vector3.UP * 1.9), 30.0)
		Sound.play(&"swing", global_position, 2.0)
		await wait(0.12)
		Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 2.6, 24.0, 12.0)
		Battle.current.effects.debris(at, Color(0.3, 0.3, 0.31), 1.6)
		Battle.current.shake_at(at, 0.45)
		Sound.play(&"slam", at)
		if k < count - 1:
			await wait(0.35)
			_rig.relax()
			continue
		quake(at, 16.0, 12.0)
		var stuck: Array[HitZone] = [_claws[side]]
		set_open(stuck, true, 1.5)
		var until := _time + 1.9
		while _time < until:
			_rig.aim(side, model.global_transform.affine_inverse() * (at + Vector3.UP * (1.9 + 0.1 * sin(_time * 30.0))), 24.0)
			await ticked
		set_open(_claws, false, 0.5)
	_rig.relax()
	hover = 6.2


## Zwei schnelle Runden. Die Greifer schleifen über den Boden, dazu fallen Lasten.
func _carousel() -> void:
	hover = 4.2
	for arm in 2:
		_rig.reach(arm, Vector3(1.9, -3.4, -1.0), 7.0)
	await charge_up(0.7)
	var turn := 1.0 if randf() < 0.5 else -1.0
	var until := _time + 3.4 + phase * 0.7
	var next := _time
	Sound.play(&"train", global_position, 0.0)
	while _time < until:
		_roll(turn * (17.0 + phase * 2.0), 20.0)
		turn_to(Vector3(-sin(_angle), 0, cos(_angle)) * turn, 9.0)
		var low := global_position
		low.y = arena.y + 0.6
		if Battle.current.player.global_position.distance_to(low) < 2.9:
			Battle.current.hurt_sphere(Hit.Team.ENEMY, low, 2.9, 20.0, 13.0)
		if randf() < 0.4:
			Battle.current.effects.sparks(low + Vector3(randf_range(-1.6, 1.6), -0.5, randf_range(-1.6, 1.6)), Vector3.UP, glow, 0.9)
		if _time > next:
			next = _time + 0.75 - phase * 0.12
			strike(_in_arena(get_player_position() + get_player().velocity * 0.3), 2.3, 0.95, 16.0)
		await ticked
	while absf(_pace) > 0.5:
		_roll(0.0, 22.0)
		await ticked
	_pace = 0.0
	_rig.relax()
	hover = 6.2


## Rüttelt an der Schiene: Druckwellen von beiden Seiten, Trümmer von oben.
func _rattle() -> void:
	hover = 7.4
	for arm in 2:
		_rig.reach(arm, Vector3(2.4, 3.0, 0.0), 6.0)
	await charge_up(0.7)
	hover = 3.8
	for arm in 2:
		_rig.reach(arm, Vector3(1.6, -3.2, -1.8), 24.0)
	await wait(0.28)
	for k in 2 + phase:
		quake(global_position, 17.0, 13.0)
		if k > 0:
			quake(arena * 2.0 - global_position, 17.0, 13.0)
		strike(_in_arena(get_player_position()), 2.2, 1.0, 16.0)
		await wait(0.85)
	_rig.relax()
	hover = 6.2
	await track(0.3)


# --- Bewegung -----------------------------------------------------------------

func _animate_parts(delta: float) -> void:
	_hatch = lerpf(_hatch, _hatch_goal, 1.0 - exp(-8.0 * delta))
	model.part("HatchL").rotation.y = _hatch * 1.9
	model.part("HatchR").rotation.y = -_hatch * 1.9
	# Laufwagen und Mast bleiben an der Schiene, auch wenn die Kanzel sinkt oder kippt.
	var up := RAIL_HEIGHT - (global_position.y - arena.y)
	var upright := model.offset.basis.inverse()
	var trolley := model.part("Trolley")
	var yaw := atan2(-cos(_angle), -sin(_angle)) - facing
	trolley.transform = Transform3D(upright * Basis(Vector3.UP, yaw), upright * Vector3(0, up, 0) - upright * model.offset.origin)
	model.part("Mast").transform = Transform3D(upright.scaled(Vector3(1, up / 7.0, 1)), Vector3.ZERO)
	_rig.update(delta, model.part("Body").transform)
	if absf(_pace) > 6.0 and _time > _next_spark:
		_next_spark = _time + 0.06
		Battle.current.effects.sparks(trolley.global_position + Vector3.DOWN * 0.3, Vector3.DOWN, Color(1.0, 0.7, 0.3), 0.8)

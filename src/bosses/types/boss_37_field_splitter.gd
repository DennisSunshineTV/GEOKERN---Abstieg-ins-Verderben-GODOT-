extends FloatBoss
## Level 37: Feldspalter. Metalltrümmer kreisen als Schutzschicht um seinen Kern. An den
## vier Feldgeneratoren der Arena lässt sich das Feld umpolen: Dann reißt es ihm die
## Trümmer weg und der Kern liegt frei.

const POLE := preload("res://src/bosses/models/field_pole.scn")
const GUARDED := 0.5
const EXPOSED := 1.9
const COPPER := Color(1.0, 0.62, 0.25)

var _core: Array[HitZone] = []
var _shield: ScrapShield
var _spin := 0.0
var _spin_rate := 0.7
var _pole_used: BossSwitch
var _has_explained := false
var _next_arc := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/field_splitter.scn")


func _setup() -> void:
	display_name = "FELDSPALTER"
	epithet = "Alles Eisen gehört ihm"
	glow = Color(0.72, 0.40, 1.0)
	speed = 5.2
	turn_rate = 3.0
	body_radius = 2.0
	aim_height = 0.0
	hover = 4.4
	_core.append(add_weak_point("Body", 1.2, Vector3.ZERO, GUARDED))
	_shield = ScrapShield.new(self)
	Battle.current.add_child(_shield)
	tree_exited.connect(func() -> void:
		if is_instance_valid(_shield):
			_shield.queue_free())
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0 + facing) * arena_radius * 0.66
		var pole := BossSwitch.new()
		pole.set_up(self, POLE, _on_ground(arena + out), arena, "Umpolen")
		pole.body_radius = 1.0
		pole.top = 3.7
		pole.used.connect(_on_flipped.bind(pole))
		Battle.current.add_child(pole)


func begin_fight() -> void:
	super()
	_arm_poles()


func _calm() -> void:
	super()
	_spin_rate = 0.7
	_shield.magnet = Vector3.INF
	set_open(_core, false, GUARDED)


func _die() -> void:
	_shield.scatter()
	super()


func _fight() -> void:
	if _pole_used:
		await _stagger()
	if phase == 1:
		for k in 2:
			await impulse("Muzzle")
	elif phase == 2:
		for k in 2:
			await impulse("Muzzle", 0.55)
		await spiral("Muzzle", 4, 2.8)
	await _fling(4 + phase * 2)
	match randi() % (3 if phase == 0 else 4):
		0:
			await _storm()
		1:
			await _bolts()
		2:
			await sweep_beam("Muzzle", 2.3, 2.0, 22.0)
		3:
			await _fence()
	_arm_poles()
	await circle(1.4, 13.0)


func _enter_phase() -> void:
	_pole_used = null
	await roar()
	_arm_poles()


# --- Generatoren --------------------------------------------------------------

## Hält zwei Generatoren bereit, immer andere als zuletzt.
func _arm_poles() -> void:
	if _shield.magnet != Vector3.INF:
		return
	var free: Array[BossSwitch] = []
	var ready := 0
	for pole in switches:
		if pole.is_enabled:
			ready += 1
		else:
			free.append(pole)
	free.shuffle()
	while ready < 2 and not free.is_empty():
		free.pop_back().arm(COPPER)
		ready += 1
	if not _has_explained:
		_has_explained = true
		announce("Feldgeneratoren bereit", "Pole sie um, das reißt ihm die Trümmer weg")


func _on_flipped(pole: BossSwitch) -> void:
	if _dying >= 0.0 or is_invulnerable:
		return
	for other in switches:
		other.disarm()
	pole.disarm(COPPER)
	_pole_used = pole
	Sound.play(&"hack_done", pole.global_position, 2.0)
	Sound.play(&"shockwave", pole.global_position, 0.0)
	Battle.current.effects.wave(pole.global_position + Vector3.UP * 0.1, 12.0, 0.5, COPPER)
	interrupt()


## Ohne Trümmer taumelt er tief über dem Boden.
func _stagger() -> void:
	var pole := _pole_used
	_pole_used = null
	stop()
	_shield.magnet = pole.get_top()
	hover = 2.5
	_spin_rate = 0.15
	set_open(_core, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 3.0)
	Battle.current.effects.flare(global_position, 3.4, COPPER, 0.4)
	var until := _time + 7.0 - phase * 0.7
	while _time < until:
		tilt = Vector3(sin(_time * 4.0) * 0.2, 0, cos(_time * 3.1) * 0.25)
		if _time > _next_arc:
			_next_arc = _time + 0.09
			var out := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
			Battle.current.effects.lightning(pole.get_top(), pole.get_top() + out * 2.4, COPPER, 0.04, 0.1)
			if randf() < 0.3:
				Battle.current.effects.lightning(global_position, global_position + out * 2.0, glow, 0.04, 0.12)
		await ticked
	tilt = Vector3.ZERO
	_shield.magnet = Vector3.INF
	hover = _calm_hover
	set_open(_core, false, GUARDED)
	pole.disarm()
	Sound.play(&"shield_on", global_position, 2.0)
	await wait(0.9)


# --- Angriffe -----------------------------------------------------------------

## Schleudert Trümmer aus seinem Schild.
func _fling(count: int) -> void:
	stop()
	_spin_rate = 2.6
	_shield.spin_speed = 2.4
	await charge_up(0.7)
	for k in count:
		var from := _shield.throw_piece()
		if from == Vector3.INF:
			break
		Battle.current.effects.flare(from, 1.4, glow, 0.25)
		await _aim_for(0.16)
		var goal := get_player_position() + Vector3.UP + get_player().velocity * Vector3(1, 0, 1) * 0.35
		var shot := _fire(from, (goal - from).normalized() * (21.0 + phase * 2.0), 15.0, 0.46)
		shot.force = 8.0
		Sound.play(&"swing", from, 2.0, 0.1)
		await _aim_for(0.2)
	_spin_rate = 0.7
	_shield.spin_speed = 1.0


## Magnetsturm: zieht die Figur heran, während Ladungen treiben, und stößt sie dann ab.
func _storm() -> void:
	stop()
	hover = 3.2
	_spin_rate = 3.4
	_shield.spin_speed = 3.0
	await minefield(7 + phase * 3, 5.0, 12.0)
	var until := _time + 2.4
	Battle.current.effects.mark(_on_ground(global_position), 6.4, 2.4, glow)
	while _time < until:
		get_player().drag(-get_player_direction() * (2.8 + phase * 0.3) * get_physics_process_delta_time())
		model.set_charge(2.0 + sin(_time * 20.0))
		if randf() < 0.25:
			var out := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(5.0, 9.0)
			Battle.current.effects.lightning(global_position, _on_ground(global_position + out), glow, 0.03, 0.12)
		await ticked
	model.set_charge(0.0)
	Battle.current.explode(Hit.Team.ENEMY, _on_ground(global_position) + Vector3.UP, 6.4, 24.0, glow)
	for k in 1 + phase:
		quake(global_position, 16.0, 13.0)
		await wait(0.5)
	hover = _calm_hover
	_spin_rate = 0.7
	_shield.spin_speed = 1.0


## Entladungen schlagen rund um die Figur ein.
func _bolts() -> void:
	for wave in 4 + phase:
		var center := get_player_position() + get_player().velocity * 0.4
		for k in 3 + phase:
			var spread := Vector3.ZERO if k == 0 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.5, 8.0)
			var spot := _in_arena(center + spread)
			strike(spot, 2.1, 0.95, 16.0)
			Battle.current.effects.lightning(global_position, spot + Vector3.UP * 0.2, glow, 0.02, 0.3)
		await _aim_for(0.55)
	await wait(0.5)


## Spannt Blitze zwischen den Generatoren. Wer dazwischen steht, wird getroffen.
func _fence() -> void:
	hover = 6.0
	Sound.play(&"charge", global_position, 2.0)
	var start := _time
	while _time < start + 4.4:
		var is_hot := _time > start + 1.1
		for k in switches.size():
			var from := switches[k].global_position + Vector3.UP * 0.9
			var to := switches[(k + 1) % switches.size()].global_position + Vector3.UP * 0.9
			var cross := switches[(k + 2) % switches.size()].global_position + Vector3.UP * 0.9
			for goal: Vector3 in ([to, cross] if phase == 2 else [to]):
				if is_hot:
					Battle.current.effects.beam(from, goal, glow, 0.10, 0.03)
					if randf() < 0.3:
						Battle.current.effects.lightning(from, goal, glow, 0.05, 0.08)
					_burn_along(goal, from, 18.0)
				else:
					Battle.current.effects.beam(from, goal, Color(glow * 0.5, 1.0), 0.02, 0.03)
		turn_to(get_player_direction())
		if is_hot and fmod(_time, 0.7) < get_physics_process_delta_time():
			fan(_at("Muzzle"), 5, 0.8, 16.0, 9.0)
		await ticked
	hover = _calm_hover


func _animate_parts(delta: float) -> void:
	_spin += _spin_rate * delta
	model.part("Crescent0").transform = Transform3D(Basis.from_euler(Vector3(sin(_spin * 0.9) * 0.5, _spin * 0.8, 0)), Vector3.ZERO)
	model.part("Crescent1").transform = Transform3D(Basis.from_euler(Vector3(sin(_spin * 0.9) * 0.5, _spin * 0.8, 0)), Vector3.ZERO)

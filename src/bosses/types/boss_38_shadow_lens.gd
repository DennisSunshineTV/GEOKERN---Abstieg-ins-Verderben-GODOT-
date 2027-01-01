extends SpiderBoss
## Level 38: Schattenlinse. Lautlos und im Dunkeln fast unsichtbar umkreist sie die Figur.
## Erst im Kreis eines eingeschalteten Lichtsenders wird sie sichtbar, und das grelle Licht
## blendet ihr großes Auge.

const HIDDEN := 0.12
const LIT := 0.75
const EXPOSED := 1.9
const LIGHT_TIME := 13.0
const CLOAK := 0.80

var _pylons: Array[LightPylon] = []
var _eye: Array[HitZone] = []
var _hull: HitZone
var _cloak := 0.0
var _is_blinded := false
## Ab dann kann das Licht sie wieder blenden.
var _next_blind := 0.0
var _next_glint := 0.0
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/shadow_lens.scn")


func _setup() -> void:
	display_name = "SCHATTENLINSE"
	epithet = "Sie hat dich längst gesehen"
	glow = Color(1.0, 0.16, 0.08)
	speed = 7.2
	turn_rate = 4.4
	body_radius = 1.9
	aim_height = 2.6
	ride_height = 2.5
	build_legs(6, 1.9, 3.0, Vector2(1.2, 1.2), Vector2(3.4, 3.2), 0.06, 32.0, 148.0)
	walker.step_time = 0.26
	_eye.append(add_weak_point("Lens", 0.85, Vector3(0, 0, -0.1), HIDDEN))
	_hull = add_zone("Body", Vector3(2.6, 2.0, 2.8), Vector3(0, 0.05, 0.2), HIDDEN)
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0 + facing) * arena_radius * 0.56
		var pylon := LightPylon.create(self, _on_ground(arena + out), arena)
		pylon.used.connect(_on_pylon_used.bind(pylon))
		Battle.current.add_child(pylon)
		_pylons.append(pylon)


func begin_fight() -> void:
	super()
	for pylon in _pylons:
		pylon.arm(LightPylon.COLOR)


func _on_step(at: Vector3) -> void:
	# Lautlos, nur im Licht klackern die Beine.
	if _cloak < 0.3:
		Sound.play(&"step", at, -4.0, 0.2)


func _calm() -> void:
	super()
	_guard()


func _die() -> void:
	_cloak = 0.0
	super()


func _on_pylon_used(pylon: LightPylon) -> void:
	pylon.ignite(LIGHT_TIME - phase * 1.5)


func _is_in_light() -> bool:
	return _pylons.any(func(item: LightPylon) -> bool: return item.covers(global_position))


func _guard() -> void:
	var is_lit := _is_in_light()
	set_open(_eye, false, LIT * 1.4 if is_lit else HIDDEN)
	_hull.multiplier = LIT if is_lit else HIDDEN


func _physics_process(delta: float) -> void:
	super(delta)
	if _dying >= 0.0 or not _is_fighting:
		return
	var is_lit := _is_in_light()
	if _open_zones.is_empty():
		_guard()
	if is_lit and not _is_blinded and not is_invulnerable and _time > _next_blind:
		_is_blinded = true
		interrupt()


func take_hit(hit: Hit) -> bool:
	if _cloak > 0.4 and not _has_explained:
		_has_explained = true
		announce("Treffer verpuffen im Dunkeln", "Schalte die Lichtsender ein und locke sie ins Licht")
	return super(hit)


func _fight() -> void:
	if _is_blinded:
		await _reel()
		await _slink()
	if phase == 1:
		await encircle(1)
	elif phase == 2:
		await spiral("Muzzle", 3, 2.4)
	for k in 1 + mini(phase, 1):
		await _stalk(1.6 + randf())
		if randi() % 3 == 0:
			await _needles()
		else:
			await _pounce()
	match randi() % 3:
		0:
			await _gaze()
		1:
			await _scythe()
		2:
			await _needles()
	if phase == 2:
		await summon([StalkerEnemy, DroneEnemy], 2)


# --- Licht ----------------------------------------------------------------------

## Geblendet: Sie bäumt sich auf, das Auge steht offen.
func _reel() -> void:
	stop()
	set_open(_eye, true, EXPOSED)
	_hull.multiplier = 0.9
	lean = 0.5
	Sound.play(&"roar", global_position, 1.0)
	Sound.play(&"shield_break", global_position, 1.0)
	Battle.current.effects.flare(_at("Lens"), 3.2, LightPylon.COLOR, 0.4)
	var until := _time + 5.4 - phase * 0.5
	while _time < until:
		twist = sin(_time * 7.0) * 0.25
		crouch = 0.3 + sin(_time * 9.0) * 0.12
		turn_to(get_player_direction(), 2.0)
		if randf() < 0.08:
			Battle.current.effects.sparks(_at("Lens"), Vector3.UP, glow, 0.8)
		await ticked
	lean = 0.0
	crouch = 0.0
	twist = 0.0
	_is_blinded = false
	_next_blind = _time + 4.0
	_guard()


## Flieht aus dem Licht. Später zerschießt sie vorher den Lichtsender.
func _slink() -> void:
	if phase > 0:
		for pylon in _pylons:
			if pylon.covers(global_position):
				await charge_up(0.4)
				Battle.current.effects.beam(_at("Muzzle"), pylon.get_top(), glow, 0.14, 0.2)
				Battle.current.effects.explosion(pylon.get_top(), 1.2, glow)
				Sound.play(&"beam", _at("Muzzle"), 0.0)
				pylon.switch_off()
				break
	var until := _time + 1.8
	while _time < until and _is_in_light():
		move(_away_from_light(), 2.2)
		turn_to(velocity)
		await ticked
	stop()


func _away_from_light() -> Vector3:
	for pylon in _pylons:
		if pylon.is_lit:
			var gap := global_position - pylon.global_position
			gap.y = 0.0
			if gap.length() < LightPylon.REACH + 2.5:
				return gap.normalized() if gap.length() > 0.1 else get_forward()
	return Vector3.ZERO


# --- Aus dem Dunkeln ------------------------------------------------------------

## Umkreist die Figur außerhalb des Lichts. Nur ab und zu glimmt das Auge.
func _stalk(seconds: float) -> void:
	var until := _time + seconds
	while _time < until:
		var gap := get_player_distance() - 13.0
		var way := get_player_direction() * clampf(gap * 0.3, -1, 1) + get_player_direction().cross(Vector3.UP) * _strafe_side
		way += _away_from_light() * 2.5
		move(way.normalized(), 1.5)
		turn_to(get_player_direction(), 6.0)
		if _time > _next_glint:
			_next_glint = _time + 0.9
			Battle.current.effects.flare(_at("Muzzle"), 0.7, glow, 0.35)
			Sound.play(&"beep", global_position, -10.0, 0.1)
		await ticked
	stop()
	_strafe_side = -_strafe_side


## Das Auge leuchtet auf, dann springt sie heraus.
func _pounce() -> void:
	var line := get_player_direction()
	crouch = 0.7
	Battle.current.effects.flare(_at("Muzzle"), 2.0, glow, 0.55)
	Sound.play(&"charge", global_position, 1.0)
	for k in 7:
		Battle.current.effects.mark(_on_ground(global_position + line * (2.5 + k * 2.6)), 1.6, 0.62, glow)
	var until := _time + 0.6
	while _time < until:
		facing = lerp_angle(facing, atan2(-line.x, -line.z), 0.2)
		model.set_charge(3.0)
		await ticked
	crouch = -0.2
	await rush(23.0 + phase * 1.5, 24.0, 0.02, 20.0)
	crouch = 0.0
	swipe(5.0, 2.4, 18.0)
	await wait(0.4)


## Gezielte Schüsse aus wechselnden Winkeln.
func _needles() -> void:
	for k in 2 + phase:
		await _stalk(0.5)
		Battle.current.effects.flare(_at("Muzzle"), 1.3, glow, 0.3)
		await _aim_for(0.28)
		await volley(["Muzzle"], 5 + phase, 0.07, 26.0, 8.0, 0.03)


## Der Blick: ein Strahl, der die Arena abtastet.
func _gaze() -> void:
	stop()
	lean = -0.1
	await sweep_beam("Muzzle", 2.6, 2.1 - phase * 0.2, 22.0)
	lean = 0.0


## Schlägt mit den Vorderbeinen Spuren in den Boden.
func _scythe() -> void:
	await approach(6.0, 1.6, 1.4)
	for k in 2 + phase:
		lean = 0.4
		twist = 0.5 * _strafe_side
		await charge_up(0.38)
		lean = -0.3
		twist = -0.5 * _strafe_side
		_strafe_side = -_strafe_side
		swipe(5.6, 2.4, 20.0)
		eruption(global_position, 8, 1.6, 16.0)
		await wait(0.42)
	lean = 0.0
	twist = 0.0


func _animate_body(delta: float, _body: Node3D) -> void:
	var toward := get_player_position() + Vector3.UP - _at("Lens")
	var pitch := clampf(atan2(toward.y, maxf(Vector2(toward.x, toward.z).length(), 1.0)), -0.6, 0.3)
	model.part("Lens").rotation = Vector3(pitch, sin(_time * 1.1) * 0.12, _time * 0.4)
	var goal := CLOAK if _is_fighting and _dying < 0.0 and not _is_in_light() else 0.0
	_cloak = move_toward(_cloak, goal, delta * (1.2 if goal > _cloak else 4.0))
	model.set_dissolve(_cloak)

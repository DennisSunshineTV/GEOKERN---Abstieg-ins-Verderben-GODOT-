extends FloatBoss
## Level 47: Spannungshüter. Er saugt Energie aus vier Spulen und gibt sie in einem
## gewaltigen Schlag wieder ab. Bis dahin schützt ihn ein Feld, nach jeder Entladung
## bricht es für kurze Zeit zusammen.

const SHIELDED := 0.12
const EXPOSED := 1.6
const PALE := Color(0.62, 0.86, 1.0)
const COILS := 4

var _body: Array[HitZone] = []
var _bubble: ShieldBubble
var _coils: Array[Vector3] = []
var _power := 0.0
var _halo_spin := 0.0
var _spread := 0.0
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/volt_keeper.scn")


func _setup() -> void:
	display_name = "SPANNUNGSHÜTER"
	epithet = "Er gibt nur, was er genommen hat"
	glow = Color(0.62, 0.42, 1.0)
	speed = 6.0
	turn_rate = 3.4
	body_radius = 2.0
	aim_height = 0.4
	hover = 4.4
	_body.append(add_weak_point("Muzzle", 0.8, Vector3(0, 0, 0.5), SHIELDED))
	_body.append(add_zone("Body", Vector3(3.0, 4.6, 2.2), Vector3(0, 0.2, 0), SHIELDED))
	_bubble = ShieldBubble.new(Vector3(4.2, 4.2, 4.2), glow)
	_bubble.position.y = 0.4
	add_child(_bubble)
	for k in COILS:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / COILS + facing)
		_coils.append(_on_ground(arena + out * arena_radius * 0.86) + Vector3.UP * 7.0)


func begin_fight() -> void:
	super()
	_bubble.set_up(true)


func take_hit(hit: Hit) -> bool:
	if _bubble.is_up and hit.team == Hit.Team.PLAYER:
		_bubble.flash()
	return super(hit)


func _calm() -> void:
	super()
	_power = 0.0
	_close()


func _die() -> void:
	_bubble.set_up(false)
	super()


func _open() -> void:
	_bubble.set_up(false)
	for zone in _body:
		zone.multiplier = EXPOSED
	_open_zones.assign([_body[0]])


func _close() -> void:
	_bubble.set_up(true)
	for zone in _body:
		zone.multiplier = SHIELDED
	_open_zones.clear()


func _enter_phase() -> void:
	await roar()
	await summon([DroneEnemy, StalkerEnemy, DroneEnemy], 1 + phase)


func _fight() -> void:
	if phase == 1:
		await minefield(8, 6.0)
	elif phase == 2:
		await spiral("Muzzle", 4, 2.6)
	await _harass()
	await _absorb()
	match (randi() % 3) if phase > 0 else (randi() % 2):
		0:
			await _nova()
		1:
			await _impulses()
		2:
			await _storm()
	await _sag()


## Bedrängt die Figur mit Salven und Sturzflug, solange das Feld steht.
func _harass() -> void:
	await circle(1.6, 12.0)
	await volley(["Tip0", "Tip1"], 8 + phase * 3, 0.11, 23.0, 8.0, 0.04)
	if phase > 0:
		await _rake()


## Zieht mit Blitzen aus den Spulen Energie. Der Ring hinter ihm stellt sich auf.
func _absorb() -> void:
	var middle := arena + (global_position - arena) * Vector3(1, 0, 1) * 0.35
	var until := _time + 1.6
	while _time < until and ((middle - global_position) * Vector3(1, 0, 1)).length() > 1.5:
		move(((middle - global_position) * Vector3(1, 0, 1)).normalized(), 1.8)
		turn_to(get_player_direction())
		await ticked
	stop()
	hover = 6.4
	if not _has_explained:
		_has_explained = true
		announce("Er lädt sich auf", "Weich der Entladung aus, danach fällt sein Schutzfeld")
	Sound.play(&"charge", global_position, 4.0)
	var time := 2.8 - phase * 0.35
	until = _time + time
	var next := 0.0
	var lit := 0
	while _time < until:
		_power = 1.0 - (until - _time) / time
		model.set_charge(_power * 3.0)
		turn_to(get_player_direction(), 1.6)
		if _time > next:
			next = _time + 0.07
			var coil := randi() % mini(1 + int(_power * COILS), COILS)
			Battle.current.effects.lightning(_coils[coil], global_position + Vector3(0, 0.7, 0), glow if randf() < 0.6 else PALE, 0.09, 0.12)
		if int(_power * COILS) > lit:
			lit += 1
			Sound.play(&"beep", global_position, 2.0 + lit)
			Battle.current.effects.wave(_coils[lit - 1] + Vector3.DOWN * 6.8, 5.0, 0.5, glow)
			strike(_in_arena(get_player_position()), 2.2, 0.9, 14.0)
		await ticked
	_power = 1.0


func _discharge_flash() -> void:
	Sound.play(&"shockwave", global_position, 5.0)
	Battle.current.camera.add_shake(0.6)
	Battle.current.effects.flare(global_position, 6.0, PALE, 0.35)


## Ringe über den Boden, dazwischen Geschosskränze mit Lücken.
func _nova() -> void:
	hover = 3.4
	Battle.current.effects.mark(_on_ground(global_position), 6.0, 0.8, glow)
	await track(0.8)
	_discharge_flash()
	Battle.current.hurt_sphere(Hit.Team.ENEMY, _on_ground(global_position) + Vector3.UP, 6.0, 24.0, 12.0)
	for k in 3 + phase:
		quake(global_position, 16.0, 15.0)
		burst(global_position, 18 + phase * 2, 13.0, 10.0, k * 0.17)
		await track(0.62)


## Gebündelte Impulse, einer nach dem anderen.
func _impulses() -> void:
	hover = 5.0
	for k in 3 + phase:
		await impulse("Muzzle", 0.62 - phase * 0.06)


## Blitze springen zwischen den Spulen und jagen die Figur.
func _storm() -> void:
	hover = 6.0
	_discharge_flash()
	for wave in 6:
		var center := get_player_position() + get_player().velocity * Vector3(1, 0, 1) * 0.45
		for k in 3:
			var spot := _in_arena(center + (Vector3.ZERO if k == 0 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.5, 8.0)))
			strike(spot, 2.1, 0.9, 15.0)
			Battle.current.effects.lightning(_coils[randi() % COILS], spot + Vector3.UP * 0.2, glow, 0.03, 0.3)
		await _aim_for(0.42)
	await wait(0.6)


## Leer: Das Feld ist weg, er hängt schwach in der Luft.
func _sag() -> void:
	_power = 0.0
	stop()
	hover = 2.7
	_open()
	model.set_charge(0.0)
	var until := _time + 5.4 - phase * 0.5
	while _time < until:
		tilt = Vector3(0.18 + sin(_time * 2.6) * 0.08, 0, sin(_time * 1.9) * 0.18)
		if randf() < 0.1:
			Battle.current.effects.lightning(global_position, global_position + Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)), glow, 0.03, 0.1)
		if randf() < 0.012 and phase > 0:
			fan(_at("Muzzle"), 3, 0.5, 15.0, 8.0)
		await ticked
	tilt = Vector3.ZERO
	hover = _calm_hover
	_close()
	await track(0.5)


## Sturzflug mit ausgebreiteten Schwingen.
func _rake() -> void:
	hover = 2.2
	await charge_up(0.7)
	var line := get_player_direction()
	Sound.play(&"leap", global_position, 3.0)
	var has_hit := false
	var until := _time + 0.85
	while _time < until:
		move(line, 4.4)
		acceleration = 90.0
		turn_to(line, 10.0)
		if not has_hit and get_player_distance() < 2.9 and absf(get_player_position().y + 1.0 - global_position.y) < 2.4:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 20.0, get_player_position() + Vector3.UP, line, 13.0))
		await ticked
	acceleration = _calm_acceleration
	hover = _calm_hover
	stop()
	await wait(0.3)


func _animate_parts(delta: float) -> void:
	_spread = lerpf(_spread, _power, 1.0 - exp(-4.0 * delta))
	_halo_spin += delta * (0.4 + _spread * 5.0)
	model.part("Halo").transform = Transform3D(Basis(Vector3.BACK, _halo_spin).scaled(Vector3.ONE * (0.9 + _spread * 0.25)), model.part("Halo").position)
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		model.part("Wing%d" % k).rotation = Vector3(0, side * (0.35 - _spread * 0.3), side * (sin(_time * 1.8) * 0.12 + _spread * 0.45 - 0.1))

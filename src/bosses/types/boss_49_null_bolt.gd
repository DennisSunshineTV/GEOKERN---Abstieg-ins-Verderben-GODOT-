extends FloatBoss
## Level 49: Nullriegel. Ein aufrechtes Panzerrad vor dem Reaktortor. In jeder Phase dreht
## sich ein Ring aus Panzerplatten, die einzeln zerschossen werden müssen. Erst ohne den
## Ring liegt der Kern in der Mitte frei.

const RINGS := 3
## Halbmesser und Plattenzahl der Ringe wie im Modell.
const SIZES: Array[float] = [5.3, 3.9, 2.5]
const COUNTS: Array[int] = [6, 5, 4]
const GUARDED := 0.15
const EXPOSED := 1.5
## Anteil der Lebenspunkte, den ein ganzer Plattenring aushält.
const RING_SHARE := 0.13
const HEIGHT := 6.4

## Eine Panzerplatte mit eigenen Lebenspunkten.
class Plate extends Node3D:
	var boss: Boss
	var part: Node3D
	var zone: HitZone
	var life := 1.0
	var is_broken := false

	func take_hit(hit: Hit) -> bool:
		if hit.team != Hit.Team.PLAYER or is_broken or not boss.is_plate_open(self):
			Sound.play(&"shield_hit", hit.position, -8.0, 0.15)
			return false
		life -= hit.damage
		# Der Schaden zählt halb für den Boss, damit die Anzeige mitläuft.
		hit.damage *= 0.5
		boss.take_hit(hit)
		if life <= 0.0:
			boss.break_plate(self)
		return true

var _plates: Array[Array] = []
var _core: Array[HitZone] = []
var _spin: Array[float] = [0.0, 0.0, 0.0]
var _rates: Array[float] = [0.4, 0.0, 0.0]
var _home := Vector3.ZERO
var _roll := 0.0
var _roll_rate := 0.0
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/null_bolt.scn")


func _setup() -> void:
	display_name = "NULLRIEGEL"
	epithet = "Zu ist zu"
	glow = Color(1.0, 0.60, 0.16)
	speed = 5.0
	turn_rate = 2.2
	body_radius = 2.4
	aim_height = 0.0
	hover = HEIGHT
	_core.append(add_weak_point("Core", 0.95, Vector3(0, 0, 0.3), GUARDED))
	add_zone("Body", Vector3(2.6, 3.0, 1.4), Vector3(0, 0, 0.2), GUARDED)
	for r in RINGS:
		var row: Array[Plate] = []
		for k in COUNTS[r]:
			var plate := Plate.new()
			plate.boss = self
			plate.part = model.part("Plate%d_%d" % [r, k])
			plate.zone = HitZone.box(plate, Vector3(SIZES[r] * 0.82 * TAU / COUNTS[r] * 0.95, 1.5, 0.8))
			plate.part.add_child(plate)
			plate.add_child(plate.zone)
			row.append(plate)
		_plates.append(row)
	_home = arena + ((global_position - arena) * Vector3(1, 0, 1)).normalized() * (arena_radius - 9.0)


func begin_fight() -> void:
	super()
	for r in RINGS:
		for plate: Plate in _plates[r]:
			plate.life = health.max_health * RING_SHARE / COUNTS[r]
			# Beim Einstieg in eine spätere Phase fehlen die äußeren Ringe schon.
			if r < phase:
				plate.is_broken = true
				plate.zone.set_active(false)
				plate.part.visible = false
	_aim_at_plate()


func is_plate_open(plate: Plate) -> bool:
	return not is_invulnerable and _dying < 0.0 and plate in _plates[mini(phase, RINGS - 1)]


func break_plate(plate: Plate) -> void:
	plate.is_broken = true
	plate.zone.set_active(false)
	plate.part.visible = false
	var at := plate.part.global_position
	Battle.current.effects.explosion(at, 1.8, glow)
	Battle.current.effects.debris(at, Color(0.36, 0.30, 0.26), 2.4)
	Battle.current.shake_at(at, 0.45)
	Sound.play(&"crate_break", at, 4.0)
	Sound.play(&"blast", at, -2.0)
	_aim_at_plate()
	if _is_ring_broken():
		_core[0].multiplier = EXPOSED
		_core[0].is_weak_point = true
		_open_zones.assign(_core)
		Sound.play(&"shield_break", global_position, 5.0)
		announce("Panzerring zerstört", "Der Kern in der Mitte liegt frei")


## Der Bosswert kann erst unter die Grenze der Phase fallen, wenn der Ring zerstört ist.
func take_hit(hit: Hit) -> bool:
	if not _is_ring_broken():
		var floor_value := health.max_health * (PHASE_LIMITS[phase] if phase < PHASE_LIMITS.size() else 0.0)
		hit.damage = minf(hit.damage, maxf(health.health - floor_value - health.max_health * 0.03, 0.0))
	return super(hit)


func _is_ring_broken() -> bool:
	return _plates[mini(phase, RINGS - 1)].all(func(plate: Plate) -> bool: return plate.is_broken)


## Zielhilfe und Kamera folgen einer Platte des aktiven Rings.
func _aim_at_plate() -> void:
	if _is_ring_broken():
		return
	_open_zones.clear()
	for plate: Plate in _plates[mini(phase, RINGS - 1)]:
		if not plate.is_broken:
			_open_zones.append(plate.zone)


func _calm() -> void:
	super()
	_roll_rate = 0.0


func _enter_phase() -> void:
	_core[0].multiplier = GUARDED
	_aim_at_plate()
	Sound.play(&"barrier_on", global_position, 4.0)
	await _return_home()
	await roar()
	await summon([DroneEnemy, TrooperEnemy, DroneEnemy], 2 + phase)


func _fight() -> void:
	if not _has_explained:
		_has_explained = true
		announce("Drehende Panzerplatten", "Zerschieß den leuchtenden Ring, Platte für Platte")
	await _return_home()
	if phase > 0:
		await minefield(7, 6.0)
	await _plate_guns()
	match randi() % 3:
		0:
			await sweep_beam("Muzzle", 2.0, 2.0, 21.0)
		1:
			await _pulses()
		2:
			await bombard(3 + phase, 3, 2.3, 1.1, 0.5, 17.0)
	await track(0.8)
	await _roll_over()
	if phase == 2:
		await _roll_over()
	await track(1.0)


func _return_home() -> void:
	var until := _time + 2.6
	while _time < until and ((_home - global_position) * Vector3(1, 0, 1)).length() > 1.0:
		move(((_home - global_position) * Vector3(1, 0, 1)).normalized(), 2.0)
		turn_to(get_player_direction(), 4.0)
		await ticked
	stop()


## Aus den Lücken zwischen den Platten feuern Geschütze im Drehsinn.
func _plate_guns() -> void:
	stop()
	_rates[mini(phase, 2)] = 1.4
	var ring := mini(phase, 2)
	var until := _time + 3.4
	var arm := 0
	while _time < until:
		arm += 1
		var a := -_spin[ring] + TAU * (arm % COUNTS[ring] + 0.5) / COUNTS[ring]
		var from := model.part("Body").to_global(Vector3(cos(a), sin(a), -0.1) * SIZES[ring])
		if from.y > arena.y + 1.0:
			shoot(from, 19.0, 9.0, 0.08, 0.35, 0.2)
		await _aim_for(0.13 - phase * 0.015)
	_rates[mini(phase, 2)] = 0.4 + phase * 0.12


## Schwere Stöße: Das Rad schlägt auf und schickt Wellen über den Boden.
func _pulses() -> void:
	for k in 2 + phase:
		hover = HEIGHT + 1.4
		await charge_up(0.55)
		hover = HEIGHT - 0.2
		await wait(0.16)
		quake(_on_ground(global_position + get_forward() * 1.5), 17.0, 14.0 + k)
		await track(0.4)
	hover = HEIGHT


## Stellt sich quer und rollt wie eine Säge über die Figur hinweg.
func _roll_over() -> void:
	var line := ((get_player_position() - global_position) * Vector3(1, 0, 1)).normalized()
	Sound.play(&"charge", global_position, 4.0)
	var until := _time + 1.15 - phase * 0.12
	while _time < until:
		line = line.slerp(get_player_direction(), 0.06).normalized()
		turn_to(line.cross(Vector3.UP), 7.0)
		_roll_rate = lerpf(_roll_rate, 9.0, 0.05)
		model.set_charge(2.5 * (1.0 - (until - _time) / 1.15))
		if randf() < 0.4:
			Battle.current.effects.sparks(_on_ground(global_position), -line, glow, 1.6)
		await ticked
	for k in 9:
		var spot := global_position + line * (3.0 + k * 5.0)
		if ((spot - arena) * Vector3(1, 0, 1)).length() < arena_radius:
			Battle.current.effects.mark(_on_ground(spot), 2.2, 0.35 + k * 0.05, glow)
	await wait(0.3)
	Sound.play(&"roar", global_position, 1.0)
	var has_hit := false
	var from := global_position
	while global_position.distance_to(from) < 60.0:
		var ahead := global_position + line * 3.4 - arena
		if Vector2(ahead.x, ahead.z).length() > arena_radius and ahead.dot(line) > 0.0:
			break
		velocity.x = line.x * (20.0 + phase * 2.0)
		velocity.z = line.z * (20.0 + phase * 2.0)
		_wish = Vector3(velocity.x, _wish.y, velocity.z)
		var gap := get_player_position() - global_position
		var side := absf(gap.dot(line.cross(Vector3.UP)))
		if not has_hit and side < 1.5 and absf(gap.dot(line)) < 4.6:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, 26.0, get_player_position() + Vector3.UP, line, 15.0))
		if randf() < 0.5:
			Battle.current.effects.sparks(_on_ground(global_position), -line, glow, 1.8)
		await ticked
	stop()
	velocity = Vector3.ZERO
	model.set_charge(0.0)
	quake(_on_ground(global_position), 14.0, 13.0)
	Sound.play(&"slam", global_position, 3.0)
	_roll_rate = 0.0
	await track(0.7, 4.0)


func _animate_parts(delta: float) -> void:
	_roll += _roll_rate * delta
	if _roll_rate <= 0.0:
		_roll = lerp_angle(_roll, 0.0, 1.0 - exp(-4.0 * delta))
	model.part("Body").rotation.z = _roll
	for r in RINGS:
		var goal := (0.4 + phase * 0.12) if r == phase else 0.08
		if r != phase:
			_rates[r] = move_toward(_rates[r], goal, delta)
		_spin[r] += _rates[r] * delta * (1.0 if r % 2 == 0 else -1.0)
		model.part("Ring%d" % r).rotation.z = _spin[r]

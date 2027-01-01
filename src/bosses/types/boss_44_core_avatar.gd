extends SpiderBoss
## Level 44: Kernavatar, die vorgelagerte Hand von ASTRAVORN. Er lädt sich am Kernstrahl
## auf. Dabei liegt der Kern auf seinem Rücken offen: Genug Treffer überlasten ihn, sonst
## entlädt er sich über die ganze Arena.

const GUARDED := 0.45
const EXPOSED := 1.9
## Schaden bis zur Überlastung, als Anteil seiner Lebenspunkte.
const LIMIT := 0.07
const CHARGE_TIME := 6.5

var _core: Array[HitZone] = []
## Richtung von der Mitte der Arena zum Kernstrahl.
var _back := Vector3.FORWARD
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/core_avatar.scn")


func _setup() -> void:
	display_name = "KERNAVATAR"
	epithet = "Eine Hand von vielen"
	glow = Color(1.0, 0.68, 0.14)
	speed = 4.8
	acceleration = 16.0
	turn_rate = 2.6
	body_radius = 2.8
	aim_height = 4.0
	ride_height = 4.0
	build_legs(8, 3.0, 3.8, Vector2(1.9, 2.4), Vector2(6.0, 5.6), 0.35, 28, 152)
	walker.step_time = 0.34
	walker.step_length = 2.6
	add_weak_point("Head", 0.85, Vector3(0, 0.05, -0.75), 1.4)
	add_zone("Head", Vector3(3.2, 2.6, 1.3), Vector3(0, -0.1, 0.2), 0.65)
	add_zone("Body", Vector3(4.6, 2.6, 5.4), Vector3(0, 0.2, 0.7), GUARDED)
	_core.append(add_weak_point("Core", 1.0, Vector3.ZERO, GUARDED))
	_back = ((global_position - arena) * Vector3(1, 0, 1)).normalized()


func _calm() -> void:
	super()
	set_open(_core, false, GUARDED)


func _enter_phase() -> void:
	await roar()
	await summon([DroneEnemy, TrooperEnemy, DroneEnemy], 2 + phase)


func _fight() -> void:
	if phase == 2:
		await leap_to_player(8.0, 0.95, 4.0, 25.0)
	await _hunt()
	if phase > 0:
		await stomp(phase + 1, 18.0)
		await missiles(["Muzzle"], 4 + phase * 2)
	await _recharge()


## Verfolgung mit Beinstößen, Sprung und Strahl.
func _hunt() -> void:
	await approach(8.0, 2.4, 1.0 + phase * 0.12)
	for k in 2 + phase:
		await leg_strike()
	await leap_to_player(7.0, 1.0, 5.0, 26.0)
	await track(0.5)
	if randf() < 0.5:
		await sweep_beam("Muzzle", 2.2, 1.9, 22.0)
	else:
		for k in 3:
			fan(_at("Muzzle"), 9 + phase * 2, 1.6, 16.0, 10.0)
			await track(0.45)
	await track(0.6)


## Läuft unter den Kernstrahl und lädt sich dort auf.
func _recharge() -> void:
	var spot := _on_ground(arena + _back * (arena_radius - 17.0))
	var until := _time + 3.5
	while _time < until and (spot - global_position).length() > 1.5:
		var way := (spot - global_position) * Vector3(1, 0, 1)
		turn_to(way)
		move(way.normalized(), 1.7)
		await ticked
	stop()
	if not _has_explained:
		_has_explained = true
		announce("Er lädt sich am Kernstrahl auf", "Triff den offenen Kern auf seinem Rücken")
	set_open(_core, true, EXPOSED)
	crouch = 1.5
	lean = -0.2
	Sound.play(&"charge", global_position, 4.0)
	var beam := arena + _back * (arena_radius - 10.0) + Vector3.UP * 15.0
	var limit := health.health - _get_timed_damage(LIMIT)
	until = _time + CHARGE_TIME
	while _time < until and health.health > limit:
		# Er dreht der Figur den Rücken zu, der Strahl trifft von oben.
		turn_to(-get_player_direction(), 1.2)
		var power := 1.0 - (until - _time) / CHARGE_TIME
		model.set_charge(power * 3.0)
		Battle.current.effects.beam(beam, _at("Core"), glow, 0.12 + power * 0.25, 0.035)
		if randf() < 0.3:
			Battle.current.effects.lightning(beam, _at("Core"), glow, 0.05, 0.12)
		if randf() < 0.02 + phase * 0.008:
			strike(_in_arena(get_player_position()), 2.1, 1.0, 14.0)
		await ticked
	model.set_charge(0.0)
	if health.health <= limit:
		await _overload()
	else:
		set_open(_core, false, GUARDED)
		crouch = 0.0
		lean = 0.0
		await _core_storm(3 + phase)


## Überlastet: Er sackt zusammen und liegt offen.
func _overload() -> void:
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.effects.explosion(_at("Core"), 3.0, glow)
	Battle.current.shake_at(global_position, 0.6)
	crouch = 2.2
	lean = -0.14
	var until := _time + 4.0
	while _time < until:
		if randf() < 0.12:
			Battle.current.effects.smoke(_at("Core"), 1.8)
			Battle.current.effects.sparks(_at("Core"), Vector3.UP, glow, 1.2)
		await ticked
	set_open(_core, false, GUARDED)
	crouch = 0.0
	lean = 0.0


func _core_storm(rings: int) -> void:
	for k in rings:
		burst(_at("Muzzle"), 22, 12.0, 10.0, k * 0.14)
		quake(global_position, 15.0, 15.0)
		await track(0.85)


func _animate_body(_delta: float, _body: Node3D) -> void:
	model.part("Head").rotation = Vector3(sin(_time * 1.2) * 0.05 - lean * 0.5, sin(_time * 0.8) * 0.12, sin(_time * 0.6) * 0.06)

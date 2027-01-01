extends SpiderBoss
## Level 8: Sperrkrone. Geschlossen prallt alles ab. Zum Feuern ihrer schweren Waffen muss
## sie die Panzersegmente öffnen, dann liegt der Kern frei.

const PETALS := 6

var _core: Array[HitZone] = []
var _is_open := false
var _spread := 0.0
var _turn := 0.0
var _turn_speed := 0.8


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/lock_crown.scn")


func _setup() -> void:
	display_name = "SPERRKRONE"
	epithet = "Zutritt endgültig verweigert"
	glow = Color(1.0, 0.16, 0.08)
	speed = 3.6
	turn_rate = 2.4
	body_radius = 2.0
	aim_height = 2.6
	ride_height = 2.6
	build_legs(4, 1.5, 1.8, Vector2(1.5, 1.5), Vector2(2.7, 2.7), 0.3)
	_core.append(add_weak_point("Body", 1.25, Vector3.ZERO, 1.6))
	add_zone("Body", Vector3(3.6, 1.2, 3.6), Vector3(0, -1.5, 0), 0.5)


func take_hit(hit: Hit) -> bool:
	if not _is_open and _is_fighting and _dying < 0.0 and hit.team == Hit.Team.PLAYER:
		Sound.play(&"shield_hit", hit.position, -6.0, 0.15)
		Battle.current.effects.sparks(hit.position, -hit.direction, Color(1.0, 0.8, 0.6), 0.4)
		return false
	return super(hit)


func _calm() -> void:
	super()
	_close()


func _fight() -> void:
	await approach(12.0, 1.0)
	if phase == 1:
		await encircle(1)
	elif phase == 2:
		await leap_to_player(7.0, 0.95, 3.8, 24.0)
	match randi() % 3:
		0:
			await _lighthouse(3 + mini(phase, 1), 3.4)
		1:
			_turn_speed = 9.0
			for k in 1 + phase:
				await rush(17.0, 24.0, 0.7, 30.0)
			_turn_speed = 0.8
		2:
			await missiles(["Petal0", "Petal2", "Petal4"], 5 + phase * 2, 13.0)
			await stomp(1 + phase, 15.0)
	await _fire_open()
	await track(0.4)


## Laserspeichen drehen sich über dem Boden. Drüberspringen oder mitlaufen.
func _lighthouse(spokes: int, seconds: float) -> void:
	stop()
	crouch = 1.2
	var angle := randf() * TAU
	var way := 1.0 if randf() < 0.5 else -1.0
	var from := Vector3(global_position.x, arena.y + 0.6, global_position.z)
	Sound.play(&"charge", from, 2.0)
	var start := _time
	while _time < start + 1.0:
		_draw_spokes(from, angle, spokes, 0.02)
		await ticked
	Sound.play(&"beam", from, 3.0)
	start = _time
	while _time < start + seconds:
		angle += way * (0.75 + phase * 0.12) * get_physics_process_delta_time()
		_draw_spokes(from, angle, spokes, 0.16)
		for k in spokes:
			_burn_along(from + Vector3.FORWARD.rotated(Vector3.UP, angle + TAU * k / spokes) * arena_radius, from, 17.0)
		await ticked
	crouch = 0.0


func _draw_spokes(from: Vector3, angle: float, spokes: int, width: float) -> void:
	for k in spokes:
		Battle.current.effects.beam(from, from + Vector3.FORWARD.rotated(Vector3.UP, angle + TAU * k / spokes) * arena_radius, glow, width, 0.035)


## Die Krone geht auf. Sie feuert aus allen Rohren und ist selbst am verwundbarsten.
func _fire_open() -> void:
	stop()
	await charge_up(0.6)
	_is_open = true
	set_open(_core, true, 1.6)
	_turn_speed = 0.3
	Sound.play(&"shield_break", global_position)
	Battle.current.effects.flare(get_aim_position(), 3.0, glow, 0.35)
	var until := _time + 5.4
	var pattern := randi() % 3
	while _time < until:
		match pattern:
			0:
				await spiral("Body", 3 + phase, 1.4, 0.15, 9.5, 8.0)
			1:
				burst(_at("Body"), 14 + phase * 3, 10.0, 9.0, randf())
				await track(0.75)
			2:
				fan(_at("Body"), 7, 1.1, 15.0, 9.0)
				await track(0.42)
				strike(get_player_position(), 2.2, 0.9, 16.0)
				await track(0.42)
	_close()
	Sound.play(&"barrier_on", global_position)
	quake(global_position, 13.0, 12.0)
	await wait(0.4)


func _close() -> void:
	_is_open = false
	_turn_speed = 0.8
	set_open(_core, false, 1.0)


func _animate_body(delta: float, _body: Node3D) -> void:
	_spread = lerpf(_spread, 1.0 if _is_open else 0.0, 1.0 - exp(-9.0 * delta))
	_turn += _turn_speed * delta
	model.part("Crown").rotation.y = _turn
	for k in PETALS:
		var angle := TAU * k / PETALS
		model.part("Petal%d" % k).transform = Transform3D(Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, _spread * 0.95 + sin(_time * 3.0 + k) * 0.03),
				Vector3(sin(angle), 0, cos(angle)) * (1.35 + _spread * 0.3) + Vector3(0, -0.95 - _spread * 0.2, 0))

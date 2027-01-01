extends SpiderBoss
## Level 25: Rußschleicher. In der Aschewolke unsichtbar und unverwundbar, stößt er
## überraschend daraus hervor. Ein freigeschossener Lüfter bläst die Asche fort: Er liegt
## hustend da, und die Filter auf seinem Rücken stehen offen.

const ARMORED := 0.6
const EXPOSED := 2.2
const ASH := Color(0.085, 0.08, 0.08, 0.85)

var _filter: Array[HitZone] = []
var _fans: Array[VentFan] = []
var _is_hidden := false
var _is_blown := false
var _flap := 0.0
var _flap_goal := 0.0
var _next_puff := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/soot_creeper.scn")


func _setup() -> void:
	display_name = "RUSSSCHLEICHER"
	epithet = "Man sieht ihn erst, wenn er zubeißt"
	glow = Color(1.0, 0.42, 0.1)
	speed = 7.0
	turn_rate = 4.6
	body_radius = 1.9
	aim_height = 1.7
	ride_height = 1.3
	build_legs(6, 1.25, 1.6, Vector2(1.1, 1.5), Vector2(2.5, 2.7), 0.2, 35.0, 145.0)
	_filter.append(add_weak_point("Filter", 0.8, Vector3(0, 0.15, 0), 1.0))
	add_zone("Body", Vector3(2.6, 1.2, 4.0), Vector3(0, 0.1, 0), ARMORED)
	add_zone("Head", Vector3(1.6, 1.0, 1.4), Vector3(0, 0, -0.4), 0.9)
	for k in 3:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 3.0) * (arena_radius - 3.4)
		var fan := VentFan.create_fan(self, _on_ground(arena + out), arena, 95.0, glow)
		fan.broken.connect(_on_fan_started)
		Battle.current.add_child(fan)
		_fans.append(fan)


func begin_fight() -> void:
	super()
	for fan in _fans:
		fan.restore()


func _calm() -> void:
	super()
	_show()
	_close()


func _die() -> void:
	_show()
	super()


func _fight() -> void:
	for k in 1 + mini(phase, 1):
		await _hide_and_strike()
		if _is_blown:
			await _cough()
			return
	if phase == 1:
		for turn: float in [-0.45, 0.0, 0.45]:
			eruption(_on_ground(global_position), 9, 1.9, 16.0, 0.0, turn)
		await track(1.5)
	elif phase == 2:
		await encircle(3)
	match randi() % 3:
		0:
			await _spit_ash()
		1:
			await _claw_rush()
		2:
			await approach(6.0, 1.2, 1.2)
			await stomp(1 + mini(phase, 1), 16.0)
	if phase == 2:
		await summon([CrawlerEnemy, CrawlerEnemy], 3)
	if _is_blown:
		await _cough()
	await track(0.35)


# --- In der Asche -------------------------------------------------------------

func _hide() -> void:
	_is_hidden = true
	is_invulnerable = true
	model.visible = false
	for k in 5:
		Battle.current.effects.smoke(global_position + Vector3(randf_range(-2, 2), randf_range(0.4, 2.0), randf_range(-2, 2)), 3.4, ASH)
	Sound.play(&"dodge", global_position, 3.0)


func _show() -> void:
	_is_hidden = false
	is_invulnerable = false
	model.visible = true


## Kreist unsichtbar um die Figur. Nur die Aschefahne verrät ihn, dann springt er heraus.
func _hide_and_strike() -> void:
	if _is_any_blowing():
		_is_blown = true
		return
	stop()
	crouch = 0.5
	await charge_up(0.35)
	crouch = 0.0
	_hide()
	for strike_number in 2 + phase:
		var until := _time + randf_range(1.1, 1.9) - phase * 0.15
		while _time < until:
			if _is_blown:
				_show()
				return
			turn_to(velocity.normalized() if velocity.length() > 1.0 else get_player_direction(), 9.0)
			var gap := get_player_distance() - 11.0
			move((get_player_direction() * clampf(gap * 0.3, -1, 1) + get_player_direction().cross(Vector3.UP) * _strafe_side).normalized(), 1.75)
			await ticked
		stop()
		_strafe_side = -_strafe_side
		await _pounce()
		if _is_blown:
			_show()
			return
		if strike_number < 1 + phase:
			await wait(0.45)
			_hide()
	_show()


## Glühende Augen, eine Spur am Boden, dann der Sturmlauf.
func _pounce() -> void:
	var line := get_player_direction()
	turn_to(line, 40.0)
	Battle.current.effects.flare(global_position + Vector3.UP * 1.3 + line * 2.6, 1.6, glow, 0.45)
	Sound.play(&"roar", global_position, -4.0)
	for k in 7:
		Battle.current.effects.mark(_on_ground(global_position + line * (2.5 + k * 2.6)), 1.5, 0.55, glow)
	var until := _time + 0.5
	while _time < until:
		facing = atan2(-line.x, -line.z)
		if _is_blown:
			return
		await ticked
	_show()
	Battle.current.effects.smoke(global_position + Vector3.UP, 3.6, ASH)
	await rush(22.0 + phase, 22.0, 0.05, 20.0)


# --- Lüfter -------------------------------------------------------------------

func _is_any_blowing() -> bool:
	return _fans.any(func(item: VentFan) -> bool: return item.is_blowing)


func _on_fan_started(_fan: BossDevice) -> void:
	if _dying < 0.0:
		_is_blown = true


## Ohne Asche liegt er frei. Der Sog verstopft seine Filter.
func _cough() -> void:
	_is_blown = false
	_show()
	stop()
	Battle.current.effects.flare(get_aim_position(), 2.6, glow, 0.3)
	Sound.play(&"shield_break", global_position, 2.0)
	_flap_goal = 1.0
	crouch = 0.55
	set_open(_filter, true, EXPOSED)
	var until := _time + 5.6 - phase * 0.4
	while _time < until:
		twist = sin(_time * 13.0) * 0.06
		if randf() < 0.12:
			Battle.current.effects.smoke(_at("Filter") + Vector3.UP * 0.6, 1.3, ASH)
		await ticked
	_close()
	await wait(0.3)


func _close() -> void:
	_flap_goal = 0.0
	crouch = 0.0
	twist = 0.0
	set_open(_filter, false, 1.0)


# --- Sichtbar -----------------------------------------------------------------

## Spuckt glühende Aschebrocken im Fächer.
func _spit_ash() -> void:
	stop()
	lean = 0.18
	await charge_up(0.55)
	lean = 0.0
	for k in 3 + phase:
		fan(_at("Muzzle"), 5 + (k % 2), 0.9, 15.0, 9.0, 0.26)
		Battle.current.effects.smoke(_at("Muzzle"), 1.4, ASH)
		await _aim_for(0.4)


func _claw_rush() -> void:
	for k in 1 + mini(phase, 1):
		await rush(18.0, 24.0, 0.6, 24.0)
		eruption(global_position, 7, 1.6, 14.0, 1.6)
		await track(0.3)


func _animate_body(delta: float, _body: Node3D) -> void:
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-9.0 * delta))
	for k in 2:
		model.part("Flap%d" % k).rotation.z = (1.0 if k == 0 else -1.0) * _flap * 1.9
	model.part("Head").rotation.y = sin(_time * 1.7) * 0.12
	if _is_hidden and _time > _next_puff:
		_next_puff = _time + 0.07
		Battle.current.effects.smoke(global_position + Vector3(randf_range(-1.2, 1.2), randf_range(0.3, 1.8), randf_range(-1.2, 1.2)), 2.3, ASH)
		if randf() < 0.3:
			Battle.current.effects.sparks(global_position + Vector3.UP * 0.5, Vector3.UP, glow, 0.5)

extends SpiderBoss
## Level 5, Hauptboss: Schienenbrecher. Reißt Güterwagen vom Gleis und schleudert sie.
## Danach überhitzen seine vier Antriebe, nur dann nimmt er vollen Schaden.

const WAGON := preload("res://src/bosses/models/cargo_wagon.scn")
const WAGON_SIZE := Vector3(2.6, 2.9, 7.0)
## Abstand der drei Gleise im Rangierhof.
const TRACK_GAP := 13.0
const ARMORED := 0.32
const HEATED := 2.1

var _claw: Limb
var _claw_goal := Vector3.ZERO
var _claw_now := Vector3(2.0, 4.0, -6.5)
var _claw_rate := 3.0
var _spin := 0.0
var _motors: Array[HitZone] = []
var _heat := 0.0
var _heat_goal := 0.0
var _cargo: ThrownCargo
## Richtung der Gleise.
var _rail := Vector3.FORWARD


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/rail_breaker.scn")


func _setup() -> void:
	display_name = "SCHIENENBRECHER"
	epithet = "Hinter ihm endet jede Strecke"
	speed = 2.6
	turn_rate = 1.7
	body_radius = 3.3
	aim_height = 4.4
	ride_height = 3.9
	build_legs(4, 2.5, 2.9, Vector2(3.0, 2.9), Vector2(5.2, 4.8), 0.55)
	walker.step_time = 0.42
	_claw = Limb.new(model, "Arm0", 5.0, 5.0)
	add_zone("Upper", Vector3(3.6, 3.0, 4.4), Vector3(0, 1.8, 0.8), ARMORED)
	add_zone("Body", Vector3(5.0, 1.8, 6.0), Vector3(0, 0.3, 0), ARMORED)
	for k in 4:
		var zone := HitZone.sphere(self, 1.15, ARMORED)
		zone.position = Vector3(-0.5 if k % 2 == 0 else 0.5, 0, 0)
		model.part("Motor%d" % k).add_child(zone)
		_motors.append(zone)
	_rest()


func begin_fight() -> void:
	var out := (global_position - arena) * Vector3(1, 0, 1)
	_rail = out.normalized() if out.length() > 1.0 else Vector3.FORWARD
	super()


func _calm() -> void:
	super()
	_cool_down()
	_rest()
	if is_instance_valid(_cargo):
		# Der Wagen fällt aus dem Greifer.
		_cargo.throw_to(_on_ground(model.part("Arm0Foot").global_position), 0.6, 3.0, 12.0, 0.5)
		_cargo = null


func _fight() -> void:
	await approach(15.0, 1.6)
	for k in 1 + phase:
		await _smash()
	if phase > 0:
		_live_rails()
	if phase == 2:
		await strike_lanes(2)
	match randi() % (2 + mini(phase, 1)):
		0:
			for k in 2 + phase:
				await _throw_wagon()
		1:
			for k in 1 + phase:
				await _ram()
		2:
			await _swing_wagon()
	await _overheat(5.2 - phase * 0.4)
	if phase == 2:
		await summon([CrawlerEnemy, DroneEnemy, CrawlerEnemy], 3)
	await track(0.5)


# --- Angriffe -----------------------------------------------------------------

func _smash() -> void:
	_claw_rate = 5.0
	_claw_goal = Vector3(1.2, 12.0, -3.0)
	lean = 0.08
	await _aim_for(0.8 - phase * 0.1)
	var at := global_position + (get_player_position() - global_position).limit_length(11.0)
	at.y = arena.y
	Battle.current.effects.mark(at, 3.2, 0.42, glow)
	await wait(0.3)
	_claw_rate = 22.0
	_claw_goal = model.global_transform.affine_inverse() * (at + Vector3.UP * 2.4)
	lean = -0.08
	Sound.play(&"swing", global_position, 2.0)
	await wait(0.14)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 3.2, 25.0, 12.0)
	quake(at, 14.0, 12.0)
	await wait(0.4)
	lean = 0.0
	_rest()


## Greift einen Wagen vom Gleis, hebt ihn über sich und wirft ihn dorthin, wo die Figur
## gleich sein wird.
func _throw_wagon() -> void:
	await _grab_wagon()
	_claw_rate = 5.0
	_claw_goal = Vector3(0.6, 12.6, 1.5)
	lean = 0.12
	Sound.play(&"charge", global_position, 2.0)
	await _aim_for(0.75 - phase * 0.1)
	var goal := _in_arena(get_player_position() + get_player().velocity * 0.55, 3.0)
	_claw_rate = 15.0
	_claw_goal = Vector3(0.6, 9.0, -8.0)
	lean = -0.12
	Sound.play(&"swing", global_position, 5.0)
	await wait(0.16)
	if is_instance_valid(_cargo):
		_cargo.throw_to(goal, 0.95, 4.2, 28.0, 3.5)
	_cargo = null
	await wait(0.45)
	lean = 0.0


func _grab_wagon() -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	_claw_rate = 6.5
	_claw_goal = Vector3(side * 7.0, 3.4, -3.0)
	await _aim_for(0.55)
	_cargo = ThrownCargo.create(self, WAGON, WAGON_SIZE, model.part("Arm0Foot"), Transform3D(Basis(), Vector3(0, -2.9, 0)))
	var at := _on_ground(model.part("Arm0Foot").global_position)
	Battle.current.effects.debris(at, Color(0.4, 0.36, 0.33), 2.0)
	Battle.current.effects.smoke(at + Vector3.UP * 0.5, 2.6, Color(0.36, 0.33, 0.3, 0.6))
	Battle.current.shake_at(at, 0.3)
	Sound.play(&"crate_break", at, 2.0)


## Schwingt einen Wagen im Kreis. Sicher ist man nur weit weg oder ganz nah am Fahrgestell.
func _swing_wagon() -> void:
	await _grab_wagon()
	stop()
	Battle.current.effects.mark(global_position, 14.5, 1.3, glow)
	_claw_goal = Vector3(9.0, 4.4, 0.0)
	await charge_up(1.2)
	Sound.play(&"swing", global_position, 6.0)
	var start := _time
	var last_hit := 0.0
	while _time < start + 1.9:
		var angle := -PI * 0.5 - (_time - start) / 1.9 * TAU * 1.5
		_claw_rate = 40.0
		_claw_goal = Vector3(-sin(angle) * 9.0, 4.3, -cos(angle) * 9.0)
		var wagon := model.global_transform * (_claw_now * Vector3(1, 0, 1))
		var gap := (get_player_position() - wagon) * Vector3(1, 0, 1)
		if gap.length() < 3.9 and _time > last_hit + 0.8:
			last_hit = _time
			get_player().take_hit(Hit.create(Hit.Team.ENEMY, 26.0, get_player_position() + Vector3.UP, get_player_direction(), 16.0))
		if randf() < 0.3:
			Battle.current.effects.sparks(Vector3(wagon.x, arena.y + 0.2, wagon.z), Vector3.UP, glow, 1.0)
		await ticked
	if is_instance_valid(_cargo):
		_cargo.throw_to(_in_arena(get_player_position(), 3.0), 0.8, 4.0, 24.0, 2.0)
	_cargo = null
	_rest()
	await wait(0.3)


## Stürmt mit angelegtem Greifer los und zieht Funken hinter sich her.
func _ram() -> void:
	_claw_rate = 6.0
	_claw_goal = Vector3(1.0, 5.4, -7.0)
	crouch = 0.8
	await rush(18.0 + phase * 1.5, 28.0, 0.9 - phase * 0.1, 40.0)
	crouch = 0.0
	quake(global_position, 15.0, 13.0)
	await wait(0.4)


## Setzt die drei Gleise unter Strom, eines nach dem anderen. Läuft neben dem nächsten
## Angriff her.
func _live_rails() -> void:
	var side := _rail.cross(Vector3.UP)
	var order := [-1, 0, 1]
	order.shuffle()
	for k: int in order.slice(0, 1 + phase):
		var middle := arena + side * TRACK_GAP * k + Vector3.UP * 0.35
		var reach := sqrt(maxf(arena_radius * arena_radius - TRACK_GAP * TRACK_GAP * k * k, 1.0)) - 2.0
		var a := middle - _rail * reach
		var b := middle + _rail * reach
		var until := _time + 1.3
		Sound.play(&"beep", middle)
		while _time < until:
			Battle.current.effects.beam(a, b, glow, 0.03 + 0.03 * absf(sin(_time * 14.0)), 0.035)
			await ticked
		Sound.play(&"beam", middle, 2.0)
		until = _time + 0.9
		while _time < until:
			Battle.current.effects.beam(a, b, Color(0.5, 0.8, 1.0), 0.26, 0.035)
			if randf() < 0.35:
				var spot := a.lerp(b, randf())
				Battle.current.effects.sparks(spot, Vector3.UP, Color(0.6, 0.85, 1.0), 1.0)
			_shock_along(a, b)
			await ticked


func _shock_along(a: Vector3, b: Vector3) -> void:
	var body := get_player_position()
	var gap := body - Geometry3D.get_closest_point_to_segment(body, a, b)
	if Vector2(gap.x, gap.z).length() < 1.25 and gap.y < 0.5:
		get_player().take_hit(Hit.create(Hit.Team.ENEMY, 18.0, body + Vector3.UP, gap.normalized(), 7.0))


# --- Überhitzung --------------------------------------------------------------

## Die Antriebe glühen, er sackt zusammen und ist verwundbar.
func _overheat(seconds: float) -> void:
	stop()
	_heat_goal = 3.4
	crouch = 1.5
	_claw_rate = 2.0
	_claw_goal = Vector3(4.0, 2.4, -7.0)
	set_open(_motors, true, HEATED)
	Sound.play(&"flame", global_position, 3.0)
	Battle.current.effects.flare(get_aim_position(), 2.4, glow, 0.4)
	var until := _time + seconds
	while _time < until:
		if randf() < 0.09:
			var at := _at("Motor%d" % (randi() % 4))
			Battle.current.effects.smoke(at + Vector3.UP * 0.6, 1.3, Color(0.5, 0.46, 0.42, 0.5))
			Battle.current.effects.sparks(at, Vector3.UP, glow, 0.8)
		await ticked
	_cool_down()
	_rest()
	await wait(0.4)


func _cool_down() -> void:
	_heat_goal = 0.0
	set_open(_motors, false, ARMORED)


func _rest() -> void:
	_claw_rate = 3.0
	_claw_goal = Vector3(2.0, 4.0, -6.5)


func _animate_body(delta: float, body: Node3D) -> void:
	var upper := model.part("Upper")
	_claw_now = _claw_now.lerp(_claw_goal, 1.0 - exp(-_claw_rate * delta))
	var yaw := atan2(-_claw_now.x, -_claw_now.z) * 0.85
	_spin = lerp_angle(_spin, yaw, 1.0 - exp(-9.0 * delta))
	upper.rotation.y = _spin
	_claw.solve(body.transform * upper.transform * Vector3(1.0, 3.7, -0.4), _claw_now, Vector3(0.2, 1.0, 0.3))
	_claw.align_foot()
	_heat = lerpf(_heat, _heat_goal, 1.0 - exp(-4.0 * delta))
	for k in 4:
		var mesh: MeshInstance3D = model.part("Motor%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _heat * (0.8 + 0.2 * sin(_time * 9.0 + k)))
		mesh.set_instance_shader_parameter(&"glow_tint", Color(1.0, 0.2, 0.05, clampf(_heat * 0.4, 0.0, 1.0)))

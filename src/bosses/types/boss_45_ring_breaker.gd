extends SpiderBoss
## Level 45, Hauptboss: Ringbrecher. Die Bergungsmaschine reißt ganze Segmente aus dem
## Arenaboden und wirft sie. Beim Anheben steht die Klappe über ihrem Motor offen: Wer sie
## dann schwer trifft, lässt sie die Last auf sich selbst fallen.

const GUARDED := 0.4
const EXPOSED := 1.9
## So viel Schaden lässt sie das Segment fallen, als Anteil ihrer Lebenspunkte.
const GRIP := 0.055
const LIFT_TIME := 4.6
## So viele Segmente bleiben je Phase mindestens stehen.
const KEEP: Array[int] = [6, 4, 3]

var _core: Array[HitZone] = []
var _arms: ArmRig
var _floor: SegmentFloor
## Hier steht die Figur nach einem Sturz wieder auf.
var _safe := 0
var _held := -1
var _load: MachineModel
var _load_from := Transform3D.IDENTITY
var _flap := 0.0
var _flap_goal := 0.0
var _boom := 0.0
var _has_explained := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/ring_breaker.scn")


func _setup() -> void:
	display_name = "RINGBRECHER"
	epithet = "Was lose ist, nimmt er mit"
	glow = Color(1.0, 0.46, 0.10)
	speed = 4.6
	turn_rate = 2.6
	body_radius = 2.6
	aim_height = 3.6
	ride_height = 3.3
	build_legs(4, 2.5, 3.0, Vector2(1.5, 1.7), Vector2(3.6, 3.4), 0.42)
	_arms = ArmRig.new(model, 2.6, 2.7, Vector3(2.0, 0.5, -1.7), Vector3(2.9, 1.9, -3.6))
	add_weak_point("Muzzle", 0.75, Vector3(0, 0, 0.35), 1.1)
	add_zone("Body", Vector3(3.8, 2.8, 5.6), Vector3(0, 0.3, 0.3), GUARDED)
	_core.append(add_weak_point("Core", 1.0, Vector3.ZERO, GUARDED))
	_floor = get_tree().get_first_node_in_group(SegmentFloor.GROUP)
	if _floor == null:
		_floor = SegmentFloor.new()
		_floor.position = arena
		Battle.current.add_child(_floor)
		tree_exited.connect(_floor.queue_free)
	_floor.restore()
	_safe = _floor.find_segment(arena - (global_position - arena) * 2.0)


func _exit_tree() -> void:
	if _dying < 0.0 and is_instance_valid(_floor):
		_floor.restore()


func _calm() -> void:
	super()
	_flap_goal = 0.0
	set_open(_core, false, GUARDED)
	_arms.relax()
	if _held >= 0:
		_floor.shatter(_held)
		_held = -1
		_load = null


func _enter_phase() -> void:
	await roar()
	await summon([DroneEnemy, DroneEnemy, DroneEnemy], 2 + phase)


func _fight() -> void:
	await approach(7.0, 2.6)
	if phase == 2:
		for k in 3:
			await impulse("Muzzle")
	for k in 2 + mini(phase, 1):
		await _grab(k % 2)
	await _tear_out()
	match randi() % 3:
		0:
			await stomp(1 + phase, 18.0)
		1:
			await sweep_beam("Muzzle", 2.0, 2.0, 20.0)
		2:
			await _scrap_rain()
	if phase > 0:
		await _tear_out()
	await track(0.7)


# --- Segmente -------------------------------------------------------------------

## Das Segment unter der Figur, sonst ein zufälliges. -1 = keins mehr übrig.
func _pick_segment() -> int:
	if _floor.count_solid() <= KEEP[phase]:
		return -1
	var under := _floor.find_segment(get_player_position())
	if under >= 0 and under != _safe and _floor.is_solid(under):
		return under
	var free := range(SegmentFloor.COUNT).filter(func(k: int) -> bool: return k != _safe and _floor.is_solid(k))
	return free.pick_random() if not free.is_empty() else -1


func _tear_out() -> void:
	var index := _pick_segment()
	if index < 0:
		await _scrap_rain()
		return
	var center := _floor.get_center(index)
	var out := ((center - arena) * Vector3(1, 0, 1)).normalized()
	var place := arena + out * (SegmentFloor.INNER - 3.2)
	var until := _time + 3.0
	while _time < until and ((place - global_position) * Vector3(1, 0, 1)).length() > 1.2:
		var way := (place - global_position) * Vector3(1, 0, 1)
		turn_to(way)
		move(way.normalized(), 1.8)
		await ticked
	stop()
	if not _has_explained:
		_has_explained = true
		announce("Der Boden bricht heraus", "Runter vom blinkenden Segment, dann auf den Motor im Heck")
	_floor.warn(index)
	Sound.play(&"charge", global_position, 3.0)
	until = _time + 1.7 - phase * 0.15
	while _time < until:
		turn_to(out, 6.0)
		_arms.reach(0, Vector3(1.4, 0.5, -5.2), 5.0)
		_arms.reach(1, Vector3(1.4, 0.5, -5.2), 5.0)
		model.set_charge((1.0 - (until - _time) / 1.7) * 2.5)
		if randf() < 0.3:
			Battle.current.effects.sparks(arena + out * (SegmentFloor.INNER + 0.3), Vector3.UP, glow, 1.2)
		await ticked
	lean = -0.18
	_held = index
	_load = _floor.tear(index)
	_load_from = _load.global_transform
	Battle.current.camera.add_shake(0.8)
	Sound.play(&"slam", center, 4.0)
	Sound.play(&"roar", global_position, 1.0)
	for k in 6:
		Battle.current.effects.debris(arena + out.rotated(Vector3.UP, randf_range(-0.4, 0.4)) * randf_range(12.0, 30.0), Color(0.3, 0.29, 0.28), 2.0)
	await _lift(out)


## Stemmt das Segment hoch. Der Motor steht solange offen.
func _lift(out: Vector3) -> void:
	_flap_goal = 1.0
	set_open(_core, true, EXPOSED)
	var limit := health.health - _get_timed_damage(GRIP)
	var start := _time
	while _time < start + LIFT_TIME - phase * 0.4 and health.health > limit:
		var t := minf((_time - start) / 1.6, 1.0)
		var lift := smoothstep(0.0, 1.0, t)
		_place_load(out, lift)
		_arms.reach(0, Vector3(1.7, lerpf(0.5, 5.4, lift), lerpf(-5.2, -3.0, lift)), 9.0)
		_arms.reach(1, Vector3(1.7, lerpf(0.5, 5.4, lift), lerpf(-5.2, -3.0, lift)), 9.0)
		lean = lerpf(-0.18, 0.10, lift)
		if t >= 1.0:
			turn_to(get_player_direction(), 1.1)
		model.set_charge(1.4 + sin(_time * 14.0))
		if randf() < 0.1:
			Battle.current.effects.smoke(_at("Core"), 1.2)
		await ticked
	model.set_charge(0.0)
	if health.health <= limit:
		await _collapse_under_load()
	else:
		await _throw_load()
	_flap_goal = 0.0
	set_open(_core, false, GUARDED)
	lean = 0.0


## Die Last hängt mit ihrer Innenkante in den Greifern und ragt über den Rücken hinaus.
func _place_load(out: Vector3, lift: float) -> void:
	var front := get_forward() if lift >= 1.0 else out
	var tilt := lerpf(0.0, 0.95, lift)
	var grip := global_position + front * lerpf(SegmentFloor.INNER - 9.0, 3.2, lift) + Vector3.UP * lerpf(0.0, 6.2, lift)
	var yaw := atan2(-front.x, -front.z)
	var turn := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
	# Der Ursprung des Modells ist die Arenamitte, das Segment beginnt in INNER Metern.
	_load.global_transform = Transform3D(turn, grip - turn * (Vector3.FORWARD * SegmentFloor.INNER)) if lift > 0.02 else _load_from


func _throw_load() -> void:
	Sound.play(&"swing", global_position, 5.0)
	lean = -0.3
	var goal := _in_arena(get_player_position() + get_player().velocity * Vector3(1, 0, 1) * 0.4, 4.0)
	var from := _load.global_transform * (Vector3.FORWARD * 22.0)
	var turn := _load.global_basis.orthonormalized()
	Battle.current.effects.mark(goal, 5.4, 1.15, glow)
	_arms.reach(0, Vector3(1.2, 2.2, -5.0), 16.0)
	_arms.reach(1, Vector3(1.2, 2.2, -5.0), 16.0)
	var start := _time
	while _time < start + 1.15:
		var t := (_time - start) / 1.15
		var middle := from.lerp(goal, t) + Vector3.UP * 26.0 * t * (1.0 - t)
		var spin := Basis(Vector3.RIGHT.rotated(Vector3.UP, facing), -t * 2.6) * turn
		_load.global_transform = Transform3D(spin, middle - spin * (Vector3.FORWARD * 22.0))
		await ticked
	_drop_load(goal, 5.4, 28.0)
	quake(goal, 15.0, 13.0)
	await track(0.6)


## Genug getroffen: Das Segment fällt ihm auf den Rücken.
func _collapse_under_load() -> void:
	var at := global_position
	Sound.play(&"shield_break", at, 4.0)
	var start := _time
	var from := _load.global_transform
	while _time < start + 0.35:
		_load.global_transform = from.translated(Vector3.DOWN * 5.0 * pow((_time - start) / 0.35, 2.0))
		await ticked
	_drop_load(at, 0.0, 0.0)
	announce("Last verloren", "Der Motor liegt frei")
	crouch = 1.7
	lean = -0.1
	_arms.reach(0, Vector3(3.4, 0.4, -2.2), 8.0)
	_arms.reach(1, Vector3(3.4, 0.4, -2.2), 8.0)
	var until := _time + 4.2 - phase * 0.4
	while _time < until:
		if randf() < 0.14:
			Battle.current.effects.sparks(_at("Core"), Vector3.UP, glow, 1.5)
			Battle.current.effects.smoke(_at("Core"), 1.6)
		await ticked
	crouch = 0.0
	_arms.relax()


func _drop_load(at: Vector3, radius: float, damage: float) -> void:
	_floor.shatter(_held)
	_held = -1
	_load = null
	if radius > 0.0:
		Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, radius, damage, 14.0)
	for k in 7:
		var spread := Vector3(randf_range(-4, 4), randf_range(0.2, 2.0), randf_range(-4, 4))
		Battle.current.effects.debris(at + spread, Color(0.3, 0.29, 0.28), 2.2)
		Battle.current.effects.smoke(at + spread, 3.0, Color(0.32, 0.29, 0.27, 0.6))
	Battle.current.shake_at(at, 1.0)
	Sound.play(&"slam", at, 5.0)


# --- Weitere Angriffe -------------------------------------------------------------

## Greifer schnellt auf die Stelle, an der die Figur steht.
func _grab(side: int) -> void:
	_arms.reach(side, Vector3(3.2, 5.2, -0.6), 7.0)
	twist = 0.35 if side == 0 else -0.35
	await charge_up(0.55)
	var offset := (get_player_position() - global_position) * Vector3(1, 0, 1)
	var at := _on_ground(global_position + offset.limit_length(8.0))
	Battle.current.effects.mark(at, 2.4, 0.42, glow)
	await wait(0.28)
	_arms.aim(side, model.global_transform.affine_inverse() * (at + Vector3.UP * 0.9), 24.0)
	twist = -twist
	lean = -0.2
	Sound.play(&"swing", global_position, 2.0)
	await wait(0.14)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.4, 22.0, 12.0)
	Battle.current.effects.debris(at, Color(0.3, 0.29, 0.28), 1.4)
	Battle.current.shake_at(at, 0.4)
	Sound.play(&"slam", at, -2.0)
	await wait(0.25)
	_arms.relax()
	twist = 0.0
	lean = 0.0


## Schlägt gegen die Decke, bis Trümmer fallen.
func _scrap_rain() -> void:
	stop()
	Sound.play(&"roar", global_position, 0.0)
	_arms.reach(0, Vector3(1.6, 6.8, -0.4), 8.0)
	_arms.reach(1, Vector3(1.6, 6.8, -0.4), 8.0)
	await wait(0.5)
	for wave in 4 + phase:
		var center := get_player_position() + get_player().velocity * Vector3(1, 0, 1) * 0.5
		DebrisFall.drop(center, 1.15, 16.0, 1.2)
		for k in 2 + phase:
			DebrisFall.drop(_in_arena(center + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 9.0)), 1.2 + randf() * 0.3, 16.0, 1.1)
		await _aim_for(0.55)
	_arms.relax()
	await wait(0.5)


## Nach dem Sieg bleiben die Lücken, der Rest hält.
func _die() -> void:
	if _held >= 0:
		_floor.shatter(_held)
		_held = -1
		_load = null
	super()


func _animate_body(delta: float, body: Node3D) -> void:
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-9.0 * delta))
	model.part("HatchL").rotation.y = -_flap * 1.9
	model.part("HatchR").rotation.y = _flap * 1.9
	_boom = lerp_angle(_boom, sin(_time * 0.35) * 0.9, 1.0 - exp(-2.0 * delta))
	model.part("Boom").rotation.y = _boom
	model.part("Hook").rotation = Vector3(sin(_time * 1.9) * 0.16, 0, cos(_time * 1.5) * 0.2)
	_arms.update(delta, body.transform)

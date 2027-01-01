extends SpiderBoss
## Level 28: Bebenläufer. Sein Stampfkolben lässt Teile des Bodens in die Hitze absinken.
## Glühende Segmente verraten, welche es trifft. Nach dem Stoß steckt der Kolben fest und
## die Lider vor dem Auge stehen offen.

const ARMORED := 0.5
const EXPOSED := 2.1

var _floor: SinkingFloor
var _eye: Array[HitZone] = []
var _lid := 0.0
var _lid_goal := 0.0
var _piston := 0.0
var _piston_goal := 0.0
var _piston_rate := 6.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/quake_walker.scn")


func _setup() -> void:
	display_name = "BEBENLÄUFER"
	epithet = "Wo er auftritt, gibt die Welt nach"
	glow = Color(1.0, 0.58, 0.18)
	speed = 5.2
	turn_rate = 2.8
	body_radius = 2.0
	aim_height = 4.4
	ride_height = 4.3
	build_legs(4, 3.2, 4.1, Vector2(1.4, 1.4), Vector2(4.4, 4.4), 0.4, 42.0, 138.0)
	_eye.append(add_weak_point("Eye", 0.95, Vector3(0, 0, -0.1), 0.8))
	add_zone("Body", Vector3(3.3, 2.8, 3.2), Vector3(0, 0.1, 0.2), ARMORED)
	for k in 4:
		add_zone("Leg%dLower" % k, Vector3(0.9, 2.6, 0.9), Vector3(0, -1.7, 0), 0.3)
	_floor = get_tree().get_first_node_in_group(SinkingFloor.GROUP)
	if _floor == null:
		_floor = SinkingFloor.new()
		_floor.position = arena
		Battle.current.add_child(_floor)


func _calm() -> void:
	super()
	_close_eye()
	_piston_goal = 0.0
	_piston_rate = 6.0


func _die() -> void:
	_floor.raise_all()
	super()


func _exit_tree() -> void:
	if is_instance_valid(_floor):
		_floor.raise_all()


func _fight() -> void:
	if phase == 2:
		for k in 3:
			await impulse("Muzzle")
	match randi() % 4:
		0:
			await _step_hunt(3 + phase)
		1:
			await _cracks()
		2:
			await sweep_beam("Muzzle", 2.1, 1.8 - phase * 0.12, 20.0)
		3:
			await leap_to_player(6.0, 1.0, 4.2, 25.0)
	await track(0.3)
	if phase > 0:
		await _debris_rain(2 + phase)
	await _great_quake()


# --- Beben --------------------------------------------------------------------

## Läuft zur Mitte und rammt den Kolben in den Boden. Mehrere Segmente sinken ab, auch
## das unter der Figur. Mindestens zwei bleiben oben.
func _great_quake() -> void:
	var limit := _time + 2.6
	while _time < limit:
		var way := (arena - global_position) * Vector3(1, 0, 1)
		if way.length() < 1.5:
			break
		turn_to(way.normalized(), 6.0)
		move(way.normalized(), 1.7)
		await ticked
	stop()
	var strokes := 1 + phase
	for stroke in strokes:
		var picked := _pick_segments(2 + mini(phase, 2))
		var warning := 1.25 - phase * 0.12
		for index in picked:
			_floor.sink(index, warning, 3.6 + phase * 0.5)
		crouch = -0.9
		_piston_rate = 6.0
		_piston_goal = 0.7
		Sound.play(&"charge", global_position, 4.0)
		var until := _time + warning - 0.12
		while _time < until:
			turn_to(get_player_direction(), 2.0)
			model.set_charge((1.0 - (until - _time) / warning) * 3.0)
			await ticked
		crouch = 1.0
		_piston_rate = 30.0
		_piston_goal = -1.0
		await wait(0.12)
		model.set_charge(0.0)
		Battle.current.hurt_sphere(Hit.Team.ENEMY, global_position + Vector3.UP, 4.6, 24.0, 14.0)
		quake(global_position, 15.0, 12.5)
		Battle.current.camera.add_shake(0.6)
		if stroke < strokes - 1:
			await _aim_for(1.6)
	await _get_stuck()


## Das Segment der Figur ist immer dabei, die übrigen sind Zufall.
func _pick_segments(count: int) -> Array[int]:
	var picked: Array[int] = []
	var here := _floor.find_segment(get_player_position())
	if here >= 0 and not _floor.segments[here].is_busy:
		picked.append(here)
	var others := range(SinkingFloor.COUNT)
	others.shuffle()
	for index: int in others:
		if picked.size() >= count:
			break
		if index not in picked and not _floor.segments[index].is_busy:
			picked.append(index)
	return picked


func _get_stuck() -> void:
	_lid_goal = 1.0
	set_open(_eye, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 2.0)
	var until := _time + 5.0 - phase * 0.35
	while _time < until:
		twist = sin(_time * 9.0) * 0.05
		lean = -0.12
		if randf() < 0.1:
			Battle.current.effects.sparks(global_position + Vector3.UP * 0.6, Vector3.UP, glow, 1.4)
		await ticked
	_close_eye()
	_piston_rate = 6.0
	_piston_goal = 0.0
	crouch = 0.0
	await wait(0.4)


func _close_eye() -> void:
	_lid_goal = 0.0
	twist = 0.0
	lean = 0.0
	set_open(_eye, false, 0.8)


# --- Unterwegs ----------------------------------------------------------------

## Setzt die Beine gezielt auf die Figur. Jeder Tritt schickt eine kleine Welle los.
func _step_hunt(count: int) -> void:
	for k in count:
		await approach(7.0, 0.8, 1.3)
		var at := _in_arena(get_player_position() + get_player().velocity * 0.3)
		strike(at, 2.4, 0.65, 20.0)
		lean = -0.1
		await _aim_for(0.62)
		lean = 0.0
		quake(at, 12.0, 11.0)
		await _aim_for(0.3)


## Risse laufen sternförmig auf die Figur zu.
func _cracks() -> void:
	stop()
	crouch = -0.8
	await charge_up(0.7)
	crouch = 0.8
	await wait(0.12)
	Battle.current.shake_at(global_position, 0.5)
	for k in 3 + phase:
		eruption(_on_ground(global_position), 9, 1.8, 16.0, 1.4, (k - (2 + phase) * 0.5) * 0.42)
	await _aim_for(1.3)
	crouch = 0.0


func _debris_rain(waves: int) -> void:
	stop()
	Sound.play(&"roar", global_position, 1.0)
	await bombard(waves, 4, 2.2, 1.0, 0.5, 16.0)


func _animate_body(delta: float, _body: Node3D) -> void:
	_lid = lerpf(_lid, _lid_goal, 1.0 - exp(-10.0 * delta))
	model.part("Lid0").rotation.x = 0.35 - _lid * 1.5
	model.part("Lid1").rotation.x = -0.35 + _lid * 1.5
	_piston = lerpf(_piston, _piston_goal, 1.0 - exp(-_piston_rate * delta))
	model.part("Piston").position.y = -1.2 + _piston * 0.9

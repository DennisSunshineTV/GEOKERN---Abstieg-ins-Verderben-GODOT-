extends Boss
## Level 19: Kältezange. Steht fest in der Mitte und friert die Halle Stück für Stück ein.
## Schlägt eine Zange ins Eis, steckt sie fest und das Gelenk liegt frei.

const REACH := 14.5
const ARMORED := 0.45
const JOINT := 1.9

var _arms: ArmRig
var _joints: Array[HitZone] = []
var _core: Array[HitZone] = []
var _jaw: Array[float] = [0.3, 0.3]
var _jaw_now: Array[float] = [0.3, 0.3]
var _core_charge := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/cold_pincer.scn")


func _setup() -> void:
	display_name = "KÄLTEZANGE"
	epithet = "Was sie greift, taut nie wieder auf"
	glow = Color(0.45, 0.84, 1.0)
	speed = 0.0
	turn_rate = 1.5
	body_radius = 4.7
	aim_height = 3.8
	weight = 10000.0
	global_position = _on_ground(arena)
	_arms = ArmRig.new(model, 5.0, 5.6, Vector3(3.7, 6.1, 0.0), Vector3(7.0, 6.4, -5.0))
	_arms.pole = Vector3(0.7, 0.9, 0.35)
	_core.append(add_zone("Core", Vector3(6.2, 1.8, 6.2), Vector3(0, 0.9, 0), 0.7))
	_aim_part = _core[0]
	add_zone("Body", Vector3(6.4, 2.6, 6.4), Vector3(0, 3.0, 0), ARMORED)
	add_zone("Base", Vector3(7.4, 2.6, 7.4), Vector3(0, 1.3, 0), 0.2)
	for side in 2:
		var zone := HitZone.sphere(self, 1.25, 0.0)
		model.part("Joint%d" % side).add_child(zone)
		zone.set_active(false)
		_joints.append(zone)


func _calm() -> void:
	super()
	_arms.relax()
	_jaw = [0.3, 0.3]
	_core_charge = 0.0
	turn_rate = 1.5
	for side in 2:
		_lock_joint(side)
	set_open(_core, false, 0.7)


func _fight() -> void:
	if phase == 1:
		await shot_wall(2)
	elif phase == 2:
		await encircle(2)
	await _freeze_sectors(2 + phase)
	for k in 1 + mini(phase, 1):
		await _strike_and_stick(k % 2 if randf() < 0.5 else 1 - k % 2)
	match randi() % 3:
		0:
			await _sweep_arms()
		1:
			await _icicles(3 + phase)
		2:
			await _blizzard()
	await _strike_and_stick(randi() % 2)
	await _overheat()


# --- Zangen -------------------------------------------------------------------

## Holt weit aus, schlägt zu und steckt fest. Um den Einschlag gefriert der Boden.
func _strike_and_stick(side: int) -> void:
	_jaw[side] = 0.75
	_arms.reach(side, Vector3(6.2, 11.0, -1.0), 5.0)
	Sound.play(&"charge", global_position)
	var until := _time + 0.85 - phase * 0.1
	while _time < until:
		turn_to(get_player_direction(), 3.0)
		await ticked
	var offset := (get_player_position() + get_player().velocity * 0.25 - global_position) * Vector3(1, 0, 1)
	var at := _on_ground(global_position + offset.normalized() * clampf(offset.length(), 7.0, REACH))
	Battle.current.effects.mark(at, 3.0, 0.42, glow)
	await wait(0.3)
	# Das Handgelenk endet über dem Boden, die Backen reichen den Rest hinab.
	var out := offset.normalized()
	_arms.aim(side, model.global_transform.affine_inverse() * (at - out * 1.4 + Vector3.UP * 3.7), 22.0)
	await wait(0.13)
	_jaw[side] = 0.05
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 3.0, 25.0, 13.0)
	Battle.current.effects.debris(at, Color(0.7, 0.86, 0.96), 2.0)
	Battle.current.shake_at(at, 0.6)
	Sound.play(&"slam", at, 2.0)
	quake(at, 14.0, 12.0)
	FrostPatch.disc(at, 3.6 + phase * 0.4, 0.0, 6.0)
	_joints[side].set_active(true)
	_joints[side].multiplier = JOINT
	_joints[side].is_weak_point = true
	_open_zones.assign([_joints[side]])
	until = _time + 3.0 - phase * 0.3
	while _time < until:
		if randf() < 0.1:
			Battle.current.effects.sparks(_at("Joint%d" % side), Vector3.UP, glow, 1.3)
		await ticked
	_lock_joint(side)
	Battle.current.effects.debris(at, Color(0.7, 0.86, 0.96), 1.2)
	_jaw[side] = 0.3
	_arms.reach(side, _arms.rest, 4.0)
	await wait(0.35)


func _lock_joint(side: int) -> void:
	_joints[side].set_active(false)
	_joints[side].is_weak_point = false
	_open_zones.clear()


## Beide Arme fegen flach über den Boden, einmal ganz herum. Drüberspringen.
func _sweep_arms() -> void:
	for side in 2:
		_jaw[side] = 0.1
		_arms.reach(side, Vector3(9.6, 3.9, 0.0), 5.0)
	Sound.play(&"charge", global_position, 3.0)
	await charge_up(1.0)
	var way := 1.0 if randf() < 0.5 else -1.0
	var turns := 0.75 + phase * 0.25
	var start := _time
	var seconds := turns * 2.6
	var from := facing
	var next_hit := 0.0
	Sound.play(&"swing", global_position, 6.0)
	while _time < start + seconds:
		var t := (_time - start) / seconds
		facing = from + way * TAU * turns * smoothstep(0.0, 1.0, t)
		var offset := get_player_position() - global_position
		var flat := Vector2(offset.x, offset.z)
		for side in 2:
			var arm := Vector3(-1.0 if side == 0 else 1.0, 0, 0).rotated(Vector3.UP, facing)
			var gap := absf(wrapf(atan2(offset.x, offset.z) - atan2(arm.x, arm.z), -PI, PI))
			if _time > next_hit and flat.length() < REACH and gap * flat.length() < 1.1 and offset.y < 0.85:
				next_hit = _time + 0.6
				get_player().take_hit(Hit.create(Hit.Team.ENEMY, 22.0, get_player_position() + Vector3.UP, arm.cross(Vector3.UP) * -way, 14.0))
			if randf() < 0.4:
				Battle.current.effects.sparks(Vector3(global_position.x, arena.y + 0.15, global_position.z) + arm * randf_range(8.0, REACH), Vector3.UP, glow, 0.9)
		await ticked
	_arms.relax()
	await wait(0.5)


# --- Kälte --------------------------------------------------------------------

## Ganze Ausschnitte der Halle frieren zu. Einer trifft immer die Figur.
func _freeze_sectors(count: int) -> void:
	_core_charge = 2.0
	await charge_up(0.6)
	var toward := get_player_direction()
	var first := atan2(-toward.x, -toward.z)
	var used := [0]
	while used.size() < mini(count, 4):
		var pick := randi_range(1, 5)
		if pick not in used:
			used.append(pick)
	for k: int in used:
		FrostPatch.sector(_on_ground(arena), first + k * TAU / 6.0, 5.2, arena_radius - 1.0, PI / 6.0 - 0.03, 1.35, 7.0 + phase)
		await wait(0.12)
	Sound.play(&"flame", global_position, 3.0)
	await track(1.1)
	_core_charge = 0.0


## Eiszapfen fallen von der Decke und hinterlassen Eisflecken.
func _icicles(waves: int) -> void:
	for side in 2:
		_arms.reach(side, Vector3(5.0, 11.5, 0.0), 5.0)
	await charge_up(0.6)
	for wave in waves:
		var center := get_player_position() + get_player().velocity * 0.4
		for k in 3 + phase:
			var spread := Vector3.ZERO if k == 0 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 10.0)
			var at := _in_arena(center + spread)
			strike(at, 2.1, 1.0, 16.0)
			if k == 0:
				FrostPatch.disc(at, 2.4, 1.0, 5.0)
		await _aim_for(0.6)
	_arms.relax()


func _blizzard() -> void:
	_core_charge = 2.0
	await charge_up(0.7)
	await spiral("Vent", 2 + phase, 3.4, 0.13, 10.0, 8.0, 0.24)
	_core_charge = 0.0


## Der Kühlkreislauf läuft heiß: Das Fensterband steht offen.
func _overheat() -> void:
	_core_charge = 3.0
	set_open(_core, true, 1.5)
	for side in 2:
		_arms.reach(side, Vector3(8.0, 3.2, -4.0), 3.0)
	Sound.play(&"shield_break", global_position)
	var until := _time + 4.2 - phase * 0.3
	while _time < until:
		if randf() < 0.15:
			var out := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
			Battle.current.effects.smoke(global_position + out * 4.0 + Vector3.UP * 4.0, 2.2, Color(0.8, 0.92, 1.0, 0.45))
		await ticked
	set_open(_core, false, 0.7)
	_core_charge = 0.0
	_arms.relax()
	await wait(0.4)


func _animate(delta: float) -> void:
	_arms.update(delta, Transform3D.IDENTITY)
	model.part("Base").rotation.y = -facing
	for side in 2:
		_jaw_now[side] = lerpf(_jaw_now[side], _jaw[side], 1.0 - exp(-12.0 * delta))
		for jaw in 2:
			model.part("Jaw%d%d" % [side, jaw]).rotation.x = (1.0 if jaw == 0 else -1.0) * _jaw_now[side]
	var mesh: MeshInstance3D = model.part("Core").get_child(0)
	mesh.set_instance_shader_parameter(&"charge", _core_charge * (0.7 + 0.3 * sin(_time * 9.0)))

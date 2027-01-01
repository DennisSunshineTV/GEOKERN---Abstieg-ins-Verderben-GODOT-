extends SpiderBoss
## Level 17: Voltkriecher. Klettert auf die Energieleitungen zwischen den Kupplungsmasten
## und ist dort unter Strom unverwundbar. Fällt der Mast unter ihm aus, stürzt er ab.

const COUPLING := preload("res://src/bosses/models/coupling.scn")
const ARMORED := 0.65
const DRAINED := 1.9
const CABLE_COLOR := Color(1.0, 0.62, 0.16)

var _masts: Array[BossDevice] = []
var _cables: Array[MeshInstance3D] = []
var _battery: Array[HitZone] = []
var _bubble: ShieldBubble
## Der Mast, von dem er gerade zehrt.
var _source: BossDevice
var _restore_at := 0.0
var _charge_level := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/volt_crawler.scn")


func _setup() -> void:
	display_name = "VOLTKRIECHER"
	epithet = "Er trinkt aus der Leitung"
	glow = Color(1.0, 0.68, 0.18)
	speed = 5.0
	turn_rate = 3.2
	body_radius = 1.9
	aim_height = 2.6
	ride_height = 2.2
	build_legs(6, 1.9, 2.5, Vector2(1.05, 1.15), Vector2(3.2, 3.3), 0.25, 38.0, 142.0)
	_battery.append(add_weak_point("Coil", 0.95, Vector3.ZERO, 1.0))
	add_zone("Body", Vector3(2.3, 1.5, 3.4), Vector3(0, 0.1, -0.4), ARMORED)
	add_zone("Head", Vector3(1.2, 1.0, 1.1), Vector3(0, 0, -0.1), 0.9)
	_bubble = ShieldBubble.new(Vector3(3.2, 2.6, 3.8), glow)
	_bubble.position.y = 2.6
	add_child(_bubble)
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0) * arena_radius * 0.6
		var mast := BossDevice.create(self, COUPLING, _on_ground(arena + out), Vector2(1.0, 6.2), 170.0, CABLE_COLOR)
		mast.broken.connect(_on_mast_broken)
		Battle.current.add_child(mast)
		_masts.append(mast)
	for k in 4:
		_cables.append(_create_cable(_masts[k].get_top(), _masts[(k + 1) % 4].get_top()))


func _create_cable(from: Vector3, to: Vector3) -> MeshInstance3D:
	var view := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.1
	tube.bottom_radius = 0.1
	tube.height = from.distance_to(to)
	tube.radial_segments = 8
	tube.rings = 0
	view.mesh = tube
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.09, 0.08)
	material.metallic = 0.4
	material.roughness = 0.5
	material.emission_enabled = true
	material.emission = CABLE_COLOR
	material.emission_energy_multiplier = 0.0
	view.material_override = material
	view.top_level = true
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(view)
	var up := (to - from).normalized()
	var side := up.cross(Vector3.UP).normalized()
	view.global_transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5)
	view.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	return view


func take_hit(hit: Hit) -> bool:
	if _source:
		_bubble.flash()
	return super(hit)


func _calm() -> void:
	super()
	_source = null
	_bubble.set_up(false)
	set_open(_battery, false, 1.0)


func _die() -> void:
	_source = null
	_bubble.set_up(false)
	super()


func _enter_phase() -> void:
	_restore_at = 0.0
	await super()


func _fight() -> void:
	if _count_masts() == 0 and _time >= _restore_at:
		await _restore_masts()
	if phase == 1:
		await shot_wall(2)
	elif phase == 2:
		await spiral("Coil", 3, 2.4)
	await _ground_attack()
	if _count_masts() > 0:
		await _climb()
	else:
		await approach(9.0, 1.2)
		await _ground_attack()
	await track(0.4)


func _ground_attack() -> void:
	match randi() % 4:
		0:
			await approach(7.0, 1.4)
			await stomp(1 + phase, 16.0)
		1:
			await _ground_current(3 + phase)
		2:
			for k in 1 + mini(phase, 1):
				await rush(16.0, 23.0, 0.7, 28.0)
		3:
			await _discharge()


# --- Leitung ------------------------------------------------------------------

func _count_masts() -> int:
	return _masts.reduce(func(sum: int, item: BossDevice) -> int: return sum + int(item.is_active), 0)


func _restore_masts() -> void:
	stop()
	crouch = -0.6
	await charge_up(0.8)
	for mast in _masts:
		mast.restore()
		Battle.current.effects.lightning(get_aim_position(), mast.get_top(), glow, 0.1, 0.3)
		await wait(0.12)
	crouch = 0.0


## Springt auf den nächsten Mast, läuft auf der Leitung hin und her und schickt von dort
## Stromstöße hinab. Wer den Mast zerstört, holt ihn herunter.
func _climb() -> void:
	var from := _masts[0]
	for mast in _masts:
		if mast.is_active and (not from.is_active or mast.global_position.distance_to(global_position) < from.global_position.distance_to(global_position)):
			from = mast
	stop()
	await charge_up(0.4)
	Sound.play(&"leap", global_position)
	is_flying = true
	await _travel(global_position, _perch(from), 0.8, 4.0)
	_source = from
	is_invulnerable = true
	_bubble.set_up(true)
	var until := _time + 11.0 - phase
	var index := _masts.find(from)
	while _time < until and _source:
		await _perch_attack()
		if _source == null:
			break
		# Weiter zum Nachbarn, solange dessen Mast noch Strom führt.
		var step := 1 if randf() < 0.5 else -1
		var next := _masts[posmod(index + step, 4)]
		if not next.is_active:
			next = _masts[posmod(index - step, 4)]
		if next.is_active:
			index = _masts.find(next)
			await _walk_cable(next)
	if _source:
		_source = null
		is_invulnerable = false
		_bubble.set_up(false)
		is_flying = false
		await leap_to_player(3.0, 0.9, 3.8, 22.0)
	else:
		await _fall()


func _perch(mast: BossDevice) -> Vector3:
	return mast.get_top() + Vector3.UP * 0.35


func _walk_cable(next: BossDevice) -> void:
	var goal := _perch(next)
	var way := goal - global_position
	var next_spark := 0.0
	while _source and global_position.distance_to(goal) > 0.3:
		turn_to(Vector3(way.x, 0, way.z).normalized(), 9.0)
		velocity = Vector3.ZERO
		_wish = Vector3.ZERO
		global_position = global_position.move_toward(goal, (9.0 + phase * 1.5) * get_physics_process_delta_time())
		if _time > next_spark:
			next_spark = _time + 0.32 - phase * 0.05
			strike(Vector3(global_position.x, arena.y, global_position.z) + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5)), 1.7, 0.7, 14.0)
		await ticked
	if _source:
		_source = next


func _perch_attack() -> void:
	var foot := _source.global_position
	model.set_charge(1.5)
	await _aim_for(0.35)
	if _source == null:
		return
	if randf() < 0.55:
		# Der Strom läuft durch den Mast in den Boden.
		Battle.current.effects.lightning(get_aim_position(), foot, glow, 0.16, 0.25)
		for k in 1 + mini(phase, 1):
			quake(foot, 15.0, 12.0)
			await _aim_for(0.5)
	else:
		for k in 3 + phase:
			var at := _in_arena(get_player_position() + get_player().velocity * 0.4)
			Battle.current.effects.lightning(_at("Muzzle"), at, glow, 0.03, 0.4)
			strike(at, 2.0, 0.75, 16.0)
			await _aim_for(0.4)
	model.set_charge(0.0)


func _on_mast_broken(mast: BossDevice) -> void:
	if _count_masts() == 0:
		_restore_at = _time + 16.0
	if mast == _source:
		_source = null


## Ohne Strom stürzt er rücklings auf den Boden. Die Batterie liegt offen.
func _fall() -> void:
	is_invulnerable = false
	_bubble.set_up(false)
	var down := _in_arena(global_position + (arena - global_position).normalized() * 3.0, 3.0)
	await _travel(global_position, down, 0.55, 0.6)
	is_flying = false
	Battle.current.effects.debris(down, Color(0.3, 0.29, 0.28), 2.0)
	Battle.current.shake_at(down, 0.7)
	Sound.play(&"slam", down, 3.0)
	set_open(_battery, true, DRAINED)
	crouch = 1.35
	lean = 0.1
	var until := _time + 5.2 - phase * 0.4
	while _time < until:
		twist = sin(_time * 9.0) * 0.05
		if randf() < 0.1:
			var at := get_aim_position()
			Battle.current.effects.lightning(at, at + Vector3(randf_range(-3, 3), randf_range(-1.5, 1.5), randf_range(-3, 3)), glow, 0.04, 0.12)
		await ticked
	set_open(_battery, false, 1.0)
	crouch = 0.0
	lean = 0.0
	twist = 0.0
	await wait(0.4)


func _travel(from: Vector3, goal: Vector3, seconds: float, height: float) -> void:
	var start := _time
	while _time < start + seconds:
		var t := (_time - start) / seconds
		global_position = from.lerp(goal, t) + Vector3.UP * 4.0 * height * t * (1.0 - t)
		velocity = Vector3.ZERO
		walker.reset()
		await ticked
	global_position = goal


# --- Am Boden -----------------------------------------------------------------

## Stromspuren kriechen fächerförmig über den Boden und bleiben kurz geladen.
func _ground_current(count: int) -> void:
	stop()
	crouch = 0.8
	await charge_up(0.7)
	for k in count:
		eruption(_on_ground(global_position), 9, 1.7, 15.0, 2.2, (k - (count - 1) * 0.5) * 0.55)
	Sound.play(&"beam", global_position, -2.0)
	await _aim_for(1.3)
	crouch = 0.0


func _discharge() -> void:
	stop()
	await charge_up(0.7)
	for k in 2 + phase:
		burst(_at("Coil"), 14 + phase * 2, 11.0, 10.0, k * 0.22)
		for n in 5:
			var out := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.0, 6.0)
			Battle.current.effects.lightning(_at("Coil"), _on_ground(global_position + out), glow, 0.05, 0.2)
		await _aim_for(0.6)


func _animate_body(delta: float, _body: Node3D) -> void:
	_charge_level = lerpf(_charge_level, 1.0 if _source else 0.0, 1.0 - exp(-4.0 * delta))
	model.part("Coil").rotation.z = sin(_time * 2.0) * 0.04
	model.part("Head").rotation.y = clampf(wrapf(atan2(-get_player_direction().x, -get_player_direction().z) - facing, -PI, PI), -0.5, 0.5)
	for k in _cables.size():
		var is_live := _masts[k].is_active and _masts[(k + 1) % 4].is_active
		var material: StandardMaterial3D = _cables[k].material_override
		material.emission_energy_multiplier = (0.95 + sin(_time * 11.0 + k) * 0.25) if is_live else 0.0
	if randf() < 0.08 + _charge_level * 0.25:
		var side := randf_range(-1.0, 1.0)
		Battle.current.effects.lightning(_at("Coil"), model.global_transform * Vector3(side * 3.0, 0.2, randf_range(-3, 3)), glow, 0.03)

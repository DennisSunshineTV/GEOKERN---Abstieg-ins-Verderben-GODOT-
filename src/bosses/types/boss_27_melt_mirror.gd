extends MechBoss
## Level 27: Schmelzspiegel. Seine Panzerung wirft Schüsse zurück, solange er spiegelt.
## Verwundbar sind dann nur die Gelenke. Nach jeder Angriffsfolge muss er abkühlen und
## öffnet dafür die Kühlflächen auf Brust und Rücken.

const ARMORED := 0.4
const COOLING := 2.1
const HOT := Color(1.0, 0.5, 0.16)
const PRISM := Color(0.78, 0.62, 1.0)

## Spiegelnde Panzerfläche.
class Mirror extends HitZone:
	func take_hit(hit: Hit) -> bool:
		if hit.team == Hit.Team.PLAYER and not hit.is_blast and target.get(&"_is_mirroring"):
			target.call(&"_reflect", hit)
			return false
		return super(hit)

var _is_mirroring := false
var _coolers: Array[HitZone] = []
var _joints: Array[HitZone] = []
var _flap := 0.0
var _flap_goal := 0.0
var _next_reflection := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/melt_mirror.scn")


func _setup() -> void:
	display_name = "SCHMELZSPIEGEL"
	epithet = "Was du ihm gibst, bekommst du wieder"
	glow = PRISM
	speed = 4.4
	turn_rate = 3.4
	body_radius = 1.6
	aim_height = 4.6
	hip_height = 3.35
	shoulder = Vector3(1.45, 1.75, 0.0)
	rest_pose = Vector3(2.3, 2.9, -1.0)
	build_rig(Vector2(1.75, 1.85), Vector2(1.55, 1.5), 0.62, 0.95, 0.3)
	_add_mirror("Torso", Vector3(2.6, 2.2, 1.5), Vector3(0, 1.4, 0))
	_add_mirror("Head", Vector3(0.9, 1.1, 0.9), Vector3(0, 0.35, 0))
	_add_mirror("Body", Vector3(1.6, 1.0, 1.1), Vector3.ZERO)
	for side in 2:
		_add_mirror("Leg%dLower" % side, Vector3(0.7, 1.1, 0.8), Vector3(0, -1.2, 0))
		for joint: String in ["Arm%dJoint", "Leg%dJoint"]:
			_joints.append(add_weak_point(joint % side, 0.56, Vector3.ZERO, 1.15))
		_coolers.append(add_weak_point("Cooler%d" % side, 0.78, Vector3.ZERO, 0.0))
		_coolers[side].set_active(false)


func _add_mirror(part: String, size: Vector3, center: Vector3) -> void:
	var zone := Mirror.new()
	var shape := BoxShape3D.new()
	shape.size = size
	zone.setup(self, shape)
	zone.multiplier = ARMORED
	zone.position = center
	model.part(part).add_child(zone)


func _calm() -> void:
	super()
	_set_mirroring(false)
	_close()


func _die() -> void:
	_set_mirroring(false)
	super()


func _fight() -> void:
	_set_mirroring(true)
	if phase > 0:
		await strike_lanes(phase)
	for k in 2 + mini(phase, 1):
		match randi() % 5:
			0:
				await _blade_dance()
			1:
				await _shard_waves(2 + phase)
			2:
				await _shard_rain()
			3:
				await sweep_beam("Head", 2.0, 1.7 - phase * 0.12, 20.0)
			4:
				await _glide()
		await track(0.3)
	if phase == 2:
		await _prism_burst()
	await _cool_down()


# --- Spiegel ------------------------------------------------------------------

func _set_mirroring(on: bool) -> void:
	if on == _is_mirroring:
		return
	_is_mirroring = on
	model.set_tint(Color(PRISM, 1.0) if on else Color(HOT, 1.0))
	_open_zones.clear()
	if on:
		_open_zones.assign(_joints)
		Sound.play(&"shield_on", global_position, 3.0)
		Battle.current.effects.warp(get_aim_position(), PRISM, 3.4)


## Wirft einen Schuss zurück, höchstens sechs in der Sekunde.
func _reflect(hit: Hit) -> void:
	Battle.current.effects.sparks(hit.position, -hit.direction, PRISM, 0.6)
	if _time < _next_reflection:
		return
	_next_reflection = _time + 0.17
	Sound.play(&"shield_hit", hit.position, -4.0, 0.15)
	Battle.current.effects.flare(hit.position, 0.9, PRISM, 0.12)
	var toward := (get_player_position() + Vector3.UP - hit.position).normalized()
	var spread := Vector3(randf_range(-1, 1), randf_range(-0.4, 0.6), randf_range(-1, 1)) * 0.13
	_fire(hit.position - hit.direction * 0.4, (toward + spread).normalized() * 19.0, 6.0, 0.14)


## Die Platten klappen auf, das Glas glüht aus.
func _cool_down() -> void:
	stop()
	_set_mirroring(false)
	glow = HOT
	_flap_goal = 1.0
	crouch = 0.9
	lean = -0.18
	set_arms(_mirror(Vector3(2.0, 0.9, -1.6), 0), Vector3(2.0, 0.9, -1.6), 4.0)
	for zone in _coolers:
		zone.set_active(true)
	set_open(_coolers, true, COOLING)
	Sound.play(&"flame", global_position, 3.0)
	var until := _time + 5.0 - phase * 0.35
	while _time < until:
		if randf() < 0.13:
			Battle.current.effects.smoke(_at("Cooler%d" % (randi() % 2)) + Vector3.UP * 0.4, 1.4, Color(0.8, 0.7, 0.68, 0.4))
		await ticked
	_close()
	rest_arms()
	await wait(0.35)


func _close() -> void:
	glow = PRISM
	_flap_goal = 0.0
	crouch = 0.0
	set_open(_coolers, false, 0.0)
	for zone in _coolers:
		zone.set_active(false)


# --- Angriffe des Kriegers ----------------------------------------------------

func _blade_dance() -> void:
	await approach(5.6, 2.0, 1.5)
	for k in 2 + mini(phase, 1):
		await arm_sweep(k % 2, 6.8, 21.0)
		if phase > 0:
			fan(global_position + Vector3.UP * 1.4 + get_forward() * 2.0, 5, 0.9, 17.0, 9.0, 0.2)


## Schnitte in die Luft, aus denen Glasscherben fliegen.
func _shard_waves(count: int) -> void:
	stop()
	for k in count:
		var side := k % 2
		arm_goal[side] = _mirror(Vector3(3.2, 5.6, 0.6), side)
		arm_rate = 8.0
		twist = -0.6 if side == 1 else 0.6
		await _aim_for(0.42)
		arm_goal[side] = _mirror(Vector3(-1.6, 2.2, -3.4), side)
		arm_rate = 20.0
		twist = -twist
		Sound.play(&"swing", global_position, 1.0)
		await wait(0.1)
		fan(global_position + Vector3.UP * 1.5 + get_forward() * 2.0, 7 + phase, 1.3, 16.0, 10.0, 0.24)
		await _aim_for(0.25)
	rest_arms()


## Splitter stürzen von der Decke.
func _shard_rain() -> void:
	stop()
	set_arms(_mirror(Vector3(1.6, 7.6, -0.6), 0), Vector3(1.6, 7.6, -0.6), 6.0)
	await charge_up(0.7)
	await bombard(3 + phase, 4 + phase, 2.0, 0.95, 0.5, 17.0)
	rest_arms()


## Gleitet mit vorgestreckten Klingen durch die Halle, die Spur bleibt glühend zurück.
func _glide() -> void:
	set_arms(_mirror(Vector3(1.0, 3.6, -2.6), 0), Vector3(1.0, 3.6, -2.6), 8.0)
	for k in 1 + mini(phase, 1):
		var from := global_position
		await rush(20.0 + phase, 24.0, 0.65, 26.0)
		var way := global_position - from
		for n in 5:
			GroundFire.spawn(_on_ground(from + way * (n + 0.5) / 5.0), 1.5, 3.6, 7.0, HOT)
		await track(0.25)
	rest_arms()


func _prism_burst() -> void:
	stop()
	set_arms(_mirror(Vector3(4.0, 5.4, 0.0), 0), Vector3(4.0, 5.4, 0.0), 6.0)
	await charge_up(0.7)
	for k in 3:
		burst(global_position + Vector3.UP * 3.4, 18, 11.0, 10.0, k * 0.17)
		await _aim_for(0.5)
	rest_arms()


func _animate(delta: float) -> void:
	super(delta)
	_flap = lerpf(_flap, _flap_goal, 1.0 - exp(-9.0 * delta))
	for k in 2:
		model.part("Flap%d" % k).rotation.y = (-1.0 if k == 0 else 1.0) * _flap * 2.1

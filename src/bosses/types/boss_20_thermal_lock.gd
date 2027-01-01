extends MechBoss
## Level 20, Hauptboss: Thermalsperre. Kämpft abwechselnd mit Feuer und mit Energie. Der
## Schild hält alles ab, was von vorn kommt. Nur zum Abkühlen öffnet sie die Schutzplatten.

const ARMORED := 0.35
const COOLING := 2.1
const FIRE := Color(1.0, 0.42, 0.08)
const ENERGY := Color(0.35, 0.75, 1.0)

## Der Schild am linken Arm fängt Treffer ab.
class Guard extends HitZone:
	func take_hit(hit: Hit) -> bool:
		Sound.play(&"shield_hit", hit.position, -7.0, 0.15)
		Battle.current.effects.sparks(hit.position, -hit.direction, Color(1.0, 0.8, 0.5), 0.4)
		return false

var _hearts: Array[HitZone] = []
var _is_burning := true
var _open := 0.0
var _open_goal := 0.0
var _mace_goal := Vector3.UP
var _mace_now := Vector3.UP
var _mace_rate := 5.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/thermal_lock.scn")


func _setup() -> void:
	display_name = "THERMALSPERRE"
	epithet = "Bis hierher reicht die Welt der Menschen"
	glow = FIRE
	speed = 3.0
	turn_rate = 1.8
	body_radius = 2.8
	aim_height = 7.0
	hip_height = 4.7
	shoulder = Vector3(2.9, 3.5, 0.0)
	rest_pose = Vector3(3.8, 5.2, -2.2)
	build_rig(Vector2(2.5, 2.6), Vector2(2.6, 2.7), 1.2, 1.9, 0.72)
	add_weak_point("Torso", 0.95, Vector3(0, 2.4, -1.5), 0.75)
	add_zone("Torso", Vector3(4.6, 3.4, 2.5), Vector3(0, 2.3, 0.1), ARMORED)
	add_zone("Head", Vector3(1.4, 1.6, 1.5), Vector3(0, 0.5, 0), 0.6)
	add_zone("Body", Vector3(3.2, 2.6, 2.2), Vector3(0, -0.8, 0), ARMORED)
	for k in 2:
		var zone := HitZone.box(self, Vector3(1.4, 2.0, 1.0), 0.0)
		model.part("Heart%d" % k).add_child(zone)
		zone.set_active(false)
		_hearts.append(zone)
	var guard := Guard.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.8, 4.4, 0.6)
	guard.setup(self, shape)
	model.part("Shield").add_child(guard)


func _get_toughness() -> float:
	return 1.0


func _calm() -> void:
	super()
	_close_plates()
	_rest_mace()


func _fight() -> void:
	await _change_mode()
	if phase > 0:
		await leap_to_player(6.0, 1.0, 4.0, 24.0)
	await approach(10.0, 1.6)
	var rounds := 2 if phase < 2 else 3
	for k in rounds:
		if _is_burning:
			await _attack_with_fire()
		else:
			await _attack_with_energy()
		await track(0.25)
	if phase == 2:
		await _change_mode()
		if _is_burning:
			await _attack_with_fire()
		else:
			await _attack_with_energy()
	await _cool_down()


## Wechselt zwischen Feuer und Energie. Die Farbe verrät, was kommt.
func _change_mode() -> void:
	_is_burning = not _is_burning
	glow = FIRE if _is_burning else ENERGY
	model.set_tint(Color(glow, 1.0))
	Sound.play(&"flame" if _is_burning else &"charge", global_position, 4.0)
	Battle.current.effects.warp(_at("Core"), glow, 4.0)
	Battle.current.effects.wave(Vector3(global_position.x, arena.y + 0.1, global_position.z), 7.0, 0.5, glow)
	await charge_up(0.55)


func _attack_with_fire() -> void:
	match randi() % 3:
		0:
			await _mace_slam()
		1:
			await _flame_wall()
		2:
			await _shield_charge()


func _attack_with_energy() -> void:
	match randi() % 3:
		0:
			await sweep_beam("Core", 2.2, 1.9 - phase * 0.15, 20.0)
		1:
			await _pulses(3 + phase)
		2:
			await _staff_storm(2 + phase)


# --- Feuer --------------------------------------------------------------------

## Der Kolben kracht herunter, Feuerspuren laufen auf die Figur zu und brennen nach.
func _mace_slam() -> void:
	stop()
	set_arms(_arm_now[0], Vector3(2.2, 10.6, 0.6), 6.0)
	_mace_goal = Vector3(0.15, 0.95, 0.35).normalized()
	lean = 0.18
	await charge_up(0.95 - phase * 0.1)
	var at := _on_ground(global_position + get_forward() * 6.6)
	Battle.current.effects.mark(at, 3.6, 0.28, glow)
	await wait(0.16)
	set_arms(_mirror(rest_pose, 0), Vector3(1.4, 4.4, -4.0), 24.0)
	_mace_rate = 24.0
	_mace_goal = Vector3(-0.1, -0.35, -1.0).normalized()
	lean = -0.35
	crouch = 0.7
	Sound.play(&"swing", global_position, 4.0)
	await wait(0.13)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 3.8, 28.0, 14.0)
	quake(at, 16.0, 12.0)
	GroundFire.spawn(at, 3.0, 4.0, 7.0, glow)
	for turn: float in ([0.0] if phase == 0 else [-0.45, 0.0, 0.45]):
		eruption(at, 8, 1.8, 16.0, 2.6, turn)
	await wait(0.75)
	crouch = 0.0
	rest_arms()
	_rest_mace()


## Fegt eine Feuerwand vor sich her. Zur Seite ausweichen oder zurück.
func _flame_wall() -> void:
	stop()
	twist = -0.6
	set_arms(_mirror(rest_pose, 0), Vector3(5.0, 4.6, 0.4), 6.0)
	_mace_goal = Vector3(0.9, -0.1, -0.2).normalized()
	await charge_up(0.8)
	twist = 0.6
	_mace_rate = 12.0
	var start := _time
	var seconds := 1.0
	var next := 0.0
	Sound.play(&"flame", global_position, 5.0)
	while _time < start + seconds:
		var t := (_time - start) / seconds
		var angle := lerpf(1.15, -1.15, t)
		var out := Vector3(sin(angle), 0, -cos(angle))
		_mace_goal = (out + Vector3.DOWN * 0.25).normalized()
		set_arms(_mirror(rest_pose, 0), out * 3.4 + Vector3(0, 4.4, 0), 20.0)
		if _time > next:
			next = _time + 0.13 - phase * 0.015
			var way := model.global_basis * out
			for ring: float in [6.5, 10.5, 14.5]:
				strike(global_position + way * (ring + randf_range(-0.8, 0.8)), 1.8, 0.5, 14.0, 1.8)
		await ticked
	rest_arms()
	_rest_mace()
	await wait(0.4)


## Stürmt hinter dem Schild her.
func _shield_charge() -> void:
	arm_goal[0] = _mirror(Vector3(1.0, 5.4, -3.2), 0)
	arm_rate = 8.0
	for k in 1 + mini(phase, 1):
		await rush(15.5 + phase, 25.0, 0.75, 26.0)
		quake(global_position, 14.0, 12.0)
	rest_arms()


# --- Energie ------------------------------------------------------------------

func _pulses(count: int) -> void:
	stop()
	set_arms(_mirror(Vector3(4.8, 6.4, 0.0), 0), Vector3(4.8, 6.4, 0.0), 5.0)
	await charge_up(0.6)
	for k in count:
		burst(_at("Core"), 16 + phase * 3, 11.5, 10.0, k * 0.2)
		if k % 2 == 1:
			quake(global_position, 14.0, 13.0)
		await _aim_for(0.5)
	rest_arms()


## Rammt den Stab auf und ruft Blitze herab.
func _staff_storm(waves: int) -> void:
	stop()
	set_arms(_mirror(rest_pose, 0), Vector3(3.0, 8.2, -2.6), 7.0)
	await charge_up(0.6)
	set_arms(_mirror(rest_pose, 0), Vector3(3.0, 5.6, -2.8), 20.0)
	await wait(0.12)
	quake(global_position + get_forward() * 2.0, 15.0, 13.0)
	for k in 3:
		Battle.current.effects.lightning(_at("Mace") + Vector3.UP * 6.0, _at("Mace") + Vector3(randf_range(-4, 4), 9.0, randf_range(-4, 4)), glow, 0.08, 0.3)
	await bombard(waves + 1, 4, 2.2, 0.95, 0.5, 17.0)
	rest_arms()


# --- Abkühlen -----------------------------------------------------------------

## Kniet nieder, die Schutzplatten klappen auf und Hitze strömt aus.
func _cool_down() -> void:
	stop()
	glow = FIRE
	model.set_tint(Color(1.0, 0.7, 0.35, 1.0))
	_open_goal = 1.0
	crouch = 1.6
	lean = 0.12
	set_arms(_mirror(Vector3(5.6, 3.2, -0.4), 0), Vector3(3.6, 5.0, -2.6), 4.0)
	for zone in _hearts:
		zone.set_active(true)
	set_open(_hearts, true, COOLING)
	Sound.play(&"flame", global_position, 5.0)
	var until := _time + 5.6 - phase * 0.35
	while _time < until:
		if randf() < 0.14:
			Battle.current.effects.smoke(_at("Heart%d" % (randi() % 2)) + get_forward() * 0.5, 1.8, Color(0.85, 0.7, 0.6, 0.5))
		await ticked
	_close_plates()
	crouch = 0.0
	rest_arms()
	await wait(0.5)


func _close_plates() -> void:
	_open_goal = 0.0
	set_open(_hearts, false, 0.0)
	for zone in _hearts:
		zone.set_active(false)


func _rest_mace() -> void:
	_mace_rate = 5.0
	_mace_goal = Vector3.UP


func _animate(delta: float) -> void:
	super(delta)
	_mace_now = _mace_now.lerp(_mace_goal, 1.0 - exp(-_mace_rate * delta))
	if _mace_now.length() < 0.1:
		_mace_now = Vector3.FORWARD * 0.2
	var up := _mace_now.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.UP).normalized()
	model.part("Mace").transform = Transform3D(Basis(side, up, side.cross(up)), model.part("Arm1Foot").transform * Vector3(0, -0.8, -0.2))
	# Der Schild sitzt am Unterarm und zeigt immer nach vorn, beim Kühlen zur Seite.
	var lower := model.part("Arm0Lower")
	var turn := Basis(Vector3.UP, _open * 1.3) * Basis(Vector3.RIGHT, -0.08)
	model.part("Shield").transform = Transform3D(turn, lower.transform * Vector3(0, -1.7, 0) + turn * Vector3(0.2, 0.2, -0.95))
	_open = lerpf(_open, _open_goal, 1.0 - exp(-7.0 * delta))
	for k in 2:
		model.part("Plate%d" % k).rotation.y = (1.0 if k == 0 else -1.0) * _open * 2.2
		var mesh: MeshInstance3D = model.part("Heart%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _open * (2.6 + sin(_time * 7.0) * 0.6))

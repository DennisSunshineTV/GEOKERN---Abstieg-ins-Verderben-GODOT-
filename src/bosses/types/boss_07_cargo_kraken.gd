extends SpiderBoss
## Level 7: Lastenkrake. Acht Arme, von denen immer nur einer sein Gelenk zeigt. Nach
## jedem zweiten zerstörten Arm sackt sie ab und ihre Kanzel liegt frei.

const CONTAINER := preload("res://src/bosses/models/cargo_container.scn")
const CONTAINER_SIZE := Vector3(2.3, 2.3, 4.6)
const ARMS := 8
## Anteil der Lebenspunkte, den ein Arm aushält.
const ARM_SHARE := 0.062
const CABIN_OPEN := 2.2

## Gelenk eines Arms. Nur das leuchtende lässt sich zerstören.
class Joint extends HitZone:
	var index := 0

	func take_hit(hit: Hit) -> bool:
		if target.get(&"_active") != index:
			Sound.play(&"shield_hit", hit.position, -8.0, 0.15)
			return false
		var was_hurt := super(hit)
		if was_hurt:
			target.call(&"_wear_arm", hit.damage)
		return was_hurt

var _active := -1
var _arm_life := 0.0
var _is_broken: Array[bool] = []
## Arme, die gerade etwas anderes tun als laufen: Nummer -> Zielpunkt im Modell.
var _busy: Dictionary[int, Vector3] = {}
var _tips: Array[Vector3] = []
var _cabin: Array[HitZone] = []
var _cargo: ThrownCargo
var _needs_rest := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/cargo_kraken.scn")


func _setup() -> void:
	display_name = "LASTENKRAKE"
	epithet = "Acht Hände, keine Pause"
	speed = 3.4
	turn_rate = 2.0
	body_radius = 2.2
	aim_height = 3.2
	ride_height = 3.3
	build_legs(ARMS, 2.7, 3.6, Vector2(1.3, 1.5), Vector2(4.3, 4.3), 0.25, 25.0, 155.0)
	for leg in walker.legs:
		leg.pole = Vector3(leg.home.x * 0.12, 1.6, leg.home.z * 0.12)
	_cabin.append(add_weak_point("Body", 1.15, Vector3(0, 0.1, -0.9), 0.3))
	add_zone("Body", Vector3(3.2, 1.9, 3.4), Vector3(0, 0.2, 0.9), 0.25)
	for k in ARMS:
		var joint := Joint.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.75
		joint.setup(self, shape)
		joint.multiplier = 1.5
		joint.is_weak_point = true
		joint.index = k
		model.part("Leg%dLower" % k).add_child(joint)
		_is_broken.append(false)
		_tips.append(Vector3.ZERO)
	_close_cabin()


func get_aim_position() -> Vector3:
	return _at("Leg%dLower" % _active) if _active >= 0 and _open_zones.is_empty() else super()


func _calm() -> void:
	super()
	_busy.clear()
	_close_cabin()
	if is_instance_valid(_cargo):
		_cargo.throw_to(_on_ground(_cargo.global_position), 0.6, 2.4, 10.0, 0.5)
		_cargo = null


func _fight() -> void:
	if _needs_rest:
		await _collapse()
	if _count_arms() == 0:
		await _last_stand()
		return
	if _active < 0:
		_choose_arm()
	await approach(11.0, 1.4)
	match randi() % 4:
		0, 1:
			for k in 2 + phase:
				await _throw_container()
				if _needs_rest:
					return
		2:
			for k in 3 + phase:
				await _stab()
				if _needs_rest:
					return
		3:
			await stomp(1 + phase, 16.0)
	if phase > 0 and not _needs_rest:
		await _container_rain(3 + phase * 2)
	await track(0.6)


# --- Arme ---------------------------------------------------------------------

func _count_arms() -> int:
	return _is_broken.count(false)


## Der nächste Arm leuchtet auf: der, der der Figur am nächsten steht.
func _choose_arm() -> void:
	var best := -1
	for k in ARMS:
		if not _is_broken[k] and (best < 0 or _at("Leg%dLower" % k).distance_to(get_player_position()) < _at("Leg%dLower" % best).distance_to(get_player_position())):
			best = k
	_active = best
	_arm_life = health.max_health * ARM_SHARE
	if best >= 0:
		Battle.current.effects.flare(_at("Leg%dLower" % best), 1.8, glow, 0.4)
		Sound.play(&"beep", _at("Leg%dLower" % best))
	_tint_arms()


func _wear_arm(damage: float) -> void:
	_arm_life -= damage
	if _arm_life > 0.0 or _active < 0:
		return
	var at := _at("Leg%dLower" % _active)
	_is_broken[_active] = true
	_busy.erase(_active)
	Battle.current.effects.explosion(at, 2.2, glow)
	Battle.current.effects.debris(at, Color(0.5, 0.38, 0.12), 1.8)
	Battle.current.shake_at(at, 0.5)
	Sound.play(&"destroyed", at, 3.0)
	_active = -1
	if _count_arms() % 2 == 0:
		_needs_rest = true
	else:
		_choose_arm()
	_tint_arms()


func _tint_arms() -> void:
	for k in ARMS:
		for piece: String in ["Upper", "Lower"]:
			var mesh: MeshInstance3D = model.part("Leg%d%s" % [k, piece]).get_child(0)
			mesh.set_instance_shader_parameter(&"glow_tint", Color(1.0, 0.25, 0.05, 1.0) if k == _active else Color(0.09, 0.08, 0.07, 0.95))


# --- Angriffe -----------------------------------------------------------------

## Hebt einen Container mit einem freien Arm und wirft ihn.
func _throw_container() -> void:
	var arm := _pick_arm()
	if arm < 0:
		return
	var side := signf(walker.legs[arm].home.x)
	_tips[arm] = _foot_of(arm)
	_busy[arm] = Vector3(side * 5.0, 1.2, -2.5)
	await _aim_for(0.35)
	_cargo = ThrownCargo.create(self, CONTAINER, CONTAINER_SIZE, model.part("Leg%dFoot" % arm), Transform3D(Basis(), Vector3(0, -1.4, 0)))
	Battle.current.effects.sparks(_at("Leg%dFoot" % arm), Vector3.UP, glow, 1.0)
	Sound.play(&"crate_break", _at("Leg%dFoot" % arm))
	_busy[arm] = Vector3(side * 1.6, 8.2, -0.6)
	await _aim_for(0.6 - phase * 0.08)
	var goal := _in_arena(get_player_position() + get_player().velocity * 0.45, 2.5)
	_busy[arm] = Vector3(side * 0.8, 6.4, -4.6)
	Sound.play(&"swing", global_position, 3.0)
	await wait(0.14)
	if is_instance_valid(_cargo):
		_cargo.throw_to(goal, 0.85, 3.3, 23.0, 3.0)
	_cargo = null
	await wait(0.3)
	_busy.erase(arm)


## Sticht mit einem Vorderarm auf die Stelle, an der die Figur steht.
func _stab() -> void:
	var arm := _pick_arm()
	if arm < 0:
		return
	_tips[arm] = _foot_of(arm)
	_busy[arm] = Vector3(signf(walker.legs[arm].home.x) * 1.8, 7.8, -2.5)
	await _aim_for(0.42)
	var at := global_position + (get_player_position() - global_position).limit_length(9.5)
	at.y = arena.y
	Battle.current.effects.mark(at, 2.0, 0.34, glow)
	await wait(0.26)
	_busy[arm] = model.global_transform.affine_inverse() * (at + Vector3.UP * 0.4)
	await wait(0.1)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, 2.0, 21.0, 10.0)
	Battle.current.effects.debris(at, Color(0.3, 0.28, 0.25), 1.1)
	Battle.current.shake_at(at, 0.3)
	Sound.play(&"slam", at, -3.0)
	await wait(0.22)
	_busy.erase(arm)


## Die Kräne der Halle lassen Container fallen.
func _container_rain(count: int) -> void:
	for k in count:
		var spread := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 10.0)
		var spot := _in_arena(get_player_position() + (spread if k else Vector3.ZERO), 2.5)
		var cargo := ThrownCargo.create(self, CONTAINER, CONTAINER_SIZE)
		cargo.drop(spot, 24.0, 1.35, 3.0, 20.0)
		await _aim_for(0.28)


## Ein vorderer, heiler Arm, der nicht gerade verwundbar ist.
func _pick_arm() -> int:
	var options: Array[int] = []
	for k in [0, 1, 2, 3]:
		if not _is_broken[k] and k != _active and not _busy.has(k):
			options.append(k)
	if options.is_empty():
		for k in ARMS:
			if not _is_broken[k] and not _busy.has(k):
				options.append(k)
	return options.pick_random() if not options.is_empty() else -1


# --- Kanzel -------------------------------------------------------------------

## Nach zwei verlorenen Armen verliert sie kurz den Halt.
func _collapse() -> void:
	_needs_rest = false
	stop()
	crouch = ride_height - 1.6
	lean = -0.18
	Battle.current.shake_at(global_position, 0.6)
	Sound.play(&"slam", global_position, 2.0)
	set_open(_cabin, true, CABIN_OPEN)
	var until := _time + 4.6 - phase * 0.3
	while _time < until:
		if randf() < 0.1:
			Battle.current.effects.sparks(_at("Body"), Vector3.UP, glow, 1.4)
		await ticked
	_close_cabin()
	crouch = 0.0
	lean = 0.0
	if _count_arms() > 0:
		_choose_arm()
		await roar()


## Ohne Arme bleibt nur die Kanzel: offen, aber wütend.
func _last_stand() -> void:
	stop()
	crouch = ride_height - 1.5
	set_open(_cabin, true, CABIN_OPEN)
	await spiral("Body", 3, 3.0, 0.12, 10.0, 8.0)
	await _container_rain(5)


func _close_cabin() -> void:
	set_open(_cabin, false, 0.3)


# --- Darstellung --------------------------------------------------------------

func _foot_of(arm: int) -> Vector3:
	return model.part("Leg%dFoot" % arm).position


func _animate(delta: float) -> void:
	super(delta)
	var body := model.part("Body")
	for k in ARMS:
		var leg := walker.legs[k]
		var out := Vector3(leg.home.x, 0, leg.home.z).normalized()
		if _is_broken[k]:
			# Schlaff am Boden, das Gelenk ist abgeknickt.
			var rest := out * 5.2 + Vector3.UP * 0.2
			_tips[k] = _tips[k].lerp(rest, 1.0 - exp(-5.0 * delta))
			leg.limb.solve(body.transform * leg.hip, _tips[k], out * 0.8 + Vector3.DOWN * 0.1)
		elif _busy.has(k):
			_tips[k] = _tips[k].lerp(_busy[k], 1.0 - exp(-13.0 * delta))
			leg.limb.solve(body.transform * leg.hip, _tips[k], out * 0.6 + Vector3.UP)
			leg.limb.align_foot()
		else:
			_tips[k] = leg.limb.foot.position

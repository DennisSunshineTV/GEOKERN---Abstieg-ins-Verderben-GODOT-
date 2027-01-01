extends Boss
## Level 29: Hitzefresser. Saugt Wärme aus den Türmen der Halle. Je heißer er wird, desto
## härter schlägt er zu und desto weiter fahren seine Kühlrippen aus. Fällt ein Turm,
## während er daraus trinkt, überhitzt er auf der Stelle.

const TOWER := preload("res://src/bosses/models/heat_tower.scn")
const COLD := Color(1.0, 0.30, 0.06)
const HOT := Color(1.0, 0.72, 0.30)

var _arms: ArmRig
var _fins: Array[HitZone] = []
var _towers: Array[BossDevice] = []
var _heat := 0.15
var _heat_shown := 0.15
var _is_drinking := false
var _is_choking := false
var _restore_at := 0.0
var _lean := 0.0
var _lean_now := 0.0
var _next_puff := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/heat_eater.scn")


func _setup() -> void:
	display_name = "HITZEFRESSER"
	epithet = "Satt ist er nie"
	glow = COLD
	speed = 3.0
	turn_rate = 2.2
	body_radius = 2.8
	aim_height = 5.4
	_arms = ArmRig.new(model, 2.5, 2.7, Vector3(2.5, 5.1, 0.0), Vector3(4.2, 2.9, -1.4))
	add_zone("Body", Vector3(3.2, 3.4, 2.2), Vector3(0, 1.9, 0.1), 0.45)
	add_zone("Base", Vector3(4.8, 1.4, 4.8), Vector3(0, 0.8, 0), 0.3)
	for k in 3:
		_fins.append(add_weak_point("Fin%d" % k, 0.95, Vector3.ZERO, 0.6))
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0) * arena_radius * 0.72
		var tower := BossDevice.create(self, TOWER, _on_ground(arena + out), Vector2(1.15, 6.0), 210.0, Color(1.0, 0.45, 0.1))
		tower.broken.connect(_on_tower_broken)
		Battle.current.add_child(tower)
		_towers.append(tower)


func begin_fight() -> void:
	super()
	for tower in _towers:
		tower.restore()


func _calm() -> void:
	super()
	_arms.relax()
	_is_drinking = false
	_is_choking = false
	_lean = 0.0


func _fight() -> void:
	if phase == 1:
		await encircle(1)
	elif phase == 2:
		await encircle(1)
		await spiral("Mouth", 4, 2.6)
	if _count_towers() == 0 and _time >= _restore_at:
		await _light_towers()
	if _count_towers() > 0:
		await _drink()
	else:
		# Ohne Türme verbrennt er seine eigene Glut.
		_heat = minf(_heat + 0.3, 1.0)
		await charge_up(0.8)
	if _is_choking:
		await _overheat()
		return
	for k in 2 + mini(phase, 1):
		await _hot_attack()
		_heat = maxf(_heat - 0.12, 0.1)
		await track(0.3)
	if _heat > 0.72:
		await _nova()


func _hot_attack() -> void:
	match randi() % 4:
		0:
			await _press(randi() % 2)
		1:
			await _breath()
		2:
			await _double_press()
		3:
			await _fire_lanes()


# --- Wärme --------------------------------------------------------------------

func _count_towers() -> int:
	return _towers.reduce(func(sum: int, item: BossDevice) -> int: return sum + int(item.is_active), 0)


func _light_towers() -> void:
	stop()
	await charge_up(0.7)
	for tower in _towers:
		tower.restore()
		Battle.current.effects.beam(_at("Mouth"), tower.get_top(), glow, 0.12, 0.4)
		await wait(0.12)


## Zieht Glut aus allen Türmen, die noch brennen. Das dauert, und so lange steht er still.
func _drink() -> void:
	var target := _towers[0]
	for tower in _towers:
		if tower.is_active and (not target.is_active or tower.global_position.distance_to(global_position) < target.global_position.distance_to(global_position)):
			target = tower
	var limit := _time + 2.2
	while _time < limit and target.is_active and (target.global_position - global_position).length() > 11.0:
		var way := ((target.global_position - global_position) * Vector3(1, 0, 1)).normalized()
		turn_to(way)
		move(way, 1.5)
		await ticked
	stop()
	_is_drinking = true
	_lean = 0.16
	for side in 2:
		_arms.reach(side, Vector3(4.6, 6.0, -1.8), 4.0)
	Sound.play(&"beam", global_position, 1.0)
	var until := _time + 3.6 - phase * 0.3
	while _time < until and not _is_choking and _heat < 1.0:
		for tower in _towers:
			if tower.is_active:
				_heat = minf(_heat + get_physics_process_delta_time() * (0.075 + phase * 0.012), 1.0)
				Battle.current.effects.beam(tower.get_top(), _at("Mouth"), glow, 0.07 + 0.05 * _heat, 0.05)
		turn_to(get_player_direction(), 1.2)
		await ticked
	_is_drinking = false
	_lean = 0.0
	_arms.relax()


func _on_tower_broken(_tower: BossDevice) -> void:
	if _count_towers() == 0:
		_restore_at = _time + 14.0
	if _is_drinking:
		_heat = 1.0
		_is_choking = true


## Verschluckt sich: Alle Rippen stehen offen, er kippt nach vorn.
func _overheat() -> void:
	stop()
	_is_choking = false
	_heat = 1.0
	_lean = -0.32
	for side in 2:
		_arms.reach(side, Vector3(3.6, 1.2, -2.6), 6.0)
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.effects.explosion(get_aim_position(), 3.4, glow)
	set_open(_fins, true, 2.3)
	var until := _time + 5.6 - phase * 0.4
	while _time < until:
		if randf() < 0.16:
			Battle.current.effects.smoke(_at("Fin%d" % (randi() % 3)), 1.8, Color(0.5, 0.42, 0.38, 0.5))
		await ticked
	set_open(_fins, false, 1.0)
	_heat = 0.1
	_lean = 0.0
	_arms.relax()
	await wait(0.4)


# --- Angriffe mit Hitze -------------------------------------------------------

## Ein Pressarm kracht auf die Stelle der Figur. Heiß lässt er Feuer zurück.
func _press(side: int) -> void:
	await approach(9.0, 1.6)
	stop()
	_arms.reach(side, Vector3(3.6, 9.0, 0.4), 7.0)
	await charge_up(0.72 - phase * 0.06)
	var offset := (get_player_position() + get_player().velocity * 0.25 - global_position) * Vector3(1, 0, 1)
	var at := _on_ground(global_position + offset.limit_length(6.6))
	Battle.current.effects.mark(at, 3.0, 0.3, glow)
	await wait(0.2)
	_arms.aim(side, model.global_transform.affine_inverse() * (at + Vector3.UP * 1.8), 26.0)
	Sound.play(&"swing", global_position, 3.0)
	await wait(0.12)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.6, 3.0, 24.0, 13.0)
	quake(at, 14.0, 12.0)
	if _heat > 0.4:
		GroundFire.spawn(at, 2.8, 4.0, 7.0, glow)
	await wait(0.4)
	_arms.relax()


func _double_press() -> void:
	for k in 2:
		await _press(k)
	if _heat > 0.6:
		eruption(global_position, 9, 1.9, 16.0, 2.0)


## Glutatem im Fächer. Je heißer, desto dichter.
func _breath() -> void:
	stop()
	_lean = 0.2
	await charge_up(0.7)
	_lean = -0.12
	Sound.play(&"flame", global_position, 4.0)
	for k in 5 + phase * 2:
		fan(_at("Mouth"), 4 + roundi(_heat * 3.0), 0.8, 17.0, 9.0, 0.28)
		await track(0.24, 1.6)
	_lean = 0.0


func _fire_lanes() -> void:
	stop()
	for side in 2:
		_arms.reach(side, Vector3(5.4, 6.4, -0.6), 5.0)
	await charge_up(0.7)
	for k in 3 + roundi(_heat * 2.0):
		eruption(_on_ground(global_position), 10, 1.8, 15.0, 2.4, (k - (2.0 + roundi(_heat * 2.0)) * 0.5) * 0.5)
	await _aim_for(1.3)
	_arms.relax()


## Lässt die ganze Hitze auf einmal ab: Druckwellen und Glutringe. Danach ist er leer.
func _nova() -> void:
	stop()
	for side in 2:
		_arms.reach(side, Vector3(5.2, 8.0, 0.0), 5.0)
	Sound.play(&"roar", global_position, 3.0)
	await charge_up(1.2)
	for k in 2 + phase:
		quake(global_position, 16.0, 13.0)
		burst(_at("Mouth"), 16 + phase * 2, 11.0, 10.0, k * 0.19)
		_heat = maxf(_heat - 0.3, 0.0)
		await _aim_for(0.75)
	await _overheat()


func _animate(delta: float) -> void:
	_heat_shown = lerpf(_heat_shown, _heat, 1.0 - exp(-4.0 * delta))
	glow = COLD.lerp(HOT, _heat_shown)
	_lean_now = lerpf(_lean_now, _lean, 1.0 - exp(-6.0 * delta))
	model.part("Base").rotation.y += delta * (0.4 + _heat_shown * 2.4)
	var body := model.part("Body")
	body.position = Vector3(0, 2.75 + sin(_time * 2.0) * 0.05, 0)
	body.rotation.x = _lean_now
	_arms.update(delta, Transform3D(Basis(Vector3.RIGHT, _lean_now), Vector3.ZERO))
	# Die Rippen fahren mit der Hitze aus und werden zugleich verwundbarer.
	for k in 3:
		var out: Vector3 = [Vector3.LEFT, Vector3.RIGHT, Vector3.BACK][k]
		var foot: Vector3 = [Vector3(-1.5, 3.5, 0), Vector3(1.5, 3.5, 0), Vector3(0, 2.2, 1.1)][k]
		model.part("Fin%d" % k).position = foot + (out * 0.5 + Vector3.UP * (0.75 if k < 2 else 0.0)) * _heat_shown
		if _open_zones.is_empty():
			_fins[k].multiplier = lerpf(0.6, 1.9, _heat_shown)
			_fins[k].is_weak_point = _heat_shown > 0.45
		var mesh: MeshInstance3D = model.part("Fin%d" % k).get_child(0)
		mesh.set_instance_shader_parameter(&"charge", _heat_shown * (2.4 + sin(_time * 8.0) * 0.5))
	var oven: MeshInstance3D = model.part("Oven").get_child(0)
	oven.set_instance_shader_parameter(&"charge", _heat_shown * 2.6)
	if _time > _next_puff and _dying < 0.0:
		_next_puff = _time + lerpf(0.7, 0.14, _heat_shown)
		Battle.current.effects.smoke(_at("Stack%d" % (randi() % 2)), 1.3, Color(0.14, 0.12, 0.12, 0.6))

extends FloatBoss
## Level 15, Hauptboss: Archivar-Null. Solange Datensäulen laufen, schützt ihn ein Schild
## und sie schicken Kampfdrohnen. Sind alle abgeschaltet, bricht er zusammen.

const PILLAR := preload("res://src/bosses/models/data_pillar.scn")
const ARMORED := 0.6
const STUNNED := 1.9
const DATA := Color(0.15, 0.85, 0.95)

var _pillars: Array[BossDevice] = []
var _bubble: ShieldBubble
var _arms: ArmRig
var _chest: Array[HitZone] = []
var _is_shielded := false
var _next_drone := 0.0
var _lean := 0.0
var _lean_now := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/archivist.scn")


func _setup() -> void:
	display_name = "ARCHIVAR-NULL"
	epithet = "Er vergisst nichts. Er verzeiht nichts."
	glow = Color(1.0, 0.62, 0.2)
	speed = 3.8
	turn_rate = 2.2
	body_radius = 2.4
	aim_height = 0.0
	hover = 4.4
	_arms = ArmRig.new(model, 3.0, 3.2, Vector3(1.4, 2.85, 0), Vector3(4.3, 1.6, -2.4))
	_chest.append(add_weak_point("Torso", 0.75, Vector3(0, 2.15, -0.45), ARMORED * 1.4))
	add_zone("Torso", Vector3(2.8, 2.4, 1.4), Vector3(0, 2.1, 0.1), ARMORED)
	add_zone("Head", Vector3(1.0, 1.3, 1.1), Vector3(0, 0.35, 0), 1.0)
	add_zone("Body", Vector3(3.0, 3.8, 3.0), Vector3(0, -2.1, 0), 0.35)
	_bubble = ShieldBubble.new(Vector3(4.6, 5.4, 4.6), DATA)
	add_child(_bubble)
	for k in 4:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (k + 0.5) / 4.0) * arena_radius * 0.66
		var pillar := BossDevice.create(self, PILLAR, _on_ground(arena + out), Vector2(1.1, 5.0), 210.0, DATA)
		pillar.broken.connect(_on_pillar_broken)
		Battle.current.add_child(pillar)
		_pillars.append(pillar)


func _get_toughness() -> float:
	return 0.85


func take_hit(hit: Hit) -> bool:
	if _is_shielded:
		_bubble.flash()
	return super(hit)


func _calm() -> void:
	super()
	_lean = 0.0
	_arms.relax()
	_drop_shield()
	set_open(_chest, false, ARMORED * 1.4)


func _die() -> void:
	_drop_shield()
	super()


## Eine Runde: Säulen hochfahren, unter dem Schild kämpfen, zusammenbrechen, ungeschützt weiter.
func _fight() -> void:
	await _wake_pillars()
	if phase == 1:
		await minefield(8, 6.0)
	elif phase == 2:
		await encircle(2)
	while _is_shielded:
		await _attack()
		if _is_shielded:
			await circle(1.1, 13.0)
	await _collapse()
	var until := _time + 15.0
	while _time < until:
		await _attack()
		await circle(0.8, 11.0)


func _attack() -> void:
	match randi() % (4 if phase == 0 else 5):
		0:
			await _show_plates(3 + phase)
		1:
			await _point_at_player(3 + phase * 2)
		2:
			_lean = -0.12
			await sweep_beam("Eye", 2.0, 2.0 - phase * 0.2, 19.0)
			_lean = 0.0
		3:
			await _catalogue(3 + phase)
		4:
			await _purge()


# --- Säulen und Schild --------------------------------------------------------

func _wake_pillars() -> void:
	is_invulnerable = true
	_arms.reach(0, Vector3(3.4, 6.2, 0.4), 5.0)
	_arms.reach(1, Vector3(3.4, 6.2, 0.4), 5.0)
	await charge_up(0.9)
	var count := 2 + phase
	var turn := randi() % 4
	for k in count:
		var pillar := _pillars[(turn + k * (2 if count == 2 else 1)) % 4]
		pillar.restore()
		Battle.current.effects.beam(pillar.get_top(), get_aim_position(), DATA, 0.12, 0.5)
		await wait(0.3)
	_bubble.set_up(true)
	_is_shielded = true
	_next_drone = _time + 2.5
	_arms.relax()
	await wait(0.4)


func _count_pillars() -> int:
	return _pillars.reduce(func(sum: int, item: BossDevice) -> int: return sum + int(item.is_active), 0)


func _on_pillar_broken(pillar: BossDevice) -> void:
	Battle.current.effects.lightning(pillar.get_top(), get_aim_position(), DATA, 0.12, 0.3)
	if _count_pillars() == 0:
		_drop_shield()


func _drop_shield() -> void:
	for pillar in _pillars:
		if is_instance_valid(pillar) and pillar.is_active:
			pillar.shut_down()
	_bubble.set_up(false)
	if _is_shielded:
		_is_shielded = false
		is_invulnerable = false


## Ohne Säulen verliert er den Faden: Die Arme sinken, der Brustkern liegt offen.
func _collapse() -> void:
	is_invulnerable = false
	set_open(_chest, true, STUNNED)
	_lean = -0.42
	_arms.reach(0, Vector3(2.6, -2.6, -2.2), 3.0)
	_arms.reach(1, Vector3(2.6, -2.6, -2.2), 3.0)
	hover = 3.9
	var until := _time + 5.0 - phase * 0.4
	while _time < until:
		if randf() < 0.08:
			var at := get_aim_position()
			Battle.current.effects.lightning(at, at + Vector3(randf_range(-3, 3), randf_range(-2, 2), randf_range(-3, 3)), DATA, 0.04, 0.15)
		await ticked
	set_open(_chest, false, ARMORED * 1.4)
	_lean = 0.0
	hover = 4.4
	_arms.relax()
	await wait(0.4)


# --- Angriffe -----------------------------------------------------------------

## Hält abwechselnd leuchtende Datentafeln hoch, aus denen Geschosse brechen.
func _show_plates(count: int) -> void:
	for k in count:
		var side := k % 2
		_arms.reach(side, Vector3(3.4, 3.4, -3.4), 9.0)
		_arms.reach(1 - side, Vector3(4.6, 0.6, -1.0), 5.0)
		await _aim_for(0.42)
		var from := _at("Hand%d" % side)
		Battle.current.effects.warp(from, DATA, 2.0)
		fan(from, 7 + phase * 2, 1.1, 15.0, 10.0)
		await _aim_for(0.38)
	_arms.relax()


## Zeigt auf die Figur: Wo der Finger hinweist, schlägt gleich ein Strahl ein.
func _point_at_player(count: int) -> void:
	for k in count:
		var side := k % 2
		var at := _in_arena(get_player_position() + get_player().velocity * 0.35)
		var local := model.global_transform.affine_inverse() * at
		_arms.aim(side, (local - Vector3(0, 2.5, 0)).normalized() * 5.6 + Vector3(0, 2.5, 0), 12.0)
		Battle.current.effects.mark(at, 2.3, 0.62, glow)
		await _aim_for(0.62)
		Battle.current.effects.beam(_at("Hand%d" % side), at, glow, 0.3, 0.2)
		Battle.current.explode(Hit.Team.ENEMY, at + Vector3.UP * 0.4, 2.3, 18.0, glow)
	_arms.relax()


## Arbeitet die Arena zeilenweise ab. Zwischen den Einschlägen bleiben Lücken.
func _catalogue(rows: int) -> void:
	_arms.reach(0, Vector3(4.6, 4.2, -1.6), 6.0)
	_arms.reach(1, Vector3(4.6, 4.2, -1.6), 6.0)
	await charge_up(0.5)
	var along := get_player_direction().rotated(Vector3.UP, [0.0, PI * 0.5][randi() % 2])
	var across := along.cross(Vector3.UP)
	var center := get_player_position()
	for row in rows:
		var line := center + along * (row - rows * 0.5 + 0.5) * 4.6
		for k in range(-3, 4):
			var spot := line + across * (k * 5.2 + (2.6 if row % 2 else 0.0))
			if Vector2(spot.x - arena.x, spot.z - arena.z).length() < arena_radius - 1.5:
				strike(spot, 1.9, 0.95, 16.0)
		await _aim_for(0.42)
	_arms.relax()
	await _aim_for(0.6)


## Löscht alles um sich herum: mehrere Ringe, dazwischen eine Bodenwelle.
func _purge() -> void:
	_arms.reach(0, Vector3(5.4, 2.6, 0.4), 5.0)
	_arms.reach(1, Vector3(5.4, 2.6, 0.4), 5.0)
	await charge_up(0.7)
	for k in 2 + phase:
		burst(model.part("Halo").global_position, 16 + phase * 3, 10.5, 10.0, k * 0.2)
		if k % 2 == 1:
			quake(global_position, 14.0, 12.0)
		await _aim_for(0.55)
	_arms.relax()


func _physics_process(delta: float) -> void:
	super(delta)
	if not _is_shielded or _dying >= 0.0 or _time < _next_drone:
		return
	_next_drone = _time + 5.5 - phase * 0.8
	if _count_minions() >= 2 + phase:
		return
	var awake := _pillars.filter(func(item: BossDevice) -> bool: return item.is_active)
	if awake.is_empty():
		return
	var pillar: BossDevice = awake.pick_random()
	var inward := (arena - pillar.global_position).normalized()
	_add_minion(DroneEnemy, pillar.global_position + inward * 2.4 + Vector3.UP * 3.0)
	Battle.current.effects.beam(pillar.get_top(), pillar.global_position + inward * 2.4 + Vector3.UP * 3.0, DATA, 0.1, 0.3)


func _animate_parts(delta: float) -> void:
	_lean_now = lerpf(_lean_now, _lean, 1.0 - exp(-5.0 * delta))
	var body := model.part("Body")
	var torso := model.part("Torso")
	body.rotation.y = sin(_time * 0.7) * 0.05
	torso.rotation = Vector3(_lean_now + sin(_time * 1.1) * 0.02, sin(_time * 0.9) * 0.06, 0)
	model.part("Head").rotation = Vector3(-_lean_now * 0.4 - 0.12, sin(_time * 0.8) * 0.12, sin(_time * 0.6) * 0.08)
	model.part("Halo").rotation.y = _time * 0.5
	_arms.update(delta, body.transform * torso.transform)
	if _is_shielded and randf() < 0.35:
		for pillar in _pillars:
			if pillar.is_active and randf() < 0.5:
				Battle.current.effects.beam(pillar.get_top(), get_aim_position(), DATA, 0.03, 0.09)

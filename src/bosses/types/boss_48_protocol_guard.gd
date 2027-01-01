extends FloatBoss
## Level 48: Protokollwache. Sie startet Schutzprogramme, die den Raum mit virtuellen
## Schranken umbauen. Jedes Programm hat einen schwebenden Kern: Wer ihn zerstört, lässt
## das Programm abstürzen und legt die Wache für ein paar Sekunden lahm.

const CORE := preload("res://src/bosses/models/program_core.scn")
const GUARDED := 0.4
const EXPOSED := 1.9
const PROGRAM_TIME := 15.0
const ALARM := Color(1.0, 0.24, 0.12)
const NAMES: Array[String] = ["SPERRKREUZ", "SCHLEUSENGANG", "QUARANTÄNE"]
## Bahn des Programmkerns als Anteil des Arenaradius.
const CORE_ORBIT := 0.55

var _heart: Array[HitZone] = []
var _arms: ArmRig
var _small_arms: ArmRig
var _barriers: Array[HoloBarrier] = []
var _core: BossDevice
var _core_angle := 0.0
var _program := -1
var _program_start := 0.0
var _last_program := -1
var _has_crashed := false
var _has_explained := false
var _halo := 0.0
var _axis := Vector3.FORWARD
## Mitte, Drehung und Beginn des Rings im Programm „Quarantäne“.
var _ring_center := Vector3.INF
var _ring_turn := 0.0
var _ring_round := -1


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/protocol_guard.scn")


func _setup() -> void:
	display_name = "PROTOKOLLWACHE"
	epithet = "Zugriff verweigert"
	glow = Color(1.0, 0.56, 0.16)
	speed = 5.4
	turn_rate = 4.0
	body_radius = 1.5
	aim_height = 0.8
	hover = 4.1
	_arms = ArmRig.new(model, 1.6, 1.7, Vector3(1.15, 1.95, 0), Vector3(1.9, -0.6, -0.9))
	_small_arms = ArmRig.new(model, 1.28, 1.36, Vector3(0.75, 1.25, 0.1), Vector3(1.3, -0.9, 0.3), 2)
	_heart.append(add_weak_point("Core", 0.62, Vector3(0, 0, 0.2), GUARDED))
	_heart.append(add_zone("Torso", Vector3(2.2, 2.0, 1.1), Vector3(0, 1.2, 0), GUARDED))
	add_zone("Body", Vector3(1.6, 3.2, 1.6), Vector3(0, -1.2, 0), GUARDED)
	add_zone("Head", Vector3(0.8, 1.0, 0.8), Vector3(0, 0.35, 0), 0.7)
	_core = BossDevice.create(self, CORE, arena + Vector3.UP * 2.0, Vector2(1.05, 1.9), 150.0, ALARM)
	_core.broken.connect(_on_core_broken)
	Battle.current.add_child(_core)
	# Der Kern schwebt, er steht niemandem im Weg.
	_core.obstacle.collision_layer = 0
	_core.visible = false


func _calm() -> void:
	super()
	_end_program()
	_arms.relax()
	_small_arms.relax()
	set_open(_heart, false, GUARDED)


func _die() -> void:
	_end_program()
	super()


func _enter_phase() -> void:
	await roar()
	await summon([DroneEnemy, DroneEnemy, TurretEnemy], 1 + phase)


func _fight() -> void:
	if _has_crashed:
		await _reboot()
	if phase == 1:
		await encircle(1)
	elif phase == 2:
		await encircle(2)
		for k in 3:
			burst(global_position, 20, 11.0, 9.0, k * 0.16)
			await track(0.5)
	await _start_program()
	while _program >= 0 and _time < _program_start + PROGRAM_TIME:
		match randi() % 3:
			0:
				await _blades()
			1:
				await _aimed()
			2:
				await _data_rain()
		await circle(0.9, 12.0)
	_end_program()
	await _blades()
	await track(1.0)


# --- Schutzprogramme ---------------------------------------------------------------

func _start_program() -> void:
	stop()
	var next := randi() % NAMES.size()
	while next == _last_program:
		next = randi() % NAMES.size()
	_last_program = next
	_arms.reach(0, Vector3(1.6, 3.6, -0.6), 5.0)
	_arms.reach(1, Vector3(1.6, 3.6, -0.6), 5.0)
	Sound.play(&"hack_start", global_position, 4.0)
	announce("Schutzprogramm: %s" % NAMES[next], "Zerstöre den roten Programmkern" if not _has_explained else "Zerstöre den Programmkern")
	_has_explained = true
	await charge_up(1.0)
	_program = next
	_program_start = _time
	_ring_round = -1
	_axis = Vector3.FORWARD.rotated(Vector3.UP, facing)
	match next:
		0:
			_build_cross()
		1:
			_build_corridor()
		2:
			_build_quarantine()
	_core.visible = true
	_core_angle = facing + PI
	_core.restore()
	Sound.play(&"barrier_on", arena, 3.0)
	_arms.relax()


func _end_program() -> void:
	_program = -1
	for barrier in _barriers:
		if is_instance_valid(barrier):
			barrier.dissolve()
	_barriers.clear()
	if is_instance_valid(_core):
		_core.shut_down()
		_core.visible = false


func _add_barrier(size: Vector2, warn := 1.2) -> HoloBarrier:
	var barrier := HoloBarrier.create(size, warn)
	Battle.current.add_child(barrier)
	_barriers.append(barrier)
	return barrier


## Vier Flügel drehen sich um die Mitte. Jeder hat einen Durchgang.
func _build_cross() -> void:
	for k in 4:
		var gap := arena_radius * (0.42 if k % 2 == 0 else 0.66)
		_add_barrier(Vector2(gap - 5.4, 2.6))
		_add_barrier(Vector2(arena_radius - gap - 2.8, 2.6))
	_move_barriers()


## Schleusentore fahren quer durch die Arena, die Öffnungen liegen versetzt.
func _build_corridor() -> void:
	for k in 3:
		_add_barrier(Vector2(arena_radius * 2.0, 2.6))
		_add_barrier(Vector2(arena_radius * 2.0, 2.6))
	_move_barriers()


## Ein Ring aus Schranken schließt sich um die Figur. Eine Seite bleibt offen.
func _build_quarantine() -> void:
	for k in 6:
		_add_barrier(Vector2(5.0, 2.6), 1.4)
	_move_barriers()


func _move_barriers() -> void:
	var t := _time - _program_start
	var height := arena.y + 0.02
	match _program:
		0:
			var turn := t * (0.30 + phase * 0.06)
			for k in 4:
				var gap := arena_radius * (0.42 if k % 2 == 0 else 0.66)
				var yaw := turn + PI * 0.5 * k
				var out := _axis.rotated(Vector3.UP, yaw)
				var basis := Basis(Vector3.UP, atan2(-out.z, out.x))
				_set_barrier(k * 2, basis, arena + out * ((gap - 5.4) * 0.5 + 3.0), height)
				_set_barrier(k * 2 + 1, basis, arena + out * ((gap + 2.6 + arena_radius - 0.2) * 0.5), height)
		1:
			var side := _axis.cross(Vector3.UP)
			var pace := 4.4 + phase * 0.7
			var length := arena_radius * 2.0 + 6.0
			for k in 3:
				var way := fposmod(t * pace + k * length / 3.0, length) - length * 0.5
				var opening := sin(k * 2.3 + floorf((t * pace + k * length / 3.0) / length) * 1.7) * arena_radius * 0.45
				var basis := Basis(Vector3.UP, atan2(-side.z, side.x))
				var center := arena + _axis * way
				# Die Tore reichen genau bis zur runden Wand.
				var wall := sqrt(maxf(arena_radius * arena_radius - way * way, 0.0))
				_barriers[k * 2].set_width(wall - opening - 2.6)
				_barriers[k * 2 + 1].set_width(wall + opening - 2.6)
				_set_barrier(k * 2, basis, center + side * (wall + opening + 2.6) * 0.5, height)
				_set_barrier(k * 2 + 1, basis, center + side * (opening - 2.6 - wall) * 0.5, height)
		2:
			# Alle fünf Sekunden zieht sich ein neuer Ring um die Figur zusammen.
			if int(t / 5.0) != _ring_round:
				_ring_round = int(t / 5.0)
				_ring_center = _in_arena(get_player_position(), 6.0)
				_ring_turn = randf() * TAU
				for barrier in _barriers:
					barrier.restart()
			var reach := lerpf(8.6, 4.4, clampf((fposmod(t, 5.0) - 1.4) / 3.2, 0.0, 1.0))
			for k in 6:
				var yaw := _ring_turn + t * 0.35 + TAU * k / 7.0
				var out := Vector3.FORWARD.rotated(Vector3.UP, yaw)
				_set_barrier(k, Basis(Vector3.UP, yaw), _ring_center + out * reach, height)


func _set_barrier(index: int, basis: Basis, at: Vector3, height: float) -> void:
	if index < _barriers.size() and is_instance_valid(_barriers[index]):
		_barriers[index].global_transform = Transform3D(basis, Vector3(at.x, height, at.z))


func _physics_process(delta: float) -> void:
	super(delta)
	if _program < 0 or _dying >= 0.0:
		return
	_move_barriers()
	_core_angle += delta * (0.42 + phase * 0.08)
	var out := Vector3.FORWARD.rotated(Vector3.UP, _core_angle)
	_core.place(arena + out * arena_radius * CORE_ORBIT + Vector3.UP * (1.1 + sin(_time * 1.6) * 0.35), 0.95)


func _on_core_broken(_device: BossDevice) -> void:
	if _dying >= 0.0 or is_invulnerable:
		return
	_has_crashed = true
	Battle.current.effects.lightning(_core.get_aim_position(), get_aim_position(), ALARM, 0.12, 0.4)
	interrupt()


## Programm abgestürzt: Die Wache sinkt herab, der Kranz steht still.
func _reboot() -> void:
	_has_crashed = false
	stop()
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.effects.flare(global_position, 3.4, ALARM, 0.4)
	hover = 3.2
	set_open(_heart, true, EXPOSED)
	_arms.reach(0, Vector3(1.2, -1.6, -0.6), 4.0)
	_arms.reach(1, Vector3(1.2, -1.6, -0.6), 4.0)
	var until := _time + 5.6 - phase * 0.5
	while _time < until:
		tilt = Vector3(-0.22 + sin(_time * 21.0) * 0.02, 0, sin(_time * 1.3) * 0.14)
		if randf() < 0.1:
			Battle.current.effects.sparks(_at("Core"), get_forward(), ALARM, 1.0)
		await ticked
	tilt = Vector3.ZERO
	hover = _calm_hover
	_arms.relax()
	set_open(_heart, false, GUARDED)
	await _aim_for(0.5)


# --- Angriffe ---------------------------------------------------------------------

## Gleitet heran und schlägt mit beiden Klingen.
func _blades() -> void:
	hover = 3.3
	await approach(4.6, 1.8, 1.7)
	for k in 2 + mini(phase, 1):
		var side := k % 2
		_arms.reach(side, Vector3(2.8, 2.6, 0.6), 9.0)
		await charge_up(0.42)
		_arms.reach(side, Vector3(-1.2, -0.6, -3.0), 22.0)
		await wait(0.1)
		swipe(6.4, 2.2, 20.0)
		Battle.current.effects.sparks(global_position + get_forward() * 3.4 + Vector3.DOWN * 1.6, get_forward(), glow, 1.2)
		await wait(0.24)
	_arms.relax()
	hover = _calm_hover


## Bündel gezielter Schüsse aus dem Strahlenkranz.
func _aimed() -> void:
	stop()
	await charge_up(0.4)
	for k in 6 + phase * 3:
		var spot := model.part("Halo").to_global(Vector3.UP.rotated(Vector3.FORWARD, k * 1.05 + _halo) * 1.4)
		shoot(spot, 23.0, 8.0, 0.03, 0.5, 0.17)
		await _aim_for(0.12)


func _data_rain() -> void:
	stop()
	_arms.reach(0, Vector3(1.6, 3.4, -0.8), 6.0)
	_arms.reach(1, Vector3(1.6, 3.4, -0.8), 6.0)
	await bombard(3 + phase, 3 + phase, 2.1, 1.1, 0.5, 16.0)
	_arms.relax()


func _animate_parts(delta: float) -> void:
	_halo += delta * (0.5 if _program < 0 else 2.2)
	model.part("Halo").rotation.z = _halo
	model.part("Torso").rotation = Vector3(sin(_time * 1.1) * 0.03, 0, 0)
	model.part("Head").rotation = Vector3(clampf(-1.6 / maxf(get_player_distance(), 3.0), -0.5, 0.0), 0, 0)
	var frame := Transform3D(Basis(), Vector3(0, 0.35, 0))
	_arms.update(delta, frame)
	_small_arms.update(delta, frame)

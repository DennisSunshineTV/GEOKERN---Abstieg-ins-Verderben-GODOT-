class_name Encounter
extends Node3D
## Eine Kampfzone: Kraftfeld zu, Gegnerwellen, Aufgabe erfüllt, Kraftfeld auf.

signal started(encounter: Encounter)
signal finished(encounter: Encounter)

## CLEAR: alle besiegen. HACK: Terminal starten und schützen. SABOTAGE: Generatoren
## zerstören. HOLD: eine Zeit lang durchhalten.
enum Kind { CLEAR, HACK, SABOTAGE, HOLD }
enum State { WAITING, ACTIVE, DONE }

const HACK_TIME := 26.0
const HOLD_TIME := 32.0
const WAVE_PAUSE := 1.4
## So lange darf ein Gegner außer Sicht bleiben, bevor er an einer freien Stelle auftaucht.
const HIDE_TIME := 9.0

var spot: EncounterSpot
var kind := Kind.CLEAR
## Gegnerklassen je Welle.
var waves: Array[Array] = []
var state := State.WAITING
var number := 0

var _barrier: Barrier
var _reach := 0.0
var _alive: Array[Enemy] = []
var _queue: Array = []
var _wave := -1
var _next_spawn := 0.0
var _time := 0.0
var _task := 0.0
var _is_hacking := false
var _terminal: Terminal
var _generators: Array[FieldGenerator] = []
var _task_done := false
var _hidden: Dictionary[Enemy, float] = {}
var _next_look := 0.0


## Ohne [param gate] umschließt ein eigenes Kraftfeld die Zone. Im Finale sperrt das Tor
## der Arena den Kampf ab.
func setup(p_spot: EncounterSpot, p_kind: Kind, p_waves: Array[Array], color: Color, gate: Barrier = null) -> void:
	spot = p_spot
	kind = p_kind
	waves = p_waves
	if kind != Kind.CLEAR and kind != Kind.HOLD and spot.posts.is_empty():
		kind = Kind.CLEAR
	position = spot.center
	if gate:
		_reach = spot.radius + 6.0
		_barrier = gate
	else:
		# Auf kleinen Flächen reicht das Kraftfeld über den Rand hinaus.
		_reach = clampf(spot.radius + 1.2, 6.8, 13.5)
		_barrier = Barrier.ring(_reach, color)
		add_child(_barrier)


func _ready() -> void:
	if kind == Kind.HACK:
		_terminal = Terminal.new()
		_terminal.prompt = "Hacken"
		_terminal.hold_time = 1.6
		_terminal.position = _find_post() - position
		_terminal.rotation.y = atan2(-_terminal.position.x, -_terminal.position.z)
		add_child(_terminal)
		_terminal.used.connect(_on_terminal_used)


func get_reach() -> float:
	return _reach


func contains(point: Vector3, margin := 0.0) -> bool:
	var offset := point - global_position
	return Vector2(offset.x, offset.z).length() < get_reach() - margin and absf(offset.y) < 5.0


func start() -> void:
	state = State.ACTIVE
	_time = 0.0
	_task = 0.0
	_wave = -1
	_task_done = kind == Kind.CLEAR
	_is_hacking = false
	_barrier.set_closed(true)
	if kind == Kind.SABOTAGE:
		for k in mini(spot.posts.size(), 3):
			var generator := FieldGenerator.new()
			generator.position = spot.posts[(k * 2) % spot.posts.size() if spot.posts.size() > 4 else k] - position
			generator.destroyed.connect(_on_generator_destroyed.bind(generator))
			add_child(generator)
			_generators.append(generator)
	started.emit(self)
	if kind != Kind.HACK:
		_next_wave()


## Zurück auf Anfang, wenn die Figur besiegt wurde.
func reset() -> void:
	if state != State.ACTIVE:
		return
	state = State.WAITING
	for enemy in _alive:
		if is_instance_valid(enemy):
			enemy.dismiss()
	_alive.clear()
	_hidden.clear()
	_queue.clear()
	for generator in _generators:
		if is_instance_valid(generator):
			generator.queue_free()
	_generators.clear()
	if _terminal:
		_terminal.set_state(Terminal.READY, true)
	_barrier.set_closed(false)


## Bereits erledigt, etwa beim Fortsetzen an einem späteren Rücksetzpunkt.
func skip() -> void:
	state = State.DONE
	if _terminal:
		_terminal.set_state(Terminal.DONE, false)


func get_objective() -> String:
	if not _task_done:
		match kind:
			Kind.HACK:
				return "Schütze die Übertragung" if _is_hacking else "Starte den Zugriff am Terminal"
			Kind.SABOTAGE:
				return "Zerstöre die Generatoren (%d übrig)" % _generators.size()
			Kind.HOLD:
				return "Halte die Stellung"
	if waves.size() < 2:
		return "Besiege alle Gegner"
	if _wave + 1 >= waves.size() and kind != Kind.CLEAR:
		return "Besiege die letzten Gegner"
	return "Welle %d von %d" % [clampi(_wave + 1, 1, waves.size()), waves.size()]


## Fortschritt von 0 bis 1 oder -1, wenn kein Balken passt.
func get_progress() -> float:
	match kind:
		Kind.HACK:
			return _task / HACK_TIME if _is_hacking and not _task_done else -1.0
		Kind.HOLD:
			return _task / HOLD_TIME if not _task_done else -1.0
	return -1.0


## Wohin die Zielmarke zeigt.
func get_marker() -> Vector3:
	if kind == Kind.HACK and not _is_hacking:
		return _terminal.global_position + Vector3.UP * 2.2
	if state == State.ACTIVE:
		if kind == Kind.SABOTAGE and not _generators.is_empty():
			return _generators[0].get_aim_position() + Vector3.UP * 1.6
	return global_position + Vector3.UP * 1.6


func _physics_process(delta: float) -> void:
	if state != State.ACTIVE:
		return
	_time += delta
	_alive = _alive.filter(func(item: Variant) -> bool: return is_instance_valid(item) and not item._is_dead)
	if _time > _next_look:
		_next_look = _time + 0.5
		_look_for_hidden(0.5)
	if not _queue.is_empty() and _time > _next_spawn:
		_next_spawn = _time + 0.28
		_spawn(_queue.pop_front())
	if kind == Kind.HACK and _is_hacking or kind == Kind.HOLD:
		_task += delta
		if not _task_done and _task >= (HACK_TIME if kind == Kind.HACK else HOLD_TIME):
			_task_done = true
			if _terminal:
				_terminal.set_state(Terminal.DONE, false)
				Sound.play_ui(&"hack_done", -3.0)
	if kind == Kind.HACK and not _is_hacking:
		return
	if _queue.is_empty() and _alive.size() <= _get_refill_limit():
		if _wave + 1 < waves.size() or not _task_done:
			_next_wave()
		elif _alive.is_empty() and _task_done:
			_finish()


## Zeitaufgaben schicken Nachschub, bevor der letzte Gegner gefallen ist.
func _get_refill_limit() -> int:
	return 0 if kind == Kind.CLEAR or _task_done else 2


func _next_wave() -> void:
	_wave += 1
	_queue = waves[_wave % waves.size()].duplicate()
	_next_spawn = _time + (WAVE_PAUSE if _wave > 0 else 0.6)


func _spawn(type: GDScript) -> void:
	var enemy: Enemy = type.new()
	var player := Battle.current.player.global_position
	var options := Array(spot.spawns)
	options.shuffle()
	var place: Vector3 = options[0]
	for option: Vector3 in options.slice(0, 8):
		var is_taken := _alive.any(func(other: Enemy) -> bool: return other.global_position.distance_to(option) < 1.6)
		if not is_taken and option.distance_to(player) > place.distance_to(player):
			place = option
	enemy.position = place + Vector3.UP * 0.1
	enemy.territory = Vector4(spot.center.x, spot.center.y, spot.center.z, spot.radius)
	var way := player - place
	enemy.rotation.y = atan2(-way.x, -way.z)
	get_parent().add_child(enemy)
	_alive.append(enemy)


## Holt Gegner zurück, die hinter Deckung festsitzen. So bleibt kein Kampf stecken.
func _look_for_hidden(step: float) -> void:
	var battle := Battle.current
	var eye := battle.player.global_position + Vector3.UP * 1.5
	for enemy in _alive:
		var is_hidden := battle.is_blocked(eye, enemy.get_aim_position()) \
				or not contains(enemy.global_position, -1.0)
		_hidden[enemy] = _hidden.get(enemy, 0.0) + step if is_hidden else 0.0
		if _hidden[enemy] < HIDE_TIME:
			continue
		var best := Vector3.INF
		for option in spot.spawns:
			var gap := option.distance_to(battle.player.global_position)
			if gap > 3.5 and gap < best.distance_to(battle.player.global_position) \
					and not battle.is_blocked(eye, option + Vector3.UP * enemy.aim_height):
				best = option
		if best.is_equal_approx(Vector3.INF):
			continue
		_hidden[enemy] = 0.0
		battle.effects.warp(enemy.get_aim_position(), Color(0.6, 0.8, 1.0))
		enemy.global_position = best + Vector3.UP * 0.1
		enemy.velocity = Vector3.ZERO
		enemy.reset_physics_interpolation()
		battle.effects.warp(enemy.get_aim_position(), Color(0.6, 0.8, 1.0))


func _finish() -> void:
	_hidden.clear()
	state = State.DONE
	_barrier.set_closed(false)
	finished.emit(self)


func _find_post() -> Vector3:
	return spot.posts[0] if not spot.posts.is_empty() else spot.center


func _on_terminal_used() -> void:
	if state == State.WAITING:
		start()
	if state == State.ACTIVE and not _is_hacking:
		_is_hacking = true
		_terminal.set_state(Terminal.BUSY, false)
		Sound.play_ui(&"hack_start", -3.0)
		_next_wave()


func _on_generator_destroyed(generator: FieldGenerator) -> void:
	_generators.erase(generator)
	_task_done = _generators.is_empty()

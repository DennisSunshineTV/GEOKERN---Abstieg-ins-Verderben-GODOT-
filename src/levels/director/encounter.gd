class_name Encounter
extends Node3D
## Eine Kampfzone: Kraftfeld zu, Gegnerwellen, Aufgabe erfüllt, Kraftfeld auf.

signal started(encounter: Encounter)
signal finished(encounter: Encounter)
## Beim Aussortieren wurde ein echtes Signal abgeschaltet.
signal mistaken

## CLEAR: alle besiegen. HACK: Terminal starten und schützen, das Kraftfeld schließt sich
## schon beim Betreten, die Gegner kommen erst danach. SABOTAGE: Generatoren
## zerstören. HOLD: eine Zeit lang durchhalten. RESTORE: mehrere Terminals aktivieren.
## COLLECT: Gegenstände einsammeln. IDENTIFY: falsche Funksignale unter echten finden.
## REPEL: alle Angreifer abwehren, die Anzeige zählt jeden Abschuss.
enum Kind { CLEAR, HACK, SABOTAGE, HOLD, RESTORE, COLLECT, IDENTIFY, REPEL }
enum State { WAITING, ACTIVE, DONE }

const HACK_TIME := 26.0
const HOLD_TIME := 32.0
const WAVE_PAUSE := 1.4
## So viele echte Signale stehen zwischen den falschen.
const REAL_SIGNALS := 2
## So lange darf ein Gegner außer Sicht bleiben, bevor er an einer freien Stelle auftaucht.
const HIDE_TIME := 9.0
## Gerät die Figur aus dem Kraftfeld, etwa über ein Geländer nach unten, öffnet es sich
## nach dieser Zeit. Sonst könnte sie weder zurück noch durch das Feld schießen.
const LEAVE_TIME := 0.5
## So weit muss die Figur wieder im Feld stehen, bevor es sich schließt.
const RETURN_MARGIN := 1.2
## So tief unter der niedrigsten Stelle der Zone gilt die Figur als draußen.
const BELOW := 1.8

var spot: EncounterSpot
var kind := Kind.CLEAR
## Gegnerklassen je Welle.
var waves: Array[Array] = []
var state := State.WAITING
var number := 0

## True, solange die Figur während des Kampfs außerhalb des Kraftfelds ist.
var is_left := false

## Texte und Anzahl aus [Missions], leer bei freien Aufgaben.
var step: Dictionary = {}

var _barrier: Barrier
var _alive: Array[Enemy] = []
var _queue: Array = []
var _wave := -1
var _next_spawn := 0.0
## In diesem Versuch erschienene Gegner.
var _spawned := 0
var _time := 0.0
var _task := 0.0
var _is_hacking := false
var _terminals: Array[Terminal] = []
## Noch offene Generatoren, Terminals oder Gegenstände.
var _open: Array[Node3D] = []
var _task_done := false
var _hidden: Dictionary[Enemy, float] = {}
var _next_look := 0.0
var _outside := 0.0
## Niedrigste Standfläche der Zone.
var _lowest := 0.0


func setup(p_spot: EncounterSpot, p_kind: Kind, p_waves: Array[Array], color: Color, p_step := {}) -> void:
	spot = p_spot
	kind = p_kind
	waves = p_waves
	step = p_step
	if kind not in [Kind.CLEAR, Kind.HOLD, Kind.REPEL] and spot.posts.is_empty():
		kind = Kind.CLEAR
	position = spot.center
	_lowest = spot.center.y
	for place in spot.spawns:
		_lowest = minf(_lowest, place.y)
	_barrier = Barrier.ring(get_reach(), color)
	add_child(_barrier)


func _ready() -> void:
	if kind in [Kind.HACK, Kind.RESTORE, Kind.IDENTIFY]:
		var count: int = step.get("count", 3)
		var places := spot.pick_posts(1 if kind == Kind.HACK else count + (REAL_SIGNALS if kind == Kind.IDENTIFY else 0))
		# Die echten Signale stehen je Level an festen, aber nicht erkennbaren Stellen.
		var draw := RandomNumberGenerator.new()
		draw.seed = GameSession.current_level * 53 + number
		var forged: Array[int] = []
		while forged.size() < mini(count, places.size()):
			var pick := draw.randi_range(0, places.size() - 1)
			if pick not in forged:
				forged.append(pick)
		for index in places.size():
			var place := places[index]
			var terminal := Terminal.new()
			if kind == Kind.IDENTIFY:
				terminal.show_signal(index in forged)
			terminal.device = step.get("device", &"")
			terminal.prompt = step.get("prompt", "Hacken")
			terminal.hold_time = 1.6
			terminal.position = place - position
			terminal.rotation.y = atan2(-terminal.position.x, -terminal.position.z)
			add_child(terminal)
			terminal.used.connect(_on_terminal_used.bind(terminal))
			_terminals.append(terminal)


## Radius des Kraftfelds. Auf kleinen Flächen reicht es über den Rand hinaus.
func get_reach() -> float:
	return clampf(spot.radius + 1.2, 6.8, 13.5)


func contains(point: Vector3, margin := 0.0) -> bool:
	var offset := point - global_position
	return Vector2(offset.x, offset.z).length() < get_reach() - margin and absf(offset.y) < 5.0


func start() -> void:
	state = State.ACTIVE
	_time = 0.0
	_task = 0.0
	_wave = -1
	_spawned = 0
	_task_done = kind in [Kind.CLEAR, Kind.REPEL]
	_is_hacking = false
	is_left = false
	_outside = 0.0
	_barrier.set_closed(true)
	match kind:
		Kind.SABOTAGE:
			for place in spot.pick_posts(step.get("count", 3)):
				var generator := FieldGenerator.new()
				generator.skin = step.get("skin", &"")
				generator.destroyed.connect(_on_task_done.bind(generator))
				_add_task(generator, place)
		Kind.COLLECT:
			for place in spot.pick_posts(step.get("count", 3)):
				var item := QuestItem.create(step.get("item", &"energy_cell"))
				item.taken.connect(_on_task_done.bind(item))
				_add_task(item, place)
		Kind.RESTORE:
			_open.assign(_terminals)
		Kind.IDENTIFY:
			_open.assign(_terminals.filter(func(terminal: Terminal) -> bool: return terminal.is_forged))
	started.emit(self)
	if kind != Kind.HACK:
		_next_wave()


## Zurück auf Anfang, wenn die Figur besiegt wurde.
func reset() -> void:
	if state != State.ACTIVE:
		return
	state = State.WAITING
	is_left = false
	for enemy in _alive:
		if is_instance_valid(enemy):
			enemy.dismiss()
	_alive.clear()
	_hidden.clear()
	_queue.clear()
	for task in _open:
		if is_instance_valid(task) and not task is Terminal:
			task.queue_free()
	_open.clear()
	for terminal in _terminals:
		terminal.set_state(Terminal.READY, true)
	_barrier.set_closed(false)


## Bereits erledigt, etwa beim Fortsetzen an einem späteren Rücksetzpunkt.
func skip() -> void:
	state = State.DONE
	for terminal in _terminals:
		terminal.set_state(Terminal.DONE, false)


func get_objective() -> String:
	if is_left:
		return "Kehre in die Kampfzone zurück"
	if kind == Kind.REPEL:
		var total := count_attackers()
		return "%s (%d von %d)" % [step.get("goal", "Wehre die Angreifer ab"), total - _count_left(), total]
	if not _task_done:
		match kind:
			Kind.HACK:
				return step.get("goal", "Schütze die Übertragung") if _is_hacking else step.get("way", "Starte den Zugriff am Terminal")
			Kind.SABOTAGE:
				return "%s (%d übrig)" % [step.get("goal", "Zerstöre die Generatoren"), _open.size()]
			Kind.HOLD:
				return step.get("goal", "Halte die Stellung")
			Kind.RESTORE, Kind.COLLECT, Kind.IDENTIFY:
				var count: int = step.get("count", 3)
				return "%s (%d von %d)" % [step.get("goal", ""), count - _open.size(), count]
	if waves.size() < 2:
		return "Besiege alle Gegner"
	if _wave + 1 >= waves.size() and kind != Kind.CLEAR:
		return "Besiege die letzten Gegner"
	return "Welle %d von %d" % [clampi(_wave + 1, 1, waves.size()), waves.size()]


## Alle Gegner, die in dieser Zone erscheinen.
func count_attackers() -> int:
	return waves.reduce(func(sum: int, wave: Array) -> int: return sum + wave.size(), 0)


## Gegner, die noch leben oder erst noch kommen.
func _count_left() -> int:
	var left := _queue.size()
	for enemy: Variant in _alive:
		if is_instance_valid(enemy) and not enemy._is_dead:
			left += 1
	for k in range(_wave + 1, waves.size()):
		left += waves[k].size()
	return left


## Verbleibende Sekunden einer Aufgabe auf Zeit, sonst -1.
func get_seconds_left() -> int:
	var progress := get_progress()
	if kind not in [Kind.HACK, Kind.HOLD] or progress < 0.0:
		return -1
	return ceili((1.0 - progress) * (HACK_TIME if kind == Kind.HACK else HOLD_TIME))


## Fortschritt von 0 bis 1 oder -1, wenn kein Balken passt.
func get_progress() -> float:
	match kind:
		Kind.HACK:
			return _task / HACK_TIME if _is_hacking and not _task_done else -1.0
		Kind.HOLD:
			return _task / HOLD_TIME if not _task_done else -1.0
		Kind.REPEL:
			return 1.0 - float(_count_left()) / maxi(count_attackers(), 1)
	return -1.0


## Wohin die Zielmarke zeigt.
func get_marker() -> Vector3:
	if is_left:
		return global_position + Vector3.UP * 1.6
	if kind == Kind.HACK and not _is_hacking:
		return _terminals[0].global_position + Vector3.UP * 2.2
	# Welche Signale falsch sind, muss man selbst sehen.
	if state == State.ACTIVE and not _open.is_empty() and kind != Kind.IDENTIFY:
		return _find_nearest_task().global_position + Vector3.UP * 2.4
	return global_position + Vector3.UP * 1.6


func _physics_process(delta: float) -> void:
	if state != State.ACTIVE:
		return
	_time += delta
	_watch_player(delta)
	_alive = _alive.filter(func(item: Variant) -> bool: return is_instance_valid(item) and not item._is_dead)
	if _time > _next_look and not is_left:
		_next_look = _time + 0.5
		_look_for_hidden(0.5)
	if not _queue.is_empty() and _time > _next_spawn:
		_next_spawn = _time + 0.28
		_spawn(_queue.pop_front())
	if not is_left and (kind == Kind.HACK and _is_hacking or kind == Kind.HOLD):
		_task += delta
		if not _task_done and _task >= (HACK_TIME if kind == Kind.HACK else HOLD_TIME):
			_task_done = true
			if kind == Kind.HACK:
				_terminals[0].set_state(Terminal.DONE, false)
				Sound.play_ui(&"hack_done", -3.0)
	if kind == Kind.HACK and not _is_hacking:
		return
	if _queue.is_empty() and _alive.size() <= _get_refill_limit():
		if _wave + 1 < waves.size() or not _task_done:
			_next_wave()
		elif _alive.is_empty() and _task_done:
			_finish()


## Öffnet das Kraftfeld, solange die Figur draußen ist, und schließt es nach der Rückkehr.
func _watch_player(delta: float) -> void:
	var player := Battle.current.player
	if player.is_down:
		return
	var offset := player.global_position - global_position
	var distance := Vector2(offset.x, offset.z).length()
	var is_below := player.global_position.y < _lowest - BELOW
	if is_left:
		if distance < get_reach() - RETURN_MARGIN and not is_below and player.is_grounded():
			is_left = false
			_outside = 0.0
			_barrier.set_closed(true)
		return
	_outside = _outside + delta if distance > get_reach() + 0.3 or is_below else 0.0
	if _outside > LEAVE_TIME:
		is_left = true
		_barrier.set_closed(false)


## Zeitaufgaben schicken Nachschub, bevor der letzte Gegner gefallen ist.
func _get_refill_limit() -> int:
	if kind == Kind.REPEL:
		return 2
	return 0 if kind == Kind.CLEAR or _task_done else 2


func _next_wave() -> void:
	_wave += 1
	_queue = waves[_wave % waves.size()].duplicate()
	_next_spawn = _time + (WAVE_PAUSE if _wave > 0 else 0.6)


func _spawn(type: GDScript) -> void:
	var enemy: Enemy = type.new()
	# Endloser Nachschub zahlt nicht, sonst ließe sich eine Aufgabe beliebig hinauszögern.
	if _spawned < count_attackers():
		enemy.loot_id = "enemy_%d_%d" % [number, _spawned]
	_spawned += 1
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
	is_left = false
	state = State.DONE
	_barrier.set_closed(false)
	finished.emit(self)


func _on_terminal_used(terminal: Terminal) -> void:
	if state == State.WAITING:
		start()
	if state != State.ACTIVE:
		return
	if kind == Kind.IDENTIFY and not terminal.is_forged:
		terminal.set_state(Terminal.BUSY, false)
		_queue.append_array(waves[0].slice(0, 3))
		mistaken.emit()
	elif kind == Kind.RESTORE or kind == Kind.IDENTIFY:
		terminal.set_state(Terminal.DONE, false)
		if terminal.device:
			Sound.play(Terminal.DEVICES[terminal.device].sound, terminal.global_position, 2.0)
		Sound.play_ui(&"hack_done", -3.0)
		_on_task_done(terminal)
	elif not _is_hacking:
		_is_hacking = true
		terminal.set_state(Terminal.BUSY, false)
		Sound.play_ui(&"hack_start", -3.0)
		_next_wave()


func _on_task_done(task: Node3D) -> void:
	_open.erase(task)
	_task_done = _open.is_empty()


func _add_task(task: Node3D, place: Vector3) -> void:
	task.position = place - position
	add_child(task)
	_open.append(task)


func _find_nearest_task() -> Node3D:
	var at := Battle.current.player.global_position
	var best := _open[0]
	for task in _open:
		if task.global_position.distance_to(at) < best.global_position.distance_to(at):
			best = task
	return best

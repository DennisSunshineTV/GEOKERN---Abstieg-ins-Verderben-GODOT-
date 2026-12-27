class_name FinalRepair
extends Node3D
## Das Finale von Level 50: der Steuerstand hinter der Arena und die letzten 60 Sekunden.
##
## Nach dem Sieg über ASTRAVORN gibt die Sperre den Steg frei. Am Steuerstand wird eigens
## gespeichert ([constant SAVE_INDEX]), ein Fehlschlag wiederholt nur den Countdown.
## Den Steuerstand baut tools/levels/level_50.gd.

signal stand_reached
signal countdown_started
signal task_done(index: int)
signal failed
signal finished

enum State { LOCKED, OPEN, READY, RUNNING, FAILED, DONE }

## Rücksetzpunkt im Spielstand, der für den Steuerstand steht.
const SAVE_INDEX := 100
## Abstand des Steuerstands von der Arenamitte und sein Halbmesser.
const DISTANCE := 60.0
const RADIUS := 10.0
const SECONDS := 60.0
## So lange bleibt ein Steuerungsmodul synchron.
const SYNC_SECONDS := 14.0
## Winkel der Pulte, 0 = zur Maschine hin.
const PORTS: Array[float] = [0.0, 1.12, -1.12, 2.16, -2.16]
const PORT_RADIUS := 7.4
const START_LABEL := "Notfallreparatur starten"
## Handgriffe: Text, Aufforderung, Haltezeit und Pulte.
const TASKS: Array[Dictionary] = [
	{"title": "Reparaturmodul anschließen", "prompt": "Reparaturmodul anschließen", "hold": 2.2, "ports": [0]},
	{"title": "Vollständige Notfallautorisierung aktivieren", "prompt": "Autorisierung aktivieren", "hold": 2.6, "ports": [1]},
	{"title": "Steuerungsmodule synchronisieren", "prompt": "Modul synchronisieren", "hold": 0.8, "ports": [2, 3, 4]},
	{"title": "Fehlerhafte Notfalldirektive beenden", "prompt": "Direktive beenden", "hold": 3.0, "ports": [1]},
	{"title": "Stabilisierungsmodus starten", "prompt": "Stabilisierung starten", "hold": 3.0, "ports": [0]},
]
const DEBRIS_PAUSE := Vector2(1.9, 3.1)
const DEBRIS_DAMAGE := 9.0

var state := State.LOCKED
var time_left := SECONDS
## Laufender Handgriff.
var step := 0
## Steht für die Maschine, die bei Zeitnot unruhiger wird. Darf fehlen.
var machine: GeokernMachine
var ports: Array[RepairPort] = []

var _barrier: Barrier
## Restzeit der synchronen Module.
var _sync: Array[float] = [0.0, 0.0, 0.0]
var _next_debris := 3.0


func _ready() -> void:
	for k in PORTS.size():
		var port := RepairPort.new()
		var out := Vector3(-sin(PORTS[k]), 0, -cos(PORTS[k]))
		port.position = Vector3(0, 0, -DISTANCE) + out * PORT_RADIUS
		# Die Bedienseite (+Z) zeigt zur Mitte.
		port.rotation.y = PORTS[k]
		port.used.connect(_on_port_used.bind(k))
		add_child(port)
		ports.append(port)
	_barrier = Barrier.wall(7.0, LevelDirector.CHAPTER_COLORS[4])
	_barrier.position = Vector3(0, 0, -SegmentFloor.OUTER - 4.4)
	add_child(_barrier)
	_barrier.set_closed(true)


## Gibt nach dem Bosskampf den Weg zum Steuerstand frei.
func open() -> void:
	state = State.OPEN
	_barrier.set_closed(false)


## Alles auf Anfang: Der Countdown wartet auf den ersten Handgriff.
func make_ready() -> void:
	if state == State.LOCKED:
		open()
	state = State.READY
	time_left = SECONDS
	step = 0
	_sync.fill(0.0)
	for port in ports:
		port.set_state(RepairPort.State.DARK)
	ports[0].arm(START_LABEL, 0.9)
	if machine:
		machine.strain = 0.75


## Standort der Figur am Anfang des Steuerstands, Blick zur Maschine.
func get_entry() -> Transform3D:
	return global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, -DISTANCE + RADIUS - 3.6))


func get_center() -> Vector3:
	return to_global(Vector3(0, 0, -DISTANCE))


func get_objective() -> String:
	match state:
		State.OPEN:
			return "Erreiche die zentrale Steuerung von GEOKERN"
		State.READY:
			return "Starte das Notfallreparaturprogramm"
		State.RUNNING:
			if TASKS[step].ports.size() > 1:
				return "%s (%d/%d)" % [TASKS[step].title, count_synced(), _sync.size()]
			return TASKS[step].title
	return ""


## Nächstes Pult, das bedient werden will. Vector3.INF = keines.
func get_marker() -> Vector3:
	if state == State.OPEN:
		return get_center() + Vector3.UP * 1.6
	var port := find_port()
	return port.global_position + Vector3.UP * 2.4 if port else Vector3.INF


func find_port() -> RepairPort:
	var player := Battle.current.player.global_position
	var best: RepairPort = null
	for port in ports:
		if port.is_enabled and (best == null or port.global_position.distance_to(player) < best.global_position.distance_to(player)):
			best = port
	return best


func count_synced() -> int:
	return _sync.filter(func(left: float) -> bool: return left > 0.0).size()


func _physics_process(delta: float) -> void:
	var player := Battle.current.player
	if state == State.OPEN and player.is_grounded() and player.global_position.distance_to(get_center()) < RADIUS - 1.0:
		make_ready()
		stand_reached.emit()
	if state != State.RUNNING:
		return
	var before := ceili(time_left)
	time_left -= delta
	if ceili(time_left) != before and time_left > 0.0:
		Sound.play_ui(&"beep", -4.0 if time_left < 10.0 else -13.0)
	if time_left <= 0.0:
		time_left = 0.0
		state = State.FAILED
		for port in ports:
			port.set_state(RepairPort.State.DARK)
		failed.emit()
		return
	if machine:
		machine.strain = lerpf(1.0, 0.75, time_left / SECONDS)
	Battle.current.camera.add_shake(delta * lerpf(0.9, 0.35, time_left / SECONDS))
	_update_sync(delta)
	_rain_debris(delta, player)


func _update_sync(delta: float) -> void:
	if TASKS[step].ports.size() < 2:
		return
	for k in _sync.size():
		if _sync[k] <= 0.0:
			continue
		_sync[k] -= delta
		if _sync[k] <= 0.0:
			_arm(TASKS[step].ports[k])
			Sound.play_ui(&"ui_denied", -4.0)


func _rain_debris(delta: float, player: Player) -> void:
	_next_debris -= delta
	if _next_debris > 0.0 or player.is_down:
		return
	_next_debris = randf_range(DEBRIS_PAUSE.x, DEBRIS_PAUSE.y)
	var side := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(0.6, 4.4)
	DebrisFall.drop(player.global_position + player.velocity * Vector3(0.7, 0, 0.7) + side, 1.25, DEBRIS_DAMAGE, randf_range(0.8, 1.1))


func _arm(index: int) -> void:
	ports[index].arm(TASKS[step].prompt, TASKS[step].hold)


func _on_port_used(index: int) -> void:
	var port := ports[index]
	Sound.play(&"hack_done", port.global_position, 1.0)
	if state == State.READY:
		state = State.RUNNING
		_next_debris = 3.0
		_begin_task(0)
		countdown_started.emit()
		return
	if state != State.RUNNING:
		return
	var needed: Array = TASKS[step].ports
	if needed.size() > 1:
		_sync[needed.find(index)] = SYNC_SECONDS
		port.set_state(RepairPort.State.HELD)
		if count_synced() < needed.size():
			return
	for k: int in needed:
		ports[k].set_state(RepairPort.State.DONE)
	var done := step
	if step == TASKS.size() - 1:
		state = State.DONE
		task_done.emit(done)
		finished.emit()
		return
	_begin_task(step + 1)
	task_done.emit(done)


func _begin_task(index: int) -> void:
	step = index
	for port in ports:
		if port.state == RepairPort.State.READY:
			port.set_state(RepairPort.State.DARK)
	for k: int in TASKS[index].ports:
		_arm(k)

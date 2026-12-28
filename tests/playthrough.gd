extends Node
## Spielt ganze Level samt Kampfzonen, Terminals und Boss mit einem einfachen Bot durch.
##
## godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- 1 2 3
## Endet mit Exitcode 0, wenn alle Level geschafft sind.
## Zusatz "mortal": Die Figur kann besiegt werden, zum Einschätzen der Schwierigkeit.
## Zusatz "boss": nur der Bosskampf, wie über "Boss Kampf" im Hauptmenü.
## Zusatz "easy" oder "hard": anderer Schwierigkeitsgrad als Normal.

const LEVEL_LIMIT := 900.0
## Bleibt der Stand so lange unverändert, gilt das Level als festgefahren.
const STALL_LIMIT := 75.0
const LOOK_AHEAD := 0.45

var _level: Level
var _player: Player
var _way: Array[Vector3] = []
var _next := 1
var _time := 0.0
var _stuck := 0.0
var _last_place := Vector3.ZERO
var _last_tick_place := Vector3.ZERO
var _is_done := false
var _is_mortal := false
## Zusatz "verbose": alle 20 Sekunden eine Zeile zum Stand.
var _is_verbose := false
var _deaths := 0
var _hits := 0
var _lost := 0.0
var _teleports := 0
var _log := PackedStringArray()


func _ready() -> void:
	var data := "user://test_data/%d" % OS.get_process_id()
	SaveService.directory = data.path_join("saves")
	Settings.file_path = data.path_join("settings.cfg")
	reparent.call_deferred(get_tree().root)
	_run.call_deferred()


func _run() -> void:
	await get_tree().process_frame
	get_tree().current_scene = null
	var failed := 0
	_is_mortal = "mortal" in OS.get_cmdline_user_args()
	_is_verbose = "verbose" in OS.get_cmdline_user_args()
	for argument in OS.get_cmdline_user_args():
		if argument.is_valid_int() and not await _play(argument.to_int()):
			failed += 1
	get_tree().quit(mini(failed, 1))


func _play(number: int) -> bool:
	GameSession._end_boss_fight()
	GameSession.progress = SaveData.new()
	if "easy" in OS.get_cmdline_user_args():
		GameSession.progress.difficulty = SaveData.Difficulty.EASY
	elif "hard" in OS.get_cmdline_user_args():
		GameSession.progress.difficulty = SaveData.Difficulty.HARD
	GameSession.progress.highest_unlocked_level = number
	# Etwa die Verbesserungen, die sich bis hierher bezahlen lassen.
	# Kauft reihum, was sich bis hierher ungefähr verdienen lässt.
	GameSession.progress.cores = (number - 1) * 240
	var has_bought := true
	while has_bought:
		has_bought = false
		for id in Upgrades.get_available(number):
			has_bought = Upgrades.buy(GameSession.progress, id) or has_bought
	GameSession.current_level = number
	if "boss" in OS.get_cmdline_user_args():
		GameSession._enter_boss_fight(number, GameSession.progress.difficulty)
	seed(number)
	_level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	add_child(_level)
	_player = _level.player
	# Der Testspieler hält Abstand, dafür reicht die Shotgun nicht.
	_player.combat.setup(GameSession.get_weapon_level(), &"pulse_rifle")
	GameInput.device = GameInput.Device.XBOX
	_way.assign(Array(_level.path.points))
	_next = 1
	_last_tick_place = _player.global_position
	_time = 0.0
	_is_done = false
	_deaths = 0
	_hits = 0
	_lost = 0.0
	_teleports = 0
	_log.clear()
	var director := _level.director
	director.level_finished.connect(func() -> void: _is_done = true)
	_player.health.died.connect(func() -> void: _deaths += 1)
	_player.hurt.connect(func(_local: Vector3, _strength: float) -> void: _hits += 1)
	for encounter in director.encounters:
		encounter.finished.connect(func(item: Encounter) -> void: _log.append("%s %.0fs" % [Encounter.Kind.keys()[item.kind], _time]))
	_level.prepare()
	# Lautlos im Hintergrund laufende Ladearbeiten abwarten.
	while not GameInput.gameplay_active:
		await get_tree().process_frame
	var finale_start := 0.0
	var clock := Time.get_ticks_msec()
	if _is_verbose:
		print("  geladen nach %.1f s" % (clock / 1000.0))
	var state := ""
	var since := 0.0
	while not _is_done and _time < LEVEL_LIMIT and _time - since < STALL_LIMIT:
		var now := "%s%d%s%d" % [director.get_objective(), _next, director.stage,
				floori(director.boss.health.health / 200.0) if director.boss and is_instance_valid(director.boss) else 0]
		if now != state:
			state = now
			since = _time
		await get_tree().physics_frame
		_time += get_physics_process_delta_time()
		if finale_start == 0.0 and director.stage == LevelDirector.Stage.BOSS:
			finale_start = _time
		if not _is_mortal and not _player.health.is_dead:
			_lost += _player.health.max_health - _player.health.health
			_player.health.health = _player.health.max_health
		_think()
		if _is_verbose and fmod(_time, 20.0) < get_physics_process_delta_time():
			print("  %4.0f s (echt %3d s, Physik %.1f ms, Bild %.1f ms, Knoten %d)  %s  Weg %d/%d  %s  „%s“  Gegner %d  Hilfen %d  Boss %.2f" % [_time, (Time.get_ticks_msec() - clock) / 1000,
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
					LevelDirector.Stage.keys()[director.stage], _next, _way.size(), _player.global_position.snappedf(0.1),
					director.get_objective(), _level.battle.targets.size(), _teleports,
					director.boss.health.get_ratio() if director.get("boss") else -1.0])
	_release()
	print("%s Level %2d  Zeit %.0f s, Boss ab %.0f s, Treffer %d, Schaden %.0f, Niederlagen %d, Hilfen %d, Kerne %d, Daten %d  [%s]" % [
			"OK    " if _is_done else "FEHLER", number, _time, finale_start, _hits, _lost, _deaths, _teleports,
			director.cores_found, GameSession.progress.count_data_cores(number), ", ".join(_log)])
	if not _is_done:
		print("        Stand: %s bei %s, Ziel „%s“, Wegpunkt %d/%d, Gegner %d" % [LevelDirector.Stage.keys()[director.stage],
				_player.global_position, director.get_objective(), _next, _way.size(), _level.battle.targets.size()])
		_describe()
	_level.queue_free()
	for k in 3:
		await get_tree().process_frame
	return _is_done


func _describe() -> void:
	for encounter in _level.director.encounters:
		print("        Zone %d %s %s bei %s, Radius %.1f, Feld %.1f" % [encounter.number, Encounter.Kind.keys()[encounter.kind],
				Encounter.State.keys()[encounter.state], encounter.global_position.snappedf(0.1), encounter.spot.radius, encounter.get_reach()])
	for target in _level.battle.targets:
		if target is FieldGenerator:
			print("        Generator bei %s" % target.global_position.snappedf(0.1))
			continue
		print("        %s bei %s, Leben %.2f, Abstand %.1f, verdeckt %s" % [target.get_script().resource_path.get_file(),
				target.global_position.snappedf(0.1), target.health.get_ratio(), target.global_position.distance_to(_player.global_position),
				_level.battle.is_blocked(_player.global_position + Vector3.UP * 1.5, target.get_aim_position())])
	var path := _level.path
	print("        Arena %s Radius %.1f, Tor %s, Tor zu %s" % [path.arena, path.arena_radius, _level.director.layout.gate, _level.director._count_open() > 0])


func _think() -> void:
	var director := _level.director
	if not _player.is_controllable:
		_release()
		return
	_find_way_after_reset()
	var target := _find_target()
	if target:
		_aim(target)
	if director.stage == LevelDirector.Stage.FINALE:
		_repair(director.finale)
	elif director.active or director.stage == LevelDirector.Stage.BOSS:
		_fight(director, target)
	else:
		Input.action_release(InputActions.INTERACT)
		_travel()
	if _player.health.shield <= 0.0:
		_player.combat.use_shield()
	if _time > 2.0 and fmod(_time, 6.0) < 0.02:
		_player.combat.use_shockwave()


func _find_target() -> Node3D:
	var best: Node3D = null
	var best_gap := 45.0
	for candidate in _level.battle.targets:
		if candidate is Boss and candidate.is_invulnerable:
			continue
		var gap: float = candidate.get_aim_position().distance_to(_player.global_position)
		# Generatoren und Boss zuerst, sonst kommt endlos Nachschub.
		if candidate is FieldGenerator or candidate is Boss:
			gap *= 0.2
		if gap < best_gap and not _level.battle.is_blocked(_player.global_position + Vector3.UP * 1.5, candidate.get_aim_position(), candidate.get(&"obstacle")):
			best = candidate
			best_gap = gap
	return best


func _aim(target: Node3D) -> void:
	var way: Vector3 = target.get_aim_position() - _level.camera.global_position
	_level.camera._yaw = atan2(-way.x, -way.z)
	_level.camera._pitch = atan2(way.y, Vector2(way.x, way.z).length())
	Input.action_press(InputActions.FIRE)
	if fmod(_time, 1.0) < 0.05 and not _player.combat.weapon.is_automatic:
		Input.action_release(InputActions.FIRE)


func _fight(director: LevelDirector, target: Node3D) -> void:
	if target == null:
		Input.action_release(InputActions.FIRE)
	var goal := director.level.path.arena
	var reach := 9.0
	var encounter := director.active
	if encounter:
		goal = encounter.global_position
		reach = maxf(encounter.spot.radius * 0.45, 1.2)
		if encounter.kind == Encounter.Kind.HACK and not encounter._is_hacking:
			_use_terminal(encounter._terminals[0])
			return
		# Zwischen den Wellen Terminals bedienen und Gegenstände holen.
		if encounter.kind in [Encounter.Kind.RESTORE, Encounter.Kind.COLLECT, Encounter.Kind.IDENTIFY] and not encounter._open.is_empty():
			var task := encounter._find_nearest_task()
			if task is Terminal:
				_use_terminal(task)
			else:
				Input.action_release(InputActions.INTERACT)
				_walk_towards(_avoid(task.global_position - _player.global_position), 0.9)
			return
	elif is_instance_valid(director.boss):
		var device := _find_switch(director.boss)
		if device:
			# Das Gerät selbst steht im Weg, seine Reichweite endet weiter außen.
			_use_terminal(device, device.reach - 0.2)
			return
	Input.action_release(InputActions.INTERACT)
	# Kreist um die Mitte und rollt ab und zu.
	var angle := _time * 0.5
	var spot := goal + Vector3(sin(angle), 0, cos(angle)) * reach
	_walk_towards(spot, 0.9)
	if fmod(_time, 2.2) < 0.03 and reach > 3.0:
		_tap(InputActions.DODGE)


## Nächstes bereites Gerät, das im Bosskampf hilft.
func _find_switch(boss: Boss) -> BossSwitch:
	var best: BossSwitch = null
	for device in boss.switches:
		if is_instance_valid(device) and device.is_enabled and (best == null
				or device.global_position.distance_squared_to(_player.global_position) < best.global_position.distance_squared_to(_player.global_position)):
			best = device
	return best


## Letzter Countdown: über den Steg zum Steuerstand, dann ein Pult nach dem anderen.
func _repair(finale: FinalRepair) -> void:
	Input.action_release(InputActions.FIRE)
	var port := finale.find_port()
	if port:
		_use_terminal(port, port.reach - 0.3)
		return
	Input.action_release(InputActions.INTERACT)
	if finale.state != FinalRepair.State.OPEN:
		_stop()
		return
	var here := finale.to_local(_player.global_position)
	var goal := Vector3(0, 0, -SegmentFloor.OUTER) if here.z > -SegmentFloor.OUTER + 1.0 else Vector3(0, 0, -FinalRepair.DISTANCE)
	_walk_towards(finale.to_global(goal), 1.0)


func _use_terminal(terminal: Interactable, reach := 1.7) -> void:
	if _player.global_position.distance_to(terminal.global_position) > reach:
		Input.action_release(InputActions.INTERACT)
		_walk_towards(_avoid(terminal.global_position - _player.global_position), 0.8)
	else:
		_stop()
		Input.action_press(InputActions.INTERACT)


## Weicht ab und zu seitlich aus, falls etwas im Weg steht.
func _avoid(way: Vector3) -> Vector3:
	if fmod(_time, 6.0) > 4.0:
		way = way.rotated(Vector3.UP, 1.2 if fmod(_time, 12.0) > 6.0 else -1.2)
	return _player.global_position + way


## Folgt dem Weg. Nächster Halt ist ein Terminal, wenn eines bereitsteht.
func _travel() -> void:
	var director := _level.director
	Input.action_release(InputActions.FIRE)
	for encounter in director.encounters:
		if encounter.state == Encounter.State.WAITING and encounter.kind == Encounter.Kind.HACK \
				and encounter.contains(_player.global_position, 0.5):
			_use_terminal(encounter._terminals[0])
			return
	# Verpasste Zonen nachholen, bevor es in die Arena geht.
	if _next >= _way.size():
		_walk_towards(_level.path.arena, 1.0)
		return
	var point := _way[_next]
	var gap := Vector2(point.x - _player.global_position.x, point.z - _player.global_position.z).length()
	if gap < 0.65:
		_next += 1
		return
	_walk_towards(point, 1.0)
	_watch_for_trouble(point)


## Nach Niederlage oder Sturz geht es am nächstgelegenen Wegpunkt weiter.
func _find_way_after_reset() -> void:
	var here := _player.global_position
	if here.distance_to(_last_tick_place) > 3.0:
		_next = 0
		for k in _way.size():
			if _way[k].distance_squared_to(here) < _way[_next].distance_squared_to(here):
				_next = k
	_last_tick_place = here


## Nach Kämpfen oder Stürzen kann der Weg verloren sein. Dann zum nächsten Wegpunkt.
func _watch_for_trouble(point: Vector3) -> void:
	_stuck += get_physics_process_delta_time()
	if _player.global_position.distance_to(_last_place) > 1.5:
		_last_place = _player.global_position
		_stuck = 0.0
	if _stuck < 2.5:
		return
	_stuck = 0.0
	_teleports += 1
	if _teleports > 60:
		_time = LEVEL_LIMIT
	var place := _way[maxi(_next - 1, 0)] if _teleports % 3 != 0 else point
	_player.teleport(Transform3D(Basis.IDENTITY, place + Vector3.UP * 0.1))
	_last_tick_place = _player.global_position


func _walk_towards(goal: Vector3, strength: float) -> void:
	var way := goal - _player.global_position
	way.y = 0.0
	if way.length() < 0.25:
		_stop()
		return
	var direction := way.normalized()
	var local := direction.rotated(Vector3.UP, -_level.camera.global_rotation.y) * strength
	_press_axis(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, local.x)
	_press_axis(InputActions.MOVE_FORWARD, InputActions.MOVE_BACK, local.z)
	_jump_at_edges(direction)


func _press_axis(negative: StringName, positive: StringName, value: float) -> void:
	if value < 0.0:
		Input.action_release(positive)
		Input.action_press(negative, -value)
	else:
		Input.action_release(negative)
		Input.action_press(positive, value)


func _jump_at_edges(direction: Vector3) -> void:
	if _player.state != Player.State.GROUND:
		if _player.velocity.y < 0.0:
			Input.action_release(InputActions.JUMP)
		return
	var space := _level.get_world_3d().direct_space_state
	var ahead := _player.global_position + direction * LOOK_AHEAD
	var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(ahead + Vector3.UP, ahead + Vector3.DOWN * 1.2, 1))
	var front := _player.global_position + direction * 0.75
	var block := space.intersect_ray(PhysicsRayQueryParameters3D.create(front + Vector3.UP * 1.3, front, 1))
	if ground.is_empty() or (not block.is_empty() and block.position.y - _player.global_position.y > 0.5):
		_tap(InputActions.JUMP)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)


func _stop() -> void:
	for action: StringName in [InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, InputActions.MOVE_FORWARD, InputActions.MOVE_BACK, InputActions.JUMP]:
		Input.action_release(action)


func _release() -> void:
	_stop()
	Input.action_release(InputActions.FIRE)
	Input.action_release(InputActions.INTERACT)

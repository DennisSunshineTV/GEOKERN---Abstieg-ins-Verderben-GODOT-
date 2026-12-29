extends TestCase
## Checkpoint und Levelzeit.

var _level: Level


func before_each() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 3
	_open()
	await _wait(3)


func after_each() -> void:
	await _close()
	GameSession.current_level = 0
	GameSession.progress = null


func test_touched_checkpoint_counts_after_the_fight() -> void:
	var points := _level.get_checkpoints()
	var director := _level.director
	var index := -1
	for k in points.size():
		if index < 0 and not director.allows_checkpoint(points[k].origin):
			index = k
	check(index >= 0, "Vor einem Checkpoint liegt eine Kampfzone")
	_level.player.teleport(points[index])
	await _wait(20)
	check(GameSession.progress.checkpoint_index < index, "Vor dem Kampf zählt er noch nicht")
	for encounter in director.encounters:
		encounter.reset()
		encounter.skip()
	director.active = null
	_level.player.teleport(_level.spawn_point.global_transform)
	await _wait(20)
	check_equal(GameSession.progress.checkpoint_index, index, "Danach zählt er ohne Rückweg")


func test_time_continues_at_checkpoint() -> void:
	GameSession.progress.set_checkpoint(3, 1)
	GameSession.level_time = 59.0
	GameSession.save()
	var saved := SaveData.from_dictionary(JSON.parse_string(JSON.stringify(GameSession.progress.to_dictionary())))
	check_close(saved.checkpoint_time, 59.0, "Die Zeit steht im Spielstand")
	await _close()
	GameSession.progress = saved
	GameSession._start_index = 1
	_open()
	check_close(GameSession.level_time, 59.0, "Die Uhr läuft dort weiter")
	check_close(_level.player.global_position.distance_to(_level.get_checkpoints()[1].origin), 0.0, "Die Figur steht am Checkpoint")
	check(saved.best_times.is_empty(), "Laden trägt keine Bestzeit ein")
	await _close()
	saved.clear_checkpoint()
	_open()
	check_close(GameSession.level_time, 0.0, "Ein Neustart beginnt bei null")


func _open() -> void:
	_level = load("res://src/levels/level_03/level_03.tscn").instantiate()
	add_child(_level)


func _close() -> void:
	_level.queue_free()
	await _wait(2)


func _wait(ticks: int) -> void:
	for k in ticks:
		await get_tree().physics_frame

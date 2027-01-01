extends TestCase
## Kampfzone mit Terminal: Ohne zu hacken kommt man nicht weiter.

var _level: Level
var _zone: Encounter


func after_each() -> void:
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await _wait(3)


func test_field_closes_before_hacking() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 2
	_level = load("res://src/levels/level_02/level_02.tscn").instantiate()
	add_child(_level)
	await _level.prepare()
	for encounter in _level.director.encounters:
		if encounter.kind == Encounter.Kind.HACK and _zone == null:
			_zone = encounter
	check(_zone != null, "Level 2 hat ein Terminal")
	check(not _zone._barrier.is_closed, "Vorher ist der Weg hinein frei")
	_level.player.teleport(Transform3D(Basis.IDENTITY, _zone.global_position + Vector3.UP * 0.1))
	await _wait(60)
	check(_zone._barrier.is_closed, "Beim Betreten schließt sich die Sperrwand")
	check_equal(_level.director.active, _zone, "Die Zone läuft")
	check_close(_level.director.get_marker().distance_to(_zone._terminals[0].global_position), 2.2, "Die Zielmarke zeigt aufs Terminal")
	await _wait(240)
	check(not _zone._alive.is_empty(), "Die erste Welle kommt sofort, auch ohne Hacken")
	await _defeat_all()
	await _wait(600)
	check(_zone._barrier.is_closed and _zone._alive.is_empty(), "Die Sperrwand bleibt zu, die nächste Welle wartet aufs Terminal")
	_zone._terminals[0].used.emit()
	await _wait(300)
	check(_zone._is_hacking and not _zone._alive.is_empty(), "Beim Hacken kommt die nächste Welle")
	check(_zone._wave >= 1 and _zone.waves.size() >= 3, "Mindestens drei Wellen")
	check(_zone._barrier.is_closed, "Die Sperrwand steht weiter")


func _defeat_all() -> void:
	while not _zone._queue.is_empty():
		await _wait(10)
	for enemy in _zone._alive.duplicate():
		enemy.health.hurt(100000.0)
	await _wait(5)


func _wait(ticks: int) -> void:
	if is_instance_valid(_level):
		_level.player.health.heal(1000.0)
	for k in ticks:
		await get_tree().physics_frame

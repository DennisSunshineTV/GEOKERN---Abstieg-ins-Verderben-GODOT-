extends TestCase
## Kraftfeld einer Kampfzone, wenn die Figur währenddessen hinausgerät.

var _level: Level
var _zone: Encounter


func before_each() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 1
	_level = load("res://src/levels/level_01/level_01.tscn").instantiate()
	add_child(_level)
	await _level.prepare()
	# Die Galerie über der Rotunde: Vor dem Geländer geht es 4 m hinab.
	_zone = _level.director.encounters[3]
	_place(_zone.global_position)
	await _wait(5)
	_zone.start()
	await _wait(5)


func after_each() -> void:
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await _wait(3)


func test_field_opens_when_player_falls_out() -> void:
	check(_zone._barrier.is_closed, "Im Kampf ist das Feld zu")
	_place(Vector3(0, 0.1, -155))
	await _wait(120)
	check(not _zone._barrier.is_closed, "Draußen öffnet es sich")
	check_equal(_zone.state, Encounter.State.ACTIVE, "Der Kampf läuft weiter")
	check(_level.director.get_marker().is_finite(), "Die Zielmarke zeigt zurück")
	check(not _level.battle.is_blocked(Vector3(0, 1.5, -155), _zone.global_position + Vector3(0, 3.0, 3.0)),
			"Schüsse kommen hinein")
	_place(_zone.global_position)
	await _wait(60)
	check(_zone._barrier.is_closed, "Nach der Rückkehr schließt es sich")


func test_field_stays_closed_inside() -> void:
	for spot in _zone.spot.spawns.slice(0, 12):
		_place(spot)
		await _wait(12)
		check(not _zone.is_left, "Bei %s ist die Figur in der Zone" % spot)


func _place(at: Vector3) -> void:
	_level.player.teleport(Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.1))


func _wait(ticks: int) -> void:
	_level.player.health.heal(1000.0)
	for k in ticks:
		await get_tree().physics_frame

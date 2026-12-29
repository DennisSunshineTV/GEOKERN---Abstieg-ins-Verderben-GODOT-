extends TestCase
## Lastenkrake aus Level 7: Der Greifmagnet bleibt nur an einem bereiten Lastanker hängen.
## Dann stürzt sie herunter und ihre Kanzel liegt offen.

var _level: Level


func after_each() -> void:
	_level.queue_free()
	await get_tree().process_frame
	GameSession._end_boss_fight()
	GameSession.progress = null
	GameSession.current_level = 0


func test_magnet_catches_on_a_load_anchor() -> void:
	GameSession._enter_boss_fight(7, SaveData.Difficulty.EASY)
	_level = load("res://src/levels/level_07/level_07.tscn").instantiate()
	get_tree().root.add_child(_level)
	await _level.prepare()
	for k in 1200:
		if _level.director.stage == LevelDirector.Stage.BOSS and _level.director.boss._is_fighting:
			break
		await get_tree().physics_frame
	var boss := _level.director.boss
	var arena := _level.path.arena
	check(boss.global_position.y > arena.y + 8.0, "Sie hängt hoch über der Halle")
	check_equal(boss._open_zones.size(), 0, "Die Kanzel ist geschützt")
	var anchor: Node3D = boss._anchors[0]
	# Neben den Ankern geht der Magnet ins Leere.
	var between := arena + (anchor.global_position - arena).rotated(Vector3.UP, PI / 6.0) * 1.6
	await _stand_at(between, 3.6, boss)
	check_equal(boss._open_zones.size(), 0, "Daneben passiert nichts")
	await _stand_at(anchor.global_position, 8.0, boss)
	check(boss._open_zones.size() > 0, "Am Lastanker springt die Kanzel auf")
	for k in Engine.physics_ticks_per_second:
		await get_tree().physics_frame
	check(boss.global_position.y < arena.y + 5.0, "Sie hängt unten: %.1f m" % (boss.global_position.y - arena.y))
	check(not anchor.is_ready, "Der Anker ist verbraucht")


## Hält die Figur an einer Stelle, bis die Kanzel offen ist oder die Zeit abläuft.
func _stand_at(spot: Vector3, seconds: float, boss: Boss) -> void:
	for k in int(seconds * Engine.physics_ticks_per_second):
		_level.player.health.health = _level.player.health.max_health
		_level.player.teleport(Transform3D(Basis.IDENTITY, spot + Vector3.UP * 0.1))
		await get_tree().physics_frame
		if boss._open_zones.size() > 0:
			return

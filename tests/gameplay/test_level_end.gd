extends TestCase
## Ende eines Levels: Bosskampf, Niederlage und Sieg.

var _level: Level
var _director: LevelDirector


func after_each() -> void:
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await _wait(3)


func test_level_ends_with_its_boss() -> void:
	await _enter_arena(1)
	check(is_instance_valid(_director.boss), "Der Miniboss erscheint")
	check(_director._gate.is_closed, "Das Tor schließt sich")
	_director.boss.health.hurt(100000.0)
	_director.boss._die()
	check_equal(_director.stage, LevelDirector.Stage.VICTORY, "Danach ist das Level geschafft")
	# Bis kurz vor Schluss lässt sich die Figur steuern: 2,8 + 4,2 Sekunden und die Zeit zum Umsehen.
	await _wait(roundi((7.0 + LevelDirector.ROAM_TIME - 0.3) * Engine.physics_ticks_per_second))
	check(not _director.cinematic.is_playing and _level.player.is_controllable, "Nach dem Boss bleibt Zeit zum Umherlaufen")
	var time := GameSession.level_time
	await _director.level_finished
	check_close(GameSession.level_time, time, "Diese Zeit zählt nicht zur Levelzeit")
	check_equal(GameSession.progress.highest_unlocked_level, 2, "Das nächste Level ist frei")


func test_defeat_restarts_the_boss_fight() -> void:
	await _enter_arena(1)
	_level.player.health.hurt(100000.0)
	await _wait(340)
	check_equal(_director.stage, LevelDirector.Stage.EXPLORE, "Es geht am Rücksetzpunkt weiter")
	check(_director.boss == null, "Der Boss ist verschwunden")


func test_victory_counts_when_player_falls_at_the_same_time() -> void:
	await _enter_arena(1)
	_level.player.health.hurt(100000.0)
	_director.boss._die()
	await _wait(340)
	check_equal(_director.stage, LevelDirector.Stage.VICTORY, "Der Sieg bleibt bestehen")
	check(not _level.player.is_down, "Die Figur steht wieder")


func _enter_arena(number: int) -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = number
	_level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	add_child(_level)
	_director = _level.director
	await _level.prepare()
	for encounter in _director.encounters:
		encounter.skip()
	_level.player.teleport(Transform3D(Basis.IDENTITY, _level.path.arena + Vector3.UP * 0.3))
	await _wait(60)


func _wait(ticks: int) -> void:
	for k in ticks:
		await get_tree().physics_frame

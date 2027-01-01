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
	var time := GameSession.level_time
	check(time > 0.0, "Die Levelzeit läuft bis zum Sieg")
	_director.boss.health.hurt(100000.0)
	_director.boss._die()
	check_equal(_director.stage, LevelDirector.Stage.VICTORY, "Danach ist das Level geschafft")
	# Bis kurz vor Schluss lässt sich die Figur steuern: 2,8 + 4,2 Sekunden und die Zeit zum Umsehen.
	check(_director.get_roam_left() < 0.0, "Die Leiste läuft noch nicht")
	await _wait(roundi(7.5 * Engine.physics_ticks_per_second))
	var left := _director.get_roam_left()
	check(left > 9.0 and left < 9.9, "Von 10 Sekunden sind noch %.1f übrig" % left)
	var health := _level.player.health.health
	_level.player.take_hit(Hit.create(Hit.Team.HAZARD, 50.0, _level.player.global_position, Vector3.UP))
	check_close(_level.player.health.health, health, "Fallen verderben den Sieg nicht mehr")
	_level.respawn_player()
	check(_level.player.global_position.distance_to(_level.path.arena) < _level.path.arena_radius, "Nach einem Sturz geht es in der Arena weiter")
	await _wait(roundi((LevelDirector.ROAM_TIME - 0.8) * Engine.physics_ticks_per_second))
	check(_director.get_roam_left() < 0.6, "Die Leiste ist fast abgelaufen: %.1f s" % _director.get_roam_left())
	check(not _director.cinematic.is_playing and _level.player.is_controllable, "Nach dem Boss bleibt Zeit zum Umherlaufen")
	check_close(GameSession.level_time, time, "Die Uhr bleibt mit dem Boss sofort stehen")
	await _director.level_finished
	check_close(GameSession.level_time, time, "Diese Zeit zählt nicht zur Levelzeit")
	check(_director.is_record, "Beim ersten Mal ist es eine neue Bestzeit")
	await get_tree().process_frame
	var results: ResultsScreen = _level.find_children("*", "ResultsScreen", true, false)[0]
	var titles: Array[String] = []
	for row: ResultRow in results.find_children("*", "ResultRow", true, false):
		titles.append((row._layout.get_child(1) as Label).text)
	check(titles.find("Kernsplitter") >= 0 and titles.find("Kernsplitter") + 1 == titles.find("Datenkerne"), "Kernsplitter über den Datenkernen: %s" % [titles])
	check(titles.has("Tode"), "Die Tode stehen in der Auswertung")
	check_equal(GameSession.progress.highest_unlocked_level, 2, "Das nächste Level ist frei")


func test_defeat_restarts_the_boss_fight() -> void:
	await _enter_arena(1)
	_level.player.health.hurt(100000.0)
	await _wait(340)
	check_equal(GameSession.level_deaths, 1, "Der Tod zählt")
	GameSession.progress.set_checkpoint(1, 2)
	GameSession._keep_time()
	GameSession.progress = SaveData.from_dictionary(GameSession.progress.to_dictionary())
	GameSession.begin_level(true)
	check_equal(GameSession.level_deaths, 1, "Fortsetzen übernimmt den Stand")
	GameSession.begin_level()
	check_equal(GameSession.level_deaths, 0, "Ein Neustart beginnt ohne Tode")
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

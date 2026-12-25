extends TestCase
## Ende eines Levels: letzter Kampf in der Arena oder Boss am Kapitelende.

var _level: Level
var _director: LevelDirector


func after_each() -> void:
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await _wait(3)


func test_level_without_boss_ends_after_last_fight() -> void:
	await _enter_arena(1)
	check(_director.boss == null, "Kein Boss mitten im Kapitel")
	check(_director.active == _director.finale, "Der letzte Kampf beginnt in der Arena")
	check(_director._gate.is_closed, "Das Tor schließt sich")
	_director.finale._finish()
	check_equal(_director.stage, LevelDirector.Stage.VICTORY, "Danach ist das Level geschafft")
	await _director.level_finished
	check(GameSession.progress.highest_unlocked_level >= 2, "Das nächste Level ist frei")


func test_defeat_restarts_last_fight() -> void:
	await _enter_arena(1)
	_level.player.health.hurt(100000.0)
	await _wait(340)
	check_equal(_director.finale.state, Encounter.State.WAITING, "Der Kampf steht wieder am Anfang")
	check(_director.active == null, "Kein Kampf aktiv")
	check(not _director._gate.is_closed, "Das Tor ist wieder offen")


func test_victory_counts_when_player_falls_at_the_same_time() -> void:
	await _enter_arena(1)
	_level.player.health.hurt(100000.0)
	_director.finale._finish()
	await _wait(340)
	check_equal(_director.stage, LevelDirector.Stage.VICTORY, "Der Sieg bleibt bestehen")
	check(not _level.player.is_down, "Die Figur steht wieder")


func test_chapter_ends_with_boss() -> void:
	await _enter_arena(4)
	check(_director.finale == null, "Kein zusätzlicher Kampf vor dem Boss")
	check(is_instance_valid(_director.boss), "Der Boss erscheint")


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

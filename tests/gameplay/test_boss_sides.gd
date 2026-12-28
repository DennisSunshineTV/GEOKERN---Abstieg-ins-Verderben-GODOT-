extends TestCase
## Der Grabenkoloss aus Level 2: vorn kein Schaden, an den Seiten weniger, hinten voll.

func test_damage_depends_on_the_side() -> void:
	GameSession._enter_boss_fight(2, SaveData.Difficulty.HARD)
	var level: Level = load("res://src/levels/level_02/level_02.tscn").instantiate()
	get_tree().root.add_child(level)
	await level.prepare()
	for k in 600:
		if level.director.stage == LevelDirector.Stage.BOSS:
			break
		await get_tree().physics_frame
	var boss := level.director.boss
	var front := boss.get_forward()
	check_close(_strike(boss, front), 0.0, "Von vorn")
	check_close(_strike(boss, front.rotated(Vector3.UP, 0.6)), 0.0, "Schräg von vorn")
	check_close(_strike(boss, front.rotated(Vector3.UP, PI * 0.5)), 50.0, "Von links")
	check_close(_strike(boss, front.rotated(Vector3.UP, -PI * 0.5)), 50.0, "Von rechts")
	check_close(_strike(boss, -front), 100.0, "Von hinten")
	check_close(_strike(boss, (-front).rotated(Vector3.UP, 0.6)), 100.0, "Schräg von hinten")
	var wheel := boss.model.part("Wheel").find_children("*", "HitZone", true, false)[0] as HitZone
	var before := boss.health.health
	for turn: float in [0.0, PI * 0.5, -PI * 0.5, PI]:
		var from := front.rotated(Vector3.UP, turn)
		wheel.take_hit(Hit.create(Hit.Team.PLAYER, 100.0, wheel.global_position, -from))
	check_equal(boss.health.health, before, "Die Walze lässt nichts durch")
	level.queue_free()
	await get_tree().process_frame
	GameSession._end_boss_fight()
	GameSession.progress = null
	GameSession.current_level = 0


## Schaden eines Treffers mit 100 Punkten, der aus Richtung [param from] kommt.
func _strike(boss: Boss, from: Vector3) -> float:
	var before := boss.health.health
	boss.take_hit(Hit.create(Hit.Team.PLAYER, 100.0, boss.global_position + from * 3.0, -from))
	return before - boss.health.health

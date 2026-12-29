extends TestCase
## „Wehre … ab“: Nur Abschüsse zählen, Herumlaufen genügt nicht.


func test_only_defeated_enemies_count() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 6
	var level: Level = load("res://src/levels/level_06/level_06.tscn").instantiate()
	add_child(level)
	await level.prepare()
	var zone := level.director.encounters[1]
	check_equal(zone.kind, Encounter.Kind.REPEL, "Aufgabe")
	level.player.teleport(Transform3D(Basis.IDENTITY, zone.global_position + Vector3.UP * 0.1))
	await _wait(level, 0.1)
	if zone.state == Encounter.State.WAITING:
		zone.start()
	var total := zone.count_attackers()
	check(total >= 4, "Angreifer: %d" % total)
	check(zone.get_objective().ends_with("(0 von %d)" % total), zone.get_objective())
	await _wait(level, 36.0)
	check_equal(zone.state, Encounter.State.ACTIVE, "Abwarten schafft die Aufgabe nicht")
	check(zone.get_objective().ends_with("(0 von %d)" % total), zone.get_objective())
	for k in 60:
		for enemy: Enemy in zone._alive.duplicate():
			if is_instance_valid(enemy) and not enemy._is_dead:
				check(enemy.is_flying, "Nur Drohnen greifen an")
				enemy.health.hurt(100000.0)
		await _wait(level, 0.25)
		if zone.state == Encounter.State.DONE:
			break
	check_equal(zone.state, Encounter.State.DONE, "Alle abgewehrt")
	level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().process_frame


func _wait(level: Level, seconds: float) -> void:
	for k in int(seconds * Engine.physics_ticks_per_second):
		level.player.health.heal(1000.0)
		await get_tree().physics_frame

extends TestCase
## Wer vom Weg stürzt und unten auf festem Boden landet, wird zurückgesetzt.


func test_player_returns_from_the_ground_below() -> void:
	Level.with_gameplay = false
	var level: Level = load("res://src/levels/level_05/level_05.tscn").instantiate()
	get_tree().root.add_child(level)
	await _wait(0.5)
	var start := level.player.global_position
	# Schluchtgrund neben der Brücke, 12 m unter dem Weg.
	var space := level.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(15, 1, -1), Vector3(15, -30, -1), 1))
	check(not hit.is_empty(), "Boden unter der Brücke")
	check(level.is_lost(hit.position), "Von dort führt kein Weg hinauf")
	check(not level.is_lost(start), "Der Start liegt auf dem Weg")
	level._floor_height = hit.position.y
	level.player.teleport(Transform3D(Basis.IDENTITY, hit.position + Vector3.UP * 0.3))
	await _wait(2.4)
	check(level.player.global_position.y > start.y - 1.0, "Zurück auf dem Weg: %s" % level.player.global_position)
	level.queue_free()
	await get_tree().process_frame
	Level.with_gameplay = true


func _wait(seconds: float) -> void:
	for k in int(seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame

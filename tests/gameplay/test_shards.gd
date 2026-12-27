extends TestCase
## Kernsplitter: Gezählt wird, was im Level liegt, nicht was Gegner fallen lassen.

func test_only_placed_shards_count() -> void:
	GameSession.progress = SaveData.new()
	GameSession.current_level = 1
	var level: Level = load("res://src/levels/level_01/level_01.tscn").instantiate()
	add_child(level)
	await level.prepare()
	var spot := level.director.layout.cores[0]
	level.player.teleport(Transform3D(Basis.IDENTITY, spot + Vector3.DOWN * 0.9))
	for k in 60:
		await get_tree().physics_frame
	var found := GameSession.progress.count_shards(1)
	check(found >= 1, "Ein liegender Splitter zählt")
	var cores := GameSession.progress.cores
	level.director._on_collected(Pickups.Kind.CORE, -1)
	check_equal(GameSession.progress.cores, cores + 1, "Beute füllt das Guthaben")
	check_equal(GameSession.progress.count_shards(1), found, "Beute zählt nicht als Splitter")
	level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().physics_frame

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
	var pickups := level.director.pickups
	check(pickups._items.all(func(item: Pickups.Item) -> bool: return not item.is_loot()), "Liegende Splitter bleiben gelb")
	var before := pickups._items.size()
	level.director._on_crate_broken(level.find_children("*", "Crate", true, false)[0] as Crate)
	var loot := pickups._items.filter(func(item: Pickups.Item) -> bool: return item.is_loot())
	check(loot.size() >= 3 and pickups._items.size() >= before + 3, "Kerne aus Kisten sind orange Beute")
	check_equal(pickups._loot_batch.get_instance_shader_parameter(&"glow_tint"), Pickups.LOOT_COLOR, "Farbe der Beute")
	level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().physics_frame


## Nach dem Laden am Checkpoint liegen eingesammelte Splitter nicht noch einmal da.
func test_collected_shards_stay_gone_after_loading() -> void:
	var saved := SaveData.new()
	for index: int in [3, 5]:
		saved.collect_shard(2, index)
	# Aus einem früheren Durchlauf: zählt, liegt in diesem aber noch da.
	saved.add_shard(2, 7)
	saved.set_checkpoint(2, 1)
	GameSession.progress = SaveData.from_dictionary(JSON.parse_string(JSON.stringify(saved.to_dictionary())))
	GameSession.current_level = 2
	GameSession._start_index = GameSession.progress.checkpoint_index
	var level: Level = load("res://src/levels/level_02/level_02.tscn").instantiate()
	add_child(level)
	var left: Array = level.director.pickups._items.filter(func(item: Pickups.Item) -> bool:
		return item.kind == Pickups.Kind.CORE).map(func(item: Pickups.Item) -> int: return item.index)
	check_equal(level.start_index, 1, "Es geht am Checkpoint weiter")
	check_equal(GameSession.progress.count_shards(2), 3, "Die Anzahl bleibt")
	check(not left.has(3) and not left.has(5), "Eingesammelte Splitter sind weg")
	check(left.has(7), "Splitter aus früheren Durchläufen liegen wieder da")
	check_equal(left.size(), level.director.layout.cores.size() - 2, "Alle übrigen liegen da")
	level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().physics_frame


## Spielstände aus der Zeit vor der Liste.
func test_old_saves_keep_collected_shards() -> void:
	var saved := SaveData.new()
	saved.add_shard(2, 4)
	saved.set_checkpoint(2, 1)
	var old := saved.to_dictionary()
	old.erase("run_shards")
	check(SaveData.from_dictionary(old).run_shards.has(4), "Erster Durchlauf: Splitter bleibt weg")
	saved.complete_level(2, 100.0)
	saved.set_checkpoint(2, 1)
	old = saved.to_dictionary()
	old.erase("run_shards")
	check(SaveData.from_dictionary(old).run_shards.is_empty(), "Geschafftes Level: unklar, also liegt alles da")

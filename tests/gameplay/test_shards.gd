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


## Eingesammelte Splitter liegen nie wieder da, weder nach dem Laden noch nach einem Neustart.
func test_collected_shards_stay_gone() -> void:
	for start: int in [1, -1]:
		var saved := SaveData.new()
		for index: int in [3, 5]:
			saved.add_shard(2, index)
		var level := _load_level(_reload(saved), start)
		var left: Array = level.director.pickups._items.filter(func(item: Pickups.Item) -> bool:
			return item.kind == Pickups.Kind.CORE).map(func(item: Pickups.Item) -> int: return item.index)
		check_equal(level.start_index, start, "Startpunkt")
		check_equal(GameSession.progress.count_shards(2), 2, "Die Anzahl bleibt")
		check(not left.has(3) and not left.has(5), "Eingesammelte Splitter sind weg")
		check_equal(left.size(), level.director.layout.cores.size() - 2, "Alle übrigen liegen da")
		await _close(level)


## Gegner, Kisten, Kampfzonen und Boss zahlen nur beim ersten Mal, auch nach dem Laden.
func test_loot_pays_only_once() -> void:
	var level := _load_level(SaveData.new(), -1)
	check(_plunder(level) > 0, "Beim ersten Mal gibt es Energiekerne")
	var saved := _reload(GameSession.progress)
	await _close(level)
	level = _load_level(saved, -1)
	check_equal(_plunder(level), 0, "Beim zweiten Mal nicht mehr")
	await _close(level)
	level = _load_level(SaveData.new(), -1)
	check(_plunder(level) > 0, "Eine neue Kampagne beginnt von vorn")
	await _close(level)


## Aufgaben ohne Ende schicken Nachschub, der nichts wert ist.
func test_endless_waves_do_not_pay() -> void:
	var level := _load_level(SaveData.new(), -1)
	var zone := level.director.encounters[0]
	var ids: Array[String] = []
	for k in zone.count_attackers() + 3:
		zone._spawn(DroneEnemy)
		ids.append(zone._alive.back().loot_id)
	check_equal(ids.count(""), 3, "Nur die geplanten Gegner zahlen")
	check(ids[0] != ids[1], "Jeder Gegner zählt einzeln")
	await _close(level)


func test_old_saves_count_finished_levels_as_looted() -> void:
	var saved := SaveData.new()
	saved.complete_level(1, 100.0)
	var old := saved.to_dictionary()
	old.erase("loot")
	var loaded := SaveData.from_dictionary(old)
	check(not loaded.claim_loot(1, "boss"), "Geschaffte Level sind leer geräumt")
	check(loaded.claim_loot(2, "boss"), "Offene Level zahlen noch")


## Holt aus jeder Art von Quelle einmal alles heraus. Liefert die Zahl der Energiekerne.
func _plunder(level: Level) -> int:
	var director := level.director
	var before := GameSession.progress.cores
	for crate: Crate in level.find_children("*", "Crate", true, false):
		director._on_crate_broken(crate)
	var zone := director.encounters[0]
	zone._spawned = 0
	zone._spawn(DroneEnemy)
	director.level.player.combat.energy = 0.0
	director._on_enemy_defeated(zone._alive.back())
	director._on_encounter_finished(zone)
	check_equal(director.level.player.combat.energy, 0.0, "Gegner und Bereiche laden die Druckwelle nicht auf")
	director._pay_boss(level.player.global_position)
	var loot := director.pickups._items.filter(func(item: Pickups.Item) -> bool: return item.is_loot())
	return loot.size() + GameSession.progress.cores - before


func _reload(data: SaveData) -> SaveData:
	return SaveData.from_dictionary(JSON.parse_string(JSON.stringify(data.to_dictionary())))


func _load_level(progress: SaveData, start: int) -> Level:
	GameSession.progress = progress
	GameSession.current_level = 2
	GameSession._start_index = start
	var level: Level = load("res://src/levels/level_02/level_02.tscn").instantiate()
	add_child(level)
	return level


func _close(level: Level) -> void:
	level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().physics_frame

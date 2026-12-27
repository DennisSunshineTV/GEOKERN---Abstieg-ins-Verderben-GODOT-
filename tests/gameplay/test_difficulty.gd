extends TestCase
## Schwierigkeitsgrade: Leicht ist die Grundlage, danach wird alles strenger.

const STEEL_WARDEN := preload("res://src/bosses/types/boss_01_steel_warden.gd")
const GRADES: Array[SaveData.Difficulty] = [SaveData.Difficulty.EASY, SaveData.Difficulty.NORMAL, SaveData.Difficulty.HARD]


func after_each() -> void:
	GameSession.current_level = 0
	GameSession.progress = null
	await get_tree().physics_frame


func test_every_grade_is_stricter() -> void:
	var rules: Array[DifficultyRules] = []
	for grade in GRADES:
		rules.append(DifficultyRules.create(grade))
	check_close(rules[0].damage_taken * rules[0].enemy_health * rules[0].boss_health * rules[0].healing, 1.0, "Leicht ist die Grundlage")
	for k in 2:
		check(rules[k + 1].damage_taken > rules[k].damage_taken, "Mehr Schaden")
		check(rules[k + 1].enemy_health > rules[k].enemy_health, "Zähere Gegner")
		check(rules[k + 1].boss_health > rules[k].boss_health, "Zähere Bosse")
		check(rules[k + 1].enemy_speed > rules[k].enemy_speed, "Schnellere Geschosse")
		check(rules[k + 1].attackers > rules[k].attackers, "Mehr Angreifer")
		check(rules[k + 1].healing < rules[k].healing, "Weniger Heilung")


func test_level_follows_the_grade() -> void:
	var placed: Array[int] = []
	var dropped: Array[int] = []
	var life: Array[float] = []
	for grade in GRADES:
		GameSession.progress = SaveData.new()
		GameSession.progress.difficulty = grade
		GameSession.current_level = 1
		var level: Level = load("res://src/levels/level_01/level_01.tscn").instantiate()
		add_child(level)
		await level.prepare()
		placed.append(_count_healing(level))
		for k in 6:
			level.director._drop_healing(level.player.global_position + Vector3(0, 1, -6), 1)
		dropped.append(_count_healing(level) - placed[-1])
		var boss: Boss = STEEL_WARDEN.new()
		level.add_child(boss)
		life.append(boss.health.max_health)
		check_close(boss._get_timed_damage(0.1), life[0] * 0.1, "Aufgaben unter Zeitdruck bleiben gleich")
		level.queue_free()
		await get_tree().physics_frame
	check_equal(placed, [3, 2, 1] as Array[int], "Heilpakete im Level")
	check_equal(dropped, [6, 4, 2] as Array[int], "Heilpakete nach sechs Kämpfen")
	check(life[0] < life[1] and life[1] < life[2], "Bosse halten länger durch: %s" % [life])


## Der Umbruch steht vom ersten Buchstaben an fest, kein Wort rutscht in die nächste Zeile.
func test_radio_text_does_not_reflow() -> void:
	GameSession.current_level = 1
	GameSession.progress = SaveData.new()
	var level: Level = load("res://src/levels/level_01/level_01.tscn").instantiate()
	add_child(level)
	await level.prepare()
	var line := level.director.hud._line
	line.text = "Das ist der Stahlwächter. Er sollte das Tor schützen, nicht verschließen! ".repeat(2)
	line.visible_ratio = 1.0
	await get_tree().process_frame
	var lines := line.get_line_count()
	var last := line.text.rfind("verschließen")
	var place := line.get_character_bounds(last)
	check(lines > 1, "Der Text braucht mehrere Zeilen")
	line.visible_characters = last + 3
	check_equal(line.get_line_count(), lines, "Zeilen stehen fest")
	check_equal(line.get_character_bounds(last), place, "Das Wort beginnt schon in seiner Zeile")
	level.queue_free()


func _count_healing(level: Level) -> int:
	return level.director.pickups._items.filter(func(item: Pickups.Item) -> bool: return item.kind == Pickups.Kind.HEALTH).size()

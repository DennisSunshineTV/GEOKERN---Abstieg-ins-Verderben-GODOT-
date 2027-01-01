extends TestCase
## Die zuletzt benutzte Waffe kommt mit ins nächste Level, Level 1 beginnt mit dem Impulsgewehr.

var _level: Level


func before_each() -> void:
	Level.with_gameplay = false
	GameSession.progress = SaveData.new()


func after_each() -> void:
	Level.with_gameplay = true
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.is_boss_fight = false
	GameSession.progress = null
	await get_tree().process_frame


func test_last_weapon_stays_in_hand() -> void:
	await _enter(1)
	check_equal(_get_weapon(), &"pulse_rifle", "Level 1 beginnt mit dem Impulsgewehr")
	_level.player.combat.select_weapon(1)
	for k in 180:
		await get_tree().physics_frame
	check_equal(_get_weapon(), &"shotgun", "Gewechselt")
	await _enter(2)
	check_equal(_get_weapon(), &"shotgun", "Level 2 beginnt mit der letzten Waffe")
	await _enter(1, 0)
	check_equal(_get_weapon(), &"shotgun", "Fortsetzen mitten in Level 1 behält sie")
	await _enter(1)
	check_equal(_get_weapon(), &"pulse_rifle", "Level 1 von vorn beginnt wieder mit dem Impulsgewehr")
	await _enter(2)
	check_equal(_get_weapon(), &"pulse_rifle", "Wer dabei bleibt, behält auch sie")
	GameSession.progress.weapon = &"arc_caster"
	await _enter(3)
	check_equal(_get_weapon(), &"pulse_rifle", "Eine noch gesperrte Waffe gibt es nicht")


func _enter(number: int, start_index := -1) -> void:
	if is_instance_valid(_level):
		_level.queue_free()
		await get_tree().process_frame
	GameSession.current_level = number
	GameSession._start_index = start_index
	_level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	add_child(_level)
	await get_tree().process_frame


func _get_weapon() -> StringName:
	return _level.player.combat.weapon.id

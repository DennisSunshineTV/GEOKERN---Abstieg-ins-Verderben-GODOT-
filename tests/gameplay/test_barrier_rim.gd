extends TestCase
## Das Kraftfeld steht an der Kante der Plattform: Dahinter darf niemand abstürzen.

func test_nobody_falls_between_platform_and_field() -> void:
	for number: int in [3, 11, 33]:
		GameSession.progress = SaveData.new()
		GameSession.current_level = number
		var level: Level = load(GameSession.CAMPAIGN.get_level(number).scene_path).instantiate()
		add_child(level)
		await get_tree().physics_frame
		await get_tree().physics_frame
		for zone in level.director.encounters:
			zone.find_rim()
			zone._barrier.set_closed(true)
			await get_tree().physics_frame
			for k in 72:
				_push(level, zone, TAU * k / 72)
			zone._barrier.set_closed(false)
		level.queue_free()
		await get_tree().physics_frame
	GameSession.current_level = 0
	GameSession.progress = null


## Schiebt die Figur von innen Schritt für Schritt nach außen, bis das Feld sie aufhält. Sie muss auf festem Boden stehen bleiben.
func _push(level: Level, zone: Encounter, angle: float) -> void:
	var way := Vector3(sin(angle), 0, cos(angle))
	var distance: float = Array(zone._rim).min() - 1.2
	var start := zone.global_position + way * distance
	var ground := level.battle.find_floor(start, 1.5, 3.0)
	if is_nan(ground):
		# Hier steht eine Kiste oder Säule.
		return
	var player := level.player
	player.global_position = Vector3(start.x, ground + 0.4, start.z)
	for step in 60:
		if player.move_and_collide(way * 0.2):
			break
		ground = level.battle.find_floor(player.global_position, 1.5, 3.0)
		if not is_nan(ground):
			player.global_position.y = ground + 0.4
	var offset := player.global_position - zone.global_position
	var place := "Level %d, Zone %d, %d Grad" % [level.director.number, zone.number, roundi(rad_to_deg(angle))]
	check(Vector2(offset.x, offset.z).length() < zone._get_rim(offset) + 0.1, "%s: Das Feld hält die Figur auf (%.2f, Feld %.2f)" % [place, Vector2(offset.x, offset.z).length(), zone._get_rim(offset)])
	var has_floor := false
	for side: Vector3 in [Vector3.ZERO, -way * 0.35]:
		has_floor = has_floor or not is_nan(level.battle.find_floor(player.global_position + side, 1.5, 4.0))
	check(has_floor, "%s: Unter der Figur ist Boden" % place)

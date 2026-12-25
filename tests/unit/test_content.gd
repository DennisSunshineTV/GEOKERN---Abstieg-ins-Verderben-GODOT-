extends TestCase
## Prüft, dass zu jedem Level Aufbau, Finale, Texte und Klänge vorhanden sind.


func test_every_level_has_story() -> void:
	for number in range(1, SaveData.LEVEL_COUNT + 1):
		var story := Story.get_level(number)
		var ending := "boss" if GameSession.CAMPAIGN.is_chapter_end(number) else "finale"
		for key: String in ["objective", "intro", "fights", ending, "win", "data"]:
			check(not story.get(key, []).is_empty(), "Level %d: „%s“ fehlt" % [number, key])
		check_equal(story.data.size(), 3, "Level %d: Datenkerne" % number)
		for line: Array in story.intro + story.fights + [story.get(ending, [""]), story.win]:
			check(Story.SPEAKERS.has(line[0]), "Level %d: unbekannte Stimme %s" % [number, line[0]])


func test_every_level_has_a_complete_layout() -> void:
	for number in range(1, SaveData.LEVEL_COUNT + 1):
		var base := "res://src/levels/level_%02d/level_%02d" % [number, number]
		var layout: LevelLayout = load(base + "_layout.tres")
		var path: LevelPath = load(base + "_path.tres")
		check(layout.encounters.size() >= 3, "Level %d: nur %d Kampfzonen" % [number, layout.encounters.size()])
		check_equal(layout.data.size(), 3, "Level %d: Datenkerne" % number)
		check(layout.cores.size() >= 80, "Level %d: nur %d Kerne" % [number, layout.cores.size()])
		for spot in layout.encounters:
			check(spot.spawns.size() >= 6, "Level %d: Kampfzone mit %d Gegnerplätzen" % [number, spot.spawns.size()])
			check(_is_on_way(path, spot.center, 8.0), "Level %d: Kampfzone abseits des Wegs bei %s" % [number, spot.center])
		if GameSession.CAMPAIGN.is_chapter_end(number):
			check(layout.finale == null, "Level %d: Boss und Finale zugleich" % number)
		else:
			check(layout.finale != null and layout.finale.spawns.size() >= 12, "Level %d: zu wenig Platz fürs Finale" % number)
			check(layout.finale != null and layout.finale.posts.size() >= 3, "Level %d: Finale ohne Stellen für Aufbauten" % number)
		var gate := Vector2(layout.gate.x - path.arena.x, layout.gate.z - path.arena.z)
		check(gate.length() > path.arena_radius, "Level %d: Tor steht in der Arena" % number)


func test_only_chapters_end_with_a_boss() -> void:
	var numbers: Array[int] = []
	for number in range(1, SaveData.LEVEL_COUNT + 1):
		if GameSession.CAMPAIGN.is_chapter_end(number):
			numbers.append(number)
			var files := Array(ResourceLoader.list_directory("res://src/bosses/types"))
			check(files.any(func(file: String) -> bool: return file.begins_with("boss_%02d_" % number)), "Level %d: Boss fehlt" % number)
	check_equal(numbers, [4, 8, 12, 16, 20] as Array[int], "Level mit Boss")


func test_all_sounds_exist() -> void:
	var pattern := RegEx.create_from_string("Sound\\.play(?:_ui)?(?:\\.bind)?\\(([^,)]+)")
	var names := RegEx.create_from_string("&\"([a-z_]+)\"")
	var missing: Array[String] = []
	for path in _list_scripts("res://src"):
		for call_match in pattern.search_all(FileAccess.get_file_as_string(path)):
			for found in names.search_all(call_match.get_string(1)):
				if not ResourceLoader.exists("res://src/audio/sounds/%s.res" % found.get_string(1)) \
						and not found.get_string(1) in missing:
					missing.append(found.get_string(1))
	for weapon in PlayerCombat.WEAPONS:
		if not ResourceLoader.exists("res://src/audio/sounds/%s.res" % weapon.sound):
			missing.append(weapon.sound)
	check(missing.is_empty(), "Klänge fehlen: %s" % [missing])


func test_music_layers_fit_together() -> void:
	for chapter in range(1, 6):
		var calm: AudioStream = load("res://src/audio/music/explore_%d.res" % chapter)
		var fight: AudioStream = load("res://src/audio/music/combat_%d.res" % chapter)
		check_close(calm.get_length(), fight.get_length(), "Kapitel %d: gleiche Länge" % chapter)
		check(ResourceLoader.exists("res://src/audio/music/boss_%d.res" % chapter), "Kapitel %d: Bossmusik" % chapter)


func _is_on_way(path: LevelPath, center: Vector3, limit: float) -> bool:
	for k in path.points.size() - 1:
		if Geometry3D.get_closest_point_to_segment(center, path.points[k], path.points[k + 1]).distance_to(center) < limit:
			return true
	return false


func _list_scripts(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for name in DirAccess.get_files_at(folder):
		if name.get_extension() == "gd":
			found.append(folder.path_join(name))
	for name in DirAccess.get_directories_at(folder):
		found.append_array(_list_scripts(folder.path_join(name)))
	return found

extends TestCase
## Prüft, dass zu jedem Level Aufbau, Boss, Texte und Klänge vorhanden sind.


func test_every_level_has_story() -> void:
	for number in _list_built():
		var story := Story.get_level(number)
		for key: String in ["objective", "intro", "fights", "boss", "win", "data"]:
			check(not story.get(key, []).is_empty(), "Level %d: „%s“ fehlt" % [number, key])
		check_equal(story.data.size(), 3, "Level %d: Datenkerne" % number)
		for line: Array in story.intro + story.fights :
			check(Story.SPEAKERS.has(line[0]), "Level %d: unbekannte Stimme %s" % [number, line[0]])


func test_story_is_told_for_every_level() -> void:
	check_equal(Journey.PARTS.size(), 50, "Teile der Geschichte")
	for number in range(1, 51):
		check(Journey.PARTS.get(number, "").length() > 150, "Level %d: Teil der Geschichte" % number)


func test_every_level_has_a_complete_layout() -> void:
	for number in _list_built():
		var base := "res://src/levels/level_%02d/level_%02d" % [number, number]
		var layout: LevelLayout = load(base + "_layout.tres")
		var path: LevelPath = load(base + "_path.tres")
		check(layout.encounters.size() >= 3, "Level %d: nur %d Kampfzonen" % [number, layout.encounters.size()])
		check_equal(layout.data.size(), 3, "Level %d: Datenkerne" % number)
		check(layout.cores.size() >= 80, "Level %d: nur %d Kerne" % [number, layout.cores.size()])
		for spot in layout.encounters:
			check(spot.spawns.size() >= 6, "Level %d: Kampfzone mit %d Gegnerplätzen" % [number, spot.spawns.size()])
			check(_is_on_way(path, spot.center, 8.0), "Level %d: Kampfzone abseits des Wegs bei %s" % [number, spot.center])
		var gate := Vector2(layout.gate.x - path.arena.x, layout.gate.z - path.arena.z)
		check(gate.length() > path.arena_radius, "Level %d: Tor steht in der Arena" % number)


## Hebel, Räder und Riegel statt des Hack-Pults.
func test_devices_match_their_models() -> void:
	for id in Terminal.DEVICES:
		var device: Dictionary = Terminal.DEVICES[id]
		var model := (load(Terminal.DEVICE_PATH % device.model) as PackedScene).instantiate()
		for move: Array in device.get("moves", []) + device.get("spins", []):
			check(model.has_node("%" + move[0]), "%s: Teil %s fehlt" % [id, move[0]])
		model.free()
	for number: int in Missions.LEVELS:
		for step: Dictionary in Missions.LEVELS[number]:
			if step.has("device"):
				check(Terminal.DEVICES.has(step.device), "Level %d: Gerät %s" % [number, step.device])
			# Nur in Level 8 geht es wirklich um Rechner.
			elif step.kind == Encounter.Kind.RESTORE:
				check_equal(number, 8, "Aufgabe „%s“ zeigt das Hack-Pult" % step.goal)


## Der erste Datenkern am Weg ist Nummer 1. Danach richten sich Zähler und Tagebuch.
func test_data_cores_follow_the_way() -> void:
	for number in _list_built():
		var base := "res://src/levels/level_%02d/level_%02d" % [number, number]
		var layout: LevelLayout = load(base + "_layout.tres")
		var path: LevelPath = load(base + "_path.tres")
		var last := -1
		for item in layout.data:
			var nearest := 0
			var gap := INF
			for step in int(path.get_length()):
				var distance := path.sample(step).distance_to(item)
				if distance < gap:
					gap = distance
					nearest = step
			check(nearest > last, "Level %d: Datenkern bei %d m liegt vor dem bei %d m" % [number, nearest, last])
			last = nearest


func test_every_level_has_its_own_boss() -> void:
	var files := Array(ResourceLoader.list_directory("res://src/bosses/types"))
	var names: Array[String] = []
	for number in _list_built():
		var found := files.filter(func(file: String) -> bool: return file.begins_with("boss_%02d_" % number) and file.ends_with(".gd"))
		check_equal(found.size(), 1, "Level %d: Bosse" % number)
		names.append_array(found)
	check(names.size() == _list_built().size(), "Jeder Boss kommt genau einmal vor")


func test_missions_fit_the_layout() -> void:
	for number: int in Missions.LEVELS:
		if not GameSession.CAMPAIGN.get_level(number).is_built():
			continue
		var layout: LevelLayout = load("res://src/levels/level_%02d/level_%02d_layout.tres" % [number, number])
		var steps: Array = Missions.LEVELS[number]
		check_equal(steps.size(), layout.encounters.size(), "Level %d: Aufträge und Kampfzonen" % number)
		for k in mini(steps.size(), layout.encounters.size()):
			check(layout.encounters[k].posts.size() >= int(steps[k].get("count", 1)), "Level %d, Zone %d: zu wenig Platz für Aufbauten" % [number, k])


func test_zones_lie_on_the_way_with_room_for_devices() -> void:
	for number in range(1, 51):
		var level := GameSession.CAMPAIGN.get_level(number)
		if level == null or not level.is_built():
			continue
		var base := level.scene_path.get_basename()
		var layout: LevelLayout = load(base + "_layout.tres")
		var path: LevelPath = load(base + "_path.tres")
		for spot in layout.encounters:
			var gap := INF
			for step in int(path.get_length()):
				gap = minf(gap, path.sample(step).distance_to(spot.center))
			# Auslöseradius aus Encounter.get_reach() abzüglich Spielraum.
			check(gap < clampf(spot.radius + 1.2, 6.8, 13.5) - 1.6, "Level %d: Der Weg führt %.1f m an einer Kampfzone vorbei" % [level.number, gap])
			var places := spot.pick_posts(3)
			for a in places.size():
				for b in a:
					check(places[a].distance_to(places[b]) > 1.8, "Level %d: Aufbauten stehen ineinander" % level.number)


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
	var known: Dictionary[int, int] = {}
	for level in range(1, SaveData.LEVEL_COUNT + 1):
		var calm: AudioStreamWAV = load("res://src/audio/music/level_%02d_explore.res" % level)
		var fight: AudioStreamWAV = load("res://src/audio/music/level_%02d_combat.res" % level)
		check_close(calm.get_length(), fight.get_length(), "Level %d: gleiche Länge" % level)
		check(calm.loop_mode == AudioStreamWAV.LOOP_FORWARD and fight.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Level %d: läuft als Schleife" % level)
		for stream: AudioStreamWAV in [calm, fight]:
			var mark := hash(stream.data)
			check(not known.has(mark), "Level %d klingt wie Level %d" % [level, known.get(mark, 0)])
			known[mark] = level
	check(ResourceLoader.exists("res://src/audio/music/level_50_boss.res"), "Level 50: eigene Bossmusik")
	for chapter in range(1, 6):
		check(ResourceLoader.exists("res://src/audio/music/boss_%d.res" % chapter), "Kapitel %d: Bossmusik" % chapter)


## Das Level bestimmt die Spur, nicht das Kapitel.
func test_each_level_plays_its_own_music() -> void:
	for level: int in [1, 17, 50]:
		Sound.play_music(&"explore", level)
		check(await _has_track("level_%02d_explore" % level), "Level %d: ruhige Spur" % level)
		check(await _has_track("level_%02d_combat" % level), "Level %d: Kampfspur" % level)
	for pair: Array in [[20, "boss_2"], [41, "boss_5"], [50, "level_50_boss"]]:
		Sound.play_music(&"boss", pair[0])
		check(await _has_track(pair[1]), "Level %d: Bossmusik %s" % pair)
	Sound.play_music(&"")


func _has_track(id: String) -> bool:
	for k in 120:
		for player: AudioStreamPlayer in Sound.find_children("*", "AudioStreamPlayer", true, false):
			if player.stream and player.stream.resource_path.ends_with(id + ".res"):
				return true
		await get_tree().process_frame
	return false


func _list_built() -> Array[int]:
	var result: Array[int] = []
	for chapter in GameSession.CAMPAIGN.chapters:
		for level in chapter.levels:
			if level.is_built():
				result.append(level.number)
	return result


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


## Die Seite „Waffen“ rechnet alles aus den Waffendaten aus.
func test_weapon_cards_show_the_real_values() -> void:
	for weapon in PlayerCombat.WEAPONS:
		check(weapon.description.length() > 50, "%s hat eine Beschreibung" % weapon.id)
	var shotgun := WeaponCard.get_facts(PlayerCombat.WEAPONS[0])
	check_equal(shotgun["Schaden"], "110", "Schaden der Shotgun")
	check_equal(shotgun["Reichweite"].replace("\u00a0", " "), "15 m", "Reichweite der Shotgun")
	check_equal(shotgun["Magazin"], "7", "Magazin der Shotgun")
	check("110 bis 3 m, 88 bis 6 m, 66 bis 9 m, 44 bis 12 m, 22 bis 15 m" in WeaponCard.get_text(PlayerCombat.WEAPONS[0]).replace("\u00a0", " "), "Die Stufen stehen im Text")
	check_equal(WeaponCard.get_facts(PlayerCombat.WEAPONS[2])["Schaden"], "9 × 9", "Mehrere Kugeln")
	check_equal(WeaponCard.get_upgrades(PlayerCombat.WEAPONS[0]).size(), 2, "Verbesserungen der Shotgun")
	check_equal(WeaponCard.get_upgrades(PlayerCombat.WEAPONS[1]).size(), 2, "Verbesserungen des Impulsgewehrs")

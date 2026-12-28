extends TestCase
## Bosse erscheinen mit dem Gesicht zum Eingang. Davon leben die Vorstellung vor dem Kampf und
## die Bilder der Bossauswahl.


func test_bosses_face_the_entrance() -> void:
	# Eingänge in verschiedenen Himmelsrichtungen.
	for number: int in [1, 11, 20]:
		GameSession.progress = SaveData.new()
		GameSession.current_level = number
		var level: Level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
		add_child(level)
		var director := level.director
		director._spawn_boss()
		var entrance := (Vector3(director.layout.gate.x, 0, director.layout.gate.z) - level.path.arena) * Vector3(1, 0, 1)
		check(director.boss.get_forward().dot(entrance.normalized()) > 0.9, "Boss %d blickt zum Eingang" % number)
		level.free()
		await get_tree().process_frame
	GameSession.current_level = 0
	GameSession.progress = null

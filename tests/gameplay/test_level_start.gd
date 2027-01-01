extends TestCase
## Startfahrt: Die Kamera gleitet ruhig hinter die Figur und blickt dabei immer nach vorn ins Level.

## Zeitfenster, über das gemessen wird.
const WINDOW := 0.25

var _level: Level


func after_each() -> void:
	_level.queue_free()
	GameSession.current_level = 0
	GameSession.progress = null
	for k in 3:
		await get_tree().physics_frame


## In Level 1 beginnt der Weg vor der Figur, in Level 5 schon in ihrem Rücken.
const LEVELS: Array[int] = [1, 5, 6]


func test_start_flight_turns_calmly() -> void:
	for number in LEVELS:
		if is_instance_valid(_level):
			_level.queue_free()
			await get_tree().process_frame
		GameSession.progress = SaveData.new()
		GameSession.current_level = number
		_level = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
		add_child(_level)
		var cinematic := _level.director.cinematic
		await _level.prepare()
		_level.director._play_intro()
		var time := 0.0
		var turns: Array[Vector2] = []
		var last := cinematic._camera.global_transform
		var moving := 0.0
		var fastest := 0.0
		var jump := 0.0
		var farthest := 0.0
		var ahead := Vector3.FORWARD.rotated(Vector3.UP, _level.player.facing)
		while cinematic.is_playing and time < 30.0:
			await get_tree().process_frame
			var delta := get_process_delta_time()
			time += delta
			var now := cinematic._camera.global_transform
			var gap := now.origin.distance_to(last.origin)
			# Vor dem Flug steht in Level 1 die Kapiteltafel.
			if gap > 0.0001 or moving > 0.0:
				moving += delta
			if moving > 0.1:
				turns.append(Vector2(time, rad_to_deg(last.basis.get_rotation_quaternion().angle_to(now.basis.get_rotation_quaternion()))))
				if moving < LevelDirector.INTRO_TIME:
					jump = maxf(jump, gap / maxf(delta, 0.001))
			last = now
			if moving > 0.1:
				farthest = maxf(farthest, rad_to_deg((-now.basis.z * Vector3(1, 0, 1)).angle_to(ahead)))
			while not turns.is_empty() and time - turns[0].x > WINDOW:
				turns.pop_front()
			var sum := 0.0
			for turn in turns:
				sum += turn.y
			fastest = maxf(fastest, sum / WINDOW)
		check(moving > LevelDirector.INTRO_TIME, "Level %d: Die Fahrt läuft ganz ab: %.1f s" % [number, moving])
		check(fastest < 60.0, "Level %d: Die Kamera dreht höchstens %d Grad je Sekunde" % [number, fastest])
		check(jump < 20.0, "Level %d: Die Kamera springt nicht, höchstens %.1f m je Sekunde" % [number, jump])
		check(farthest < 75.0, "Level %d: Der Blick geht nach vorn, höchstens %d Grad daneben" % [number, farthest])
		var way := _level.director._way
		var start := 0
		for step in mini(40, way.size()):
			if way[step].distance_to(_level.player.global_position) < way[start].distance_to(_level.player.global_position):
				start = step
		var off := rad_to_deg(((way[mini(start + 12, way.size() - 1)] - _level.player.global_position) * Vector3(1, 0, 1)).angle_to(ahead))
		check(off < 50.0, "Level %d: Die Figur schaut den Weg entlang, %d Grad daneben" % [number, off])
		print("START %02d dreht %d  blick %d  figur %d  sprung %.1f" % [number, fastest, farthest, off, jump])
		check(_level.player.is_controllable, "Level %d: Danach lässt sich die Figur steuern" % number)

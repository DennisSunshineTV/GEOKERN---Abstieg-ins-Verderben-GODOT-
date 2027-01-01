extends SpiderBoss
## Level 21: Glutjäger. Ein Raubtier, das kreist, anspringt und Feuerspuren legt.

var _tail_phase := 0.0
var _whip := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/ember_hunter.scn")


func _setup() -> void:
	display_name = "GLUTJÄGER"
	epithet = "Geboren an der Feuergrenze"
	glow = Color(1.0, 0.36, 0.06)
	speed = 8.0
	acceleration = 26.0
	turn_rate = 5.5
	body_radius = 1.2
	aim_height = 1.7
	ride_height = 1.6
	build_legs(4, 1.15, 1.35, Vector2(0.55, 1.0), Vector2(1.7, 1.7), 0.13, 38, 142)
	walker.step_time = 0.17
	add_weak_point("Body", 0.75, Vector3(0, 0.65, 0.3), 1.35)
	add_zone("Body", Vector3(1.4, 1.2, 2.6), Vector3(0, 0, 0.2), 0.8)
	add_zone("Head", Vector3(0.8, 0.8, 1.5), Vector3(0, 0, -0.4), 1.0)


func _get_toughness() -> float:
	return 0.75


func _fight() -> void:
	if phase == 2:
		await encircle(2, 16.0, 1.3, 2.5)
	await circle(1.6 - phase * 0.3, 11.0)
	for k in 2 + phase:
		await leap_to_player(4.0, 0.7 - phase * 0.06, 2.8, 22.0)
		GroundFire.spawn(global_position, 2.4, 4.0, 7.0, glow)
	await circle(1.0, 9.0)
	match randi() % 3:
		0:
			await _fire_run()
		1:
			await _tail_whip()
		2:
			for k in 3 + phase:
				fan(_at("Muzzle"), 7, 1.0, 20.0, 9.0)
				await track(0.35)
	if phase > 0:
		await _tail_whip()
	if phase == 2:
		await summon([CrawlerEnemy, CrawlerEnemy, CrawlerEnemy], 4)
	await track(0.7)


## Stürmt los und lässt eine brennende Spur zurück.
func _fire_run() -> void:
	for k in 2:
		lean = -0.2
		var from := global_position
		await rush(20.0, 24.0, 0.55, 24.0)
		lean = 0.0
		var way := global_position - from
		for n in 6:
			GroundFire.spawn(from + way * (n + 0.5) / 6.0, 1.7, 4.5, 7.0, glow)
		await track(0.35)


## Dreht sich und schleudert Glut aus dem Schweif.
func _tail_whip() -> void:
	stop()
	await charge_up(0.45)
	Sound.play(&"swing", global_position, 2.0)
	var start := _time
	var turn := facing
	var next := 0
	while _time < start + 0.6:
		var t := (_time - start) / 0.6
		facing = turn + TAU * t
		_whip = sin(PI * t)
		if t * 18.0 > next:
			next += 1
			var direction := Vector3.BACK.rotated(Vector3.UP, facing)
			_fire(global_position + direction * 2.4 + Vector3.UP * 1.0, direction * 13.0, 9.0, 0.24)
		await ticked
	_whip = 0.0
	swipe(4.0, TAU, 18.0)


func _animate_body(delta: float, body: Node3D) -> void:
	_tail_phase += delta * (2.0 + velocity.length() * 0.6)
	model.part("Head").rotation = Vector3(-lean * 0.6 + sin(_time * 1.3) * 0.05, sin(_time * 0.8) * 0.12, 0)
	var frame := body.transform * Transform3D(Basis(), Vector3(0, 0.05, 1.45))
	for k in 5:
		var bend := Vector3(0.16 - k * 0.03 + sin(_tail_phase * 0.6 + k * 0.5) * 0.05, sin(_tail_phase + k * 0.7) * 0.16 + _whip * 0.3, 0)
		frame = frame * Transform3D(Basis.from_euler(bend), Vector3.ZERO)
		model.part("Tail%d" % k).transform = frame
		frame = frame * Transform3D(Basis(), Vector3(0, 0, 0.6))

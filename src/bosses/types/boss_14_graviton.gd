extends FloatBoss
## Level 14: Graviton. Krümmt den Raum, zieht die Figur an und schleudert seine Klingen.

const BLADES := 8

var _spin := 0.0
var _spin_speed := 0.7
var _blade_reach := 2.7
var _reach_now := 2.7
## Klinge -> verbleibende Zeit außer Haus.
var _away: Dictionary[int, float] = {}
var _pull := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/graviton.scn")


func _setup() -> void:
	display_name = "GRAVITON"
	epithet = "Oben und unten sind nur Vorschläge"
	glow = Color(0.35, 0.65, 1.0)
	speed = 5.0
	turn_rate = 3.0
	body_radius = 1.8
	aim_height = 0.0
	hover = 4.6
	add_weak_point("Body", 1.05, Vector3.ZERO, 1.35)
	for k in BLADES:
		add_zone("Blade%d" % k, Vector3(1.1, 3.0, 0.8), Vector3(0, 1.6, 0), 0.35)


func _calm() -> void:
	super()
	_blade_reach = 2.7
	_spin_speed = 0.7


func _fight() -> void:
	await circle(1.6, 13.0)
	await _throw_blades(3 + phase * 2)
	await track(0.6)
	match randi() % 3:
		0:
			await _gravity_well()
		1:
			await minefield(10 + phase * 4, 8.0)
			await spiral("Body", 2 + phase, 2.6)
		2:
			for k in 3 + phase:
				burst(get_aim_position(), 20, 11.0, 9.0, k * 0.15)
				await track(0.5)
	if phase > 0:
		await sweep_beam("Body", TAU * 0.45, 2.2, 20.0)
	if phase == 2:
		await _crash()
	await track(0.6)


## Klingen lösen sich, zielen und fliegen als große Geschosse los.
func _throw_blades(count: int) -> void:
	_blade_reach = 4.2
	_spin_speed = 2.4
	await charge_up(0.7)
	for k in count:
		var index := k % BLADES
		var from := model.part("Blade%d" % index).to_global(Vector3(0, 1.6, 0))
		_away[index] = 2.6
		var shot := shoot(from, 27.0, 16.0, 0.01, 0.6, 0.6)
		shot.force = 9.0
		Sound.play(&"swing", from)
		await track(0.26)
	_blade_reach = 2.7
	_spin_speed = 0.7


## Zieht die Figur zur Mitte und entlädt sich dann.
func _gravity_well() -> void:
	hover = 2.8
	Battle.current.effects.mark(Vector3(global_position.x, arena.y, global_position.z), 6.0, 2.6, glow)
	Sound.play(&"beam", global_position)
	_spin_speed = 5.0
	var until := _time + 2.6
	while _time < until:
		_pull = minf(_pull + 0.02, 1.0)
		var player := get_player()
		player.velocity -= get_player_direction() * 34.0 * get_physics_process_delta_time()
		if randf() < 0.4:
			var from := get_player_position() + Vector3.UP
			Battle.current.effects.beam(from, from.lerp(get_aim_position(), 0.3), glow, 0.03, 0.12)
		await ticked
	_pull = 0.0
	_spin_speed = 0.7
	Battle.current.hurt_sphere(Hit.Team.ENEMY, Vector3(global_position.x, arena.y + 0.6, global_position.z), 6.0, 28.0, 16.0)
	Battle.current.effects.explosion(global_position, 6.0, glow)
	quake(global_position, 16.0)
	Sound.play(&"explosion", global_position)
	hover = 4.6


## Lässt sich fallen, schwere Druckwellen.
func _crash() -> void:
	for k in 2:
		hover = 9.0
		await track(0.8)
		var spot := _in_arena(get_player_position())
		Battle.current.effects.mark(spot, 4.2, 0.9, glow)
		var from := global_position
		var start := _time
		while _time < start + 0.6:
			global_position = Vector3(lerpf(from.x, spot.x, (_time - start) / 0.6), global_position.y, lerpf(from.z, spot.z, (_time - start) / 0.6))
			await ticked
		await wait(0.2)
		velocity.y = -40.0
		hover = 1.8
		acceleration = 200.0
		await wait(0.2)
		acceleration = 16.0
		Battle.current.hurt_sphere(Hit.Team.ENEMY, spot + Vector3.UP, 4.2, 28.0, 14.0)
		quake(spot, 16.0, 15.0)
		await wait(0.7)
	hover = 4.6


func _animate_parts(delta: float) -> void:
	_spin += _spin_speed * delta
	_reach_now = lerpf(_reach_now, _blade_reach, 1.0 - exp(-5.0 * delta))
	model.part("Ring").rotation.z = -_spin * 1.4
	for k in BLADES:
		var node := model.part("Blade%d" % k)
		var back := 1.0
		if _away.has(k):
			_away[k] -= delta
			back = 1.0 - smoothstep(0.0, 0.7, _away[k])
			if _away[k] <= 0.0:
				_away.erase(k)
		node.visible = back > 0.02
		var spin := Basis(Vector3.BACK, _spin + TAU * k / BLADES)
		node.transform = Transform3D(spin * Basis(Vector3.RIGHT, sin(_time * 1.5 + k) * 0.12).scaled(Vector3.ONE * maxf(back, 0.02)),
				spin * Vector3.UP * (_reach_now + sin(_time * 2.0 + k * 1.3) * 0.2))

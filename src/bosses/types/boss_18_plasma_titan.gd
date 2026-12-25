extends FloatBoss
## Level 18: Plasmatitan. Geschlossen ist er fast unverwundbar, offen trifft man die Kugel.

const SHELLS := 8

var _open := 0.0
var _open_goal := 0.0
var _spin := 0.0
var _core: HitZone
var _shell_zones: Array[HitZone] = []


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/plasma_titan.scn")


func _setup() -> void:
	display_name = "PLASMATITAN"
	epithet = "Eine Sonne, die niemand gerufen hat"
	glow = Color(1.0, 0.72, 0.35)
	speed = 4.4
	turn_rate = 2.4
	body_radius = 2.4
	aim_height = 0.0
	hover = 4.4
	_core = add_weak_point("Body", 1.5, Vector3.ZERO, 1.3)
	for k in SHELLS:
		_shell_zones.append(add_zone("Shell%d" % k, Vector3(1.8 if k % 2 == 0 else 1.2, 3.2 if k % 2 == 0 else 1.9, 0.7), Vector3(0, 0, -2.6), 0.22))


func _get_toughness() -> float:
	return 0.95


func _fight() -> void:
	_open_goal = 0.0
	await circle(1.8, 12.0)
	for k in 2 + phase:
		burst(global_position, 20 + phase * 4, 11.0, 9.0, k * 0.16)
		await track(0.5)
	await _lightning_storm()
	# Öffnen: lange Angriffe, aber der Kern liegt frei.
	_open_goal = 1.0
	Sound.play(&"charge", global_position)
	await track(0.7)
	match randi() % 2:
		0:
			await spiral("Body", 3 + phase, 4.0, 0.12, 11.0)
		1:
			await sweep_beam("Body", TAU * 0.55, 3.0, 22.0)
	await track(1.6 - phase * 0.3)
	if phase > 0:
		await missiles(["Shell0", "Shell2", "Shell4", "Shell6"], 6 + phase * 2)
	if phase == 2:
		_open_goal = 0.4
		await summon([DroneEnemy, StalkerEnemy], 2)
		hover = 2.6
		await rush(17.0, 28.0, 0.8, 26.0)
		hover = 4.4


## Blitze schlagen in markierte Kreise ein, jeder näher an der Figur.
func _lightning_storm() -> void:
	for k in 5 + phase * 2:
		var spot := _in_arena(get_player_position() + get_player().velocity * 0.45)
		strike(spot, 2.3, 0.75, 19.0, 1.8)
		Battle.current.effects.lightning(get_aim_position(), spot, glow, 0.05, 0.12)
		await track(0.34)


func _animate_parts(delta: float) -> void:
	_open = lerpf(_open, _open_goal, 1.0 - exp(-3.5 * delta))
	_spin += delta * lerpf(1.1, 0.35, _open)
	model.part("Body").scale = Vector3.ONE * (1.0 + sin(_time * 9.0) * 0.025 + model._charge * 0.03)
	for k in SHELLS:
		var level := 0.0 if k % 2 == 0 else (0.75 if k % 4 == 1 else -0.75)
		var spin := Basis(Vector3.UP, _spin + TAU * k / SHELLS) * Basis(Vector3.RIGHT, level)
		var push := _open * 1.7 + sin(_time * 1.7 + k) * 0.08
		model.part("Shell%d" % k).transform = Transform3D(spin * Basis(Vector3.RIGHT, _open * 0.5), spin * Vector3.FORWARD * push)
	if _open > 0.4 and randf() < 0.12:
		Battle.current.effects.lightning(get_aim_position(), model.part("Shell%d" % (randi() % SHELLS)).to_global(Vector3(0, 0, -2.5)), glow, 0.03)

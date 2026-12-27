class_name PressureField
extends Node
## Druck der Tiefe: In regelmäßigen Abständen presst eine Welle durch die Druckzonen des
## Levels ([member LevelPath.pressure]). Sicher ist, wer unter einem [PressureDome] steht.
## Eine Welle kündigt sich mit Grollen, Beben und rotem Staub an.

## Ruhe, Ankündigung und Welle in Sekunden.
@export var calm := 3.6
@export var warning := 2.4
@export var crush := 0.9
@export var damage := 17.0

const SAFE_START := 2.0
const DUST := Color(0.42, 0.50, 0.62, 0.30)

var _level: Level
var _domes: Array[PressureDome] = []
## Felder, die sich abwechseln: Nach jeder Welle hält ein anderes.
var _shifting: Array[PressureDome] = []
var _open := 0
var _time := 0.0
var _is_inside := false
var _has_warned := false
var _has_hit := false
var _next_dust := 0.0


func _ready() -> void:
	_level = get_parent()
	for k in _level.path.shelters.size():
		var spot := _level.path.shelters[k]
		var is_shifting := _level.path.shelter_shifts[k] > 0
		var dome := PressureDome.create(Vector3(spot.x, spot.y, spot.z), spot.w, not is_shifting)
		_level.add_child.call_deferred(dome)
		_domes.append(dome)
		if is_shifting:
			_shifting.append(dome)
	if not _shifting.is_empty():
		_shifting[0].is_on = true


func _physics_process(delta: float) -> void:
	if _level.player == null or not _level.player.is_controllable or Battle.current == null:
		return
	var player := _level.player
	var was_inside := _is_inside
	_is_inside = _is_in_zone(player.global_position)
	if not _is_inside:
		_time = 0.0
		return
	if not was_inside:
		# Wer eine Zone betritt, hat zuerst Ruhe.
		_time = minf(calm - SAFE_START, 0.0)
		_has_hit = false
		if not _has_warned and _level.director:
			_has_warned = true
			_level.director.hud.toast("Druckwellen voraus", "Unter den blauen Schutzfeldern bist du sicher")
	var before := _time
	_time += delta
	if _time < calm:
		return
	if before < calm:
		Sound.play(&"charge", player.global_position + Vector3.UP * 3.0, 0.0)
	if _time < calm + warning:
		_announce((_time - calm) / warning, delta)
		return
	if before < calm + warning:
		_begin_crush()
	if _time < calm + warning + crush:
		Battle.current.camera.add_shake(delta * 2.2)
		if not _has_hit and not PressureDome.is_covered(player.global_position):
			_has_hit = true
			player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position + Vector3.UP, Vector3.DOWN, 0.0))
		return
	_time = 0.0
	_has_hit = false
	_shift()


func _is_in_zone(at: Vector3) -> bool:
	for zone in _level.path.pressure:
		var gap := at - Vector3(zone.x, zone.y, zone.z)
		if Vector2(gap.x, gap.z).length() < zone.w and absf(gap.y) < 7.0:
			return true
	return false


func _announce(progress: float, delta: float) -> void:
	var battle := Battle.current
	battle.camera.add_shake(delta * progress * 0.9)
	for dome in _domes:
		if dome.is_on:
			dome.press(progress * 0.5)
	if _time > _next_dust:
		_next_dust = _time + 0.12
		var out := Vector3(randf_range(-7, 7), randf_range(3.0, 5.5), randf_range(-7, 7))
		battle.effects.dust(battle.player.global_position + out, 1.2 + progress)


func _begin_crush() -> void:
	var battle := Battle.current
	var at := battle.player.global_position
	Sound.play(&"slam", at + Vector3.UP * 4.0, 3.0, 0.05)
	Sound.play(&"shockwave", at, -5.0, 0.05)
	battle.camera.add_shake(0.5)
	GameInput.rumble(0.7, 0.9, 0.35)
	battle.effects.wave(at + Vector3.UP * 0.1, 15.0, 0.5, Color(0.5, 0.66, 1.0))
	for k in 6:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 6.0 + randf()) * randf_range(3.0, 8.0)
		battle.effects.smoke(at + out + Vector3.UP * randf_range(0.4, 2.0), 2.4, DUST)
	for dome in _domes:
		if dome.is_on and dome.global_position.distance_to(at) < 40.0:
			dome.press()


func _shift() -> void:
	if _shifting.size() < 2:
		return
	_shifting[_open].is_on = false
	_open = (_open + 1 + randi() % (_shifting.size() - 1)) % _shifting.size()
	_shifting[_open].is_on = true
	Sound.play(&"barrier_on", _shifting[_open].global_position, -4.0)

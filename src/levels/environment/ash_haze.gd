class_name AshHaze
extends Node
## Verdichtet den Dunst in einzelnen Zonen, zum Beispiel in Aschewolken. Dort bleibt nur
## die nächste Umgebung sichtbar. Treibende Flocken machen die Wolke greifbar.
## Die Zonen stehen in [member LevelPath.haze].

## Dichte des Dunstes mitten in einer Zone.
@export var density := 0.075
@export var color := Color(0.16, 0.145, 0.135)

var _level: Level
var _base_density := 0.0
var _base_color := Color.BLACK
var _strength := 0.0
var _next_puff := 0.0
var _time := 0.0


func _ready() -> void:
	_level = get_parent()
	await _level.ready
	# Die Grafikstufe hat ihre Werte da schon gesetzt.
	_base_density = _level.world_environment.environment.fog_density
	_base_color = _level.world_environment.environment.fog_light_color


func _process(delta: float) -> void:
	_time += delta
	if _base_density <= 0.0 or _level.player == null:
		return
	var at := _level.player.global_position
	var wanted := 0.0
	for zone in _level.path.haze:
		var gap := at.distance_to(Vector3(zone.x, zone.y, zone.z))
		wanted = maxf(wanted, 1.0 - smoothstep(zone.w * 0.55, zone.w, gap))
	_strength = move_toward(_strength, wanted, delta * 0.6)
	var environment := _level.world_environment.environment
	environment.fog_density = lerpf(_base_density, density, _strength)
	environment.fog_light_color = _base_color.lerp(color, _strength)
	if _strength > 0.2 and _time > _next_puff and Battle.current:
		_next_puff = _time + 0.4
		var out := Vector3(randf_range(-7, 7), randf_range(0.6, 2.6), randf_range(-7, 7))
		Battle.current.effects.smoke(at + out, 3.0, Color(0.13, 0.12, 0.115, 0.20 * _strength))

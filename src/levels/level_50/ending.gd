class_name Ending
extends Node3D
## Schlusssequenz nach der Rettung von GEOKERN: Die Maschine kommt zur Ruhe, die Kamera
## fliegt durch die Reaktorkammer und durch alle Erdschichten bis zur Stadt an der
## Oberfläche und kehrt zu Taven zurück. Überspringen führt sofort zum Schriftzug.

## Höhe einer Erdschicht, siehe tools/levels/level_geokern.gd.
const LAYER_HEIGHT := 46.0
## Weit neben dem Level, damit sich die Kulissen nicht sehen.
const SHAFT := Vector3(4000, 0, 0)
const CITY := Vector3(-4000, 0, 0)
const NOISE := preload("res://src/levels/environment/textures/noise.png")
## Tiefe der Schichtgrenzen in Kilometern, von unten nach oben.
const DEPTHS: Array[float] = [6371.0, 2900.0, 660.0, 40.0, 3.0, 0.0]
## Dunst und Umgebungslicht je Schicht, von unten nach oben.
const HAZE: Array[Color] = [
	Color(0.42, 0.24, 0.10), Color(0.13, 0.09, 0.22), Color(0.32, 0.12, 0.06),
	Color(0.07, 0.17, 0.19), Color(0.36, 0.33, 0.29),
]
const QUIET := Color(0.075, 0.145, 0.235)
## Richtung der Morgensonne über der Stadt.
const SUN := Vector3(-0.085, 0.16, -1.0)
const DAWN := Color(1.0, 0.80, 0.62)

var director: LevelDirector

var _cinematic: Cinematic
var _level: Level
var _hud: Hud
var _environment: Environment


func _init(p_director: LevelDirector) -> void:
	director = p_director


func play() -> void:
	_cinematic = director.cinematic
	_level = director.level
	_hud = director.hud
	_environment = _level.world_environment.environment
	_cinematic.begin()
	_hud.set_letterbox(true)
	_hud.hide_vitals(true)
	await _calm_down()
	await _cross_chamber()
	await _rise_through_earth()
	await _reach_surface()
	await _return_to_taven()
	await _hud.show_final_title()
	await _hud.play_credits()


## Punkt im Raum des Steuerstands: x rechts, y oben, z zur Arena hin.
func _at(x: float, y: float, z: float) -> Vector3:
	return director.finale.global_transform * Vector3(x, y, z - FinalRepair.DISTANCE)


# --- Reaktorkammer ----------------------------------------------------------------

## Der Zähler rast auf die letzte Sekunde zu und bleibt stehen, dann wird es ruhig.
func _calm_down() -> void:
	var finale := director.finale
	var machine := _level.machine
	for node in _level.find_children("*", "Tremors", false):
		node.queue_free()
	var clock := create_tween()
	clock.tween_property(finale, ^"time_left", 0.9, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	var heart := machine.global_position
	_hud.hide_tasks()
	_cinematic.fly([_at(3.0, 2.2, 9.0), _at(2.0, 2.5, 6.4), _at(1.2, 3.0, 4.2)],
			func(t: float) -> Vector3: return _level.player.global_position.lerp(heart, 0.12 + 0.3 * t) + Vector3.UP * 2.0, 11.0)
	await _cinematic.wait(3.4)
	clock.custom_step(10.0)
	Sound.play_ui(&"hack_done", 3.0)
	Sound.play_music(&"victory", director.chapter)
	_hud.radio(Story.FINALE.stopped, true)
	var calm := create_tween().set_parallel()
	calm.tween_property(machine, ^"calm", 1.0, 6.0).set_trans(Tween.TRANS_SINE)
	calm.tween_property(machine, ^"strain", 0.0, 5.0)
	calm.tween_property(_environment, ^"fog_light_color", QUIET, 6.0)
	calm.tween_property(_environment, ^"background_color", QUIET * 0.4, 6.0)
	calm.tween_property(_environment, ^"ambient_light_color", Color(0.66, 0.80, 1.0), 6.0)
	await _cinematic.wait(7.4)
	calm.custom_step(20.0)
	_hud.hide_countdown()


## Von Taven an der Maschine vorbei bis unter die Decke.
func _cross_chamber() -> void:
	if _cinematic.is_skipped():
		return
	_hud.radio(Story.ENDING.slice(0, 2), true)
	var heart := _level.machine.global_position
	var top := _at(-16.0, 62.0, -70.0)
	_cinematic.fly([_at(1.2, 3.0, 4.2), _at(-7.0, 8.0, -4.0), _at(-30.0, 24.0, -20.0), _at(-38.0, 44.0, -46.0), top],
			func(t: float) -> Vector3: return heart.lerp(heart + Vector3(0, 74, 0), smoothstep(0.55, 1.0, t)), 11.5)
	await _cinematic.wait(10.6)
	await _hud.fade(Color.BLACK, 0.8)


# --- Durch den Planeten -------------------------------------------------------------

func _rise_through_earth() -> void:
	if _cinematic.is_skipped():
		return
	var shaft := (load("res://src/levels/geokern/strata.scn") as PackedScene).instantiate() as Node3D
	shaft.position = SHAFT
	add_child(shaft)
	var before := _environment.duplicate() as Environment
	_environment.fog_density = 0.011
	_hud.radio(Story.ENDING.slice(2, 4), true)
	_hud.fade(Color.TRANSPARENT, 0.7)
	var top := LAYER_HEIGHT * HAZE.size()
	var seconds := 23.0
	var time := 0.0
	var layer := -1
	while time < seconds and not _cinematic.is_skipped():
		var t := time / seconds
		var y := lerpf(6.0, top - 8.0, t * t * 0.35 + t * 0.65)
		var angle := t * 5.2
		var here := SHAFT + Vector3(sin(angle * 0.7) * 4.0, y, cos(angle * 0.7) * 4.0)
		_cinematic.place(here, here + Vector3(sin(angle), 0.62 + 0.5 * t, -cos(angle)) * 10.0)
		_tint(y / LAYER_HEIGHT)
		_hud.show_depth(_get_depth(y / LAYER_HEIGHT))
		if int(y / LAYER_HEIGHT) != layer:
			layer = int(y / LAYER_HEIGHT)
			_hud.show_layer(GameSession.CAMPAIGN.chapters[HAZE.size() - 1 - layer].region)
			Sound.play_ui(&"warp", -9.0)
		await get_tree().process_frame
		time += get_process_delta_time()
	await _hud.fade(Color.WHITE, 0.0 if _cinematic.is_skipped() else 0.8)
	_hud.show_depth(-1.0)
	shaft.queue_free()
	for key: StringName in [&"fog_density", &"fog_light_color", &"background_color", &"ambient_light_color"]:
		_environment.set(key, before.get(key))


## Färbt Dunst und Licht nach der Schicht. [param place] zählt die Schichten von unten.
func _tint(place: float) -> void:
	var k := clampi(int(place - 0.5), 0, HAZE.size() - 1)
	var color := HAZE[k].lerp(HAZE[mini(k + 1, HAZE.size() - 1)], smoothstep(0.25, 0.75, clampf(place - 0.5 - k, 0.0, 1.0)))
	_environment.fog_light_color = color
	_environment.background_color = color * 0.8
	_environment.ambient_light_color = Color.WHITE.lerp(color / maxf(color.get_luminance() * 2.4, 0.05), 0.22)


func _get_depth(place: float) -> float:
	var k := clampi(int(place), 0, DEPTHS.size() - 2)
	return lerpf(DEPTHS[k], DEPTHS[k + 1], clampf(place - k, 0.0, 1.0))


# --- Oberfläche --------------------------------------------------------------------

func _reach_surface() -> void:
	if _cinematic.is_skipped():
		return
	var city := Node3D.new()
	city.position = CITY
	add_child(city)
	city.add_child((load("res://src/ui/main_menu/stage/menu_city.scn") as PackedScene).instantiate())
	var sun := DirectionalLight3D.new()
	sun.light_color = DAWN
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	sun.directional_shadow_blend_splits = true
	city.add_child(sun)
	sun.look_at_from_position(Vector3.ZERO, -SUN)
	Graphics.apply_to_sun(sun)
	var old_sun := _level.sun.visible
	_level.sun.visible = false
	var before := _level.world_environment.environment
	_level.world_environment.environment = _create_morning()
	_hud.radio(Story.ENDING.slice(4), true)
	_hud.fade(Color.TRANSPARENT, 1.6)
	_cinematic.fly([CITY + Vector3(0.6, 1.2, 3.0), CITY + Vector3(0.4, 3.4, 0.0), CITY + Vector3(-0.6, 11.0, -5.0), CITY + Vector3(-1.4, 24.0, -10.0), CITY + Vector3(-1.0, 34.0, -14.0)],
			func(t: float) -> Vector3: return CITY + Vector3(0.0, lerpf(10.0, 66.0, smoothstep(0.1, 0.9, t)), -120.0), 15.0)
	await _cinematic.wait(5.0)
	if not _cinematic.is_skipped():
		_hud.show_title("", "Die Erde ist gerettet.")
	await _cinematic.wait(9.4)
	await _hud.fade(Color.BLACK, 0.0 if _cinematic.is_skipped() else 1.0)
	_level.world_environment.environment = before
	_level.sun.visible = old_sun
	city.queue_free()


## Klarer Morgenhimmel mit Polarlicht: Das Magnetfeld schließt sich wieder.
func _create_morning() -> Environment:
	var sky := ShaderMaterial.new()
	sky.shader = load("res://src/levels/environment/shaders/sunset_sky.gdshader")
	sky.set_shader_parameter(&"noise_map", NOISE)
	sky.set_shader_parameter(&"zenith", Color(0.035, 0.075, 0.18))
	sky.set_shader_parameter(&"horizon", Color(0.86, 0.54, 0.38))
	sky.set_shader_parameter(&"far_horizon", Color(0.17, 0.25, 0.38))
	sky.set_shader_parameter(&"sun_color", DAWN)
	sky.set_shader_parameter(&"cloudiness", 0.30)
	sky.set_shader_parameter(&"energy", 0.92)
	sky.set_shader_parameter(&"aurora", 0.95)
	var morning := _environment.duplicate() as Environment
	morning.background_mode = Environment.BG_SKY
	morning.sky = Sky.new()
	morning.sky.sky_material = sky
	morning.ambient_light_color = Color(0.62, 0.70, 0.82)
	morning.ambient_light_energy = 1.05
	morning.fog_light_color = Color(0.50, 0.46, 0.46)
	morning.fog_density = 0.0040
	return morning


# --- Rückkehr ----------------------------------------------------------------------

## Taven blickt auf die ruhige Maschine.
func _return_to_taven() -> void:
	if _cinematic.is_skipped():
		await _hud.fade(Color.TRANSPARENT, 0.0)
		return
	var player := _level.player
	player.teleport(Transform3D(director.finale.global_basis, _at(0.0, 0.05, 1.4)))
	var head := player.global_position + Vector3.UP * 1.5
	var heart := _level.machine.global_position
	_hud.fade(Color.TRANSPARENT, 1.4)
	_cinematic.fly([_at(1.9, 1.35, 5.2), _at(1.5, 1.5, 4.4), _at(0.7, 1.7, 3.9)],
			func(t: float) -> Vector3: return head.lerp(heart, 0.05 + 0.03 * t) + Vector3.UP * 0.2, 12.0)
	await _cinematic.wait(2.2)
	_hud.radio([["TAVEN", Story.LAST_WORDS]], true)
	await _cinematic.wait(8.6)

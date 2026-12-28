extends Node
## Autoload "Settings": alle Spieleroptionen an einer Stelle.
##
## Werte werden über Schlüsselkonstanten gelesen und geschrieben. Andere Systeme
## reagieren auf [signal changed], statt sich gegenseitig zu kennen.

signal changed(key: StringName)

enum WindowMode { WINDOWED, FULLSCREEN }
enum View { THIRD_PERSON, FIRST_PERSON }

const WINDOW_MODE := &"video/window_mode"
const VSYNC := &"video/vsync"
const MAX_FPS := &"video/max_fps"
const SHOW_FPS := &"video/show_fps"
const QUALITY := &"video/quality"
const RENDER_SCALE := &"video/render_scale"
const VOLUME_MASTER := &"audio/master"
const VOLUME_MUSIC := &"audio/music"
const VOLUME_SFX := &"audio/sfx"
const LOOK_SENSITIVITY := &"input/look_sensitivity"
const MOUSE_SENSITIVITY := &"input/mouse_sensitivity"
const INVERT_LOOK_Y := &"input/invert_look_y"
const STICK_DEADZONE := &"input/stick_deadzone"
const AIM_ASSIST := &"input/aim_assist"
const VIBRATION := &"input/vibration"
const CAMERA_ASSIST := &"camera/assist"
const CAMERA_SHAKE := &"camera/shake"
const CAMERA_VIEW := &"camera/view"
const SHOW_LEVEL := &"hud/show_level"
const SHOW_SHARDS := &"hud/show_shards"
const SHOW_TIME := &"hud/show_time"
const SHOW_BEST_TIME := &"hud/show_best_time"
const SHOW_COMPASS := &"hud/show_compass"
## 0 = klein, 1 = mittel, 2 = groß
const MARKER_SIZE := &"hud/marker_size"
const ADMIN_MODE := &"game/admin_mode"

const DEFAULTS: Dictionary[StringName, Variant] = {
	WINDOW_MODE: WindowMode.WINDOWED,
	VSYNC: true,
	MAX_FPS: 0,
	SHOW_FPS: false,
	QUALITY: 0,
	RENDER_SCALE: 1.0,
	VOLUME_MASTER: 0.8,
	VOLUME_MUSIC: 0.7,
	VOLUME_SFX: 0.9,
	LOOK_SENSITIVITY: 1.0,
	MOUSE_SENSITIVITY: 1.0,
	INVERT_LOOK_Y: false,
	STICK_DEADZONE: 0.15,
	AIM_ASSIST: true,
	VIBRATION: 1.0,
	CAMERA_ASSIST: true,
	CAMERA_SHAKE: 1.0,
	CAMERA_VIEW: View.THIRD_PERSON,
	SHOW_LEVEL: true,
	SHOW_SHARDS: true,
	SHOW_TIME: true,
	SHOW_BEST_TIME: true,
	SHOW_COMPASS: true,
	MARKER_SIZE: 0,
	ADMIN_MODE: false,
}

## Erlaubte Bereiche. Schützt vor beschädigten oder von Hand geänderten Dateien.
const RANGES: Dictionary[StringName, Vector2] = {
	WINDOW_MODE: Vector2(0, 1),
	MAX_FPS: Vector2(0, 360),
	QUALITY: Vector2(0, 4),
	RENDER_SCALE: Vector2(0.5, 1.0),
	VOLUME_MASTER: Vector2(0, 1),
	VOLUME_MUSIC: Vector2(0, 1),
	VOLUME_SFX: Vector2(0, 1),
	LOOK_SENSITIVITY: Vector2(0.2, 3.0),
	MOUSE_SENSITIVITY: Vector2(0.2, 3.0),
	STICK_DEADZONE: Vector2(0.05, 0.4),
	VIBRATION: Vector2(0, 1),
	CAMERA_SHAKE: Vector2(0, 1),
	CAMERA_VIEW: Vector2(0, 1),
	MARKER_SIZE: Vector2(0, 2),
}

const BUSES: Dictionary[StringName, StringName] = {
	VOLUME_MASTER: &"Master",
	VOLUME_MUSIC: &"Music",
	VOLUME_SFX: &"SFX",
}

## Bündelt schnelle Änderungen (Regler ziehen) zu einem Schreibvorgang.
const SAVE_DELAY := 0.5

var file_path := "user://settings.cfg"

var _values: Dictionary[StringName, Variant] = DEFAULTS.duplicate()
var _save_timer := Timer.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_save_timer.one_shot = true
	_save_timer.wait_time = SAVE_DELAY
	_save_timer.timeout.connect(save_to_disk)
	add_child(_save_timer)
	load_from_disk()


func _exit_tree() -> void:
	if not _save_timer.is_stopped():
		save_to_disk()


func get_value(key: StringName) -> Variant:
	return _values[key]


func get_float(key: StringName) -> float:
	return _values[key]


func get_int(key: StringName) -> int:
	return _values[key]


func get_bool(key: StringName) -> bool:
	return _values[key]


func set_value(key: StringName, value: Variant) -> void:
	var clean: Variant = _sanitize(key, value)
	if _values[key] == clean:
		return
	_values[key] = clean
	_apply_audio(key)
	changed.emit(key)
	_save_timer.start()


func reset_to_defaults() -> void:
	for key in DEFAULTS:
		set_value(key, DEFAULTS[key])


func load_from_disk() -> void:
	var config := ConfigFile.new()
	var error := config.load(file_path)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Einstellungen nicht lesbar (%s), Standardwerte aktiv." % error_string(error))
	for key in DEFAULTS:
		var parts := key.split("/")
		var stored: Variant = config.get_value(parts[0], parts[1], DEFAULTS[key])
		_values[key] = _sanitize(key, stored)
		_apply_audio(key)
		changed.emit(key)


func save_to_disk() -> void:
	_save_timer.stop()
	var config := ConfigFile.new()
	for key in _values:
		var parts := key.split("/")
		config.set_value(parts[0], parts[1], _values[key])
	var error := config.save(file_path)
	if error != OK:
		push_error("Einstellungen konnten nicht gespeichert werden: %s" % error_string(error))


func _sanitize(key: StringName, value: Variant) -> Variant:
	var fallback: Variant = DEFAULTS[key]
	match typeof(fallback):
		TYPE_BOOL:
			return value if value is bool else fallback
		TYPE_INT, TYPE_FLOAT:
			if not (value is int or value is float) or not is_finite(value):
				return fallback
			var limits := RANGES[key]
			var number := clampf(value, limits.x, limits.y)
			return int(number) if fallback is int else number
	return fallback


func _apply_audio(key: StringName) -> void:
	if not BUSES.has(key):
		return
	var bus := AudioServer.get_bus_index(BUSES[key])
	if bus < 0:
		push_error("Audiobus fehlt: %s" % BUSES[key])
		return
	var volume := get_float(key)
	AudioServer.set_bus_mute(bus, is_zero_approx(volume))
	AudioServer.set_bus_volume_linear(bus, volume)

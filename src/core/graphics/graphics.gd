extends Node
## Autoload "Graphics": überträgt Videoeinstellungen und Qualitätsstufen auf die Engine.
##
## Level geben ihre Umgebung über [method apply_to_environment] und
## [method apply_to_sun] herein und hören auf [signal preset_changed].

signal preset_changed

enum Quality { AUTO, LOW, MEDIUM, HIGH, ULTRA }

const PRESETS: Dictionary[Quality, GraphicsPreset] = {
	Quality.LOW: preload("res://src/core/graphics/presets/low.tres"),
	Quality.MEDIUM: preload("res://src/core/graphics/presets/medium.tres"),
	Quality.HIGH: preload("res://src/core/graphics/presets/high.tres"),
	Quality.ULTRA: preload("res://src/core/graphics/presets/ultra.tres"),
}

var preset: GraphicsPreset


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	Settings.changed.connect(_on_setting_changed)
	get_window().size_changed.connect(_sync_window_mode)
	_apply_window_mode()
	_apply_frame_pacing()
	_apply_quality()


## Liefert true im Forward+-Renderer, also wenn alle Effekte verfügbar sind.
func is_forward_plus() -> bool:
	return RenderingServer.get_current_rendering_method() == "forward_plus"


func resolve_quality(requested: Quality) -> Quality:
	if requested != Quality.AUTO:
		return requested
	return pick_quality(is_forward_plus(), RenderingServer.get_video_adapter_type(),
			RenderingServer.get_video_adapter_name())


## OpenGL meldet keinen Gerätetyp. Dort hilft nur der Name, um Intel-Chips zu erkennen.
static func pick_quality(forward_plus: bool, type: RenderingDevice.DeviceType,
		adapter_name: String) -> Quality:
	if forward_plus:
		return Quality.HIGH if type == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else Quality.LOW
	var is_integrated := adapter_name.contains("Intel") and not adapter_name.contains("Arc")
	return Quality.LOW if is_integrated else Quality.MEDIUM


## Überträgt die Stufe auf [param target]. [param authored] ist die unveränderte
## Vorlage des Levels und legt fest, welche Effekte gestalterisch gewollt sind.
func apply_to_environment(target: Environment, authored: Environment) -> void:
	target.glow_enabled = authored.glow_enabled and preset.glow
	target.ssao_enabled = authored.ssao_enabled and preset.ssao
	_apply_look(target, authored)


## Gemeinsamer Bildstil aller Level: weite Lichthöfe, tiefe Ecken, klare Farben. Die Level
## bestimmen Licht und Nebel, der Stil liegt nur hier.
func _apply_look(target: Environment, authored: Environment) -> void:
	target.glow_intensity = authored.glow_intensity * 1.6
	target.glow_bloom = authored.glow_bloom + 0.07
	target.glow_hdr_threshold = authored.glow_hdr_threshold - 0.10
	target.ssao_radius = 1.4
	target.ssao_intensity = 2.6
	target.ssao_power = 1.4
	target.ssao_light_affect = 0.25
	target.adjustment_enabled = true
	target.adjustment_contrast = 1.06
	target.adjustment_saturation = 1.10


## Effekte, die nur Forward+ kennt. Das Level gibt sie getrennt an, weil Godot schon
## beim Laden warnt, wenn sie in einer Umgebung für Compatibility aktiviert sind.
func apply_forward_plus_effects(target: Environment, ssil: bool, volumetric_fog: bool) -> void:
	if not is_forward_plus():
		return
	target.ssil_enabled = ssil and preset.ssil
	target.volumetric_fog_enabled = volumetric_fog and preset.volumetric_fog


func apply_to_sun(sun: DirectionalLight3D) -> void:
	sun.directional_shadow_mode = preset.shadow_mode
	sun.directional_shadow_max_distance = preset.shadow_distance


func _on_setting_changed(key: StringName) -> void:
	match key:
		Settings.WINDOW_MODE:
			_apply_window_mode()
		Settings.VSYNC, Settings.MAX_FPS:
			_apply_frame_pacing()
		Settings.QUALITY:
			_apply_quality()
		Settings.RENDER_SCALE:
			_apply_render_scale()


func _apply_window_mode() -> void:
	var fullscreen := Settings.get_int(Settings.WINDOW_MODE) == Settings.WindowMode.FULLSCREEN
	if fullscreen == _is_fullscreen():
		return
	get_window().mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED


## Godot 4.8 schaltet mit Alt+Enter selbst um. Die Einstellung zieht hier nach.
func _sync_window_mode() -> void:
	Settings.set_value(Settings.WINDOW_MODE,
			Settings.WindowMode.FULLSCREEN if _is_fullscreen() else Settings.WindowMode.WINDOWED)


func _is_fullscreen() -> bool:
	return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


func _apply_frame_pacing() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED
			if Settings.get_bool(Settings.VSYNC) else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = Settings.get_int(Settings.MAX_FPS)


func _apply_quality() -> void:
	preset = PRESETS[resolve_quality(Settings.get_int(Settings.QUALITY) as Quality)]
	var viewport := get_viewport()
	viewport.msaa_3d = preset.msaa
	viewport.mesh_lod_threshold = preset.lod_threshold
	viewport.positional_shadow_atlas_size = preset.positional_shadow_size
	RenderingServer.directional_shadow_atlas_set_size(preset.directional_shadow_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(preset.shadow_filter)
	RenderingServer.positional_soft_shadow_filter_set_quality(preset.shadow_filter)
	_apply_render_scale()
	preset_changed.emit()


func _apply_render_scale() -> void:
	var viewport := get_viewport()
	var render_scale := Settings.get_float(Settings.RENDER_SCALE)
	var use_fsr := is_forward_plus() and render_scale < 1.0
	viewport.scaling_3d_mode = (
			Viewport.SCALING_3D_MODE_FSR if use_fsr else Viewport.SCALING_3D_MODE_BILINEAR)
	viewport.scaling_3d_scale = render_scale

extends TestCase

const GraphicsScript := preload("res://src/core/graphics/graphics.gd")


func after_each() -> void:
	Settings.reset_to_defaults()
	Settings.save_to_disk()


func test_round_trip_and_sanitizing() -> void:
	Settings.set_value(Settings.LOOK_SENSITIVITY, 1.5)
	Settings.set_value(Settings.INVERT_LOOK_Y, true)
	Settings.set_value(Settings.STICK_DEADZONE, 9.0)
	check_equal(Settings.get_int(Settings.CAMERA_VIEW), Settings.View.THIRD_PERSON, "Standard ist Third Person")
	Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
	Settings.save_to_disk()
	Settings.reset_to_defaults()
	Settings.load_from_disk()
	check_close(Settings.get_float(Settings.LOOK_SENSITIVITY), 1.5, "Empfindlichkeit")
	check(Settings.get_bool(Settings.INVERT_LOOK_Y), "Invertierung")
	check_equal(Settings.get_int(Settings.CAMERA_VIEW), Settings.View.FIRST_PERSON, "Die Ansicht bleibt gespeichert")
	check_close(Settings.get_float(Settings.STICK_DEADZONE), 0.4, "Begrenzung")


func test_wrong_types_use_defaults() -> void:
	var config := ConfigFile.new()
	config.set_value("video", "vsync", "ja")
	config.set_value("audio", "master", NAN)
	config.save(Settings.file_path)
	Settings.load_from_disk()
	check(Settings.get_bool(Settings.VSYNC), "Falscher Typ")
	check_close(Settings.get_float(Settings.VOLUME_MASTER), 0.8, "NaN")


func test_audio_buses_follow_settings() -> void:
	for key in Settings.BUSES:
		var bus := AudioServer.get_bus_index(Settings.BUSES[key])
		check(bus >= 0, "Bus fehlt: %s" % Settings.BUSES[key])
		Settings.set_value(key, 0.5)
		check_close(AudioServer.get_bus_volume_linear(bus), 0.5, "Lautstärke")
		Settings.set_value(key, 0.0)
		check(AudioServer.is_bus_mute(bus), "Stumm bei 0")


func test_automatic_quality() -> void:
	var levels := GraphicsScript.Quality
	var unknown := RenderingDevice.DEVICE_TYPE_OTHER
	check_equal(Graphics.pick_quality(false, unknown, "GeForce GTX 950M"), levels.MEDIUM, "GTX")
	check_equal(Graphics.pick_quality(false, unknown, "Intel(R) HD Graphics 530"), levels.LOW, "Intel")
	check_equal(Graphics.pick_quality(true, RenderingDevice.DEVICE_TYPE_DISCRETE_GPU, "RTX"),
			levels.HIGH, "Forward+ dediziert")
	check_equal(Graphics.pick_quality(true, RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, "Iris"),
			levels.LOW, "Forward+ integriert")


func test_quality_presets_reach_viewport() -> void:
	for quality: int in [1, 2, 3, 4]:
		Settings.set_value(Settings.QUALITY, quality)
		check_equal(get_viewport().msaa_3d, Graphics.preset.msaa, "MSAA Stufe %d" % quality)
	Settings.set_value(Settings.RENDER_SCALE, 0.7)
	check_close(get_viewport().scaling_3d_scale, 0.7, "3D-Auflösung")

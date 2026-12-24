extends Node
## Misst jede Qualitätsstufe am Start von Level 1 und gibt eine Tabelle aus (rund 25 Sekunden).
##
## Aufruf: godot --path . res://tests/benchmark.tscn

const LEVEL := preload("res://src/levels/level_01/level_01.tscn")
const WARMUP := 2.0
const DURATION := 4.0


func _ready() -> void:
	Settings.file_path = "user://test_data/benchmark.cfg"
	DirAccess.make_dir_recursive_absolute("user://test_data")
	Settings.reset_to_defaults()
	Settings.set_value(Settings.VSYNC, false)
	add_child(LEVEL.instantiate())
	print("%s | %s | %s" % [RenderingServer.get_video_adapter_name(),
			RenderingServer.get_current_rendering_method(), get_window().size])
	for quality: int in [1, 2, 3, 4]:
		Settings.set_value(Settings.QUALITY, quality)
		await _measure()
	get_tree().quit()


func _measure() -> void:
	await get_tree().create_timer(WARMUP).timeout
	var frames: PackedFloat32Array = []
	var last := Time.get_ticks_usec()
	var end := last + int(DURATION * 1_000_000)
	while last < end:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
	frames.sort()
	print("%-8s %6.1f FPS im Mittel   99 %% aller Frames unter %.1f ms" % [
			Graphics.preset.display_name, frames.size() / DURATION,
			frames[int(frames.size() * 0.99)]])

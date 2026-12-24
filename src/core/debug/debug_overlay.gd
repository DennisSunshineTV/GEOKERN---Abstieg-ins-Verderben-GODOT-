extends CanvasLayer
## Autoload "DebugOverlay": Leistungswerte, umschaltbar mit F3.

const UPDATE_INTERVAL := 0.25

var _label := Label.new()
var _elapsed := 0.0
var _worst_frame := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	layer = 100
	_label.position = Vector2(24, 20)
	_label.theme_type_variation = &"DebugLabel"
	add_child(_label)
	_set_active(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.DEBUG_OVERLAY):
		_set_active(not visible)


func _process(delta: float) -> void:
	_worst_frame = maxf(_worst_frame, delta)
	_elapsed += delta
	if _elapsed < UPDATE_INTERVAL:
		return
	_label.text = _build_text()
	_elapsed = 0.0
	_worst_frame = 0.0


func _set_active(active: bool) -> void:
	visible = active
	set_process(active)
	# Die Zeitmessung kostet selbst etwas und läuft deshalb nur bei Bedarf.
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), active)


func _build_text() -> String:
	var viewport := get_viewport().get_viewport_rid()
	return "\n".join([
		"%d FPS   schlechtester Frame %.1f ms" % [
				Engine.get_frames_per_second(), _worst_frame * 1000.0],
		"CPU %.1f ms   GPU %.1f ms" % [
				RenderingServer.viewport_get_measured_render_time_cpu(viewport),
				RenderingServer.viewport_get_measured_render_time_gpu(viewport)],
		"%d Draw Calls   %d Dreiecke   %d MB VRAM" % [
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0],
		"%s   Stufe %s   Skalierung %d %%" % [
				RenderingServer.get_current_rendering_method(), Graphics.preset.display_name,
				roundi(get_viewport().scaling_3d_scale * 100.0)],
	])

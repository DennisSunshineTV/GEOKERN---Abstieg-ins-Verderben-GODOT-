extends TestCase
## Blättern mit dem Analogstick: Ein Ausschlag ist genau ein Schritt.

## Ein Stick meldet auf dem Weg nach außen viele Zwischenwerte.
const PUSH: Array[float] = [0.2, 0.55, 0.7, 0.62, 0.85, 1.0, 0.97, 1.0]

var _strip: TabStrip


func after_each() -> void:
	await _tilt([0.0])
	_strip.queue_free()
	await get_tree().process_frame


func test_nested_tabs_move_one_step_per_push() -> void:
	await _create(true)
	await _check_steps()


func test_tabs_with_arrows_move_one_step_per_push() -> void:
	await _create(false)
	await _check_steps()


func _check_steps() -> void:
	await _tilt(PUSH)
	check_equal(_strip.current, 1, "Einmal rechts")
	await _tilt([0.45, 0.6, 0.48, 0.9])
	check_equal(_strip.current, 1, "Wackeln an der Schwelle zählt nicht")
	await _tilt([0.0])
	await get_tree().process_frame
	await _tilt(PUSH)
	check_equal(_strip.current, 2, "Noch einmal rechts")
	await _tilt([0.0])
	await get_tree().process_frame
	await _tilt(PUSH.map(func(value: float) -> float: return -value))
	check_equal(_strip.current, 1, "Einmal links")


func _create(is_nested: bool) -> void:
	_strip = TabStrip.new()
	_strip.is_nested = is_nested
	_strip.uses_arrows = not is_nested
	_strip.setup(["A", "B", "C", "D"])
	add_child(_strip)
	_strip.select(0, true)
	if is_nested:
		_strip.grab_focus()
	await get_tree().process_frame


func _tilt(values: Array) -> void:
	for value: float in values:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = value
		Input.parse_input_event(event)
		await get_tree().process_frame

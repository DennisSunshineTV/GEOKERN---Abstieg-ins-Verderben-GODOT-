extends TestCase

const GameInputScript := preload("res://src/core/input/game_input.gd")


func test_stick_inside_deadzone_is_zero() -> void:
	check_equal(GameInput.shape_stick(Vector2(0.1, 0.1), 0.15), Vector2.ZERO, "Totzone")


func test_stick_starts_without_jump_after_deadzone() -> void:
	var length := GameInput.shape_stick(Vector2(0.151, 0), 0.15).length()
	check(length > 0.0 and length < 0.01, "Sprung hinter der Totzone: %f" % length)


func test_stick_reaches_full_strength_and_keeps_direction() -> void:
	var raw := Vector2(0.68, -0.68)
	var shaped := GameInput.shape_stick(raw, 0.15, 1.7)
	check_close(shaped.length(), 1.0, "Diagonale erreicht Vollausschlag")
	check_close(shaped.angle(), raw.angle(), "Richtung")


func test_device_detection() -> void:
	var devices := GameInputScript.Device
	check_equal(GameInput.detect_device("Xbox Series Controller", 0x045e), devices.XBOX, "Xbox")
	check_equal(GameInput.detect_device("PS5 Controller", 0), devices.PLAYSTATION, "PS5 per Name")
	check_equal(GameInput.detect_device("Wireless Controller", 0x054c), devices.PLAYSTATION, "Sony per ID")
	check_equal(GameInput.detect_device("Nintendo Switch Pro Controller", 0), devices.NINTENDO, "Switch")
	check_equal(GameInput.detect_device("Unbekannt", 0), devices.XBOX, "Unbekannte Pads")


func test_every_action_exists_with_keyboard_and_gamepad() -> void:
	for action: Variant in (InputActions as GDScript).get_script_constant_map().values():
		if action is Array:
			continue
		check(InputMap.has_action(action), "Aktion fehlt: %s" % action)
		if not InputMap.has_action(action) or action == InputActions.DEBUG_OVERLAY:
			continue
		var events := InputMap.action_get_events(action)
		check(events.any(func(event: InputEvent) -> bool:
			return event is InputEventKey or event is InputEventMouseButton),
				"Keine Tastenbelegung: %s" % action)
		check(events.any(func(event: InputEvent) -> bool:
			return event is InputEventJoypadButton or event is InputEventJoypadMotion),
				"Keine Gamepadbelegung: %s" % action)

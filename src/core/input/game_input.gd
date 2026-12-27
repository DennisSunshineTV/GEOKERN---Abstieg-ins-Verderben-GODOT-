extends Node
## Autoload "GameInput": Sticks, Geräteerkennung, Vibration und Mauszeiger.
##
## Tasten werden weiterhin direkt über [Input] und [InputActions] abgefragt.
## Hier liegt nur, was Aufbereitung braucht oder vom aktiven Gerät abhängt.

signal device_changed
## Das gerade benutzte Gamepad wurde getrennt. Laufende Level pausieren daraufhin.
signal active_gamepad_lost

enum Device { KEYBOARD, XBOX, PLAYSTATION, NINTENDO }

const VENDOR_SONY := 0x054c
const VENDOR_NINTENDO := 0x057e

## Ab diesem Ausschlag gilt der Stick als voll gedrückt. Viele Gamepads
## erreichen diagonal nie exakt 1,0.
const STICK_OUTER_LIMIT := 0.95
## Exponent > 1: feine Kamerakorrekturen in Stickmitte, volles Tempo am Rand.
const LOOK_CURVE := 1.7
const LOOK_SPEED := Vector2(3.0, 2.0) # rad/s bei vollem Ausschlag
const MOUSE_RADIANS_PER_PIXEL := 0.0022
## Verhindert Gerätewechsel durch Stickdrift.
const SWITCH_THRESHOLD := 0.5

const BUTTON_NAMES: Dictionary[Device, Dictionary] = {
	Device.XBOX: {
		JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
		JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
		JOY_BUTTON_START: "Menü", JOY_BUTTON_BACK: "Ansicht",
	},
	Device.PLAYSTATION: {
		JOY_BUTTON_A: "Kreuz", JOY_BUTTON_B: "Kreis",
		JOY_BUTTON_X: "Quadrat", JOY_BUTTON_Y: "Dreieck",
		JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
		JOY_BUTTON_START: "Options", JOY_BUTTON_BACK: "Create",
	},
	# Godot benennt Tasten nach Position: JOY_BUTTON_A ist unten, bei Nintendo also "B".
	Device.NINTENDO: {
		JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X",
		JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
		JOY_BUTTON_START: "+", JOY_BUTTON_BACK: "-",
	},
}
const COMMON_BUTTON_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_LEFT_STICK: "L-Stick drücken", JOY_BUTTON_RIGHT_STICK: "R-Stick drücken",
	JOY_BUTTON_DPAD_UP: "Steuerkreuz oben", JOY_BUTTON_DPAD_DOWN: "Steuerkreuz unten",
	JOY_BUTTON_DPAD_LEFT: "Steuerkreuz links", JOY_BUTTON_DPAD_RIGHT: "Steuerkreuz rechts",
}
const MOUSE_NAMES: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Linke Maustaste", MOUSE_BUTTON_RIGHT: "Rechte Maustaste",
	MOUSE_BUTTON_MIDDLE: "Mittlere Maustaste",
	MOUSE_BUTTON_WHEEL_UP: "Mausrad hoch", MOUSE_BUTTON_WHEEL_DOWN: "Mausrad runter",
}
const TRIGGER_NAMES: Dictionary[Device, Array] = {
	Device.XBOX: ["LT", "RT"],
	Device.PLAYSTATION: ["L2", "R2"],
	Device.NINTENDO: ["ZL", "ZR"],
}

var device := Device.KEYBOARD
var gamepad_id := -1
## True, solange ein Level gespielt wird: fängt die Maus für die Kamera ein.
var gameplay_active := false:
	set(value):
		gameplay_active = value
		_mouse_motion = Vector2.ZERO
		_update_mouse_mode()

var _mouse_motion := Vector2.ZERO


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		_use_gamepad(pads[0])


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.is_pressed():
		_use_gamepad(event.device)
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > SWITCH_THRESHOLD:
			_use_gamepad(event.device)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if gameplay_active:
			_mouse_motion += motion.screen_relative
		if motion.screen_relative.length_squared() > 4.0:
			_use_keyboard()
	elif event is InputEventKey or event is InputEventMouseButton:
		_use_keyboard()


## Bewegungswunsch: x = rechts, y = zurück, Länge 0 bis 1.
func get_move_vector() -> Vector2:
	var raw := Input.get_vector(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT,
			InputActions.MOVE_FORWARD, InputActions.MOVE_BACK, 0.0)
	return shape_stick(raw, Settings.get_float(Settings.STICK_DEADZONE))


## Kameradrehung dieses Frames in Radiant (x = Gieren, y = Neigen), Stick und Maus
## zusammen. Verbraucht die Mausbewegung, daher genau einmal pro Frame aufrufen.
func consume_look_delta(delta: float) -> Vector2:
	var raw := Input.get_vector(InputActions.LOOK_LEFT, InputActions.LOOK_RIGHT,
			InputActions.LOOK_UP, InputActions.LOOK_DOWN, 0.0)
	var stick := shape_stick(raw, Settings.get_float(Settings.STICK_DEADZONE), LOOK_CURVE)
	var look := stick * LOOK_SPEED * Settings.get_float(Settings.LOOK_SENSITIVITY) * delta
	look += (_mouse_motion * MOUSE_RADIANS_PER_PIXEL
			* Settings.get_float(Settings.MOUSE_SENSITIVITY))
	_mouse_motion = Vector2.ZERO
	if Settings.get_bool(Settings.INVERT_LOOK_Y):
		look.y = -look.y
	return look


## Radiale Totzone mit Außengrenze und Antwortkurve. Die Richtung bleibt exakt
## erhalten, und die Stärke beginnt hinter der Totzone ohne Sprung bei 0.
static func shape_stick(raw: Vector2, deadzone: float, curve := 1.0) -> Vector2:
	var length := raw.length()
	if length <= deadzone:
		return Vector2.ZERO
	var strength := clampf(inverse_lerp(deadzone, STICK_OUTER_LIMIT, length), 0.0, 1.0)
	return raw / length * pow(strength, curve)


func rumble(weak: float, strong: float, duration: float) -> void:
	var intensity := Settings.get_float(Settings.VIBRATION)
	if device == Device.KEYBOARD or is_zero_approx(intensity):
		return
	Input.start_joy_vibration(gamepad_id, weak * intensity, strong * intensity, duration)


## Beschriftung der Taste, die [param action] auf dem aktiven Gerät auslöst.
func get_action_label(action: StringName) -> String:
	var labels := get_action_labels(action, device)
	return "?" if labels.is_empty() else labels[0]


## Beschriftungen aller Tasten, die [param action] auf dem Gerät [param type] auslösen.
func get_action_labels(action: StringName, type: Device) -> PackedStringArray:
	var labels := PackedStringArray()
	for event in InputMap.action_get_events(action):
		if type == Device.KEYBOARD:
			if event is InputEventKey:
				labels.append(_get_key_label(event as InputEventKey))
			elif event is InputEventMouseButton:
				labels.append(MOUSE_NAMES.get((event as InputEventMouseButton).button_index, event.as_text()))
		elif event is InputEventJoypadButton:
			var button := (event as InputEventJoypadButton).button_index
			labels.append(BUTTON_NAMES[type].get(button, COMMON_BUTTON_NAMES.get(button, "?")))
		elif event is InputEventJoypadMotion:
			labels.append(_get_axis_label((event as InputEventJoypadMotion).axis, type))
	return labels


## Bauart des benutzten oder angeschlossenen Gamepads, ohne Gamepad Xbox.
func get_gamepad_type() -> Device:
	if device != Device.KEYBOARD:
		return device
	var pads := Input.get_connected_joypads()
	return Device.XBOX if pads.is_empty() else _detect_pad(pads[0])


static func detect_device(joy_name: String, vendor_id: int) -> Device:
	var lower := joy_name.to_lower()
	if vendor_id == VENDOR_SONY or lower.contains("playstation") \
			or lower.contains("dualsense") or lower.contains("dualshock") \
			or lower.begins_with("ps"):
		return Device.PLAYSTATION
	if vendor_id == VENDOR_NINTENDO or lower.contains("nintendo") \
			or lower.contains("switch") or lower.contains("joy-con"):
		return Device.NINTENDO
	return Device.XBOX


func _get_key_label(event: InputEventKey) -> String:
	var key := event.keycode
	if key == KEY_NONE:
		key = event.physical_keycode
		# Ohne Fenster (Tests) kennt der DisplayServer kein Tastaturlayout.
		if DisplayServer.get_name() != "headless":
			key = DisplayServer.keyboard_get_label_from_physical(event.physical_keycode)
	match key:
		KEY_SPACE:
			return "Leertaste"
		KEY_ESCAPE:
			return "Esc"
		KEY_SHIFT:
			return "Umschalt"
		KEY_CTRL:
			return "Strg"
		KEY_ENTER:
			return "Eingabe"
	return OS.get_keycode_string(key)


func _get_axis_label(axis: JoyAxis, type: Device) -> String:
	match axis:
		JOY_AXIS_TRIGGER_LEFT:
			return TRIGGER_NAMES[type][0]
		JOY_AXIS_TRIGGER_RIGHT:
			return TRIGGER_NAMES[type][1]
		JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y:
			return "L-Stick"
	return "R-Stick"


func _use_gamepad(id: int) -> void:
	# Läuft bei jeder Stickbewegung, daher nur bei einem echten Wechsel weiter.
	if id == gamepad_id:
		return
	if not Input.get_connected_joypads().has(id):
		_set_device(Device.XBOX, id)
		return
	_set_device(_detect_pad(id), id)


func _detect_pad(id: int) -> Device:
	var vendor: int = str(Input.get_joy_info(id).get("vendor_id", "0")).to_int()
	return detect_device(Input.get_joy_name(id), vendor)


func _use_keyboard() -> void:
	_set_device(Device.KEYBOARD, -1)


func _set_device(new_device: Device, id: int) -> void:
	if device == new_device and gamepad_id == id:
		return
	device = new_device
	gamepad_id = id
	_update_mouse_mode()
	device_changed.emit()


func _on_joy_connection_changed(id: int, connected: bool) -> void:
	if connected or id != gamepad_id:
		return
	_use_keyboard()
	active_gamepad_lost.emit()


func _update_mouse_mode() -> void:
	if gameplay_active:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif device == Device.KEYBOARD:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

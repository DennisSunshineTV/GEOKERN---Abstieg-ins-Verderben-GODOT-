class_name SettingsMenu
extends PanelContainer
## Einstellungen. Wird im Hauptmenü und im Pausenmenü verwendet.

signal closed

@onready var _rows: VBoxContainer = %Rows
@onready var _reset: Button = %Reset
@onready var _back: Button = %Back


func _ready() -> void:
	_add_heading("Grafik")
	_rows.add_child(SettingRow.choice(Settings.QUALITY, "Qualität", [0, 1, 2, 3, 4],
			["Automatisch", "Niedrig", "Mittel", "Hoch", "Ultra"]))
	_rows.add_child(SettingRow.slider(Settings.RENDER_SCALE, "3D-Auflösung"))
	_rows.add_child(SettingRow.choice(Settings.WINDOW_MODE, "Anzeige", [0, 1],
			["Fenster", "Vollbild"]))
	_rows.add_child(SettingRow.toggle(Settings.VSYNC, "VSync"))
	_rows.add_child(SettingRow.choice(Settings.MAX_FPS, "Bildrate begrenzen",
			[0, 30, 60, 120, 144], ["Aus", "30", "60", "120", "144"]))
	_add_heading("Audio")
	_rows.add_child(SettingRow.slider(Settings.VOLUME_MASTER, "Gesamt"))
	_rows.add_child(SettingRow.slider(Settings.VOLUME_MUSIC, "Musik"))
	_rows.add_child(SettingRow.slider(Settings.VOLUME_SFX, "Effekte"))
	_add_heading("Kamera")
	_rows.add_child(SettingRow.slider(Settings.LOOK_SENSITIVITY, "Drehtempo (Gamepad)"))
	_rows.add_child(SettingRow.slider(Settings.MOUSE_SENSITIVITY, "Drehtempo (Maus)"))
	_rows.add_child(SettingRow.toggle(Settings.INVERT_LOOK_Y, "Y-Achse umkehren"))
	_rows.add_child(SettingRow.toggle(Settings.CAMERA_ASSIST, "Mitdrehen (Gamepad)"))
	_rows.add_child(SettingRow.slider(Settings.CAMERA_SHAKE, "Erschütterung"))
	_add_heading("Steuerung")
	_rows.add_child(SettingRow.slider(Settings.STICK_DEADZONE, "Stick-Totzone"))
	_rows.add_child(SettingRow.toggle(Settings.AIM_ASSIST, "Zielhilfe (Gamepad)"))
	_rows.add_child(SettingRow.slider(Settings.VIBRATION, "Vibration"))
	_reset.pressed.connect(Settings.reset_to_defaults)
	_back.pressed.connect(closed.emit)


func focus_first() -> void:
	for row in _rows.get_children():
		if row is SettingRow:
			(row as SettingRow).grab_focus()
			return


func _add_heading(text: String) -> void:
	var label := Label.new()
	label.text = text.to_upper()
	label.theme_type_variation = &"SectionLabel"
	label.custom_minimum_size.y = 50.0
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_rows.add_child(label)

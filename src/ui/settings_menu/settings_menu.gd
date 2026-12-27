class_name SettingsMenu
extends PanelContainer
## Einstellungen, oben nach Kategorien sortiert. Wird im Hauptmenü und im Pausenmenü verwendet.

signal closed

const ROW_GAP := 6

var _tabs := TabStrip.new()
## Je Kategorie eine Liste, nur die gewählte ist sichtbar.
var _pages: Array[VBoxContainer] = []
var _controls := ControlsPage.new()

@onready var _content: MarginContainer = %Content
@onready var _reset: Button = %Reset
@onready var _back: Button = %Back


func _ready() -> void:
	var categories: Dictionary[String, Array] = {
		"Grafik": [
			SettingRow.choice(Settings.QUALITY, "Qualität", [0, 1, 2, 3, 4],
					["Automatisch", "Niedrig", "Mittel", "Hoch", "Ultra"]),
			SettingRow.slider(Settings.RENDER_SCALE, "3D-Auflösung"),
			SettingRow.choice(Settings.WINDOW_MODE, "Anzeige", [0, 1], ["Fenster", "Vollbild"]),
			SettingRow.toggle(Settings.VSYNC, "VSync"),
			SettingRow.choice(Settings.MAX_FPS, "Bildrate begrenzen",
					[0, 30, 60, 120, 144], ["Aus", "30", "60", "120", "144"]),
			SettingRow.toggle(Settings.SHOW_FPS, "FPS anzeigen"),
		],
		"Audio": [
			SettingRow.slider(Settings.VOLUME_MASTER, "Gesamt"),
			SettingRow.slider(Settings.VOLUME_MUSIC, "Musik"),
			SettingRow.slider(Settings.VOLUME_SFX, "Effekte"),
		],
		"Kamera": [
			SettingRow.slider(Settings.LOOK_SENSITIVITY, "Drehtempo (Gamepad)"),
			SettingRow.slider(Settings.MOUSE_SENSITIVITY, "Drehtempo (Maus)"),
			SettingRow.toggle(Settings.INVERT_LOOK_Y, "Y-Achse umkehren"),
			SettingRow.toggle(Settings.CAMERA_ASSIST, "Mitdrehen (Gamepad)"),
			SettingRow.slider(Settings.CAMERA_SHAKE, "Erschütterung"),
		],
	}
	for rows: Array in categories.values():
		var page := VBoxContainer.new()
		page.add_theme_constant_override(&"separation", ROW_GAP)
		for row: SettingRow in rows:
			page.add_child(row)
		_add_page(page)
	_controls.below = _back
	_controls.setup([
		SettingRow.slider(Settings.STICK_DEADZONE, "Stick-Totzone"),
		SettingRow.toggle(Settings.AIM_ASSIST, "Zielhilfe (Gamepad)"),
		SettingRow.slider(Settings.VIBRATION, "Vibration"),
	], ROW_GAP)
	_add_page(_controls)
	%Layout.add_child(_tabs)
	%Layout.move_child(_tabs, _content.get_index())
	_tabs.setup(PackedStringArray(categories.keys() + ["Steuerung"]))
	_tabs.selected.connect(_show_page)
	_tabs.select(0, true)
	_reset.pressed.connect(Settings.reset_to_defaults)
	_back.pressed.connect(closed.emit)


## Wählt die erste Zeile der offenen Kategorie.
func focus_first() -> void:
	(_pages[_tabs.current].get_child(0) as Control).grab_focus()


func _add_page(page: VBoxContainer) -> void:
	page.hide()
	_content.add_child(page)
	_pages.append(page)


func _show_page(index: int) -> void:
	for other in _pages.size():
		_pages[other].visible = other == index
	if is_visible_in_tree():
		focus_first()

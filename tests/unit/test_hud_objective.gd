extends TestCase
## Die Aufgabe oben links darf bei keinem Text in den Kompass laufen.

## Schmalste Breite der Oberfläche (siehe Fenster-Streckung in project.godot).
const SCREEN := 1920.0


func test_every_objective_stays_left_of_compass() -> void:
	var theme: Theme = load(ProjectSettings.get_setting("gui/theme/custom"))
	var font := theme.get_font(&"font", &"KeyBadge")
	var width := HudCorners.get_objective_end(SCREEN) - HudCorners.OBJECTIVE_LEFT
	check(HudCorners.get_objective_end(SCREEN) < (SCREEN - HudCompass.WIDTH) * 0.5, "Abstand zum Kompass")
	for text in _collect():
		var lines := HudCorners.split_text(text, font, HudCorners.OBJECTIVE_SIZE, width)
		check(lines.size() <= 2, "Höchstens zwei Zeilen: %s" % text)
		check_equal(" ".join(lines), text, "Nichts geht verloren")
		for line in lines:
			check(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, HudCorners.OBJECTIVE_SIZE).x <= width, "Zu breit: %s" % line)


func _collect() -> PackedStringArray:
	var texts := PackedStringArray(["Das Tor ist gesperrt: noch 2 Kampfzonen offen", "Erreiche die zentrale Steuerung von GEOKERN"])
	for level in GameSession.CAMPAIGN.get_all_levels():
		texts.append(Story.get_level(level.number).objective)
		texts.append(level.get_display_name())
		if Missions.LAST_WAY.has(level.number):
			texts.append(Missions.LAST_WAY[level.number])
		for step: Dictionary in Missions.LEVELS.get(level.number, []):
			texts.append(step.way)
			if step.has("goal"):
				texts.append(step.goal + " (3 von 3)")
	for task: Dictionary in FinalRepair.TASKS:
		texts.append(task.title + " (2/3)")
	return texts

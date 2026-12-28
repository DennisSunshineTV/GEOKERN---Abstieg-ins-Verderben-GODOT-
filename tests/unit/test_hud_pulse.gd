extends TestCase
## Herzlinie der Lebensanzeige.


func test_line_moves_and_stays_inside() -> void:
	var still := HudPulse.get_line(0.0, 1.0)
	check(HudPulse.get_line(0.3, 1.0) != still, "Die Linie wandert")
	for step in 40:
		var line := HudPulse.get_line(step / 40.0, 1.0)
		check_close(line[0].x, 0.0, "Linker Rand")
		check_close(line[-1].x, HudPulse.WIDTH, "Rechter Rand")
		for k in range(1, line.size()):
			check(line[k].x > line[k - 1].x, "Punkte laufen von links nach rechts")


func test_line_is_flat_without_heartbeat() -> void:
	for point in HudPulse.get_line(0.4, 0.0):
		check_close(point.y, 0.0, "Nulllinie")

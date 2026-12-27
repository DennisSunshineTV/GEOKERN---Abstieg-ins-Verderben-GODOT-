class_name HudCountdown
extends HudDrawing
## Die letzten 60 Sekunden: Restzeit groß in der Mitte oben, darunter die fünf Handgriffe.

const CALM := Color(0.42, 0.78, 1.0)
const HURRY := 10.0

var finale: FinalRepair
## Falsch in der Schlusssequenz: Dort steht nur die Uhr, unter dem Kinobalken.
var shows_tasks := true

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	var is_shown := finale.state in [FinalRepair.State.RUNNING, FinalRepair.State.FAILED, FinalRepair.State.DONE]
	vitals = move_toward(vitals, 1.0 if is_shown else 0.0, delta * 4.0)
	visible = vitals > 0.0
	if visible:
		queue_redraw()


func _draw() -> void:
	var seconds := finale.time_left
	var is_done := finale.state == FinalRepair.State.DONE
	var color := CALM if is_done else RED if seconds < HURRY else TEXT
	var beat := 1.0 + (0.10 * exp(-fposmod(-seconds, 1.0) * 5.0) if seconds < HURRY and not is_done else 0.0)
	var font_size := roundi(104 * beat)
	var text := "%02d:%02d" % [ceili(seconds) / 60, ceili(seconds) % 60]
	var width := _display.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var top := 168.0 if shows_tasks else size.y * Hud.BAND + 118.0
	var at := Vector2((size.x - width) * 0.5, top)
	draw_string_outline(_display, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 14, _fade(Color(0, 0, 0, 0.6)))
	draw_string(_display, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _fade(color))
	var bar := Vector2(420, 5)
	var left := Vector2((size.x - bar.x) * 0.5, top + 20.0)
	_bar(left, bar, 1.0, Color(0, 0, 0, 0.5))
	_bar(left, bar, seconds / FinalRepair.SECONDS, color)
	if shows_tasks:
		_draw_tasks()


func _draw_tasks() -> void:
	for k in FinalRepair.TASKS.size():
		var y := 330.0 + k * 40.0
		var is_done := k < finale.step or finale.state == FinalRepair.State.DONE
		var is_current := k == finale.step and not is_done
		var color := CALM if is_done else TEXT if is_current else MUTED
		if is_current:
			color = color.lerp(AMBER, 0.5 + 0.5 * sin(_time * 6.0))
		var spot := Vector2(MARGIN + 10.0, y - 8.0)
		if is_done or is_current:
			_diamond(spot, 8.0, color)
		else:
			_diamond_line(spot, 7.0, color, 2.0)
		var text: String = FinalRepair.TASKS[k].title
		if is_current and FinalRepair.TASKS[k].ports.size() > 1:
			text += "  %d / 3" % finale.count_synced()
		draw_string_outline(_font, Vector2(MARGIN + 32.0, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 8, _fade(Color(0, 0, 0, 0.6)))
		draw_string(_font, Vector2(MARGIN + 32.0, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, _fade(color))

class_name HudPulse
extends HudDrawing
## Laufende Herzlinie neben den Lebenspunkten. Sie schlägt schneller, je weniger Leben
## übrig ist, und wird flach, wenn die Figur am Boden liegt.
##
## Eigene Fläche, damit [HudCorners] nicht in jedem Bild neu gezeichnet wird.

const WIDTH := 44.0
## An beiden Rändern läuft die Linie weich aus.
const SOFT := 9.0
## Schläge je Sekunde bei vollem und bei leerem Leben.
const CALM := 0.85
const HECTIC := 2.3
## Ein Herzschlag, danach beginnt das Muster von vorn.
const BEAT: PackedVector2Array = [Vector2(0, 0), Vector2(8, 0), Vector2(12, -9), Vector2(18, 11), Vector2(24, -17), Vector2(29, 6), Vector2(33, 0), Vector2(50, 0)]

var _phase := 0.0
var _time := 0.0
## 1 = schlägt, 0 = Nulllinie.
var _strength := 1.0


func _process(delta: float) -> void:
	var player := director.level.player
	vitals = (get_parent() as HudDrawing).vitals
	_time += delta
	_phase = fposmod(_phase + delta * lerpf(HECTIC, CALM, player.health.get_ratio()), 1.0)
	_strength = move_toward(_strength, 0.0 if player.is_down else 1.0, delta * 4.0)
	queue_redraw()


func _draw() -> void:
	if vitals <= 0.0:
		return
	var origin := Vector2(MARGIN + 1.0, size.y - MARGIN - 27.0)
	var color := _fade(get_health_color(_time))
	var points := get_line(_phase, _strength)
	var colors := PackedColorArray()
	for k in points.size():
		colors.append(Color(color, color.a * clampf(minf(points[k].x, WIDTH - points[k].x) / SOFT, 0.0, 1.0)))
		points[k] += origin
	draw_polyline_colors(points, colors, 2.6, true)


## Sichtbarer Ausschnitt des Musters, um [param phase] (0 bis 1) nach links geschoben.
static func get_line(phase: float, strength: float) -> PackedVector2Array:
	var length := BEAT[-1].x
	var places: Array[float] = [0.0, SOFT, WIDTH - SOFT, WIDTH]
	for turn in 2:
		for point in BEAT:
			var x := point.x + (turn - phase) * length
			# Doppelte Punkte, etwa an der Naht zweier Schläge, stören beim Glätten der Linie.
			if x > 0.0 and x < WIDTH and places.all(func(other: float) -> bool: return absf(other - x) > 0.01):
				places.append(x)
	places.sort()
	var line := PackedVector2Array()
	for x in places:
		line.append(Vector2(x, _get_height(fposmod(x + phase * length, length)) * strength))
	return line


static func _get_height(x: float) -> float:
	for k in range(1, BEAT.size()):
		if x <= BEAT[k].x:
			return remap(x, BEAT[k - 1].x, BEAT[k].x, BEAT[k - 1].y, BEAT[k].y)
	return 0.0

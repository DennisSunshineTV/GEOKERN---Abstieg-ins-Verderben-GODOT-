class_name TavenHair
extends RefCounted
## Tavens Haare nach docs/referenz/taven_rhyl.png: Frisur aus Büscheln, dazu Wimpern und
## einzelne Härchen an Brauen und Bart, damit der Umriss weich wird.
##
## Alles besteht aus schmalen Bändern mit der Textur hair_strands.png. Läuft nur über
## tools/bake_taven.gd, Maße in Millimetern wie in [TavenHeadForm].

const Finish := MeshSculptor.Finish
const Form := preload("res://src/player/model/taven_head_form.gd")
const HEAD := TavenFace.HEAD

const HAIR := Color(0.128, 0.098, 0.080)
const HAIR_LIGHT := Color(0.310, 0.232, 0.176)
## Mitte des Kopfes: Von hier aus zeigen die Normalen der Frisur nach außen.
const HUB := Vector3(0, 14, -12)
const TUFTS := 410
const STEPS := 5
## Raster der Kopfhaut in Richtung und Höhe.
const SCALP := Vector2i(96, 48)
## Scheitel über dem linken Auge.
const PART := -0.36

var _sculptor: MeshSculptor
var _random := RandomNumberGenerator.new()
var _waves := FastNoiseLite.new()
var _radii := PackedFloat32Array()


func sculpt(sculptor: MeshSculptor) -> void:
	_sculptor = sculptor
	_random.seed = 36
	_waves.seed = 36
	_waves.frequency = 0.016
	_waves.fractal_octaves = 2
	_measure_scalp()
	_cap()
	# Gleichmäßig über den Kopf verteilte Büschel (Fibonacci-Kugel)
	for k in TUFTS:
		var up := 1.0 - 2.0 * (k + 0.5) / TUFTS
		var around := k * 2.39996
		var way := Vector3(cos(around) * sqrt(1.0 - up * up), up, sin(around) * sqrt(1.0 - up * up))
		way = (way + _scatter() * 0.06).normalized()
		if _get_rise(way) > 1.0:
			_tuft(way)
	_hairline()
	_strays()
	for side: float in [-1.0, 1.0]:
		_lashes(side)
		_brow(side)
	_beard()


## Höhe des Haaransatzes: Geheimratsecken, Schläfe, Kotelette vor dem Ohr, Nacken.
static func get_hairline(angle: float) -> float:
	const TURNS: PackedFloat32Array = [0.0, 0.25, 0.50, 0.70, 0.82, 0.93, 1.04, 1.18, 1.36, 1.52, 1.66, 1.90, 2.12, 2.35, 2.60, 3.15]
	const LINES: PackedFloat32Array = [57.0, 60.0, 62.5, 58.0, 44.0, 24.0, 6.0, -6.0, -16.0, -10.0, 14.0, 13.0, -8.0, -46.0, -68.0, -74.0]
	return TavenFace._profile(absf(angle), TURNS, LINES)


# --- Kopfhaut ------------------------------------------------------------------

func _measure_scalp() -> void:
	_radii.resize(SCALP.x * SCALP.y)
	var lines := []
	lines.resize(SCALP.y)
	var trace := func(row: int) -> void:
		var line := PackedFloat32Array()
		var tilt := PI * (float(row) / (SCALP.y - 1) - 0.5)
		for column in SCALP.x:
			var turn := TAU * column / SCALP.x
			line.append(Form.find_radius(HUB, Vector3(sin(turn) * cos(tilt), sin(tilt), cos(turn) * cos(tilt))))
		lines[row] = line
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(trace, SCALP.y))
	for row in SCALP.y:
		for column in SCALP.x:
			_radii[row * SCALP.x + column] = lines[row][column]


## Abstand der Haut von der Kopfmitte in Richtung [param way].
func _get_radius(way: Vector3) -> float:
	var u := fposmod(atan2(way.x, way.z) / TAU, 1.0) * SCALP.x
	var v := clampf(asin(clampf(way.y, -1.0, 1.0)) / PI + 0.5, 0.0, 1.0) * (SCALP.y - 1)
	var left := int(u) % SCALP.x
	var right := (left + 1) % SCALP.x
	var low := mini(int(v), SCALP.y - 2)
	var under := lerpf(_radii[low * SCALP.x + left], _radii[low * SCALP.x + right], fmod(u, 1.0))
	var over := lerpf(_radii[(low + 1) * SCALP.x + left], _radii[(low + 1) * SCALP.x + right], fmod(u, 1.0))
	return lerpf(under, over, v - low)


## Abstand der Haut zum Haaransatz an dieser Stelle, unter 0 wächst nichts.
func _get_rise(way: Vector3) -> float:
	var spot := HUB + way * _get_radius(way)
	return spot.y - get_hairline(atan2(spot.x, spot.z))


## Wie hoch die Frisur über der Haut steht: seitlich kurz, oben und vorn voll.
func _get_volume(way: Vector3) -> float:
	var full := lerpf(10.0, 25.0, smoothstep(0.08, 0.60, way.y))
	full += 6.0 * smoothstep(-0.1, 0.5, way.z) * smoothstep(0.45, 0.75, way.y)
	full = lerpf(full, 5.5, smoothstep(-0.02, -0.40, way.y))
	return lerpf(1.2, full, smoothstep(0.0, 30.0, _get_rise(way)))


## Kopfhaut unter den Büscheln. Der Rand taucht in die Haut ein.
func _cap() -> void:
	const COLUMNS := 144
	const ROWS := 16
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for row in ROWS + 1:
		var line := PackedVector3Array()
		for column in COLUMNS + 1:
			var angle := TAU * column / COLUMNS - PI
			var from := get_hairline(angle) + 5.0
			var tilt := lerpf(_find_tilt(angle, from), PI * 0.5, float(row) / ROWS)
			var way := Vector3(sin(angle) * cos(tilt), sin(tilt), cos(angle) * cos(tilt))
			line.append(Form.to_model(HUB + way * (_get_radius(way) + _get_volume(way) * 0.50 - 1.8)))
		grid.append(line)
		weights.append(HEAD)
	_sculptor.surface(grid, weights, func(row: int, column: int) -> Finish:
		# Nur die dichte Mitte eines Büschels, sonst blitzt die Kopfhaut durch.
		return Finish.hair(_get_uv(0, 0.40 + 0.20 * (column % 2), 0.20 + 0.10 * row / ROWS), HAIR.darkened(0.75)), true)


## Neigung, unter der die Haut in Richtung [param angle] auf der Höhe [param height] liegt.
func _find_tilt(angle: float, height: float) -> float:
	var tilt := 0.0
	for step in 8:
		var way := Vector3(sin(angle) * cos(tilt), sin(tilt), cos(angle) * cos(tilt))
		tilt = lerpf(tilt, asin(clampf((height - HUB.y) / _get_radius(way), -0.95, 0.95)), 0.8)
	return tilt


# --- Frisur --------------------------------------------------------------------

## Büschel: Mehrere Bänder folgen gemeinsam einer Linie und laufen in einer Spitze zusammen.
func _tuft(way: Vector3, reach := 1.0, bands := 0, lift := -1.0) -> void:
	var on_top := smoothstep(0.22, 0.62, way.y)
	var length := lerpf(38.0, 68.0, on_top) * _random.randf_range(0.80, 1.22) * reach
	length *= lerpf(0.62, 1.0, smoothstep(-0.45, -0.05, way.y))
	var flick := lift if lift >= 0.0 else _random.randf_range(0.0, 4.0) + 9.0 * lerpf(0.5, 1.0, on_top) * pow(_random.randf(), 2.0)
	var sway := _random.randf_range(-0.22, 0.22)
	var curl := _random.randf_range(-0.55, 0.55)
	var light := clampf(0.42 + _waves.get_noise_3dv(way * 60.0) * 0.6 + _random.randf_range(-0.10, 0.12), 0.0, 1.0)
	if bands == 0:
		bands = 5 if on_top > 0.4 else 4
	for band in bands:
		var share := (band + 0.5) / bands * 2.0 - 1.0
		var aside := share * lerpf(5.0, 7.5, on_top)
		var layer := 1.0 - absf(share)
		_band(way, length * _random.randf_range(0.78, 1.06), aside, layer, flick, sway, curl, light + _random.randf_range(-0.07, 0.07), lerpf(4.4, 5.8, on_top))


## Ein Band. [param aside] ist der seitliche Abstand zur Mitte des Büschels am Ansatz, zur
## Spitze hin schließt er sich.
func _band(way: Vector3, length: float, aside: float, layer: float, flick: float, sway: float, curl: float, light: float, width: float) -> void:
	var roll := _random.randf_range(-0.35, 0.35) - aside * 0.055
	var spots := PackedVector3Array()
	var outs := PackedVector3Array()
	var levels := PackedFloat32Array()
	for step in STEPS + 1:
		var t := float(step) / STEPS
		var volume := _get_volume(way)
		# Vom Ansatz in der Tiefe an die Oberfläche der Frisur, die Spitze löst sich.
		var depth := volume * lerpf(0.05, 0.76 + 0.26 * layer, smoothstep(0.0, 0.50, t)) + flick * t * t
		var flow := _get_flow(way)
		var across := way.cross(flow)
		var spread := aside * (1.0 - 0.78 * smoothstep(0.25, 1.0, t))
		spots.append(HUB + way * (_get_radius(way) + depth) + across * spread)
		outs.append(way)
		levels.append(depth / maxf(volume, 1.0))
		flow = flow.rotated(way, _waves.get_noise_3dv(way * 45.0) * 0.7 + sway + curl * t * t)
		way = (way + flow * length / STEPS / 95.0).normalized()
	var grid: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var weights := []
	for step in STEPS + 1:
		var t := float(step) / STEPS
		var along := (spots[mini(step + 1, STEPS)] - spots[maxi(step - 1, 0)]).normalized()
		var out := outs[step].rotated(along, roll)
		var across := along.cross(out).normalized()
		var wide := width * lerpf(0.8, 1.0, smoothstep(0.0, 0.3, t)) * (1.0 - 0.45 * smoothstep(0.45, 1.0, t))
		# Leicht gewölbt, damit jedes Band sein eigenes Licht fängt
		grid.append(PackedVector3Array([Form.to_model(spots[step] - across * wide - out * wide * 0.34),
				Form.to_model(spots[step] + out * wide * 0.12), Form.to_model(spots[step] + across * wide - out * wide * 0.34)]))
		# Überwiegend von der Kopfmitte weg: Viele Bänder wirken so wie eine weiche Frisur.
		var line := PackedVector3Array()
		for edge: float in [-0.45, 0.0, 0.45]:
			line.append((outs[step] + out * 0.45 + across * edge).normalized() * Vector3(1, 1, -1))
		normals.append(line)
		weights.append(HEAD)
	var tone := HAIR.lerp(HAIR_LIGHT, clampf(light, 0.0, 1.0))
	var field := _random.randi_range(0, 5)
	_sculptor.sheet(grid, normals, weights, func(row: int, column: int) -> Finish:
		# Tief im Haar ist es dunkel, die Spitzen sind ausgeblichen.
		var open := smoothstep(0.15, 0.95, levels[row])
		return Finish.hair(_get_uv(field, column * 0.5, float(row) / STEPS), tone * lerpf(0.42, 1.0 + 0.25 * row / STEPS, open)))


## Lage in hair_strands.png: Felder 0 bis 5 sind Büschel, 6 und 7 einzelne Härchen.
static func _get_uv(field: int, across: float, along: float) -> Vector2:
	return Vector2((field + 0.02 + 0.96 * across) / 8.0, along)


## Wuchsrichtung entlang der Kopfhaut: vom Scheitel über dem linken Auge nach rechts gelegt,
## vorn aufgestellt, an der rechten Schläfe fällt es vor. Seiten und Nacken nach hinten unten.
func _get_flow(way: Vector3) -> Vector3:
	var side := Vector3(signf(way.x) * 0.10, -0.66, -0.70)
	var over := Vector3(0.95, 0.12, -0.36).lerp(Vector3(-0.60, -0.05, -0.75), smoothstep(PART + 0.14, PART - 0.14, way.x))
	over = over.lerp(Vector3(0.22, 0.0, -1.0), smoothstep(0.10, -0.50, way.z))
	var flow := side.lerp(over, smoothstep(0.30, 0.60, way.y))
	var front := smoothstep(0.30, 0.62, way.z) * smoothstep(0.30, 0.50, way.y)
	flow = flow.lerp(Vector3(lerpf(0.95, -0.50, smoothstep(PART + 0.10, PART - 0.14, way.x)), 0.80, -0.30), front)
	# Rechts vorn kippt der Schwung über und fällt zur Schläfe.
	flow = flow.lerp(Vector3(0.55, -0.85, -0.10), 0.92 * smoothstep(0.34, 0.56, way.x) * smoothstep(0.0, 0.35, way.z))
	flow = flow.lerp(Vector3(0.0, -1.0, 0.12), smoothstep(0.0, -0.45, way.y))
	return (flow - way * flow.dot(way)).normalized()


## Haaransatz über der Stirn, dicht und mit feinen Enden.
func _hairline() -> void:
	for k in 84:
		var angle := lerpf(-1.10, 1.10, (k + _random.randf_range(-0.35, 0.35)) / 83.0)
		var spot := Vector3(sin(angle) * 74.0, get_hairline(angle) + _random.randf_range(-0.5, 7.0), cos(angle) * 74.0)
		_tuft((spot - HUB).normalized(), _random.randf_range(0.55, 1.05), 2)
	# Feine Strähnen hängen über den Rand, sonst wirkt der Ansatz wie abgeschnitten.
	for k in 150:
		var angle := lerpf(-1.15, 1.15, (k + _random.randf()) / 150.0)
		var spot := Vector3(sin(angle) * 74.0, get_hairline(angle) + _random.randf_range(1.0, 9.0), cos(angle) * 74.0)
		var way := (spot - HUB).normalized()
		var turn := _random.randf_range(0.2, 1.3) * (1.0 if way.x < PART else -1.0)
		_band(way, _random.randf_range(12.0, 26.0), 0.0, 1.0, _random.randf_range(0.5, 2.5), turn, _random.randf_range(-0.5, 0.5),
				_random.randf_range(0.1, 0.6), _random.randf_range(1.0, 2.0))
	# Zwei Strähnen fallen rechts in die Stirn.
	for k in 3:
		_tuft(Vector3(0.40 + 0.06 * k, 0.60, 0.62).normalized(), 0.95 + 0.12 * k, 3, 1.0)


## Einzelne Haare brechen den Umriss auf.
func _strays() -> void:
	for k in 150:
		var way := Vector3(_random.randf_range(-1.0, 1.0), _random.randf_range(0.0, 1.0), _random.randf_range(-0.9, 0.9)).normalized()
		if _get_rise(way) > 14.0:
			_band(way, _random.randf_range(30.0, 58.0), 0.0, 1.0, _random.randf_range(4.0, 13.0), _random.randf_range(-0.5, 0.5),
					_random.randf_range(-1.0, 1.0), _random.randf_range(0.2, 0.9), _random.randf_range(1.0, 2.4))


# --- Wimpern, Brauen, Bart -----------------------------------------------------

func _lashes(side: float) -> void:
	const BLACK := Color(0.085, 0.062, 0.050)
	var flip := Vector3(side, 1, 1)
	for k in 18:
		var place := lerpf(2.0, 17.2, (k + 0.5) / 18.0)
		var reach := 5.2 * lerpf(0.6, 1.0, place / TavenFace.LID_STEPS) * _random.randf_range(0.85, 1.15)
		var grid: Array[PackedVector3Array] = []
		for step in 3:
			var t := step / 2.0
			var line := PackedVector3Array()
			for edge: float in [-0.8, 0.8]:
				var margin := TavenFace._get_margin(clampf(place + edge * (1.0 + 0.5 * t), 0.0, TavenFace.LID_STEPS))
				# Erst nach vorn, dann nach oben geschwungen
				var bend := Vector3(margin.x * 0.5, 0.05 + 0.60 * t, 1.0).normalized()
				line.append(Form.to_model((Form.EYE + margin * (Form.EYE_RADIUS + Form.LID * 0.9) + bend * reach * t) * flip))
			grid.append(line)
		_sculptor.surface(grid, [HEAD, HEAD, HEAD], func(step: int, edge: int) -> Finish:
			return Finish.hair(_get_uv(6 + k % 2, edge, lerpf(0.05, 1.0, step / 2.0)), BLACK), false, true, Form.to_model(Form.EYE * flip))


func _brow(side: float) -> void:
	for k in 40:
		var angle := atan2(lerpf(7.0, 54.0, (k + _random.randf()) / 40.0) * side, 74.0)
		var row := _random.randf_range(4.0, 22.0) - TavenFace.LOW
		var spot := TavenFace.point(row, angle)
		if TavenFace.get_brow(spot) > 0.55:
			_fuzz(row, angle, TavenFace.get_brow_way(spot), _random.randf_range(5.5, 8.5), 1.6, 1.1, HAIR.lerp(HAIR_LIGHT, _random.randf_range(0.1, 0.45)))


func _beard() -> void:
	for k in 1500:
		var angle := _random.randf_range(-1.45, 1.45)
		var row := _random.randf_range(-60.0, 34.0)
		var spot := TavenFace.point(row, angle)
		if spot.y > -107.0 and TavenFace.get_beard(spot, angle) > _random.randf_range(0.55, 1.4):
			var low := smoothstep(-70.0, -100.0, spot.y)
			_fuzz(row, angle, TavenFace.get_beard_way(spot, angle), _random.randf_range(4.5, 7.0) + 2.0 * low, 1.7, lerpf(1.0, 2.2, low),
					HAIR.lerp(HAIR_LIGHT, 0.2 + _random.randf()))


## Kurzes Härchenband auf der Haut. [param way] läuft zur Seite und nach oben, [param lift]
## ist der Abstand der Spitze zur Haut.
func _fuzz(row: float, angle: float, way: Vector2, length: float, width: float, lift: float, tone: Color) -> void:
	way = way.rotated(_random.randf_range(-0.30, 0.30))
	var grid: Array[PackedVector3Array] = []
	for step in 3:
		var t := step / 2.0
		var line := PackedVector3Array()
		for edge: float in [-0.5, 0.5]:
			var off := way * length * t + way.orthogonal() * edge * width * (1.0 - 0.4 * t)
			var spot := TavenFace.point(row + off.y, angle + off.x / TavenFace.SIDE_REACH)
			line.append(Form.to_model(spot + Form.get_normal(spot, 1.5) * lerpf(0.15, lift, t)))
		grid.append(line)
	var field := _random.randi_range(6, 7)
	_sculptor.surface(grid, [HEAD, HEAD, HEAD], func(step: int, edge: int) -> Finish:
		return Finish.hair(_get_uv(field, edge, lerpf(0.15, 1.0, step / 2.0)), tone), false, true, Form.to_model(Vector3(0, -40, 0)))


func _scatter() -> Vector3:
	return Vector3(_random.randf_range(-1.0, 1.0), _random.randf_range(-1.0, 1.0), _random.randf_range(-1.0, 1.0))

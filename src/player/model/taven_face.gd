class_name TavenFace
extends RefCounted
## Überzieht [TavenHeadForm] mit Haut und setzt Lider, Augen, Ohren und Hals an. Vorbild ist
## docs/referenz/taven_rhyl.png. Haut, Brauen, Bart und Narbe malt
## tools/textures/face_map.gdshader als Textur, die Frisur formt [TavenHair].
##
## Läuft nur über tools/bake_taven.gd. Maße in Millimetern wie in [TavenHeadForm].

const Finish := MeshSculptor.Finish
const Form := preload("res://src/player/model/taven_head_form.gd")
const Bone := TavenRig.Bone
const HEAD := {Bone.HEAD: 1.0}

## Die Haut wird von einer Achse in der Kopfmitte aus abgetastet: zwischen diesen Höhen
## waagerecht, darunter und darüber fächerförmig. Eine Zeile heißt nach ihrem Weg über die
## Haut, 0 liegt auf Höhe von LOW.
const LOW := -62.0
const HIGH := 40.0
const CHIN_REACH := 85.0
const CROWN_REACH := 80.0
const SIDE_REACH := 80.0
## Tiefster Punkt der Kopfhaut am Hals. Ab NECK_FROM übernimmt die Haut des Halses.
const LOWEST := -126.0
const NECK_FROM := -98.0
## Ausschnitt der Textur: Zeilen und größter Winkel zur Seite.
const MAP_FROM := -110.0
const MAP_TO := 152.0
const MAP_ANGLE := 2.0
## Spalten hinter den Ohren auf jeder Seite.
const BEHIND := 8
## Freie Ecken der Textur unter dem Haar: schlichte Haut für die Ohren und den Hals.
const EAR_SPOT := Rect2(0.004, 0.004, 0.11, 0.20)
const NECK_SPOT := Rect2(0.886, 0.004, 0.11, 0.20)

## Lidspalte: Winkel zur Nase und zur Schläfe, Felder je Lid.
const EYE_INNER := -0.95
const EYE_OUTER := 1.05
const LID_STEPS := 18
## Ausschnitt um das Auge, den die Lider füllen: Mitte und Halbmesser.
const LID_CENTER := Vector2(31.5, 1.0)
const LID_REACH := Vector2(17.5, 13.5)
## Verlauf der Brauen: Abstand zur Mitte und Höhe.
const BROW_SIDES: PackedFloat32Array = [5.0, 9.0, 16.0, 25.0, 34.0, 42.0, 50.0, 57.0]
const BROW_LINE: PackedFloat32Array = [8.2, 9.2, 11.1, 13.1, 14.8, 15.2, 12.4, 8.0]


func sculpt(sculptor: MeshSculptor) -> void:
	_skin(sculptor)
	_neck(sculptor)
	for side: float in [-1.0, 1.0]:
		_lids(sculptor, side)
		_eyeball(sculptor, side)
		_ear(sculptor, side)


# --- Haut ----------------------------------------------------------------------

## Ausgangspunkt und Richtung, unter denen die Haut in Zeile [param row] liegt.
static func get_ray(row: float, angle: float) -> Array[Vector3]:
	var height := LOW + clampf(row, 0.0, HIGH - LOW)
	var tilt := 0.0
	if row < 0.0:
		tilt = row / CHIN_REACH
	elif row > HIGH - LOW:
		tilt = minf((row - HIGH + LOW) / CROWN_REACH, PI * 0.5)
	return [Vector3(0, height, 0), Vector3(sin(angle) * cos(tilt), sin(tilt), cos(angle) * cos(tilt))]


static func point(row: float, angle: float) -> Vector3:
	var ray := get_ray(row, angle)
	var radius := Form.find_radius(ray[0], ray[1])
	# Den Hals hinab reicht die Kopfhaut nur ein Stück.
	if ray[1].y < -0.1:
		radius = minf(radius, (LOWEST - ray[0].y) / ray[1].y)
	return ray[0] + ray[1] * radius


static func get_map_uv(row: float, angle: float) -> Vector2:
	return Vector2(clampf(0.5 + 0.5 * angle / MAP_ANGLE, 0.0, 1.0), clampf(inverse_lerp(MAP_TO, MAP_FROM, row), 0.0, 1.0))


static func _get_rows() -> PackedFloat32Array:
	# Dicht um Nase, Mund und Augen, grob am Scheitel: von, bis, Felder
	var rows := PackedFloat32Array()
	for part: Vector3 in [Vector3(-115, -50, 22), Vector3(-50, -14, 24), Vector3(-14, 30, 50), Vector3(30, 50, 14), Vector3(50, 84, 26), Vector3(84, 102, 8), Vector3(102, 227.7, 15)]:
		for k in int(part.z):
			rows.append(lerpf(part.x, part.y, k / part.z))
	rows.append(227.7)
	return rows


## Hinter den Ohren endet die Textur. Dort beginnt eine eigene Fläche, daher steht die
## Spalte am Rand doppelt.
static func _get_columns() -> PackedFloat32Array:
	var columns := PackedFloat32Array()
	for part: Vector3 in [Vector3(-180, -114.6, BEHIND), Vector3(-114.6, -42, 26), Vector3(-42, 42, 74), Vector3(42, 114.6, 26), Vector3(114.6, 180, BEHIND)]:
		for k in int(part.z) + (0 if part.y == -42.0 or part.y == 42.0 else 1):
			columns.append(deg_to_rad(lerpf(part.x, part.y, k / part.z)))
	return columns


func _skin(sculptor: MeshSculptor) -> void:
	var rows := _get_rows()
	var columns := _get_columns()
	var grid := []
	var normals := []
	grid.resize(rows.size())
	normals.resize(rows.size())
	var trace := func(index: int) -> void:
		var line := PackedVector3Array()
		var outs := PackedVector3Array()
		for angle in columns:
			var spot := point(rows[index], angle)
			outs.append(Form.get_normal(spot))
			line.append(_sink(spot))
		grid[index] = line
		normals[index] = outs
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(trace, rows.size()))
	_sheet(sculptor, grid, normals, func(row: int, column: int) -> Finish:
		if column > BEHIND and column < columns.size() - BEHIND - 1:
			return Finish.skin(get_map_uv(rows[row], columns[column]))
		var spot := Vector2(pingpong(columns[column] * 2.2, 1.0), clampf(inverse_lerp(60.0, 0.0, rows[row]), 0.0, 1.0) * 0.32 + 0.68)
		return Finish.skin(NECK_SPOT.position + NECK_SPOT.size * spot, Color(0.96, 0.94, 0.93)))


## Rings um das Auge liegt die Haut der Lider, weiter unten die des Halses. Dort taucht die
## Kopfhaut darunter weg.
static func _sink(spot: Vector3) -> Vector3:
	if spot.z < 30.0:
		var deep := 4.0 * smoothstep(NECK_FROM, NECK_FROM - 14.0, spot.y)
		return spot - Vector3(spot.x, 0, spot.z + 22.0).normalized() * deep
	var away := ((Vector2(absf(spot.x), spot.y) - LID_CENTER) / LID_REACH).length()
	spot.z -= 0.3 * smoothstep(1.0, 0.95, away) + 16.0 * smoothstep(0.92, 0.52, away)
	return spot


## Übergibt eine Fläche aus Punkten und Richtungen der Form an [param sculptor].
func _sheet(sculptor: MeshSculptor, grid: Array, normals: Array, paint: Callable, weights: Array = []) -> void:
	var spots: Array[PackedVector3Array] = []
	var outs: Array[PackedVector3Array] = []
	for row in grid.size():
		var line := PackedVector3Array()
		var ways := PackedVector3Array()
		for column in grid[row].size():
			line.append(Form.to_model(grid[row][column]))
			ways.append(normals[row][column] * Vector3(1, 1, -1))
		spots.append(line)
		outs.append(ways)
	if weights.is_empty():
		weights.resize(grid.size())
		weights.fill(HEAD)
	sculptor.sheet(spots, outs, weights, paint)


# --- Augen ---------------------------------------------------------------------

## Richtung vom Augapfel zum Lidrand. [param step] läuft vom inneren Augenwinkel über das
## Oberlid nach außen und unten zurück.
static func _get_margin(step: float) -> Vector3:
	var is_upper := step <= LID_STEPS
	var t := step / LID_STEPS if is_upper else 2.0 - step / LID_STEPS
	var turn := lerpf(EYE_INNER, EYE_OUTER, t)
	# Der innere Winkel liegt tiefer. Das Oberlid hängt schwer, das Unterlid ist angespannt.
	var lift := lerpf(-0.115, 0.015, t)
	if is_upper:
		lift += 0.300 * pow(sin(PI * pow(t, 0.86)), 0.80)
	else:
		lift -= 0.300 * pow(sin(PI * pow(t, 1.18)), 0.85)
	return Vector3(sin(turn) * cos(lift), sin(lift), cos(turn) * cos(lift))


func _lids(sculptor: MeshSculptor, side: float) -> void:
	# Weg vom Lidrand (0) bis zur umgebenden Haut (1)
	const RINGS: PackedFloat32Array = [0.0, 0.0, 0.035, 0.09, 0.16, 0.24, 0.33, 0.42, 0.52, 0.64, 0.76, 0.88, 1.0]
	const WET := Color(0.96, 0.80, 0.77)
	const LASHES := Color(0.42, 0.34, 0.32)
	var count := LID_STEPS * 2 + 1
	var flip := Vector3(side, 1, 1)
	var grid := []
	var normals := []
	for ring in RINGS.size():
		var line := PackedVector3Array()
		var outs := PackedVector3Array()
		for step in count:
			var margin := _get_margin(step)
			var middle := (_get_margin(step) + _get_margin(LID_STEPS * 2 - step)) * 0.5
			var inward := (middle - margin).normalized() if middle.distance_to(margin) > 0.001 else Vector3.ZERO
			var spot: Vector3
			var out: Vector3
			if ring == 0:
				# Feuchte Kante, die am Augapfel anliegt
				spot = Form.EYE + (margin + inward * 0.055).normalized() * (Form.EYE_RADIUS + 0.03)
				out = (inward + margin * 0.8).normalized()
			elif ring == 1:
				spot = Form.EYE + margin * (Form.EYE_RADIUS + Form.LID * 0.72)
				out = (inward * 0.7 + margin).normalized()
			else:
				var way := margin.slerp(_get_border(step), RINGS[ring])
				spot = Form.EYE + way * Form.find_exit(Form.EYE, way, Form.EYE_RADIUS + 1.0)
				out = Form.get_normal(spot)
			line.append(spot * flip)
			outs.append(out * flip)
		grid.append(line)
		normals.append(outs)
	_sheet(sculptor, grid, normals, func(ring: int, step: int) -> Finish:
		var spot: Vector3 = grid[ring][step]
		var is_upper: bool = step > 0 and step < LID_STEPS
		var tint := Color.WHITE
		if ring <= 1:
			tint = LASHES if is_upper else WET
		elif ring == 2:
			tint = LASHES.lerp(Color.WHITE, 0.55) if is_upper else Color(0.95, 0.88, 0.86)
		return Finish.skin(get_map_uv(spot.y - LOW, atan2(spot.x, spot.z)), tint))
	# Tränenwärzchen im inneren Winkel
	var corner := Vector3(sin(EYE_INNER + 0.07) * 0.985, -0.095, cos(EYE_INNER + 0.07)) * (Form.EYE_RADIUS + 0.1)
	sculptor.ellipsoid(Form.to_model((Form.EYE + corner) * flip), Vector3(0.0022, 0.0013, 0.0012),
			Finish.skin(EAR_SPOT.get_center(), Color(0.92, 0.74, 0.72)), HEAD, Vector3.ZERO, -1.0, 1.0, 8, 6)


## Richtung vom Augapfel zum äußeren Rand der Lidhaut.
static func _get_border(step: int) -> Vector3:
	var turn := PI - PI * step / LID_STEPS
	var spot := LID_CENTER + Vector2(cos(turn), sin(turn)) * LID_REACH
	var from := Vector3(spot.x, spot.y, 0.0)
	return (from + Vector3.BACK * Form.find_radius(from, Vector3.BACK, 110.0) - Form.EYE).normalized()


func _eyeball(sculptor: MeshSculptor, side: float) -> void:
	const RINGS := 9
	const AROUND := 24
	var center := Form.EYE * Vector3(side, 1, 1)
	var grid := []
	var normals := []
	for ring in RINGS + 1:
		var line := PackedVector3Array()
		var outs := PackedVector3Array()
		var tilt := 1.40 * ring / RINGS
		for step in AROUND + 1:
			var turn := TAU * step / AROUND
			var way := Vector3(sin(turn) * sin(tilt), cos(turn) * sin(tilt), cos(tilt))
			line.append(center + way * Form.EYE_RADIUS)
			outs.append(way)
		grid.append(line)
		normals.append(outs)
	_sheet(sculptor, grid, normals, func(ring: int, step: int) -> Finish:
		var way: Vector3 = normals[ring][step]
		# Schatten von Oberlid und Wimpern, dunkle Winkel
		var turn := atan2(way.x * side, way.z)
		var t := clampf(inverse_lerp(EYE_INNER, EYE_OUTER, turn), 0.0, 1.0)
		var gap := asin(_get_margin(t * LID_STEPS).y) - asin(way.y)
		var light := lerpf(0.42, 1.0, smoothstep(-0.02, 0.22, gap)) * lerpf(0.66, 1.0, smoothstep(0.0, 0.16, minf(t, 1.0 - t)))
		return Finish.eye(Vector2(way.x, -way.y) * 0.5 + Vector2.ONE * 0.5, Color(light, light, light)))


# --- Ohren ---------------------------------------------------------------------

## Das Ohr ist ein flaches Relief: Ringe von der Muschel nach außen über die Gegenleiste zur
## eingerollten Leiste, danach die Rückseite.
func _ear(sculptor: MeshSculptor, side: float) -> void:
	const AROUND := 40
	const RINGS: PackedFloat32Array = [0.0, 0.14, 0.27, 0.38, 0.47, 0.55, 0.62, 0.69, 0.76, 0.82, 0.87, 0.92, 0.96, 1.0]
	const HUB := Vector2(-1.5, -6.0)
	# Hinten vom Kopf abstehend, oben leicht nach hinten geneigt
	var center := Vector3(70.5, -19.0, -11.0)
	var back := Vector3(0.40, 0.0, -0.92).normalized()
	var up := (Vector3(0.10, 1.0, -0.17) - back * Vector3(0.10, 1.0, -0.17).dot(back)).normalized()
	var out := up.cross(back).normalized()
	if out.x < 0.0:
		out = -out
	var grid := []
	var heights := []
	for ring in RINGS.size() + 3:
		var line := PackedVector3Array()
		var levels := PackedFloat32Array()
		for step in AROUND + 1:
			var turn := TAU * step / AROUND
			var way := Vector2(cos(turn), sin(turn))
			var rim := _get_ear_reach(turn)
			var share: float
			var height: float
			if ring < RINGS.size():
				share = RINGS[ring]
				height = _get_ear_height(share, turn)
			else:
				# Um die Leiste herum auf die Rückseite
				share = [1.015, 0.90, 0.45][ring - RINGS.size()]
				height = _get_ear_height(1.0, turn) - [2.2, 4.6, 9.0][ring - RINGS.size()]
			var spot := HUB + way * rim * share
			line.append((center + back * spot.x + up * spot.y + out * height) * Vector3(side, 1, 1))
			levels.append(height)
		grid.append(line)
		heights.append(levels)
	var normals := _get_grid_normals(grid, center * Vector3(side, 1, 1) - Vector3(side * 26.0, 0, 0))
	_sheet(sculptor, grid, normals, func(ring: int, step: int) -> Finish:
		var share := RINGS[mini(ring, RINGS.size() - 1)]
		var turn := TAU * step / AROUND
		var deep := smoothstep(-6.5, 4.0, heights[ring][step])
		if ring >= RINGS.size():
			deep = 0.75
		var tint := Color(0.46, 0.33, 0.30).lerp(Color.WHITE, deep)
		var spot := Vector2(cos(turn), sin(turn)) * share * 0.5 + Vector2.ONE * 0.5
		return Finish.skin(EAR_SPOT.position + EAR_SPOT.size * spot, tint))


## Umriss des Ohrs um die Muschel, [param turn] 0 = hinten, PI/2 = oben, PI = vorn.
static func _get_ear_reach(turn: float) -> float:
	const TURNS: PackedFloat32Array = [0.0, 0.45, 0.9, 1.3, 1.65, 2.0, 2.4, 2.8, 3.14, 3.6, 4.1, 4.5, 4.9, 5.35, 5.85, 6.2832]
	const REACH: PackedFloat32Array = [18.5, 23.5, 30.5, 35.0, 34.5, 28.0, 17.5, 12.0, 10.0, 10.5, 15.5, 22.5, 25.0, 22.0, 18.0, 18.5]
	return _profile(turn, TURNS, REACH)


static func _get_ear_height(share: float, turn: float) -> float:
	var front := smoothstep(0.35, 0.95, -cos(turn))
	var lobe := smoothstep(0.55, 0.92, -sin(turn))
	var height := lerpf(-5.5, 0.0, smoothstep(0.22, 0.56, share))
	# Gegenleiste, Rinne, eingerollte Leiste
	height += 4.6 * _bump(share, 0.60, 0.085) * (1.0 - front) * (1.0 - lobe)
	height -= 1.6 * _bump(share, 0.765, 0.07) * (1.0 - front) * (1.0 - lobe)
	height += 4.4 * _bump(share, 0.925, 0.075) * (1.0 - 0.45 * front) * (1.0 - 0.7 * lobe)
	height += 2.6 * lobe * smoothstep(0.35, 0.65, share) * (1.0 - 0.8 * smoothstep(0.8, 1.0, share))
	# Knorpel vor dem Gehörgang
	height += 5.0 * _bump(turn, 3.35, 0.42) * _bump(share, 0.72, 0.22)
	return height - 3.0 * front * smoothstep(0.80, 1.0, share)


static func _get_grid_normals(grid: Array, inside: Vector3) -> Array:
	var normals := []
	for row in grid.size():
		var line := PackedVector3Array()
		var columns: int = grid[row].size()
		for column in columns:
			var left := columns - 2 if column == 0 else column - 1
			var right := 1 if column == columns - 1 else column + 1
			var across: Vector3 = grid[row][right] - grid[row][left]
			var along: Vector3 = grid[mini(row + 1, grid.size() - 1)][column] - grid[maxi(row - 1, 0)][column]
			var normal := across.cross(along).normalized()
			if row == 0:
				normal = ((grid[0][0] as Vector3) - inside).normalized()
			line.append(normal)
		normals.append(line)
	# Alle Richtungen gemeinsam nach außen drehen
	var sample := grid.size() / 4
	var total := 0.0
	for column in grid[sample].size():
		total += normals[sample][column].dot(grid[sample][column] - inside)
	if total < 0.0:
		for row in range(1, grid.size()):
			for column in grid[row].size():
				normals[row][column] = -normals[row][column]
	return normals


# --- Hals ----------------------------------------------------------------------

## Hals im Rollkragen, geht unter dem Kiefer in die Haut des Kopfes über.
func _neck(sculptor: MeshSculptor) -> void:
	const ROWS := 12
	const COLUMNS := 48
	var grid := []
	var normals := []
	var weights := []
	for row in ROWS + 1:
		var height := lerpf(-178.0, -66.0, float(row) / ROWS)
		var line := PackedVector3Array()
		var outs := PackedVector3Array()
		var middle := Vector3(0, height, -22.0 - 0.05 * (height + 120.0))
		for column in COLUMNS + 1:
			var angle := TAU * column / COLUMNS - PI
			var way := Vector3(sin(angle), 0, cos(angle))
			var radius := 95.0
			for step in 30:
				radius -= Form.get_neck(middle + way * radius) * 0.9
			# Oben taucht er in den Kopf ein.
			var spot := middle + way * radius
			line.append(middle + way * radius * lerpf(1.0, 0.80, smoothstep(NECK_FROM, NECK_FROM + 28.0, height)))
			var e := 0.8
			var rise := Form.get_neck(spot)
			outs.append(Vector3(Form.get_neck(spot + Vector3(e, 0, 0)) - rise, Form.get_neck(spot + Vector3(0, e, 0)) - rise,
					Form.get_neck(spot + Vector3(0, 0, e)) - rise).normalized())
		grid.append(line)
		normals.append(outs)
		var share := snappedf(smoothstep(-172.0, -100.0, height), 0.05)
		weights.append({Bone.NECK: 1.0 - share, Bone.HEAD: share} if share > 0.0 and share < 1.0 else ({Bone.HEAD: 1.0} if share > 0.0 else {Bone.NECK: 1.0}))
	_sheet(sculptor, grid, normals, func(row: int, column: int) -> Finish:
		# Unter dem Kiefer und im Kragen liegt der Hals im Schatten.
		var height: float = grid[row][column].y
		var front := smoothstep(-20.0, 20.0, grid[row][column].z)
		var light := lerpf(lerpf(0.94, 0.72, front), 1.0, smoothstep(-104.0, -124.0, height)) * lerpf(0.5, 1.0, smoothstep(-152.0, -134.0, height))
		var across := pingpong(column * 4.0 / COLUMNS, 1.0)
		var down := maxf(clampf(inverse_lerp(-96.0, -150.0, height), 0.0, 1.0), (0.70 + 0.30 * pingpong(height * 0.03, 1.0)) * (1.0 - front))
		return Finish.skin(NECK_SPOT.position + NECK_SPOT.size * Vector2(across, down), Color(light, light * 0.97, light * 0.95)), weights)


# --- Bart und Brauen -----------------------------------------------------------

## Bartdichte von 0 bis 1. [param p] liegt auf der Haut, [param angle] zeigt zur Seite.
static func get_beard(p: Vector3, angle: float) -> float:
	const TURNS: PackedFloat32Array = [0.0, 0.26, 0.40, 0.56, 0.75, 0.95, 1.15, 1.32, 1.45, 1.60, 1.80]
	const TOPS: PackedFloat32Array = [-87.0, -84.5, -72.0, -68.0, -62.0, -53.0, -39.0, -18.0, 2.0, 14.0, 20.0]
	const TIPS: PackedFloat32Array = [-48.5, -49.5, -52.5, -57.5, -65.0, -72.0, -80.0]
	var x := absf(p.x)
	var turn := absf(angle)
	# Kiefer, Kinn und Koteletten
	var soft := lerpf(4.0, 17.0, smoothstep(0.40, 0.75, turn))
	var beard := smoothstep(soft * 0.45, -soft, p.y - _profile(turn, TURNS, TOPS))
	# Schnurrbart, der neben den Mundwinkeln in den Bart läuft
	const SIDES: PackedFloat32Array = [0.0, 8.0, 16.0, 24.0, 30.0, 34.0, 38.0]
	var line := get_lip_line(x)
	var top := _profile(x, SIDES, TIPS)
	var lip_top := line + lerpf(5.2, 0.9, smoothstep(2.0, 26.0, x))
	var moustache := smoothstep(1.4, -1.6, p.y - top) * smoothstep(36.5, 32.0, x)
	moustache *= smoothstep(lip_top - 0.9, lip_top + 1.3, p.y) if x < 27.0 else smoothstep(25.0, 28.5, x)
	beard = maxf(beard, moustache * smoothstep(-96.0, -84.0, p.y))
	# Unterlippenbart, daneben kahle Stellen
	beard = maxf(beard, 0.95 * _bump(x, 0.0, 8.5) * smoothstep(-76.0, -79.5, p.y))
	beard *= 1.0 - 0.85 * _bump(x, 17.0, 6.5) * _bump(p.y, -82.5, 5.5)
	# Lippen bleiben frei.
	var from_line := p.y - line
	var lips := Vector2(x / 28.0, from_line / (5.2 if from_line > 0.0 else 9.0)).length()
	if turn < 0.6:
		beard *= smoothstep(0.86, 1.08, lips)
	# Unter dem Kinn läuft er zum Hals aus.
	return clampf(beard * smoothstep(16.0, 34.0, p.z + 0.9 * maxf(p.y + 92.0, 0.0)) * smoothstep(1.75, 1.45, turn) * smoothstep(-119.0, -109.0, p.y), 0.0, 1.0)


static func get_lip_line(x: float) -> float:
	return -66.2 - 2.4 * smoothstep(12.0, 28.0, x)


static func get_beard_way(p: Vector3, angle: float) -> Vector2:
	var x := absf(p.x)
	var way := Vector2(p.x * 0.010, -1.0).normalized()
	if p.y > get_lip_line(x) - 2.0 and absf(angle) < 0.52:
		var aside := smoothstep(0.0, 7.0, x) * 1.25
		way = way.lerp(Vector2(signf(p.x) * aside, -0.80).normalized(), smoothstep(37.0, 28.0, x))
	return way.normalized()


## Kräftige gerade Brauen, innen tief, außen abfallend. Die linke steht eine Spur höher.
static func get_brow(p: Vector3) -> float:
	const HALF: PackedFloat32Array = [1.8, 3.0, 4.1, 4.4, 4.1, 3.4, 2.4, 1.0]
	var x := absf(p.x)
	if p.z < 20.0 or x > 60.0:
		return 0.0
	var away := absf(p.y - _profile(x, BROW_SIDES, BROW_LINE) - (0.9 if p.x < 0.0 else 0.0)) / _profile(x, BROW_SIDES, HALF)
	return smoothstep(1.12, 0.62, away) * smoothstep(5.0, 9.5, x) * smoothstep(58.0, 53.0, x)


static func get_brow_way(p: Vector3) -> Vector2:
	var x := absf(p.x)
	var lift := lerpf(1.7, 0.22, smoothstep(7.0, 22.0, x)) - 0.75 * smoothstep(36.0, 52.0, x)
	lift -= (p.y - _profile(x, BROW_SIDES, BROW_LINE)) * 0.10
	return Vector2(signf(p.x), lift).normalized()


# --- Hilfen --------------------------------------------------------------------

static func _profile(value: float, stops: PackedFloat32Array, values: PackedFloat32Array) -> float:
	for index in range(1, stops.size()):
		if value <= stops[index]:
			var before := values[maxi(index - 2, 0)]
			var after := values[mini(index + 1, values.size() - 1)]
			var t := maxf(inverse_lerp(stops[index - 1], stops[index], value), 0.0)
			return lerpf(lerpf(values[index - 1], values[index], t),
					cubic_interpolate(values[index - 1], values[index], before, after, t), 0.5)
	return values[-1]


static func _bump(value: float, center: float, width: float) -> float:
	var offset := (value - center) / width
	return exp(-offset * offset)

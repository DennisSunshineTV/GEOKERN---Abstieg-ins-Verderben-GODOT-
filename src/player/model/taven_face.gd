class_name TavenFace
extends RefCounted
## Formt Tavens Kopf: Gesicht, Augen mit Lidern, Brauen, Bart, Ohren und Frisur.
##
## Gehört zu [TavenSculpture] und läuft wie diese nur über tools/bake_taven.gd. Merkmale
## sind weiche Hügel und Mulden in Metern, angegeben über x (Seite) und y (Höhe).

const Finish := MeshSculptor.Finish
const HEAD := {TavenRig.Bone.HEAD: 1.0}
const FOOT := 1.614
const TALL := 0.238
const EYE := Vector3(0.0315, 1.7405, -0.0590)
const EYE_RADIUS := Vector3(0.0158, 0.0124, 0.0124)
## Halber Öffnungswinkel des Auges zur Seite.
const EYE_CORNER := 1.02

const SKIN := Color(0.74, 0.525, 0.405)
const SKIN_RED := Color(0.70, 0.42, 0.33)
const SKIN_DARK := Color(0.50, 0.325, 0.25)
const LIPS := Color(0.60, 0.375, 0.32)
const BEARD := Color(0.205, 0.138, 0.100)
const HAIR := Color(0.150, 0.098, 0.068)
const HAIR_LIGHT := Color(0.300, 0.200, 0.135)

var _sculptor: MeshSculptor
var _random := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()


func sculpt(sculptor: MeshSculptor) -> void:
	_sculptor = sculptor
	_random.seed = 36
	_noise.seed = 5
	_noise.frequency = 90.0
	_skull()
	for side: float in [-1.0, 1.0]:
		_eye(side)
		_brow(side)
		_ear(side)
	_whiskers()
	_scar()
	_hair()


# --- Schädel und Gesicht -------------------------------------------------------

func _skull() -> void:
	# Vorn und zwischen Kinn und Stirn liegen die Linien viel dichter als am Hinterkopf.
	const COLUMNS := 104
	var heights := PackedFloat32Array()
	for k in 10:
		heights.append(0.17 * k / 10.0)
	for k in 62:
		heights.append(0.17 + 0.50 * k / 62.0)
	for k in 15:
		heights.append(0.67 + 0.33 * k / 14.0)
	var angles := PackedFloat32Array()
	for k in COLUMNS + 1:
		var t := 2.0 * k / COLUMNS - 1.0
		angles.append(PI * (0.36 * t + 0.64 * t * t * t))
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for height in heights:
		var line := PackedVector3Array()
		for angle in angles:
			line.append(point(height, angle))
		grid.append(line)
		weights.append(HEAD)
	_sculptor.surface(grid, weights, func(row: int, column: int) -> Finish:
		return _paint(grid[row][column], angles[column]), true, true)


## Punkt der Haut. [param height] von 0 (Kinn) bis 1 (Scheitel), [param angle] 0 = vorn.
func point(height: float, angle: float) -> Vector3:
	const STOPS: PackedFloat32Array = [0.0, 0.04, 0.10, 0.17, 0.25, 0.34, 0.45, 0.54, 0.62, 0.72, 0.82, 0.91, 0.97, 1.0]
	const WIDTH: PackedFloat32Array = [0.010, 0.032, 0.046, 0.0555, 0.0625, 0.0670, 0.0710, 0.0735, 0.0750, 0.0755, 0.0700, 0.0530, 0.0300, 0.001]
	const FRONT: PackedFloat32Array = [0.030, 0.066, 0.0790, 0.0800, 0.0815, 0.0800, 0.0785, 0.0790, 0.0830, 0.0845, 0.0755, 0.0530, 0.0290, 0.001]
	const BACK: PackedFloat32Array = [0.0, 0.010, 0.026, 0.046, 0.066, 0.080, 0.090, 0.096, 0.100, 0.100, 0.090, 0.066, 0.036, 0.001]
	var width := _profile(height, STOPS, WIDTH)
	var x := MeshSculptor._super(sin(angle), 2.3) * width
	var forward := cos(angle)
	var z := -MeshSculptor._super(forward, 2.3) * _profile(height, STOPS, FRONT if forward > 0.0 else BACK)
	var y := FOOT + height * TALL
	if forward > 0.0:
		z -= _relief(x, y) * smoothstep(0.0, 0.35, forward)
	return Vector3(x, y, z + 0.002)


## Haut an der Stelle ([param x], [param y]) im Gesicht. Die Merkmale schieben nur nach vorn,
## deshalb lässt sich der Winkel direkt ausrechnen.
func on_face(x: float, y: float) -> Vector3:
	var height := (y - FOOT) / TALL
	var reach := absf(point(height, PI * 0.5).x)
	return point(height, signf(x) * asin(minf(pow(absf(x) / reach, 2.3 / 2.0), 1.0)))


## Wie weit die Haut vor der Grundform steht.
func _relief(x: float, y: float) -> float:
	var side := absf(x)
	var out := 0.0
	# Nase: schmaler Rücken, runde Spitze, Flügel
	var down := clampf(inverse_lerp(1.7520, 1.6990, y), 0.0, 1.0)
	var ridge := lerpf(0.0045, 0.0215, pow(down, 1.15)) * smoothstep(1.6885, 1.6975, y) * smoothstep(1.7640, 1.7480, y)
	out += ridge * _bump(x, 0.0, lerpf(0.0068, 0.0092, down))
	out += 0.0035 * _bump(x, 0.0, 0.0065) * _bump(y, 1.7000, 0.0060)
	out += 0.0095 * _bump(side, 0.0125, 0.0052) * _bump(y, 1.6975, 0.0062)
	# Stirnwulst, Augenhöhlen
	out += 0.0062 * _bump(side, 0.0270, 0.0200) * _bump(y, 1.7600, 0.0075)
	out += 0.0030 * _bump(x, 0.0, 0.0100) * _bump(y, 1.7600, 0.0080)
	out -= 0.0125 * _bump(side, 0.0305, 0.0160) * _bump(y, 1.7400, 0.0098)
	# Wangenknochen, Wangen, Falte zum Mundwinkel
	out += 0.0055 * _bump(side, 0.0480, 0.0150) * _bump(y, 1.7180, 0.0100)
	out -= 0.0045 * _bump(side, 0.0480, 0.0130) * _bump(y, 1.6860, 0.0140)
	out -= 0.0016 * _bump(side, lerpf(0.0290, 0.0190, smoothstep(1.668, 1.696, y)), 0.0028) * _bump(y, 1.6830, 0.0110)
	# Mund: Rinne, Lippen, Spalt, Mulde darunter
	out -= 0.0012 * _bump(x, 0.0, 0.0030) * _bump(y, 1.6820, 0.0050)
	var wide := smoothstep(0.0270, 0.0120, side)
	out += 0.0024 * wide * _bump(y, _lip_line(side) + 0.0040, 0.0036)
	out += 0.0034 * wide * _bump(y, _lip_line(side) - 0.0050, 0.0042)
	out -= 0.0036 * smoothstep(0.0290, 0.0200, side) * _bump(y, _lip_line(side), 0.0018)
	out -= 0.0036 * _bump(x, 0.0, 0.0180) * _bump(y, 1.6500, 0.0048)
	# Kinn und Kieferkante
	out += 0.0062 * _bump(x, 0.0, 0.0170) * _bump(y, 1.6345, 0.0095)
	out += 0.0025 * _bump(side, 0.0400, 0.0140) * _bump(y, 1.6440, 0.0120)
	# Der Bart trägt etwas auf
	out += _get_beard(x, y) * (0.0016 + 0.0012 * _noise.get_noise_2d(x * 3.0, y))
	return out


## Höhe des Spalts zwischen den Lippen, außen leicht gesenkt: ernster Mund.
func _lip_line(side: float) -> float:
	return 1.6670 - 0.0018 * smoothstep(0.010, 0.026, side) + 0.0006 * _bump(side, 0.006, 0.004)


## Bartdichte von 0 bis 1: Koteletten, Kiefer, Kinn, Schnurrbart. Um die Lippen bleibt frei.
func _get_beard(x: float, y: float) -> float:
	const SIDES: PackedFloat32Array = [0.0, 0.012, 0.022, 0.030, 0.040, 0.050, 0.060, 0.068, 0.076]
	const TOPS: PackedFloat32Array = [1.6860, 1.6855, 1.6830, 1.6765, 1.6780, 1.6870, 1.7020, 1.7260, 1.7480]
	var side := absf(x)
	var edge := _profile(side, SIDES, TOPS) + _noise.get_noise_2d(x * 1.6, 3.0) * 0.0024
	var beard := smoothstep(edge + 0.0016, edge - 0.0040, y)
	var lip := Vector2(side / 0.0265, (y - _lip_line(side) + 0.0005) / 0.0078).length()
	beard *= smoothstep(0.86, 1.10, lip)
	# Lichte Stellen neben dem Unterlippenbart
	beard *= 1.0 - 0.55 * _bump(side, 0.0130, 0.0045) * _bump(y, 1.6530, 0.0040)
	return beard


func _paint(at: Vector3, angle: float) -> Finish:
	var side := absf(at.x)
	var color := SKIN
	if absf(angle) > PI * 0.62:
		return Finish.new(SKIN_DARK, 0.0, 0.7)
	color = color.lerp(SKIN_RED, 0.40 * _bump(side, 0.040, 0.016) * _bump(at.y, 1.712, 0.012))
	color = color.lerp(SKIN_RED, 0.45 * _bump(at.x, 0.0, 0.013) * _bump(at.y, 1.700, 0.010))
	# Schatten, den das Licht im Spiel nicht allein erzeugt
	var shade := 0.80 * _bump(side, 0.0300, 0.0165) * _bump(at.y, 1.7440, 0.0105)
	shade += 0.45 * _bump(side, 0.0170, 0.0060) * _bump(at.y, 1.7420, 0.0120)
	shade += 0.42 * _bump(side, 0.0195, 0.0035) * _bump(at.y, 1.6950, 0.0080)
	shade += 0.30 * _bump(side, 0.0500, 0.0130) * _bump(at.y, 1.6920, 0.0130)
	shade += 0.25 * _bump(at.x, 0.0, 0.0125) * _bump(at.y, 1.6895, 0.0028)
	shade += 0.18 * _bump(at.x, 0.0, 0.0016) * _bump(at.y, 1.7600, 0.0060)
	color = color.lerp(SKIN_DARK, clampf(shade, 0.0, 0.9))
	color = color.lerp(Color(0.20, 0.11, 0.09), 0.65 * _bump(side, 0.0072, 0.0026) * _bump(at.y, 1.6922, 0.0018))
	var line := _lip_line(side)
	var lips := smoothstep(0.0265, 0.0215, side)
	lips *= smoothstep(line - 0.0092, line - 0.0068, at.y) * smoothstep(line + 0.0064, line + 0.0040, at.y)
	color = color.lerp(LIPS.darkened(0.14 if at.y > line else 0.0), lips)
	color = color.lerp(Color(0.22, 0.11, 0.09), 0.92 * smoothstep(0.0275, 0.0235, side) * _bump(at.y, line, 0.0014))
	var beard := _get_beard(at.x, at.y)
	var grain := 0.5 + 0.5 * _noise.get_noise_3dv(at * 4.0)
	color = color.lerp(BEARD.lerp(HAIR_LIGHT, 0.45 * grain), beard * (0.84 + 0.12 * grain))
	return Finish.new(color, 0.0, lerpf(lerpf(0.58, 0.45, lips), 0.85, beard))


# --- Augen ---------------------------------------------------------------------

func _eye(side: float) -> void:
	# Ringe um die Pupille, damit die Iris rund und scharf wird. Außen läuft der Kreis in die
	# breitere Form des Augapfels über.
	const RINGS: PackedFloat32Array = [0.0, 0.10, 0.17, 0.20, 0.28, 0.38, 0.45, 0.49, 0.62, 0.80, 0.97]
	const AROUND := 32
	var center := Vector3(side * EYE.x, EYE.y, EYE.z)
	var ball: Array[PackedVector3Array] = []
	var weights := []
	for ring in RINGS:
		var line := PackedVector3Array()
		var stretch := lerpf(1.0, EYE_RADIUS.x / EYE_RADIUS.y, smoothstep(0.49, 0.97, ring))
		for k in AROUND + 1:
			var angle := TAU * k / AROUND
			var flat := Vector2(sin(angle) * stretch, cos(angle)) * ring * EYE_RADIUS.y
			var depth := sqrt(maxf(1.0 - pow(flat.x / EYE_RADIUS.x, 2.0) - pow(flat.y / EYE_RADIUS.y, 2.0), 0.0))
			line.append(center + Vector3(flat.x, flat.y, -depth * EYE_RADIUS.z))
		ball.append(line)
		weights.append(HEAD)
	_sculptor.surface(ball, weights, func(row: int, column: int) -> Finish:
		return _paint_eye(RINGS[row], ball[row][column] - center), true, true)
	# Lichtpunkt, damit der Blick lebt
	_sculptor.ellipsoid(center + _on_eye(-0.14, 0.17, 1.012), Vector3(0.00105, 0.00105, 0.0004),
			Finish.new(Color(0.95, 0.97, 1.0), 0.0, 0.2, 0.7), HEAD, Vector3.ZERO, -1.0, 1.0, 8, 4)
	_lid(center, side, true)
	_lid(center, side, false)


func _on_eye(turn: float, lift: float, size: float) -> Vector3:
	return Vector3(sin(turn) * cos(lift), sin(lift), -cos(turn) * cos(lift)) * EYE_RADIUS * size


func _paint_eye(ring: float, at: Vector3) -> Finish:
	var white := Color(0.76, 0.72, 0.67).lerp(Color(0.60, 0.42, 0.36), smoothstep(0.0085, 0.0135, absf(at.x)))
	white = white.lerp(Color(0.34, 0.26, 0.23), smoothstep(0.0, 0.0045, at.y) * 0.75)
	var iris := Color(0.32, 0.175, 0.08).lerp(Color(0.52, 0.31, 0.14), smoothstep(0.001, -0.004, at.y))
	var color := iris if ring < 0.40 else Color(0.09, 0.05, 0.03)
	if ring < 0.18:
		color = Color(0.015, 0.012, 0.012)
	elif ring > 0.47:
		color = white
	return Finish.new(color, 0.0, 0.22)


## Lid als Schale knapp über dem Augapfel, vom Lidrand bis tief in die Augenhöhle.
func _lid(center: Vector3, side: float, is_upper: bool) -> void:
	const COLUMNS := 22
	const STEPS: PackedFloat32Array = [0.0, 0.0, 0.10, 0.22, 0.42, 0.68, 1.0]
	const SIZES: PackedFloat32Array = [0.99, 1.085, 1.115, 1.10, 1.09, 1.07, 1.0]
	var grid: Array[PackedVector3Array] = []
	var weights := []
	var order := range(STEPS.size())
	if not is_upper:
		order.reverse()
	for step: int in order:
		var line := PackedVector3Array()
		for column in COLUMNS + 1:
			var turn := lerpf(-1.45, 1.45, float(column) / COLUMNS)
			var from_nose := turn * side
			var round := maxf(1.0 - pow(absf(turn) / EYE_CORNER, 2.4), 0.0)
			# Außen etwas höher, das obere Lid fällt zur Nase hin ab: entschlossener Blick
			var corner := 0.05 * from_nose
			var lift := corner + (round * (0.25 + 0.06 * from_nose) if is_upper else -round * 0.31)
			lift = lerpf(lift, 1.35 if is_upper else -1.35, STEPS[step])
			var size := SIZES[step] if is_upper or step < 2 else lerpf(1.0, SIZES[step], 0.35)
			line.append(center + _on_eye(turn, lift, size))
		grid.append(line)
		weights.append(HEAD)
	_sculptor.surface(grid, weights, func(row: int, _column: int) -> Finish:
		var step: int = order[row]
		var color := SKIN.lerp(SKIN_DARK, 0.55 if is_upper else 0.16)
		if step <= 1:
			color = Color(0.09, 0.055, 0.045) if is_upper else SKIN_DARK.lerp(SKIN_RED, 0.4)
		elif step == 4 and is_upper:
			color = SKIN_DARK
		return Finish.new(color, 0.0, 0.55), false, true)


func _brow(side: float) -> void:
	for index in 54:
		var t := (index / 3) / 17.0
		var x := lerpf(0.0125, 0.0480, t) + _random.randf_range(-0.0008, 0.0008)
		var y := 1.7532 + 0.0056 * sin(minf(t * 1.25, 1.0) * PI * 0.5) - 0.0050 * smoothstep(0.62, 1.0, t)
		var thick := lerpf(0.0034, 0.0014, smoothstep(0.35, 1.0, t))
		y += (index % 3 - 1) * thick
		# Narbe: Lücke in der linken Braue
		if side < 0.0 and absf(x - 0.0375) < 0.0016:
			continue
		var base := on_face(side * x, y) + Vector3(0, 0, -0.0002)
		var way := Vector2(1.0, lerpf(0.75, -0.25, smoothstep(0.0, 0.7, t)) - (index % 3 - 1) * 0.25).normalized()
		var tip := on_face(side * (x + way.x * 0.0078), y + way.y * 0.0078) + Vector3(0, 0, -0.0016)
		_sculptor.spike(base, tip, 0.0015, Vector3(side * 0.3, 0.2, -1.0),
				Finish.new(HAIR.lerp(HAIR_LIGHT, _random.randf() * 0.35), 0.0, 0.75), HEAD)


func _ear(side: float) -> void:
	var skin := Finish.new(SKIN.lerp(SKIN_RED, 0.25), 0.0, 0.6)
	var dark := Finish.new(SKIN_DARK.darkened(0.15), 0.0, 0.7)
	var turn := Vector3(0.16, side * 0.42, side * -0.10)
	var center := Vector3(side * 0.0775, 1.7290, 0.0130)
	_sculptor.ellipsoid(center, Vector3(0.0075, 0.0300, 0.0175), skin, HEAD, turn, -1.0, 1.0, 14, 10)
	var frame := Basis.from_euler(turn)
	_sculptor.ellipsoid(center + frame * Vector3(side * 0.0042, 0.0020, -0.0020), Vector3(0.0044, 0.0205, 0.0108), dark, HEAD, turn, -1.0, 1.0, 12, 8)
	_sculptor.ellipsoid(center + frame * Vector3(side * 0.0056, -0.0010, 0.0010), Vector3(0.0046, 0.0125, 0.0050), skin, HEAD, turn, -1.0, 1.0, 10, 6)


## Kurze Barthaare an Kinn, Kiefer und Oberlippe lösen den gemalten Rand auf.
func _whiskers() -> void:
	var count := 0
	while count < 330:
		var x := _random.randf_range(-0.064, 0.064)
		var y := _random.randf_range(1.622, 1.712)
		if _get_beard(x, y) < 0.45:
			continue
		count += 1
		var base := on_face(x, y)
		var out := Vector3(x * 7.0, 0.0, -1.0).normalized()
		var above_lip := smoothstep(1.668, 1.674, y) * smoothstep(0.030, 0.020, absf(x))
		var way := Vector3(x * 4.0, -1.0, 0.0).lerp(Vector3(signf(x) * 1.0, -0.55, 0.0), above_lip).normalized()
		var tip := base + (way + out * 0.42).normalized() * _random.randf_range(0.0036, 0.0060) * (1.0 - 0.25 * above_lip)
		_sculptor.spike(base, tip, 0.0014, out, Finish.new(BEARD.lerp(HAIR_LIGHT, _random.randf() * 0.35), 0.0, 0.85), HEAD)


## Alte Narbe von der Stirn durch die linke Braue.
func _scar() -> void:
	var points := PackedVector3Array()
	for spot: Vector2 in [Vector2(-0.0290, 1.7860), Vector2(-0.0322, 1.7770), Vector2(-0.0350, 1.7690), Vector2(-0.0378, 1.7600), Vector2(-0.0398, 1.7535)]:
		points.append(on_face(spot.x, spot.y) + Vector3(0, 0, 0.0004))
	var finish := Finish.new(Color(0.56, 0.31, 0.26), 0.0, 0.45)
	_sculptor.hose(points, 0.0010, func(_at: Vector3) -> Dictionary: return HEAD, func(_row: int) -> Finish: return finish, 14, 6)


# --- Frisur --------------------------------------------------------------------

## Höhe des Haaransatzes: Geheimratsecken, Schläfe, Kotelette vor dem Ohr, Nacken.
func _get_hairline(side: float) -> float:
	const ANGLES: PackedFloat32Array = [0.0, 0.35, 0.70, 0.95, 1.15, 1.32, 1.50, 1.72, 2.00, 2.40, 3.15]
	const LINES: PackedFloat32Array = [0.752, 0.762, 0.800, 0.755, 0.660, 0.500, 0.500, 0.560, 0.340, 0.170, 0.140]
	return _profile(side, ANGLES, LINES)


func _hair() -> void:
	# Kopfhaut unter den Strähnen. Der Rand taucht in die Haut ein, damit keine Kante bleibt.
	const COLUMNS := 48
	const ROWS := 12
	var cap: Array[PackedVector3Array] = []
	var weights := []
	for row in ROWS + 1:
		var line := PackedVector3Array()
		for column in COLUMNS + 1:
			var angle := TAU * column / COLUMNS - PI
			var spot := point(lerpf(_get_hairline(absf(angle)), 0.999, float(row) / ROWS), angle)
			line.append(spot + _get_out(spot) * lerpf(-0.0015, 0.0065, smoothstep(0.0, 0.22, float(row) / ROWS)))
		cap.append(line)
		weights.append(HEAD)
	var base := Finish.new(HAIR.darkened(0.15), 0.0, 0.8)
	_sculptor.surface(cap, weights, func(_row: int, _column: int) -> Finish: return base, true)

	# Von unten nach oben, damit die oberen Lagen die unteren decken
	var height := 0.15
	while height < 0.985:
		var spot := point(height, PI * 0.5)
		var around := TAU * maxf(spot.x, 0.012)
		var on_top := smoothstep(0.66, 0.86, height)
		var count := maxi(5, roundi(around / lerpf(0.0125, 0.0150, on_top)))
		for k in count:
			var angle := wrapf(TAU * (k + _random.randf_range(-0.35, 0.35)) / count, -PI, PI)
			var at := height + _random.randf_range(-0.018, 0.018)
			if at < _get_hairline(absf(angle)) + 0.004:
				continue
			_add_lock(minf(at, 0.992), angle, on_top)
		height += lerpf(0.050, 0.036, on_top)
	# Dichter Ansatz über der Stirn, nach oben gekämmt und nach hinten fallend
	for k in 34:
		var angle := lerpf(-0.98, 0.98, (k % 17 + 0.5 * (k / 17)) / 16.5) + _random.randf_range(-0.03, 0.03)
		_add_lock(_get_hairline(absf(angle)) + 0.006 + 0.022 * (k / 17), angle, 1.0, 0.75)


## Eine Strähne: flacher, spitz auslaufender Bogen. [param quiff] stellt sie über der Stirn auf.
func _add_lock(height: float, angle: float, on_top: float, quiff := 0.0) -> void:
	var root := point(height, angle)
	var out := _get_out(root)
	var side := absf(angle)
	var front := smoothstep(1.5, 0.5, side) * on_top
	var flow := Vector3(0.0, -0.95, 0.55).lerp(Vector3(0.55, 0.05, 0.85), on_top)
	flow += Vector3(_random.randf_range(-0.28, 0.28), _random.randf_range(-0.1, 0.1), 0.0)
	flow = (flow - out * flow.dot(out)).normalized()
	var length := lerpf(0.026, 0.047, on_top) * _random.randf_range(0.85, 1.2) * (1.0 + quiff * 0.15)
	var lift := lerpf(0.10, 0.34, on_top) + 0.14 * front + quiff * 0.10
	var start := root + out * 0.001
	var middle := start + out * length * lift + flow * length * lerpf(0.42, 0.34, quiff)
	var end := start + flow * length * 0.96 + out * length * lift * lerpf(0.30, 0.62, maxf(on_top * 0.4, quiff))
	var width := lerpf(0.0066, 0.0098, on_top) * _random.randf_range(0.85, 1.15)
	const STEPS := 5
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for step in STEPS + 1:
		var t := float(step) / STEPS
		var spot := start.lerp(middle, t).lerp(middle.lerp(end, t), t)
		var along := (middle - start).lerp(end - middle, t).normalized()
		var across := along.cross(out).normalized()
		var up := across.cross(along).normalized()
		var wide := width * (0.75 + 0.5 * sin(PI * minf(t * 1.3, 1.0))) * (1.0 - pow(t, 3.6)) + 0.0002
		grid.append(PackedVector3Array([spot - across * wide, spot - up * wide * 0.25, spot + across * wide, spot + up * wide * 0.52, spot - across * wide]))
		weights.append(HEAD)
	var tone := _random.randf()
	_sculptor.surface(grid, weights, func(row: int, _column: int) -> Finish:
		return Finish.new(HAIR.lerp(HAIR_LIGHT, clampf(tone * 0.55 + 0.35 * row / STEPS - 0.12, 0.0, 1.0)), 0.0, 0.55), true, true)


static func _get_out(spot: Vector3) -> Vector3:
	return ((spot - Vector3(0, 1.752, 0.012)) * Vector3(1.0, 0.95, 0.72)).normalized()


# --- Hilfen --------------------------------------------------------------------

static func _profile(value: float, stops: PackedFloat32Array, values: PackedFloat32Array) -> float:
	for index in range(1, stops.size()):
		if value <= stops[index]:
			var before := values[maxi(index - 2, 0)]
			var after := values[mini(index + 1, values.size() - 1)]
			var t := inverse_lerp(stops[index - 1], stops[index], value)
			return lerpf(lerpf(values[index - 1], values[index], t),
					cubic_interpolate(values[index - 1], values[index], before, after, t), 0.4)
	return values[-1]


static func _bump(value: float, center: float, width: float) -> float:
	var offset := (value - center) / width
	return exp(-offset * offset)

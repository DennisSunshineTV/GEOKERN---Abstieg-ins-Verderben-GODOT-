class_name TavenSculpture
extends RefCounted
## Formt Taven Rhyl nach docs/referenz/taven_rhyl.png, vom Rollkragen abwärts. Der Kopf
## entsteht in [TavenFace] und [TavenHair].
##
## Läuft nicht im Spiel, sondern einmalig über tools/bake_taven.gd. Maße in Metern,
## Blick nach -Z. Tavens linke Seite liegt auf -X.

const Finish := MeshSculptor.Finish
const Ring := MeshSculptor.Ring
const Bone := TavenRig.Bone

var suit := Finish.new(Color(0.168, 0.160, 0.157), 0.0, 0.9, 0.0, 1.0)
## Kragen: fast schwarz
var suit_dark := Finish.new(Color(0.135, 0.125, 0.120), 0.05, 0.7, 0.0, 1.0)
var suit_light := Finish.new(Color(0.232, 0.223, 0.216), 0.05, 0.85, 0.0, 1.0)
var armor := Finish.new(Color(0.455, 0.437, 0.415), 0.42, 0.4)
var armor_dark := Finish.new(Color(0.300, 0.288, 0.275), 0.4, 0.48)
var bronze := Finish.new(Color(0.72, 0.5, 0.28), 0.5, 0.4)
var leather := Finish.new(Color(0.25, 0.215, 0.19), 0.05, 0.75, 0.0, 1.0)
var coat := Finish.new(Color(0.198, 0.189, 0.184), 0.0, 0.95, 0.0, 1.0)
var teal := Finish.new(Color(0.1, 0.88, 0.84), 0.0, 0.3, 1.0)
var amber := Finish.new(Color(1.0, 0.46, 0.06), 0.0, 0.3, 1.0)

var _sculptor := MeshSculptor.new()


func sculpt() -> MeshSculptor:
	_torso()
	_collar()
	_chest_armor()
	_backpack()
	_belt()
	_coat()
	for side: float in [-1.0, 1.0]:
		_arm(side)
		_leg(side)
	_pauldron_bronze()
	_pauldron_steel()
	_helmet()
	return _sculptor


## Schutzmodule, die der Anzug mit der Tiefe erhält. [param stage] 1 bis 4 steht für die
## Kapitel II bis V, jede Stufe enthält die vorigen.
func sculpt_modules(stage: int) -> MeshSculptor:
	_module_light()
	if stage >= 2:
		_module_heat()
	if stage >= 3:
		_module_pressure()
	if stage >= 4:
		_module_core()
	return _sculptor


## Kapitel II: Schulterlampe, Atemflaschen und Knieplatten.
func _module_light() -> void:
	var chest := {Bone.CHEST: 1.0}
	_sculptor.plate(Vector3(0.128, 1.545, -0.012), Vector3(0.05, 0.04, 0.085), armor_dark, chest, Vector3(0.05, 0, -0.2))
	_sculptor.ellipsoid(Vector3(0.128, 1.546, -0.058), Vector3(0.018, 0.016, 0.01), amber, chest)
	for side: float in [-1.0, 1.0]:
		_sculptor.loft([
			Ring.new(Vector3(side * 0.06, 1.17, 0.19), Vector2(0.012, 0.012), chest),
			Ring.new(Vector3(side * 0.06, 1.185, 0.19), Vector2(0.03, 0.03), chest),
			Ring.new(Vector3(side * 0.06, 1.255, 0.196), Vector2(0.03, 0.03), chest),
		], bronze, 12)
		var shin := Bone.SHIN_L if side < 0.0 else Bone.SHIN_R
		_sculptor.plate(Vector3(side * 0.1, 0.5, -0.083), Vector3(0.1, 0.12, 0.03), armor, {shin: 1.0}, Vector3(-0.12, 0, 0), Vector2(0.8, 0.8), 0.01)
		_sculptor.plate(Vector3(side * 0.1, 0.505, -0.101), Vector3(0.05, 0.014, 0.01), teal, {shin: 1.0})


## Kapitel III: Hitzeschild am Kragen und Kühlrippen an den Unterarmen.
func _module_heat() -> void:
	var chest := {Bone.CHEST: 1.0}
	for index in 5:
		var angle := lerpf(1.35, TAU - 1.35, index / 4.0)
		var direction := Vector3(sin(angle), 0, -cos(angle))
		_sculptor.plate(Vector3(0, 1.575, 0.02) + direction * 0.142, Vector3(0.115, 0.115, 0.016), bronze,
				chest, Vector3(0.28, PI - angle, 0), Vector2(1.1, 1.0), 0.006)
	for side: float in [-1.0, 1.0]:
		var forearm := Bone.FOREARM_L if side < 0.0 else Bone.FOREARM_R
		for rib in 4:
			_sculptor.plate(Vector3(side * 0.292, 1.12 - rib * 0.035, 0.012), Vector3(0.026, 0.016, 0.085), armor,
					{forearm: 1.0}, Vector3(0, 0, side * 0.12), Vector2(1, 0.9), 0.004)
		_sculptor.plate(Vector3(side * 0.288, 1.067, 0.012), Vector3(0.014, 0.14, 0.022), teal, {forearm: 1.0}, Vector3.ZERO, Vector2.ONE, 0.004)
		var thigh := Bone.THIGH_L if side < 0.0 else Bone.THIGH_R
		_sculptor.plate(Vector3(side * 0.105, 0.77, -0.098), Vector3(0.11, 0.17, 0.028), armor_dark, {thigh: 1.0}, Vector3(0.04, -side * 0.15, 0), Vector2(1.12, 1), 0.01)


## Kapitel IV: Druckklammern an Rücken und Schienbeinen.
func _module_pressure() -> void:
	for k in 5:
		var y := 1.03 + k * 0.045
		_sculptor.plate(Vector3(0, y, 0.135), Vector3(0.085 - k * 0.006, 0.034, 0.045), bronze if k % 2 == 0 else armor,
				_torso_weights(y), Vector3(-0.05, 0, 0), Vector2(0.9, 0.8), 0.008)
	for side: float in [-1.0, 1.0]:
		var chest := {Bone.CHEST: 1.0}
		_sculptor.plate(Vector3(side * 0.172, 1.42, 0.125), Vector3(0.05, 0.17, 0.06), armor, chest, Vector3(-0.1, side * 0.4, side * 0.12), Vector2(0.8, 0.8), 0.012)
		_sculptor.plate(Vector3(side * 0.18, 1.42, 0.158), Vector3(0.016, 0.1, 0.012), teal, chest, Vector3(-0.1, side * 0.4, side * 0.12), Vector2.ONE, 0.003)
		var shin := Bone.SHIN_L if side < 0.0 else Bone.SHIN_R
		for band in 2:
			_sculptor.loft([
				Ring.new(Vector3(side * 0.1, 0.24 + band * 0.12, 0.005), Vector2(0.072, 0.078), {shin: 1.0}),
				Ring.new(Vector3(side * 0.1, 0.25 + band * 0.12, 0.005), Vector2(0.08, 0.086), {shin: 1.0}),
				Ring.new(Vector3(side * 0.1, 0.272 + band * 0.12, 0.005), Vector2(0.08, 0.086), {shin: 1.0}),
				Ring.new(Vector3(side * 0.1, 0.282 + band * 0.12, 0.005), Vector2(0.072, 0.078), {shin: 1.0}),
			], bronze, 12, 2.6)


## Kapitel V: Reaktorflossen am Rücken und offener Energiekern auf der Brust.
func _module_core() -> void:
	var chest := {Bone.CHEST: 1.0}
	for side: float in [-1.0, 1.0]:
		_sculptor.plate(Vector3(side * 0.085, 1.56, 0.22), Vector3(0.022, 0.21, 0.075), armor, chest, Vector3(0.32, 0, -side * 0.24), Vector2(0.7, 0.45), 0.007)
		_sculptor.plate(Vector3(side * 0.099, 1.565, 0.222), Vector3(0.008, 0.16, 0.036), teal, chest, Vector3(0.32, 0, -side * 0.24), Vector2(0.8, 0.5), 0.002)
		var upper := Bone.UPPER_ARM_L if side < 0.0 else Bone.UPPER_ARM_R
		_sculptor.plate(Vector3(side * 0.297, 1.3, 0.01), Vector3(0.022, 0.1, 0.08), bronze, {upper: 1.0}, Vector3(0, 0, side * 0.06), Vector2(0.9, 0.8), 0.008)
	_sculptor.ellipsoid(Vector3(0, 1.385, -0.142), Vector3(0.04, 0.04, 0.02), bronze, chest)
	_sculptor.ellipsoid(Vector3(0, 1.385, -0.155), Vector3(0.026, 0.026, 0.014), teal, chest)


## Gewichte des Oberkörpers: weiche Übergänge zwischen Becken, Wirbelsäule und Brust.
func _torso_weights(y: float) -> Dictionary:
	if y <= 1.02:
		return {Bone.HIPS: 1.0}
	if y < 1.16:
		var t := snappedf(smoothstep(1.02, 1.16, y), 0.05)
		return {Bone.HIPS: 1.0 - t, Bone.SPINE: t}
	if y < 1.32:
		var t := snappedf(smoothstep(1.18, 1.32, y), 0.05)
		return {Bone.SPINE: 1.0 - t, Bone.CHEST: t}
	return {Bone.CHEST: 1.0}


func _torso() -> void:
	var rings: Array[Ring] = []
	for row: Array in [
		[0.86, 0.1, 0.09], [0.92, 0.158, 0.115], [1.0, 0.162, 0.115], [1.08, 0.146, 0.103],
		[1.15, 0.142, 0.1], [1.22, 0.156, 0.108], [1.3, 0.176, 0.12], [1.38, 0.19, 0.125],
		[1.45, 0.185, 0.115], [1.5, 0.15, 0.098], [1.54, 0.085, 0.08],
	]:
		rings.append(Ring.new(Vector3(0, row[0], 0.012), Vector2(row[1], row[2]),
				_torso_weights(row[0])))
	_sculptor.loft(rings, suit, 20, 2.3)

	# Rollkragen in Falten
	var folds: Array[Ring] = []
	for row: Array in [[1.500, 0.088], [1.532, 0.083], [1.548, 0.078], [1.562, 0.081], [1.575, 0.074], [1.589, 0.077], [1.602, 0.071], [1.611, 0.064]]:
		folds.append(Ring.new(Vector3(0, row[0], 0.008), Vector2(row[1], row[1] + 0.002),
				{Bone.CHEST: 1.0} if row[0] < 1.54 else {Bone.CHEST: 0.5, Bone.NECK: 0.5}))
	_sculptor.loft(folds, suit_dark, 20)


## Hoher Mantelkragen, vorn als V geöffnet, mit Metallkante und Schnalle.
func _collar() -> void:
	var chest := {Bone.CHEST: 1.0}
	const COLUMNS := 22
	const ROWS := 5
	var layers: Array[Array] = []
	for thickness: float in [0.0, 0.010]:
		var grid: Array[PackedVector3Array] = []
		for row in ROWS + 1:
			var line := PackedVector3Array()
			for column in COLUMNS + 1:
				line.append(_get_collar_point(float(row) / ROWS, float(column) / COLUMNS, thickness))
			grid.append(line)
		layers.append(grid)
	var weights := []
	weights.resize(ROWS + 1)
	weights.fill(chest)
	_sculptor.surface(layers[0], weights, func(_row: int, _column: int) -> Finish: return suit)
	_sculptor.surface(layers[1], weights, func(_row: int, _column: int) -> Finish: return suit_dark)
	# Die Kante läuft vorn hoch, um den Nacken und wieder hinab.
	var edge := PackedVector3Array()
	for row in ROWS:
		edge.append(_get_collar_point(float(row) / ROWS, 0.0, 0.005))
	for column in range(0, COLUMNS + 1, 2):
		edge.append(_get_collar_point(1.0, float(column) / COLUMNS, 0.005))
	for row in range(ROWS - 1, -1, -1):
		edge.append(_get_collar_point(float(row) / ROWS, 1.0, 0.005))
	_sculptor.hose(edge, 0.0065, func(_point: Vector3) -> Dictionary: return chest,
			func(_row: int) -> Finish: return armor_dark, 64, 6)
	for side: float in [-1.0, 1.0]:
		var spot := _get_collar_point(0.62, 0.075 if side > 0.0 else 0.925, 0.015)
		var turn := atan2(spot.x, -spot.z)
		_sculptor.plate(spot, Vector3(0.018, 0.040, 0.010), armor, chest, Vector3(0.1, PI - turn, side * 0.35),
				Vector2(0.9, 0.9), 0.003)


## [param up] von 0 (Brust) bis 1 (Oberkante), [param around] von 0 bis 1 einmal um den Hals.
func _get_collar_point(up: float, around: float, thickness: float) -> Vector3:
	var gap := lerpf(0.16, 0.80, pow(up, 0.8))
	var angle := lerpf(gap, TAU - gap, around)
	var back := 0.5 - 0.5 * cos(angle)
	var top := lerpf(1.560, 1.638, smoothstep(0.08, 0.60, back))
	var wide := lerpf(0.100, 0.126, smoothstep(0.0, 1.0, up)) + thickness
	var deep := lerpf(0.098, 0.116, smoothstep(0.0, 1.0, up)) + thickness
	return Vector3(sin(angle) * wide, lerpf(1.492, top, up), 0.012 - cos(angle) * deep)


func _chest_armor() -> void:
	var chest := {Bone.CHEST: 1.0}
	var middle := {Bone.SPINE: 0.6, Bone.CHEST: 0.4}
	for side: float in [-1.0, 1.0]:
		_sculptor.plate(Vector3(side * 0.083, 1.392, -0.122), Vector3(0.158, 0.125, 0.045), armor,
				chest, Vector3(0.1, -side * 0.3, side * 0.06), Vector2(0.86, 0.75), 0.012)
		_sculptor.plate(Vector3(side * 0.07, 1.472, -0.1), Vector3(0.12, 0.035, 0.035), armor_dark,
				chest, Vector3(0.35, -side * 0.28, side * 0.1), Vector2(0.9, 0.8))
		# Leuchtende Lüftungsgitter unter den Brustplatten
		_sculptor.plate(Vector3(side * 0.125, 1.292, -0.098), Vector3(0.062, 0.058, 0.02), armor_dark,
				middle, Vector3(0, -side * 0.75, side * 0.25))
		for slot in 3:
			_sculptor.plate(Vector3(side * 0.129, 1.276 + slot * 0.016, -0.108),
					Vector3(0.044, 0.007, 0.012), amber, middle, Vector3(0, -side * 0.75, side * 0.25),
					Vector2.ONE, 0.002)
		_sculptor.plate(Vector3(side * 0.158, 1.21, -0.03), Vector3(0.02, 0.1, 0.12), armor_dark,
				{Bone.SPINE: 1.0}, Vector3(0, 0, side * 0.1), Vector2(1, 0.85))
	_sculptor.plate(Vector3(0, 1.305, -0.122), Vector3(0.15, 0.062, 0.036), armor, middle,
			Vector3(-0.05, 0, 0), Vector2(1.18, 1), 0.009)
	_sculptor.plate(Vector3(0, 1.232, -0.112), Vector3(0.125, 0.062, 0.034), armor,
			{Bone.SPINE: 1.0}, Vector3(-0.06, 0, 0), Vector2(1.16, 1), 0.009)
	_sculptor.plate(Vector3(0, 1.158, -0.106), Vector3(0.102, 0.066, 0.032), armor,
			{Bone.SPINE: 0.7, Bone.HIPS: 0.3}, Vector3(0.02, 0, 0), Vector2(1.18, 1), 0.009)

	# Kühlschläuche von der Schulter zum Gürtel
	for side: float in [-1.0, 1.0]:
		for lane in 2 if side < 0.0 else 1:
			var shift := lane * 0.024
			_sculptor.hose(PackedVector3Array([
				Vector3(side * (0.105 + shift), 1.5, -0.075), Vector3(side * (0.115 + shift), 1.42, -0.15),
				Vector3(side * (0.15 + shift), 1.34, -0.135), Vector3(side * (0.158 + shift * 0.6), 1.25, -0.1),
				Vector3(side * (0.112 + shift), 1.16, -0.115), Vector3(side * (0.108 + shift), 1.05, -0.125),
			]), 0.0095, func(point: Vector3) -> Dictionary: return _torso_weights(point.y),
					func(row: int) -> Finish:
						if row in [4, 11, 15]:
							return bronze
						return teal if row in [12, 13] and lane == 0 else armor)
	_sculptor.plate(Vector3(-0.118, 1.45, -0.145), Vector3(0.062, 0.05, 0.022), bronze, chest,
			Vector3(0.2, 0.25, 0))


## Rückenansicht, im Spiel fast immer sichtbar: Energie- und Kühlmodul.
func _backpack() -> void:
	var chest := {Bone.CHEST: 1.0}
	_sculptor.plate(Vector3(0, 1.36, 0.165), Vector3(0.23, 0.25, 0.085), armor_dark, chest,
			Vector3(-0.04, 0, 0), Vector2(1.12, 0.85), 0.016)
	_sculptor.plate(Vector3(0, 1.375, 0.216), Vector3(0.13, 0.19, 0.035), armor, chest,
			Vector3(-0.04, 0, 0), Vector2(1.1, 0.9), 0.01)
	_sculptor.ellipsoid(Vector3(0, 1.4, 0.23), Vector3(0.04, 0.04, 0.016), bronze, chest)
	_sculptor.ellipsoid(Vector3(0, 1.4, 0.238), Vector3(0.027, 0.027, 0.014), teal, chest)
	for side: float in [-1.0, 1.0]:
		_sculptor.loft([
			Ring.new(Vector3(side * 0.125, 1.25, 0.175), Vector2(0.026, 0.026), chest),
			Ring.new(Vector3(side * 0.125, 1.265, 0.175), Vector2(0.034, 0.034), chest),
			Ring.new(Vector3(side * 0.13, 1.45, 0.17), Vector2(0.034, 0.034), chest),
			Ring.new(Vector3(side * 0.13, 1.475, 0.17), Vector2(0.02, 0.02), chest),
			Ring.new(Vector3(side * 0.13, 1.476, 0.17), Vector2(0.001, 0.001), chest),
		], armor, 10)
		_sculptor.loft([
			Ring.new(Vector3(side * 0.128, 1.33, 0.175), Vector2(0.036, 0.036), chest),
			Ring.new(Vector3(side * 0.128, 1.37, 0.175), Vector2(0.036, 0.036), chest),
		], teal, 10)
		for slot in 3:
			_sculptor.plate(Vector3(side * 0.04, 1.302 + slot * 0.018, 0.233),
					Vector3(0.042, 0.008, 0.012), amber, chest, Vector3(-0.04, 0, 0), Vector2.ONE, 0.002)
	for index in 3:
		var y := 1.2 - index * 0.055
		_sculptor.plate(Vector3(0, y, 0.12), Vector3(0.085 - index * 0.008, 0.046, 0.034), armor,
				_torso_weights(y), Vector3(0.06, 0, 0), Vector2(1.12, 0.9))


func _belt() -> void:
	var hips := {Bone.HIPS: 1.0}
	_sculptor.loft([
		Ring.new(Vector3(0, 0.992, 0.01), Vector2(0.166, 0.122), hips),
		Ring.new(Vector3(0, 0.994, 0.01), Vector2(0.176, 0.132), hips),
		Ring.new(Vector3(0, 1.046, 0.01), Vector2(0.172, 0.128), hips),
		Ring.new(Vector3(0, 1.048, 0.01), Vector2(0.15, 0.108), hips),
	], leather, 22, 2.3)
	_sculptor.plate(Vector3(0, 1.02, -0.13), Vector3(0.088, 0.062, 0.026), armor, hips)
	_sculptor.plate(Vector3(0, 1.02, -0.144), Vector3(0.046, 0.034, 0.014), bronze, hips)
	for angle: float in [-2.6, -2.05, 1.0, 1.55, 2.1, 2.65]:
		var direction := Vector3(sin(angle), 0, -cos(angle))
		_sculptor.plate(Vector3(0, 1.012, 0.01) + direction * Vector3(0.192, 0, 0.152),
				Vector3(0.07, 0.092, 0.042), leather, hips, Vector3(0, PI - angle, 0),
				Vector2(1.0, 0.85))
	# Steuermodul mit türkiser Anzeige an der linken Hüfte
	_sculptor.plate(Vector3(-0.118, 1.018, -0.116), Vector3(0.064, 0.1, 0.034), armor_dark, hips,
			Vector3(0, 0.65, 0))
	for slot in 4:
		_sculptor.plate(Vector3(-0.129, 0.992 + slot * 0.017, -0.13), Vector3(0.034, 0.008, 0.01), teal,
				hips, Vector3(0, 0.65, 0), Vector2.ONE, 0.002)


## Drei Mantelbahnen, vorn offen. Je zwei Knochen lassen sie schwingen.
func _coat() -> void:
	_coat_panel(deg_to_rad(-128.0), deg_to_rad(-34.0), Bone.COAT_L, Bone.COAT_L_END)
	_coat_panel(deg_to_rad(34.0), deg_to_rad(128.0), Bone.COAT_R, Bone.COAT_R_END)
	_coat_panel(deg_to_rad(122.0), deg_to_rad(238.0), Bone.COAT_BACK, Bone.COAT_BACK_END)


func _coat_panel(from: float, to: float, upper: Bone, lower: Bone) -> void:
	var stops: PackedFloat32Array = [0.0, 0.05, 0.16, 0.28, 0.4, 0.52, 0.64, 0.76, 0.87, 0.95, 1.0]
	var is_back := upper == Bone.COAT_BACK
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for row in 10:
		# Zeile 0 ist der Saum, damit die Reihen von unten nach oben laufen.
		var drop: float = [1.0, 0.95, 0.85, 0.72, 0.6, 0.48, 0.36, 0.24, 0.12, 0.0][row]
		var line := PackedVector3Array()
		for stop in stops:
			var angle := lerpf(from, to, stop)
			# Vorn kürzer als hinten, dadurch läuft der Saum schräg wie in der Vorlage.
			var length := lerpf(0.42, 0.54, clampf(absf(wrapf(angle, -PI, PI)) / PI * 1.5, 0.0, 1.0))
			var folds := sin(angle * 9.0) * 0.007 * drop
			var spread := 0.03 * drop + folds + (0.006 if is_back else 0.0)
			line.append(Vector3(sin(angle) * (0.18 + spread * 1.6),
					1.0 - drop * length, 0.012 - cos(angle) * (0.138 + spread * 1.9)))
		grid.append(line)
		var t := snappedf(smoothstep(0.3, 0.62, drop), 0.05)
		weights.append({upper: 1.0 - t, lower: t} if t > 0.0 and t < 1.0
				else ({lower: 1.0} if t >= 1.0 else {upper: 1.0}))
	_sculptor.surface(grid, weights, func(row: int, column: int) -> Finish:
		return bronze if row == 0 or column == 0 or column == stops.size() - 2 else coat)


func _arm(side: float) -> void:
	var is_left := side < 0.0
	var upper: Bone = Bone.UPPER_ARM_L if is_left else Bone.UPPER_ARM_R
	var fore: Bone = Bone.FOREARM_L if is_left else Bone.FOREARM_R
	var hand: Bone = Bone.HAND_L if is_left else Bone.HAND_R
	var x := side * 0.235
	_sculptor.ellipsoid(Vector3(side * 0.212, 1.462, 0.01), Vector3(0.07, 0.074, 0.074), suit,
			{Bone.CHEST: 0.45, upper: 0.55})
	_sculptor.loft([
		Ring.new(Vector3(x, 0.94, 0.01), Vector2(0.032, 0.034), {fore: 1.0}),
		Ring.new(Vector3(x, 1.0, 0.01), Vector2(0.038, 0.04), {fore: 1.0}),
		Ring.new(Vector3(x, 1.09, 0.012), Vector2(0.049, 0.05), {fore: 1.0}),
		Ring.new(Vector3(x, 1.145, 0.012), Vector2(0.048, 0.05), {fore: 0.85, upper: 0.15}),
		Ring.new(Vector3(x, 1.175, 0.011), Vector2(0.045, 0.047), {fore: 0.65, upper: 0.35}),
		Ring.new(Vector3(x, 1.205, 0.01), Vector2(0.046, 0.048), {fore: 0.35, upper: 0.65}),
		Ring.new(Vector3(x, 1.235, 0.01), Vector2(0.049, 0.05), {fore: 0.15, upper: 0.85}),
		Ring.new(Vector3(x, 1.32, 0.01), Vector2(0.056, 0.058), {upper: 1.0}),
		Ring.new(Vector3(side * 0.228, 1.41, 0.01), Vector2(0.06, 0.063), {upper: 1.0}),
		Ring.new(Vector3(side * 0.222, 1.47, 0.01), Vector2(0.056, 0.06), {upper: 0.8, Bone.CHEST: 0.2}),
	], suit, 12)
	for y: float in [1.245, 1.262]:
		_sculptor.loft([
			Ring.new(Vector3(x, y - 0.007, 0.01), Vector2(0.05, 0.051), {upper: 1.0}),
			Ring.new(Vector3(x, y, 0.01), Vector2(0.055, 0.056), {upper: 1.0}),
			Ring.new(Vector3(x, y + 0.007, 0.01), Vector2(0.051, 0.052), {upper: 1.0}),
		], suit_light, 12)
	_sculptor.plate(Vector3(side * 0.292, 1.32, 0.01), Vector3(0.022, 0.09, 0.08), armor_dark,
			{upper: 1.0}, Vector3(0, 0, side * 0.04), Vector2(1, 1.1))

	# Unterarmschiene: außen Panzerung, links mit Computer
	var forearm := {fore: 1.0}
	_sculptor.plate(Vector3(side * 0.285, 1.05, 0.01), Vector3(0.026, 0.175, 0.082), armor, forearm,
			Vector3(0, 0, -side * 0.06), Vector2(1, 1.25), 0.01)
	_sculptor.plate(Vector3(x, 1.055, -0.045), Vector3(0.07, 0.165, 0.024), armor, forearm,
			Vector3(-0.07, 0, 0), Vector2(1.22, 1), 0.009)
	_sculptor.plate(Vector3(x, 1.06, 0.062), Vector3(0.066, 0.14, 0.02), armor_dark, forearm,
			Vector3(0.07, 0, 0), Vector2(1.2, 1))
	_sculptor.plate(Vector3(side * 0.28, 1.155, 0.01), Vector3(0.03, 0.05, 0.07), armor_dark, forearm,
			Vector3(0, 0, -side * 0.25), Vector2(1, 0.7))
	if is_left:
		_sculptor.plate(Vector3(x, 1.07, -0.061), Vector3(0.056, 0.085, 0.014), armor_dark, forearm,
				Vector3(-0.07, 0, 0))
		_sculptor.plate(Vector3(x, 1.072, -0.068), Vector3(0.042, 0.066, 0.008), teal, forearm,
				Vector3(-0.07, 0, 0), Vector2.ONE, 0.002)
	else:
		for slot in 4:
			_sculptor.plate(Vector3(side * 0.299, 1.02 + slot * 0.018, 0.01),
					Vector3(0.008, 0.008, 0.04), amber, forearm, Vector3(0, 0, -side * 0.06),
					Vector2.ONE, 0.002)
	_sculptor.loft([
		Ring.new(Vector3(x, 0.945, 0.01), Vector2(0.036, 0.038), forearm),
		Ring.new(Vector3(x, 0.947, 0.01), Vector2(0.043, 0.045), forearm),
		Ring.new(Vector3(x, 0.968, 0.01), Vector2(0.043, 0.045), forearm),
		Ring.new(Vector3(x, 0.97, 0.01), Vector2(0.036, 0.038), forearm),
	], leather, 12)

	# Handschuh: Finger leicht gekrümmt, Daumen nach vorn
	var palm := {hand: 1.0}
	_sculptor.plate(Vector3(x, 0.892, 0.006), Vector3(0.036, 0.085, 0.08), leather, palm,
			Vector3.ZERO, Vector2(1, 0.85), 0.012)
	_sculptor.plate(Vector3(side * 0.257, 0.898, 0.006), Vector3(0.014, 0.05, 0.066), armor, palm,
			Vector3(0, 0, side * 0.08))
	for finger in 4:
		var z := -0.024 + finger * 0.021
		var short := 0.005 if finger == 3 else 0.0
		_sculptor.plate(Vector3(x - side * 0.002, 0.832 + short, z), Vector3(0.022, 0.046, 0.019),
				leather, palm, Vector3(0, 0, -side * 0.18), Vector2.ONE, 0.006)
		_sculptor.plate(Vector3(x - side * 0.014, 0.797 + short, z), Vector3(0.02, 0.042, 0.018),
				leather, palm, Vector3(0, 0, -side * 0.6), Vector2.ONE, 0.006)
	_sculptor.plate(Vector3(x - side * 0.012, 0.878, -0.046), Vector3(0.024, 0.062, 0.024), leather,
			palm, Vector3(-0.45, 0, -side * 0.2), Vector2.ONE, 0.007)


func _leg(side: float) -> void:
	var is_left := side < 0.0
	var thigh: Bone = Bone.THIGH_L if is_left else Bone.THIGH_R
	var shin: Bone = Bone.SHIN_L if is_left else Bone.SHIN_R
	var foot: Bone = Bone.FOOT_L if is_left else Bone.FOOT_R
	var x := side * 0.1
	_sculptor.loft([
		Ring.new(Vector3(x, 0.1, 0.005), Vector2(0.047, 0.052), {foot: 0.5, shin: 0.5}),
		Ring.new(Vector3(x, 0.17, 0.006), Vector2(0.05, 0.054), {shin: 1.0}),
		Ring.new(Vector3(x, 0.26, 0.012), Vector2(0.056, 0.062), {shin: 1.0}),
		Ring.new(Vector3(x, 0.37, 0.018), Vector2(0.065, 0.072), {shin: 1.0}),
		Ring.new(Vector3(x, 0.45, 0.012), Vector2(0.063, 0.068), {shin: 0.9, thigh: 0.1}),
		Ring.new(Vector3(x, 0.5, 0.004), Vector2(0.063, 0.065), {shin: 0.68, thigh: 0.32}),
		Ring.new(Vector3(x, 0.545, 0.0), Vector2(0.065, 0.067), {shin: 0.36, thigh: 0.64}),
		Ring.new(Vector3(x, 0.6, 0.0), Vector2(0.069, 0.073), {shin: 0.1, thigh: 0.9}),
		Ring.new(Vector3(x, 0.72, 0.002), Vector2(0.079, 0.086), {thigh: 1.0}),
		Ring.new(Vector3(side * 0.097, 0.84, 0.006), Vector2(0.086, 0.096), {thigh: 1.0}),
		Ring.new(Vector3(side * 0.09, 0.93, 0.01), Vector2(0.084, 0.098), {thigh: 0.6, Bone.HIPS: 0.4}),
		Ring.new(Vector3(side * 0.085, 0.98, 0.012), Vector2(0.072, 0.09), {Bone.HIPS: 1.0}),
	], suit, 14)

	# Knie, Schienbein und Waden
	var knee := {shin: 0.55, thigh: 0.45}
	_sculptor.plate(Vector3(x, 0.545, -0.074), Vector3(0.098, 0.112, 0.042), armor, knee,
			Vector3(0.05, 0, 0), Vector2(0.76, 0.7), 0.016)
	_sculptor.plate(Vector3(x, 0.47, -0.07), Vector3(0.066, 0.05, 0.03), armor_dark, {shin: 1.0},
			Vector3(-0.1, 0, 0), Vector2(1.4, 1))
	_sculptor.plate(Vector3(x, 0.345, -0.066), Vector3(0.07, 0.2, 0.034), armor, {shin: 1.0},
			Vector3(-0.05, 0, 0), Vector2(1.38, 1), 0.012)
	for lateral: float in [-1.0, 1.0]:
		_sculptor.plate(Vector3(x + lateral * 0.066, 0.36, -0.014), Vector3(0.02, 0.15, 0.07),
				armor_dark, {shin: 1.0}, Vector3(0, 0, -lateral * 0.06), Vector2(1, 1.2))
		for slot in 4:
			_sculptor.plate(Vector3(x + lateral * 0.056, 0.335 + slot * 0.018, -0.06),
					Vector3(0.018, 0.008, 0.012), amber, {shin: 1.0},
					Vector3(0, -lateral * 0.6, lateral * 0.3), Vector2.ONE, 0.002)
	_sculptor.plate(Vector3(x, 0.36, 0.088), Vector3(0.07, 0.13, 0.02), armor_dark, {shin: 1.0},
			Vector3(0.08, 0, 0), Vector2(1.15, 1))

	# Oberschenkelgurt, rechts mit Tasche
	_sculptor.loft([
		Ring.new(Vector3(x, 0.722, 0.002), Vector2(0.08, 0.087), {thigh: 1.0}),
		Ring.new(Vector3(x, 0.724, 0.002), Vector2(0.086, 0.093), {thigh: 1.0}),
		Ring.new(Vector3(x, 0.752, 0.003), Vector2(0.088, 0.095), {thigh: 1.0}),
		Ring.new(Vector3(x, 0.754, 0.003), Vector2(0.081, 0.089), {thigh: 1.0}),
	], leather, 14)
	_sculptor.plate(Vector3(x, 0.738, -0.094), Vector3(0.036, 0.034, 0.014), armor, {thigh: 1.0})
	if not is_left:
		_sculptor.plate(Vector3(x + 0.082, 0.7, -0.02), Vector3(0.03, 0.14, 0.08), armor_dark,
				{thigh: 1.0}, Vector3(0, 0, 0.05))
		_sculptor.plate(Vector3(x + 0.098, 0.655, -0.02), Vector3(0.008, 0.009, 0.05), amber,
				{thigh: 1.0}, Vector3(0, 0, 0.05), Vector2.ONE, 0.002)

	# Stiefel: Schaft, Riemen, Fuß, Kappe und Profilsohle
	_sculptor.loft([
		Ring.new(Vector3(x, 0.13, 0.006), Vector2(0.056, 0.062), {shin: 0.6, foot: 0.4}),
		Ring.new(Vector3(x, 0.2, 0.008), Vector2(0.061, 0.066), {shin: 1.0}),
		Ring.new(Vector3(x, 0.245, 0.01), Vector2(0.066, 0.07), {shin: 1.0}),
		Ring.new(Vector3(x, 0.25, 0.01), Vector2(0.056, 0.06), {shin: 1.0}),
	], leather, 14)
	_sculptor.plate(Vector3(x, 0.222, -0.066), Vector3(0.07, 0.026, 0.016), armor, {shin: 1.0})
	_sculptor.plate(Vector3(x + side * 0.064, 0.18, 0.0), Vector3(0.012, 0.018, 0.045), amber,
			{shin: 1.0}, Vector3.ZERO, Vector2.ONE, 0.003)
	var boot := {foot: 1.0}
	_sculptor.plate(Vector3(x, 0.088, -0.006), Vector3(0.102, 0.105, 0.17), leather, boot,
			Vector3.ZERO, Vector2(0.86, 0.72), 0.018)
	_sculptor.plate(Vector3(x, 0.066, -0.115), Vector3(0.106, 0.066, 0.12), armor_dark, boot,
			Vector3.ZERO, Vector2(0.84, 0.72), 0.02)
	_sculptor.plate(Vector3(x, 0.104, -0.068), Vector3(0.1, 0.022, 0.05), armor, boot,
			Vector3(-0.5, 0, 0))
	for block in 4:
		_sculptor.plate(Vector3(x, 0.017, 0.062 - block * 0.066), Vector3(0.112, 0.034, 0.058),
				suit_light, boot, Vector3.ZERO, Vector2.ONE, 0.007)


## Große Bronzeschulter links mit türkisem Schlitz und Sensorkamera.
func _pauldron_bronze() -> void:
	var weights := {Bone.CHEST: 0.5, Bone.UPPER_ARM_L: 0.5}
	_sculptor.ellipsoid(Vector3(-0.236, 1.452, 0.01), Vector3(0.112, 0.112, 0.116), bronze, weights,
			Vector3(0, 0, 0.42), -0.1, 1.0, 18, 7)
	_sculptor.ellipsoid(Vector3(-0.246, 1.405, 0.01), Vector3(0.108, 0.1, 0.112), armor_dark, weights,
			Vector3(0, 0, 0.32), -0.3, 0.55, 18, 4)
	_sculptor.ellipsoid(Vector3(-0.236, 1.452, 0.01), Vector3(0.1165, 0.1165, 0.1205), bronze, weights,
			Vector3(0, 0, 0.42), -0.12, 0.04, 18, 2)
	for index in 5:
		var angle := -0.95 + index * 0.3
		var direction := Vector3(-cos(angle), 0.18, sin(angle))
		_sculptor.plate(Vector3(-0.236, 1.45, 0.01) + direction * 0.112, Vector3(0.012, 0.012, 0.036),
				teal, weights, Vector3(0, angle, 0.2), Vector2.ONE, 0.003)
	_sculptor.plate(Vector3(-0.205, 1.578, 0.012), Vector3(0.022, 0.06, 0.022), armor_dark, weights)
	_sculptor.plate(Vector3(-0.205, 1.617, 0.002), Vector3(0.042, 0.04, 0.084), armor, weights)
	_sculptor.ellipsoid(Vector3(-0.205, 1.617, -0.042), Vector3(0.014, 0.014, 0.01), teal, weights)


func _pauldron_steel() -> void:
	for layer in 3:
		var share := 0.4 + layer * 0.2
		_sculptor.plate(Vector3(0.252 + layer * 0.018, 1.515 - layer * 0.052, 0.01),
				Vector3(0.118 - layer * 0.028, 0.03, 0.15 - layer * 0.012), armor if layer != 1 else armor_dark,
				{Bone.CHEST: 1.0 - share, Bone.UPPER_ARM_R: share},
				Vector3(0, 0, -0.42 - layer * 0.38), Vector2(0.86, 0.86), 0.01)


## Der Einsatzhelm hängt links am Gürtel.
func _helmet() -> void:
	var helmet := {Bone.HELMET: 1.0}
	var center := Vector3(-0.268, 0.835, -0.07)
	var turn := Vector3(0, 0.55, 0.08)
	_sculptor.hose(PackedVector3Array([Vector3(-0.215, 0.975, -0.05), Vector3(-0.25, 0.965, -0.058),
			Vector3(-0.258, 0.93, -0.064)]), 0.006, func(_point: Vector3) -> Dictionary: return helmet,
			func(_row: int) -> Finish: return armor, 6, 6)
	_sculptor.ellipsoid(center, Vector3(0.078, 0.092, 0.086), armor_dark, helmet, turn)
	_sculptor.ellipsoid(center + Vector3(-0.018, 0.004, -0.03), Vector3(0.066, 0.06, 0.068),
			Finish.new(Color(0.5, 0.27, 0.08), 0.8, 0.12, 0.25), helmet, turn)
	_sculptor.plate(center + Vector3(-0.004, 0.072, -0.006), Vector3(0.036, 0.03, 0.12), armor, helmet, turn)
	_sculptor.plate(center + Vector3(-0.028, -0.068, -0.048), Vector3(0.062, 0.032, 0.036), armor,
			helmet, turn)


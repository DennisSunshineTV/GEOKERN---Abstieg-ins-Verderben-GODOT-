class_name MeshSculptor
extends RefCounted
## Baut ein geskinntes Mesh aus Lofts, abgeschrägten Platten, Ellipsoiden und Schläuchen.
##
## Alles landet in einer Oberfläche mit einem Material, also in einem Draw Call.
## Farbe steckt in COLOR, Metall und Rauheit in UV, Leuchtkraft in UV2.x, Gewebe in UV2.y.
## Geskinnte Meshes tragen in CUSTOM0 die Lage in der Ruhehaltung.

## Oberflächeneigenschaften eines Bauteils.
class Finish:
	var color: Color
	var metallic: float
	var roughness: float
	var emission: float
	## 1 = gewebter Stoff oder Leder mit sichtbarer Struktur.
	var fabric: float

	func _init(p_color: Color, p_metallic := 0.0, p_roughness := 0.9, p_emission := 0.0,
			p_fabric := 0.0) -> void:
		color = p_color
		metallic = p_metallic
		roughness = p_roughness
		emission = p_emission
		fabric = p_fabric


## Querschnitt eines Lofts. [member weights] ordnet Knochen Gewichte zu.
class Ring:
	var center: Vector3
	var radius: Vector2
	var weights: Dictionary

	func _init(p_center: Vector3, p_radius: Vector2, p_weights: Dictionary) -> void:
		center = p_center
		radius = p_radius
		weights = p_weights


var _positions: PackedVector3Array = []
var _normals: PackedVector3Array = []
var _colors: PackedColorArray = []
var _uvs: PackedVector2Array = []
var _uv2s: PackedVector2Array = []
var _bones: PackedInt32Array = []
var _bone_weights: PackedFloat32Array = []
var _indices: PackedInt32Array = []
var _lookup: Dictionary[String, int] = {}


## [param skinned] = false lässt die Knochen weg, für starre Teile.
func build(skinned := true) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _positions
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_TEX_UV2] = _uv2s
	var format := 0
	if skinned:
		arrays[Mesh.ARRAY_CUSTOM0] = _rest_positions()
		format = Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		arrays[Mesh.ARRAY_BONES] = _bones
		arrays[Mesh.ARRAY_WEIGHTS] = _bone_weights
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
	return mesh


func _rest_positions() -> PackedFloat32Array:
	var values := PackedFloat32Array()
	values.resize(_positions.size() * 3)
	for k in _positions.size():
		values[k * 3] = _positions[k].x
		values[k * 3 + 1] = _positions[k].y
		values[k * 3 + 2] = _positions[k].z
	return values


func get_triangle_count() -> int:
	return _indices.size() / 3


## Geschlossener Schlauch durch waagerechte Ringe von unten nach oben.
## [param squareness] > 2 macht den Querschnitt kantiger.
func loft(rings: Array[Ring], finish: Finish, segments := 14, squareness := 2.0) -> void:
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for ring in rings:
		var row := PackedVector3Array()
		for segment in segments + 1:
			var angle := TAU * segment / segments
			row.append(ring.center + Vector3(
					_super(sin(angle), squareness) * ring.radius.x, 0.0,
					-_super(cos(angle), squareness) * ring.radius.y))
		grid.append(row)
		weights.append(ring.weights)
	surface(grid, weights, func(_row: int, _column: int) -> Finish: return finish, true)


## Gitterfläche mit weichen Normalen. [param paint] liefert je Feld das [Finish],
## mit [param blend_colors] je Eckpunkt, sodass Farben weich ineinander übergehen.
func surface(grid: Array[PackedVector3Array], row_weights: Array, paint: Callable,
		is_closed := false, blend_colors := false) -> void:
	var rows := grid.size()
	var columns := grid[0].size()
	var normals: Array[PackedVector3Array] = []
	for row in rows:
		var line := PackedVector3Array()
		for column in columns:
			var left := column - 1
			var right := column + 1
			if is_closed:
				left = columns - 2 if left < 0 else left
				right = 1 if right >= columns else right
			else:
				left = maxi(left, 0)
				right = mini(right, columns - 1)
			var across := grid[row][right] - grid[row][left]
			var up := grid[mini(row + 1, rows - 1)][column] - grid[maxi(row - 1, 0)][column]
			line.append(up.cross(across).normalized())
		normals.append(line)
	for row in rows - 1:
		for column in columns - 1:
			var finish: Finish = null if blend_colors else paint.call(row, column)
			var corners := [[row, column], [row + 1, column], [row + 1, column + 1], [row, column + 1]]
			var ids: PackedInt32Array = []
			for corner: Array in corners:
				ids.append(_vertex(grid[corner[0]][corner[1]], normals[corner[0]][corner[1]],
						paint.call(corner[0], corner[1]) if blend_colors else finish,
						row_weights[corner[0]]))
			_indices.append_array([ids[0], ids[2], ids[1], ids[0], ids[3], ids[2]])


## Panzerplatte mit gefasten Kanten. [param taper] skaliert die Oberseite (x, z).
## Die Fasen sind heller und blanker, wie abgeriebene Kanten.
func plate(center: Vector3, size: Vector3, finish: Finish, weights: Dictionary,
		rotation := Vector3.ZERO, taper := Vector2.ONE, bevel := 0.008) -> void:
	var worn := Finish.new(finish.color.lerp(Color(0.62, 0.6, 0.57), 0.32 if finish.metallic > 0.3 else 0.08),
			minf(finish.metallic + 0.1, 1.0), finish.roughness * 0.8, finish.emission, finish.fabric)
	var frame := Transform3D(Basis.from_euler(rotation), center)
	var half := size * 0.5
	var cut := minf(bevel, minf(half.x, minf(half.y, half.z)) * 0.7)
	# Jede Ecke hat drei Punkte, einen je angrenzender Fläche.
	var point := func(corner: Vector3, axis: int) -> Vector3:
		var inset := Vector3.ONE * cut
		inset[axis] = 0.0
		var local := corner * (half - inset)
		var t := local.y / size.y + 0.5
		local.x *= lerpf(1.0, taper.x, t)
		local.z *= lerpf(1.0, taper.y, t)
		return frame * local
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for side: float in [-1.0, 1.0]:
			var face: Array[Vector3] = []
			for uv: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var corner := Vector3.ZERO
				corner[axis] = side
				corner[u] = uv.x
				corner[v] = uv.y
				face.append(point.call(corner, axis))
			_flat(face, finish, weights, center)
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for su: float in [-1.0, 1.0]:
			for sv: float in [-1.0, 1.0]:
				var a := Vector3.ZERO
				a[axis] = -1.0
				a[u] = su
				a[v] = sv
				var b := a
				b[axis] = 1.0
				_flat([point.call(a, u), point.call(b, u), point.call(b, v), point.call(a, v)],
						worn, weights, center)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var corner := Vector3(x, y, z)
				_flat([point.call(corner, 0), point.call(corner, 1), point.call(corner, 2)],
						worn, weights, center)


## Ellipsoid oder Kuppel. [param from] und [param to] sind Höhenanteile von -1 bis 1.
func ellipsoid(center: Vector3, radii: Vector3, finish: Finish, weights: Dictionary,
		rotation := Vector3.ZERO, from := -1.0, to := 1.0, segments := 14, rows := 8) -> void:
	var frame := Transform3D(Basis.from_euler(rotation), center)
	var grid: Array[PackedVector3Array] = []
	var row_weights := []
	for row in rows + 1:
		var latitude := lerpf(asin(from), asin(to), float(row) / rows)
		var line := PackedVector3Array()
		for segment in segments + 1:
			var angle := TAU * segment / segments
			line.append(frame * (Vector3(sin(angle) * cos(latitude), sin(latitude),
					-cos(angle) * cos(latitude)) * radii))
		grid.append(line)
		row_weights.append(weights)
	surface(grid, row_weights, func(_row: int, _column: int) -> Finish: return finish, true)


## Schlauch entlang einer Kurve durch [param points].
func hose(points: PackedVector3Array, radius: float, weigh: Callable, paint: Callable,
		steps := 18, segments := 7) -> void:
	var curve := Curve3D.new()
	for index in points.size():
		var tangent := (points[mini(index + 1, points.size() - 1)]
				- points[maxi(index - 1, 0)]) / 6.0
		curve.add_point(points[index], -tangent, tangent)
	var length := curve.get_baked_length()
	var grid: Array[PackedVector3Array] = []
	var row_weights := []
	for step in steps + 1:
		var center := curve.sample_baked(length * step / steps, true)
		var ahead := curve.sample_baked(minf(length * step / steps + 0.004, length), true)
		var behind := curve.sample_baked(maxf(length * step / steps - 0.004, 0.0), true)
		var forward := (ahead - behind).normalized()
		var side := forward.cross(Vector3.FORWARD).normalized()
		var other := side.cross(forward)
		var line := PackedVector3Array()
		for segment in segments + 1:
			var angle := TAU * segment / segments
			line.append(center + (side * cos(angle) + other * sin(angle)) * radius)
		grid.append(line)
		row_weights.append(weigh.call(center))
	surface(grid, row_weights, func(row: int, _column: int) -> Finish: return paint.call(row), true)


## Spitz zulaufende Strähne von [param base] nach [param tip]. Die Normalen folgen
## überwiegend [param up], damit viele Strähnen als eine weiche Frisur wirken.
func spike(base: Vector3, tip: Vector3, width: float, up: Vector3, finish: Finish,
		weights: Dictionary) -> void:
	var forward := (tip - base).normalized()
	var side := forward.cross(up).normalized() * width
	var lift := side.cross(forward).normalized() * width * 0.4
	var middle := base.lerp(tip, 0.5) + lift * 1.6
	var start: Array[Vector3] = [base - side, base + lift, base + side, base - lift]
	var center: Array[Vector3] = [middle - side * 0.8, middle + lift, middle + side * 0.8, middle - lift]
	var inside := base.lerp(tip, 0.4)
	for index in 4:
		var next := (index + 1) % 4
		_flat([start[index], start[next], center[next], center[index]], finish, weights, inside, up)
		_flat([center[index], center[next], tip], finish, weights, inside, up)


## Ebene Fläche mit eigener Normale, die immer von [param inside] weg zeigt.
func _flat(points: Array[Vector3], finish: Finish, weights: Dictionary, inside: Vector3,
		soften := Vector3.ZERO) -> void:
	var normal := (points[2] - points[0]).cross(points[1] - points[0])
	if normal.length_squared() < 1e-14:
		return
	normal = normal.normalized()
	if normal.dot(points[0] - inside) < 0.0:
		points.reverse()
		normal = -normal
	if soften != Vector3.ZERO:
		normal = (normal * 0.45 + soften.normalized()).normalized()
	var ids: PackedInt32Array = []
	for point in points:
		ids.append(_vertex(point, normal, finish, weights))
	for index in range(1, ids.size() - 1):
		_indices.append_array([ids[0], ids[index], ids[index + 1]])


func _vertex(position: Vector3, normal: Vector3, finish: Finish, weights: Dictionary) -> int:
	var key := "%.5v|%.3v|%s|%.3f|%.3f|%.1f|%s" % [
			position, normal, finish.color, finish.metallic, finish.emission, finish.fabric, weights]
	if _lookup.has(key):
		return _lookup[key]
	var id := _positions.size()
	_lookup[key] = id
	_positions.append(position)
	_normals.append(normal)
	_colors.append(finish.color)
	_uvs.append(Vector2(finish.metallic, finish.roughness))
	_uv2s.append(Vector2(finish.emission, finish.fabric))
	var total := 0.0
	for weight: float in weights.values():
		total += weight
	var bones := weights.keys()
	for slot in 4:
		_bones.append(bones[slot] if slot < bones.size() else 0)
		_bone_weights.append(weights[bones[slot]] / total if slot < bones.size() else 0.0)
	return id


static func _super(value: float, exponent: float) -> float:
	return signf(value) * pow(absf(value), 2.0 / exponent)

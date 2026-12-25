class_name LevelOverlaps
extends RefCounted
## Findet Flächen, die auf gleicher Höhe übereinander liegen. Ohne Vorrang flackern sie,
## weil die Grafikkarte für jeden Bildpunkt neu entscheidet, was vorn ist.
##
## [method resolve] gibt einer der beiden Flächen Vorrang. Der Wert landet im Alpha der
## Vertexfarbe, surface.gdshader zieht die Fläche damit unmerklich zur Kamera.

const Surface := LevelGeometry.Surface
const MAX_PRIORITY := 6
const MAX_PASSES := 20
## Bei gleicher Höhe gewinnt die Fläche, die weiter hinten steht.
const ORDER: Array[Surface] = [Surface.SOIL, Surface.ASPHALT, Surface.ROCK, Surface.MAGMA, Surface.CONCRETE,
		Surface.PLATES, Surface.STEEL, Surface.RUST, Surface.ARMOR, Surface.GRATE]
## Farbe wird im Shader ohnehin zur Kamera gezogen, Pflanzen, Dunst, Scheiben, Wasser und
## Kristalle liegen nirgends auf.
const IGNORED: Array[Surface] = [Surface.PAINT, Surface.FOLIAGE, Surface.BEAM,
		Surface.PANE, Surface.WATER, Surface.CRYSTAL, Surface.FALL, Surface.LEAVES, Surface.SIGN]
## Kleinerer Abstand flackert schon aus mittlerer Entfernung.
const MIN_GAP := 0.007
const MIN_AREA := 0.004
const CELL := 4.0
const PLANE_STEP := 0.05


## Vergibt den Vorrang und liefert die Stellen, an denen das nicht möglich ist. Dort
## müssen die Flächen im Bauplan weiter auseinander.
static func resolve(geometry: LevelGeometry) -> PackedStringArray:
	var unsolved := PackedStringArray()
	var priorities := PackedInt32Array()
	priorities.resize(geometry.faces.size())
	var ordered: Array[Vector2i] = []
	# Gleiche Höhe, gleiches Material: Wer vorn ist, ist egal, es muss nur feststehen.
	var free: Array[Vector2i] = []
	for pair in find_pairs(geometry):
		var low := geometry.faces[pair.x]
		var high := geometry.faces[pair.y]
		if low.chunk.surface in ORDER and high.chunk.surface in ORDER:
			var gap := absf(high.normal.dot(high.corners[0] - low.corners[0]))
			if low.chunk.surface == high.chunk.surface and gap < 0.0005:
				free.append(Vector2i(mini(pair.x, pair.y), maxi(pair.x, pair.y)))
			else:
				ordered.append(pair)
		elif low.chunk.surface != high.chunk.surface or _get_color(low) != _get_color(high):
			unsolved.append("%s auf %s bei %s und %s" % [Surface.find_key(high.chunk.surface),
					Surface.find_key(low.chunk.surface), high.corners[0].snappedf(0.1), low.corners[0].snappedf(0.1)])
	free.sort()
	for step in MAX_PASSES:
		var is_done := true
		for pair in ordered:
			if priorities[pair.y] <= priorities[pair.x]:
				priorities[pair.y] = priorities[pair.x] + 1
				is_done = false
		for pair in free:
			if priorities[pair.x] == priorities[pair.y]:
				priorities[pair.y] += 1
				is_done = false
		if is_done:
			break
	for chunk: LevelGeometry.Chunk in geometry.chunks.values():
		chunk.priorities.resize(chunk.positions.size())
	for index in priorities.size():
		if priorities[index] == 0:
			continue
		var face := geometry.faces[index]
		if priorities[index] > MAX_PRIORITY:
			unsolved.append("Zu viele Flächen übereinander bei %s" % face.corners[0].snappedf(0.1))
		for k in face.count:
			face.chunk.priorities[face.start + k] = mini(priorities[index], MAX_PRIORITY)
	return unsolved


## Paare als (untere, obere) Fläche.
static func find_pairs(geometry: LevelGeometry) -> Array[Vector2i]:
	var cells: Dictionary[int, PackedInt32Array] = {}
	var pairs: Array[Vector2i] = []
	for index in geometry.faces.size():
		var face := geometry.faces[index]
		if face.chunk.surface in IGNORED:
			continue
		var distance := face.normal.dot(face.corners[0])
		var tested: Dictionary[int, bool] = {}
		for key in _get_cells(face, distance):
			var others: PackedInt32Array = cells.get(key, PackedInt32Array())
			for k in others:
				if tested.has(k):
					continue
				tested[k] = true
				var other := geometry.faces[k]
				if face.normal.dot(other.normal) > 0.9999 \
						and absf(face.normal.dot(other.corners[0]) - distance) < MIN_GAP \
						and _get_overlap(face, other) > MIN_AREA:
					pairs.append(Vector2i(k, index) if _is_above(face, other) else Vector2i(index, k))
			others.append(index)
			cells[key] = others
	return pairs


## Rasterfelder, die die Fläche berührt, getrennt nach Richtung und Abstand der Ebene.
static func _get_cells(face: LevelGeometry.Face, distance: float) -> PackedInt64Array:
	var box := AABB(face.corners[0], Vector3.ZERO)
	for corner in face.corners:
		box = box.expand(corner)
	var low := Vector3i(((box.position - Vector3.ONE * MIN_GAP) / CELL).floor())
	var high := Vector3i(((box.end + Vector3.ONE * MIN_GAP) / CELL).floor())
	var axis := face.normal.abs().max_axis_index()
	var direction := axis * 2 + int(face.normal[axis] > 0.0)
	var keys := PackedInt64Array()
	for plane in range(floori((distance - MIN_GAP) / PLANE_STEP),
			floori((distance + MIN_GAP) / PLANE_STEP) + 1):
		for x in range(low.x, high.x + 1):
			for y in range(low.y, high.y + 1):
				for z in range(low.z, high.z + 1):
					var key := (x + 512) << 53 | (y + 512) << 43 | (z + 512) << 33
					keys.append(key | (plane + 32768) << 8 | direction)
	return keys


static func _get_overlap(a: LevelGeometry.Face, b: LevelGeometry.Face) -> float:
	var axis := a.normal.abs().max_axis_index()
	var area := 0.0
	for shape in Geometry2D.intersect_polygons(_flatten(a, axis), _flatten(b, axis)):
		for k in range(1, shape.size() - 1):
			area += absf((shape[k] - shape[0]).cross(shape[k + 1] - shape[0])) * 0.5
	return area


static func _flatten(face: LevelGeometry.Face, axis: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for corner in face.corners:
		points.append(Vector2(corner[(axis + 1) % 3], corner[(axis + 2) % 3]))
	return points


static func _is_above(a: LevelGeometry.Face, b: LevelGeometry.Face) -> bool:
	var height := a.normal.dot(a.corners[0] - b.corners[0])
	if absf(height) > 0.0005:
		return height > 0.0
	# Sonst gewinnt bei gleichem Material, was später gebaut wurde (immer a).
	return ORDER.find(a.chunk.surface) >= ORDER.find(b.chunk.surface)


static func _get_color(face: LevelGeometry.Face) -> Color:
	return face.chunk.colors[face.start]

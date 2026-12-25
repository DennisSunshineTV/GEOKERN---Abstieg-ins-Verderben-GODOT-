class_name LevelGeometry
extends RefCounted
## Sammelt die Geometrie eines Levels: sichtbare Flächen nach Material und Raster
## getrennt, dazu Kollisionskörper und Lampen. LevelBaker macht daraus eine Szene.
##
## Alle Maße in Metern. Bausteine werden im aktuellen Koordinatensystem gebaut
## (siehe [method push]), Texturen liegen ebenfalls in Metern an.

enum Surface { CONCRETE, STEEL, PLATES, GRATE, ROCK, ASPHALT, PAINT, FOLIAGE, GLOW, GLASS,
		BEAM, ENERGY, CRYSTAL, WATER, PANE, FALL, ARMOR, MAGMA }

## Kantenlänge der Teilstücke. Was außerhalb des Bildes liegt, wird nicht gezeichnet.
const CHUNK := 28.0
## Wände ab dieser Größe verdecken, was hinter ihnen liegt.
const OCCLUDER_SIZE := 4.0
## Größte Kantenlänge eines Dreiecks. Bestimmt, wie fein Lampenlicht abgebildet wird.
const DETAIL := 1.3


class Chunk:
	var surface: Surface
	## Kleinteile sind nur in der Nähe sichtbar.
	var is_detail := false
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	## Vorrang je Vertex, wo Flächen aufeinander liegen (siehe LevelOverlaps).
	var priorities := PackedByteArray()


## Ebene Fläche, wie sie der Bauplan angelegt hat. LevelOverlaps vergleicht diese.
class Face:
	var chunk: Chunk
	var start: int
	var count: int
	var corners: PackedVector3Array
	var normal: Vector3


class Lamp:
	var position: Vector3
	## Abstrahlrichtung. Null = in alle Richtungen.
	var direction: Vector3
	var color: Color
	var energy: float
	var reach: float


class Solid:
	var transform: Transform3D
	var shape: Shape3D


var chunks: Dictionary[Vector3i, Chunk] = {}
var faces: Array[Face] = []
var lamps: Array[Lamp] = []
var solids: Array[Solid] = []
var tint := Color.WHITE
## Solange true, zählt alles Gebaute zu den Kleinteilen.
var is_detail := false
## Unter 1 werden Texturen auf Dreiecken größer, passend für Felswände.
var texture_density := 1.0
## Dreiecke großer Wände. Was dahinter liegt, muss nicht gezeichnet werden.
var occluders := PackedVector3Array()
var random := RandomNumberGenerator.new()

var _transform := Transform3D.IDENTITY
var _stack: Array[Transform3D] = []
var _box_shapes: Dictionary[Vector3, BoxShape3D] = {}


## Baut alles Folgende relativ zu [param position], gedreht um die Winkel (Bogenmaß).
func push(position: Vector3, yaw := 0.0, pitch := 0.0, roll := 0.0) -> void:
	_stack.append(_transform)
	_transform *= Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)), position)


func pop() -> void:
	_transform = _stack.pop_back()


func to_world(point: Vector3) -> Vector3:
	return _transform * point


func get_vertex_count() -> int:
	var count := 0
	for chunk: Chunk in chunks.values():
		count += chunk.positions.size()
	return count


## Viereck, von außen gesehen: unten links, unten rechts, oben rechts, oben links.
func quad(surface: Surface, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		color := tint, detail := DETAIL, uv_shift := Vector2.ZERO) -> void:
	var normal := (c - a).cross(d - b).normalized()
	var nu := clampi(ceili(maxf(a.distance_to(b), d.distance_to(c)) / detail - 0.05), 1, 60)
	var nv := clampi(ceili(maxf(a.distance_to(d), b.distance_to(c)) / detail - 0.05), 1, 60)
	quad_smooth(surface, [a, b, c, d], [normal, normal, normal, normal], nu, nv, color, uv_shift)


## Viereck mit Normalen je Ecke, für Fasen und Rundungen.
func quad_smooth(surface: Surface, p: Array[Vector3], n: Array[Vector3], nu: int, nv: int,
		color := tint, uv_shift := Vector2.ZERO) -> void:
	var chunk := _get_chunk(surface, (p[0] + p[2]) * 0.5)
	var right := (p[1] - p[0] + p[2] - p[3]).normalized()
	var face := (p[2] - p[0]).cross(p[3] - p[1]).normalized()
	var up := face.cross(right)
	var basis := _transform.basis
	var world_right := (basis * right).normalized()
	var start := chunk.positions.size()
	for j in nv + 1:
		var v := float(j) / nv
		for i in nu + 1:
			var u := float(i) / nu
			var point := p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v)
			var normal := n[0].lerp(n[1], u).lerp(n[3].lerp(n[2], u), v).normalized()
			chunk.positions.append(_transform * point)
			chunk.normals.append((basis * normal).normalized())
			chunk.tangents.append_array([world_right.x, world_right.y, world_right.z, 1.0])
			chunk.colors.append(color)
			chunk.uvs.append(Vector2(point.dot(right), -point.dot(up)) + uv_shift)
	if n[0].dot(n[2]) > 0.9999 and n[1].dot(n[3]) > 0.9999:
		_add_face(chunk, start, p)
	for j in nv:
		for i in nu:
			var k := start + j * (nu + 1) + i
			chunk.indices.append_array([k, k + nu + 1, k + nu + 2, k, k + nu + 2, k + 1])


## Dreieck, von außen gegen den Uhrzeigersinn.
func triangle(surface: Surface, a: Vector3, b: Vector3, c: Vector3, color := tint) -> void:
	var chunk := _get_chunk(surface, (a + b + c) / 3.0)
	var normal := (b - a).cross(c - a).normalized()
	# Abbildung entlang der Hauptachse, damit benachbarte Dreiecke zusammenpassen
	var axis := normal.abs().max_axis_index()
	var right := Vector3.RIGHT if axis != Vector3.AXIS_X else Vector3.BACK
	right = (right - normal * normal.dot(right)).normalized()
	var up := normal.cross(right)
	var world_right := _transform.basis * right
	var world_normal := (_transform.basis * normal).normalized()
	var start := chunk.positions.size()
	for point: Vector3 in [a, c, b]:
		chunk.positions.append(_transform * point)
		chunk.normals.append(world_normal)
		chunk.tangents.append_array([world_right.x, world_right.y, world_right.z, 1.0])
		chunk.colors.append(color)
		chunk.uvs.append(Vector2(point.dot(right), -point.dot(up)) * texture_density)
	chunk.indices.append_array([start, start + 1, start + 2])
	_add_face(chunk, start, [a, b, c])


## Quader mit weich schattierter Fase.
func box(surface: Surface, center: Vector3, size: Vector3, bevel := 0.04, solid := true,
		color := tint) -> void:
	if solid:
		add_box_solid(center, size)
		_add_box_occluder(center, size)
	var was_detail := is_detail
	is_detail = is_detail or not solid and maxf(size.x, maxf(size.y, size.z)) < 1.3
	_box_surfaces(surface, center, size, bevel, color)
	is_detail = was_detail


func _box_surfaces(surface: Surface, center: Vector3, size: Vector3, bevel: float,
		color: Color) -> void:
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.45)
	var i := h - Vector3(b, b, b)
	var shift := Vector2.ZERO
	# Kleine Teile bekommen einen zufälligen Ausschnitt, sonst sehen alle gleich aus.
	if size.x < 3.0 and size.y < 3.0 and size.z < 3.0:
		shift = Vector2(random.randf(), random.randf()) * 4.0
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = side
			var up := Vector3.UP if axis != 1 else Vector3.FORWARD
			var right := up.cross(n)
			var middle := center + n * h[axis]
			var r := right * absf(right.dot(i))
			var u := up * absf(up.dot(i))
			quad(surface, middle - r - u, middle + r - u, middle + r + u, middle - r + u,
					color, DETAIL, shift)
	if b < 0.008:
		return
	for axis in 3:
		_box_bevels(surface, center, h, i, axis, color, shift)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var px := center + Vector3(x * h.x, y * i.y, z * i.z)
				var py := center + Vector3(x * i.x, y * h.y, z * i.z)
				var pz := center + Vector3(x * i.x, y * i.y, z * h.z)
				if x * y * z > 0.0:
					triangle(surface, px, py, pz, color)
				else:
					triangle(surface, px, pz, py, color)


## Körper aus acht Ecken: erst die untere, dann die obere Fläche, jeweils von oben
## gesehen gegen den Uhrzeigersinn. Für Rampen, schräge Pfeiler und Bögen.
func hexahedron(surface: Surface, p: PackedVector3Array, solid := true, color := tint,
		with_bottom := true) -> void:
	for k in 4:
		var m := (k + 1) % 4
		quad(surface, p[k], p[m], p[m + 4], p[k + 4], color)
	quad(surface, p[4], p[5], p[6], p[7], color)
	if with_bottom:
		quad(surface, p[3], p[2], p[1], p[0], color)
	if solid:
		add_convex_solid(p)


## Ringförmige Wand oder Plattform um den Ursprung. Winkel im Bogenmaß, von +X nach +Z.
func ring(surface: Surface, inner: float, outer: float, bottom: float, top: float,
		from := 0.0, to := TAU, segments := 32, solid := true, color := tint) -> void:
	var is_open := to - from < TAU - 0.01
	for k in segments:
		var a := lerpf(from, to, float(k) / segments)
		var b := lerpf(from, to, float(k + 1) / segments)
		var p := PackedVector3Array()
		for y: float in [bottom, top]:
			p.append_array([polar(inner, b, y), polar(outer, b, y),
					polar(outer, a, y), polar(inner, a, y)])
		quad(surface, p[1], p[2], p[6], p[5], color)
		if inner > 0.05:
			quad(surface, p[3], p[0], p[4], p[7], color)
		quad(surface, p[4], p[5], p[6], p[7], color)
		quad(surface, p[3], p[2], p[1], p[0], color)
		if is_open and k == 0:
			quad(surface, p[2], p[3], p[7], p[6], color)
		if is_open and k == segments - 1:
			quad(surface, p[0], p[1], p[5], p[4], color)
		if solid:
			add_convex_solid(p)
			if top - bottom >= OCCLUDER_SIZE:
				var middle := (inner + outer) * 0.5
				_add_occluder(polar(middle, a, bottom), polar(middle, b, bottom),
						polar(middle, b, top), polar(middle, a, top))


## Zylinder oder Kegelstumpf mit senkrechter Achse, steht auf [param base].
func cylinder(surface: Surface, base: Vector3, bottom_radius: float, top_radius: float,
		height: float, sides := 16, solid := true, color := tint) -> void:
	var rows := clampi(ceili(height / (DETAIL * 2.0)), 1, 30)
	var slope := (bottom_radius - top_radius) / height
	for k in sides:
		var a := TAU * k / sides
		var b := TAU * (k + 1) / sides
		var na := Vector3(cos(a), slope, sin(a)).normalized()
		var nb := Vector3(cos(b), slope, sin(b)).normalized()
		var pa := base + polar(bottom_radius, a, 0.0)
		var pb := base + polar(bottom_radius, b, 0.0)
		var qa := base + polar(top_radius, a, height)
		var qb := base + polar(top_radius, b, height)
		quad_smooth(surface, [pb, pa, qa, qb], [nb, na, na, nb], 1, rows, color,
				Vector2(-a * bottom_radius, 0.0))
		if top_radius > 0.01:
			triangle(surface, base + Vector3.UP * height, qb, qa, color)
	if solid:
		var points := PackedVector3Array()
		var steps := mini(sides, 16)
		for k in steps:
			points.append(base + polar(bottom_radius, TAU * k / steps, 0.0))
			points.append(base + polar(maxf(top_radius, 0.02), TAU * k / steps, height))
		add_convex_solid(points)


## Rundes Rohr entlang von Punkten: Leitungen, Kabel, Geländer, Streben.
func tube(surface: Surface, points: PackedVector3Array, radius: float, sides := 8,
		color := tint) -> void:
	var was_detail := is_detail
	is_detail = is_detail or radius < 0.045
	var count := points.size()
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var previous := Vector3.ZERO
	for k in count:
		var forward := (points[mini(k + 1, count - 1)] - points[maxi(k - 1, 0)]).normalized()
		var side := previous - forward * previous.dot(forward)
		if side.length() < 0.1:
			side = forward.cross(Vector3.UP if absf(forward.y) < 0.9 else Vector3.RIGHT)
		side = side.normalized()
		previous = side
		var up := side.cross(forward)
		var ring_points := PackedVector3Array()
		var ring_normals := PackedVector3Array()
		for s in sides + 1:
			var angle := TAU * s / sides
			var n := side * cos(angle) + up * sin(angle)
			ring_normals.append(n)
			ring_points.append(points[k] + n * radius)
		rings.append(ring_points)
		normals.append(ring_normals)
	for k in count - 1:
		var rows := clampi(ceili(points[k].distance_to(points[k + 1]) / (DETAIL * 1.6)), 1, 40)
		for s in sides:
			var p: Array[Vector3] = [rings[k][s + 1], rings[k][s], rings[k + 1][s], rings[k + 1][s + 1]]
			var n: Array[Vector3] = [normals[k][s + 1], normals[k][s],
					normals[k + 1][s], normals[k + 1][s + 1]]
			if (p[2] - p[0]).cross(p[3] - p[1]).dot(n[0]) < 0.0:
				p = [p[1], p[0], p[3], p[2]]
				n = [n[1], n[0], n[3], n[2]]
			quad_smooth(surface, p, n, 1, rows, color)
	is_detail = was_detail


## Kantiger Felsbrocken. Gleicher [param seed_value] ergibt die gleiche Form.
func rock(center: Vector3, size: Vector3, seed_value: int, solid := true, color := tint,
		surface := Surface.ROCK, refine := 1) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.9
	var hull := PackedVector3Array()
	for face in get_icosphere(refine):
		var p: Array[Vector3] = []
		for v in face:
			var stretch := 0.86 + noise.get_noise_3dv(v * 1.3) * 0.75
			# Abgeflachte Seiten wirken wie gebrochener Stein statt wie eine Kartoffel.
			var limit := 0.72 + noise.get_noise_3dv(v.sign() * 5.0) * 0.25
			var point := (v * stretch).clamp(Vector3.ONE * -limit, Vector3.ONE * limit)
			p.append(center + point * size * 0.65)
			hull.append(p[-1])
		triangle(surface, p[0], p[1], p[2], color)
	if solid:
		add_convex_solid(hull)


## Viereck mit einer Farbe je Ecke, für Lichtschächte und Dunst.
func sheet(surface: Surface, p: Array[Vector3], c: Array[Color], nu := 2, nv := 6) -> void:
	var chunk := _get_chunk(surface, (p[0] + p[2]) * 0.5)
	var start := chunk.positions.size()
	var normal := (_transform.basis * (p[2] - p[0]).cross(p[3] - p[1])).normalized()
	for j in nv + 1:
		var v := float(j) / nv
		for i in nu + 1:
			var u := float(i) / nu
			chunk.positions.append(_transform * p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v))
			chunk.normals.append(normal)
			chunk.tangents.append_array([1.0, 0.0, 0.0, 1.0])
			chunk.colors.append(c[0].lerp(c[1], u).lerp(c[3].lerp(c[2], u), v))
			chunk.uvs.append(Vector2(u, v))
	for j in nv:
		for i in nu:
			var k := start + j * (nu + 1) + i
			chunk.indices.append_array([k, k + nu + 1, k + nu + 2, k, k + nu + 2, k + 1])


## Kantige Felsfläche aus einem Gitter. [param at] liefert zu (i, j) den Punkt. Sichtbar
## ist die Seite, von der aus i nach rechts und j nach oben zählt. Felder, für die
## [param skip] zur Mitte true liefert, bleiben offen.
func rock_sheet(nu: int, nv: int, at: Callable, skip := Callable(), color := tint,
		surface := Surface.ROCK) -> void:
	var grid: Array[PackedVector3Array] = []
	for j in nv + 1:
		var row := PackedVector3Array()
		for i in nu + 1:
			row.append(at.call(i, j))
		grid.append(row)
	var hull := PackedVector3Array()
	texture_density = 0.38
	for j in nv:
		for i in nu:
			var a := grid[j][i]
			var b := grid[j][i + 1]
			var c := grid[j + 1][i + 1]
			var d := grid[j + 1][i]
			if skip.is_valid() and skip.call((a + b + c + d) * 0.25):
				continue
			var corners: Array[Vector3] = [a, b, c, a, c, d]
			if (i + j) % 2 == 1:
				corners = [a, b, d, b, c, d]
			for k: int in [0, 3]:
				if (corners[k + 1] - corners[k]).cross(corners[k + 2] - corners[k]).length() < 0.01:
					continue
				triangle(surface, corners[k], corners[k + 1], corners[k + 2], color)
				for point: Vector3 in [corners[k], corners[k + 2], corners[k + 1]]:
					hull.append(_transform * point)
	texture_density = 1.0
	var shape := ConcavePolygonShape3D.new()
	# Von außen muss die Höhle auch dicht sein, sonst regnet es hinein.
	shape.backface_collision = true
	shape.set_faces(hull)
	_add_solid(Transform3D.IDENTITY, shape)


## Geländefläche. [param height] liefert zu (x, z) die Höhe.
func terrain(surface: Surface, area: Rect2, step: float, height: Callable, solid := true,
		color := tint) -> void:
	var nx := ceili(area.size.x / step)
	var nz := ceili(area.size.y / step)
	var faces := PackedVector3Array()
	for j in nz:
		for i in nx:
			var p: Array[Vector3] = []
			for o: Vector2i in [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0)]:
				var x := area.position.x + (i + o.x) * area.size.x / nx
				var z := area.position.y + (j + o.y) * area.size.y / nz
				p.append(Vector3(x, height.call(x, z), z))
			triangle(surface, p[0], p[1], p[2], color)
			triangle(surface, p[0], p[2], p[3], color)
			for corner: Vector3 in [p[0], p[2], p[1], p[0], p[3], p[2]]:
				faces.append(_transform * corner)
	if solid:
		var shape := ConcavePolygonShape3D.new()
		shape.set_faces(faces)
		_add_solid(Transform3D.IDENTITY, shape)


func add_box_solid(center: Vector3, size: Vector3) -> void:
	var key := size.snappedf(0.001)
	if not _box_shapes.has(key):
		_box_shapes[key] = BoxShape3D.new()
		_box_shapes[key].size = key
	_add_solid(_transform * Transform3D(Basis.IDENTITY, center), _box_shapes[key])


func add_convex_solid(points: PackedVector3Array) -> void:
	var middle := Vector3.ZERO
	for point in points:
		middle += point / points.size()
	var local := PackedVector3Array()
	for point in points:
		local.append(_transform.basis * (point - middle))
	var shape := ConvexPolygonShape3D.new()
	shape.points = local
	_add_solid(Transform3D(Basis.IDENTITY, _transform * middle), shape)


func add_lamp(position: Vector3, color: Color, energy: float, reach := 9.0,
		direction := Vector3.ZERO) -> void:
	var lamp := Lamp.new()
	lamp.position = _transform * position
	lamp.direction = (_transform.basis * direction).normalized()
	lamp.color = color
	lamp.energy = energy
	lamp.reach = reach
	lamps.append(lamp)


static func polar(radius: float, angle: float, y := 0.0) -> Vector3:
	return Vector3(cos(angle) * radius, y, sin(angle) * radius)


func _box_bevels(surface: Surface, center: Vector3, h: Vector3, i: Vector3, axis: int,
		color: Color, shift: Vector2) -> void:
	var u_axis := (axis + 1) % 3
	var v_axis := (axis + 2) % 3
	var steps := clampi(ceili(i[axis] * 2.0 / DETAIL - 0.05), 1, 60)
	var along := Vector3.ZERO
	along[axis] = i[axis]
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			var nu := Vector3.ZERO
			nu[u_axis] = su
			var nv := Vector3.ZERO
			nv[v_axis] = sv
			var on_u := center + nu * h[u_axis] + nv * i[v_axis]
			var on_v := center + nu * i[u_axis] + nv * h[v_axis]
			var p: Array[Vector3] = [on_u - along, on_u + along, on_v + along, on_v - along]
			if (p[1] - p[0]).cross(p[3] - p[0]).dot(nu + nv) < 0.0:
				p = [on_u + along, on_u - along, on_v - along, on_v + along]
			quad_smooth(surface, p, [nu, nu, nv, nv], steps, 1, color, shift)


## Drei gekreuzte Ebenen in der Mitte des Quaders genügen zum Verdecken.
func _add_box_occluder(center: Vector3, size: Vector3) -> void:
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		if size[u] < OCCLUDER_SIZE or size[v] < OCCLUDER_SIZE:
			continue
		var du := Vector3.ZERO
		du[u] = size[u] * 0.49
		var dv := Vector3.ZERO
		dv[v] = size[v] * 0.49
		_add_occluder(center - du - dv, center + du - dv, center + du + dv, center - du + dv)


func _add_occluder(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point: Vector3 in [a, b, c, a, c, d]:
		occluders.append(_transform * point)


func _add_face(chunk: Chunk, start: int, corners: PackedVector3Array) -> void:
	var face := Face.new()
	face.chunk = chunk
	face.start = start
	face.count = chunk.positions.size() - start
	face.corners = _transform * corners
	face.normal = chunk.normals[start]
	faces.append(face)


func _add_solid(transform: Transform3D, shape: Shape3D) -> void:
	var solid := Solid.new()
	solid.transform = transform
	solid.shape = shape
	solids.append(solid)


func _get_chunk(surface: Surface, center: Vector3) -> Chunk:
	var world := _transform * center
	var layer := surface + (Surface.size() if is_detail else 0)
	var key := Vector3i(floori(world.x / CHUNK), floori(world.z / CHUNK), layer)
	if not chunks.has(key):
		chunks[key] = Chunk.new()
		chunks[key].surface = surface
		chunks[key].is_detail = is_detail
	return chunks[key]


static func get_icosphere(refine: int) -> Array[PackedVector3Array]:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var corners: Array[Vector3] = []
	for v: Vector3 in [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
			Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
			Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]:
		corners.append(v.normalized())
	var faces: Array[PackedVector3Array] = []
	for f: Array in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9],
			[5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6],
			[3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		faces.append(PackedVector3Array([corners[f[0]], corners[f[1]], corners[f[2]]]))
	for step in refine:
		var finer: Array[PackedVector3Array] = []
		for f in faces:
			var ab := (f[0] + f[1]).normalized()
			var bc := (f[1] + f[2]).normalized()
			var ca := (f[2] + f[0]).normalized()
			for g: Array in [[f[0], ab, ca], [f[1], bc, ab], [f[2], ca, bc], [ab, bc, ca]]:
				finer.append(PackedVector3Array(g))
		faces = finer
	return faces

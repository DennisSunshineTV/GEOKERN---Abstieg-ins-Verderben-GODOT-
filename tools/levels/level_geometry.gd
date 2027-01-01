class_name LevelGeometry
extends RefCounted
## Sammelt die Geometrie eines Levels: sichtbare Flächen nach Material und Raster
## getrennt, dazu Kollisionskörper und Lampen. LevelBaker macht daraus eine Szene.
##
## Alle Maße in Metern. Bausteine werden im aktuellen Koordinatensystem gebaut
## (siehe [method push]), Texturen liegen ebenfalls in Metern an.

enum Surface { CONCRETE, STEEL, PLATES, GRATE, ROCK, ASPHALT, PAINT, FOLIAGE, GLOW, GLASS,
		BEAM, ENERGY, CRYSTAL, WATER, PANE, FALL, ARMOR, MAGMA, LEAVES, RUST, SOIL, SIGN, SHAFT, SCREEN }

## Kantenlänge der Teilstücke. Was außerhalb des Bildes liegt, wird nicht gezeichnet.
const CHUNK := 28.0
## Wände ab dieser Größe verdecken, was hinter ihnen liegt.
const OCCLUDER_SIZE := 4.0
## Größte Kantenlänge eines Dreiecks. Bestimmt, wie fein Lampenlicht abgebildet wird.
const DETAIL := 1.3
## Abstand der Punkte auf sichtbarem Fels. Feinere Formen liefert die Textur.
const ROCK_DETAIL := 0.95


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
	## Von wo aus das Licht berechnet wird, wenn die sichtbare Fläche hinter der Kollision
	## liegt. Schlüssel = Vertex.
	var light_origins: Dictionary[int, Vector3] = {}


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


## Kantenlänge der Teilstücke. Wo man weit sieht, sparen größere Stücke mehr Draw Calls,
## als sie Dreiecke kosten. Kleinteile und Kollision bleiben beim Raster [constant CHUNK].
var chunk_size := CHUNK
var chunks: Dictionary[Vector3i, Chunk] = {}
var faces: Array[Face] = []
var lamps: Array[Lamp] = []
var solids: Array[Solid] = []
## Halten nur die Spielfigur auf, nicht Kamera, Gegner und Schüsse.
var player_barriers: Array[Solid] = []
## Rasterfelder mit Pflanzen am Boden, siehe [Undergrowth].
var plants: Dictionary[Vector3i, bool] = {}
## Unsichtbare Sperren. Sie kommen erst nach der Lichtberechnung dazu und werfen keinen Schatten.
var barriers: Array[Solid] = []
var tint := Color.WHITE
## Solange true, zählt alles Gebaute zu den Kleinteilen.
var is_detail := false
## Über 1 werden große Flächen gröber unterteilt, für Bauten weit im Hintergrund.
var coarseness := 1.0
## Dreiecke großer Wände. Was dahinter liegt, muss nicht gezeichnet werden.
var occluders := PackedVector3Array()
var random := RandomNumberGenerator.new()

var _transform := Transform3D.IDENTITY
var _stack: Array[Transform3D] = []
var _box_shapes: Dictionary[Vector3, BoxShape3D] = {}
static var _relief: Array[FastNoiseLite] = []


## Baut alles Folgende relativ zu [param position], gedreht um die Winkel (Bogenmaß).
func push(position: Vector3, yaw := 0.0, pitch := 0.0, roll := 0.0) -> void:
	_stack.append(_transform)
	_transform *= Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)), position)


func pop() -> void:
	_transform = _stack.pop_back()


func to_world(point: Vector3) -> Vector3:
	return _transform * point


## Drehung des aktuellen Koordinatensystems um die Hochachse.
func get_yaw() -> float:
	return _transform.basis.get_euler().y


func get_vertex_count() -> int:
	var count := 0
	for chunk: Chunk in chunks.values():
		count += chunk.positions.size()
	return count


## Viereck, von außen gesehen: unten links, unten rechts, oben rechts, oben links.
func quad(surface: Surface, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		color := tint, detail := DETAIL, uv_shift := Vector2.ZERO) -> void:
	var normal := (c - a).cross(d - b).normalized()
	detail *= coarseness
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


## Bildschirm mit laufenden Daten, Ecken wie bei [method quad]. Ausgeschaltet zeigt er dunkles
## Glas mit einem Riss. Inhalt und Riss ergeben sich aus dem Ort (siehe screen.gdshader).
func screen(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, is_on := true) -> void:
	var chunk := _get_chunk(Surface.SCREEN, (a + c) * 0.5)
	var normal := (_transform.basis * (c - a).cross(d - b)).normalized()
	var right := (_transform.basis * (b - a)).normalized()
	var number := absi(hash(Vector3i((_transform * ((a + c) * 0.5) * 10.0).round()))) % 64
	var shift := Vector2(number, roundi(a.distance_to(b) / a.distance_to(d) * 10.0))
	var start := chunk.positions.size()
	var corners: Array[Vector3] = [a, b, c, d]
	var places: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	for k in 4:
		chunk.positions.append(_transform * corners[k])
		chunk.normals.append(normal)
		chunk.tangents.append_array([right.x, right.y, right.z, 1.0])
		chunk.colors.append(Color(color, 1.0 if is_on else 0.0))
		# Knapp unter 0,5, damit der ganzzahlige Teil am Rand eindeutig bleibt.
		chunk.uvs.append(places[k] * 0.4999 + shift)
	_add_face(chunk, start, corners)
	chunk.indices.append_array([start, start + 3, start + 2, start, start + 2, start + 1])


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
		chunk.uvs.append(Vector2(point.dot(right), -point.dot(up)))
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


## Haut über Querschnitte gleicher Punktzahl, weich schattiert. Außen ist, wo die Punkte
## eines Querschnitts von rechts über oben nach links laufen und die Schnitte nach +Z.
func loft(surface: Surface, sections: Array[PackedVector3Array], color := tint) -> void:
	var width := sections[0].size()
	var points := PackedVector3Array()
	for section in sections:
		points.append_array(section)
	var normals := _get_grid_normals(points, width, sections.size(), false)
	var chunk := _get_chunk(surface, points[points.size() / 2])
	var start := chunk.positions.size()
	var shift := Vector2(random.randf(), random.randf()) * 4.0
	for j in sections.size():
		var across := 0.0
		for i in width:
			var k := j * width + i
			if i > 0:
				across += points[k].distance_to(points[k - 1])
			var right := _transform.basis * (points[j * width + mini(i + 1, width - 1)] - points[j * width + maxi(i - 1, 0)]).normalized()
			chunk.positions.append(_transform * points[k])
			chunk.normals.append((_transform.basis * normals[k]).normalized())
			chunk.tangents.append_array([right.x, right.y, right.z, 1.0])
			chunk.colors.append(color)
			chunk.uvs.append(Vector2(across, points[k].z) + shift)
	for j in sections.size() - 1:
		for i in width - 1:
			var k := start + j * width + i
			chunk.indices.append_array([k, k + width, k + width + 1, k, k + width + 1, k + 1])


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
		# Unterteilt wird nur für das gebackene Licht. Leuchtendes und Glas brauchen das nicht.
		if surface in [Surface.GLOW, Surface.BEAM, Surface.PANE]:
			rows = 1
		for s in sides:
			var p: Array[Vector3] = [rings[k][s + 1], rings[k][s], rings[k + 1][s], rings[k + 1][s + 1]]
			var n: Array[Vector3] = [normals[k][s + 1], normals[k][s],
					normals[k + 1][s], normals[k + 1][s + 1]]
			if (p[2] - p[0]).cross(p[3] - p[1]).dot(n[0]) < 0.0:
				p = [p[1], p[0], p[3], p[2]]
				n = [n[1], n[0], n[3], n[2]]
			quad_smooth(surface, p, n, 1, rows, color)
	is_detail = was_detail


## Felsbrocken. Gleicher [param seed_value] ergibt die gleiche Form.
func rock(center: Vector3, size: Vector3, seed_value: int, solid := true, color := tint,
		surface := Surface.ROCK, refine := 1) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.9
	var hull := PackedVector3Array()
	var corners: Dictionary[Vector3i, int] = {}
	var normals := PackedVector3Array()
	var shapes: Array[PackedInt32Array] = []
	for face in get_icosphere(refine):
		var indices := PackedInt32Array()
		for v in face:
			var key := Vector3i((v * 1000.0).round())
			if not corners.has(key):
				corners[key] = hull.size()
				hull.append(center + _get_rock_point(noise, v) * size * 0.65)
				normals.append(Vector3.ZERO)
			indices.append(corners[key])
		shapes.append(indices)
	for f in shapes:
		var normal := (hull[f[1]] - hull[f[0]]).cross(hull[f[2]] - hull[f[0]])
		for k in f:
			normals[k] += normal
	for f in shapes:
		var flat := (hull[f[1]] - hull[f[0]]).cross(hull[f[2]] - hull[f[0]]).normalized()
		var n := PackedVector3Array()
		for k in f:
			# Halb weich, halb kantig: Bruchkanten bleiben, einzelne Dreiecke verschwinden.
			n.append((normals[k].normalized() * 1.3 + flat).normalized())
		_add_rock_triangle(surface, [hull[f[0]], hull[f[1]], hull[f[2]]], n, color)
	if solid:
		add_convex_solid(hull)


static func _get_rock_point(noise: FastNoiseLite, v: Vector3) -> Vector3:
	var stretch := 0.86 + noise.get_noise_3dv(v * 1.3) * 0.75
	# Abgeflachte Seiten wirken wie gebrochener Stein statt wie eine Kartoffel.
	var limit := 0.72 + noise.get_noise_3dv(v.sign() * 5.0) * 0.25
	return (v * stretch).clamp(Vector3.ONE * -limit, Vector3.ONE * limit)


func _add_rock_triangle(surface: Surface, p: PackedVector3Array, n: PackedVector3Array, color: Color) -> void:
	var chunk := _get_chunk(surface, (p[0] + p[1] + p[2]) / 3.0)
	var start := chunk.positions.size()
	for k: int in [0, 2, 1]:
		_add_rock_vertex(chunk, _transform * p[k], (_transform.basis * n[k]).normalized(), color)
	chunk.indices.append_array([start, start + 1, start + 2])


## Fels braucht weder UVs noch Tangenten, der Shader rechnet mit Weltkoordinaten.
func _add_rock_vertex(chunk: Chunk, position: Vector3, normal: Vector3, color: Color) -> void:
	chunk.positions.append(position)
	chunk.normals.append(normal)
	chunk.tangents.append_array([1.0, 0.0, 0.0, 1.0])
	chunk.colors.append(color)
	chunk.uvs.append(Vector2.ZERO)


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


## Lichtkegel zwischen zwei Punkten. Die Fläche dreht sich im Shader zur Kamera (siehe
## shaft.gdshader), deshalb liegen alle Punkte zunächst auf der Achse.
func shaft(foot: Vector3, top: Vector3, foot_radius: float, top_radius: float, color: Color) -> void:
	var chunk := _get_chunk(Surface.SHAFT, (foot + top) * 0.5)
	var axis := (_transform.basis * (top - foot)).normalized()
	var seed_value := fposmod(foot.x * 0.37 + foot.z * 0.73, 1.0)
	var steps := 10
	for k in steps + 1:
		var t := float(k) / steps
		for side: float in [-1.0, 1.0]:
			chunk.positions.append(_transform * foot.lerp(top, t))
			chunk.normals.append(axis)
			chunk.colors.append(Color(color, seed_value))
			chunk.uvs.append(Vector2(side * lerpf(foot_radius, top_radius, t), t))
		if k < steps:
			var start := chunk.positions.size() - 2
			chunk.indices.append_array([start, start + 1, start + 3, start, start + 3, start + 2])


## Felsfläche aus einem Gitter. [param at] liefert zu (i, j) den Punkt. Sichtbar ist die
## Seite, von der aus i nach rechts und j nach oben zählt. Felder, für die [param skip]
## zur Mitte true liefert, bleiben offen. Die Kollision folgt dem groben Gitter, sichtbar
## ist ein feineres mit Schichten, Klüften und Vorsprüngen.
func rock_sheet(nu: int, nv: int, at: Callable, skip := Callable(), color := tint,
		surface := Surface.ROCK) -> void:
	var grid: Array[PackedVector3Array] = []
	for j in nv + 1:
		var row := PackedVector3Array()
		for i in nu + 1:
			row.append(at.call(i, j))
		grid.append(row)
	var hull := PackedVector3Array()
	var open: Dictionary[Vector2i, bool] = {}
	for j in nv:
		for i in nu:
			var a := grid[j][i]
			var b := grid[j][i + 1]
			var c := grid[j + 1][i + 1]
			var d := grid[j + 1][i]
			if skip.is_valid() and skip.call((a + b + c + d) * 0.25):
				open[Vector2i(i, j)] = true
				continue
			var corners: Array[Vector3] = [a, b, c, a, c, d]
			if (i + j) % 2 == 1:
				corners = [a, b, d, b, c, d]
			for k: int in [0, 3]:
				if (corners[k + 1] - corners[k]).cross(corners[k + 2] - corners[k]).length() < 0.01:
					continue
				for point: Vector3 in [corners[k], corners[k + 2], corners[k + 1]]:
					hull.append(_transform * point)
	_add_rock_relief(grid, open, surface, color)
	var shape := ConcavePolygonShape3D.new()
	# Von außen muss die Höhle auch dicht sein, sonst regnet es hinein.
	shape.backface_collision = true
	shape.set_faces(hull)
	_add_solid(Transform3D.IDENTITY, shape)


## Verfeinert ein Felsgitter: weich gerundet, dann entlang der Normalen verschoben.
func _add_rock_relief(grid: Array[PackedVector3Array], open: Dictionary[Vector2i, bool],
		surface: Surface, color: Color) -> void:
	var nu := grid[0].size() - 1
	var nv := grid.size() - 1
	var middle := grid[nv / 2]
	var cell := (middle[nu / 2].distance_to(middle[nu / 2 + 1]) + grid[0][0].distance_to(grid[1][0])) * 0.5
	var fine := clampi(roundi(cell / ROCK_DETAIL), 1, 4)
	var is_closed := middle[0].distance_to(middle[nu]) < 0.01
	var width := nu * fine + 1
	var rows := nv * fine + 1
	var points := PackedVector3Array()
	points.resize(width * rows)
	for j in rows:
		var cj := mini(j / fine, nv - 1)
		var tj := float(j) / fine - cj
		for i in width:
			var ci := mini(i / fine, nu - 1)
			var ti := float(i) / fine - ci
			var column: Array[Vector3] = []
			for m in range(-1, 3):
				var row := grid[clampi(cj + m, 0, nv)]
				var q: Array[Vector3] = []
				for k in range(-1, 3):
					q.append(row[posmod(ci + k, nu)] if is_closed else row[clampi(ci + k, 0, nu)])
				column.append(q[1].cubic_interpolate(q[2], q[0], q[3], ti))
			points[j * width + i] = _transform * column[1].cubic_interpolate(column[2], column[0], column[3], tj)
	# An Öffnungen bleibt der Fels in der Ebene, sonst klafft er neben dem Rahmen.
	var calm := {}
	for key in open:
		for o: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
			calm[key + o] = true
	var smooth := _get_grid_normals(points, width, rows, is_closed)
	var shifted := points.duplicate()
	for j in rows:
		for i in width:
			var near := Vector2i(roundi(float(i) / fine), roundi(float(j) / fine))
			var k := j * width + i
			var amount := 0.15 if calm.has(near) else clampf(cell / 2.6, 0.7, 1.6)
			# Begehbare Kuppen bleiben auf Höhe der Kollision, sonst sinken Füße ein.
			amount *= lerpf(1.0, 0.04, smoothstep(0.35, 0.80, smooth[k].y))
			var source := j * width if is_closed and i == width - 1 else k
			shifted[k] = shifted[source] if source != k else points[k] + smooth[k] * get_rock_relief(points[k]) * amount
	var normals := _get_grid_normals(shifted, width, rows, is_closed)
	var back := _transform.affine_inverse()
	for j in nv:
		for i in nu:
			if open.has(Vector2i(i, j)):
				continue
			var first := (j * width + i) * fine
			var chunk := _get_chunk(surface, back * points[first + (width + 1) * (fine / 2)])
			var start := chunk.positions.size()
			for v in fine + 1:
				for u in fine + 1:
					var k := first + v * width + u
					chunk.light_origins[chunk.positions.size()] = points[k] + smooth[k] * 0.4
					_add_rock_vertex(chunk, shifted[k], normals[k], color)
			for v in fine:
				for u in fine:
					var k := start + v * (fine + 1) + u
					if (u + v) % 2 == 0:
						chunk.indices.append_array([k, k + fine + 1, k + fine + 2, k, k + fine + 2, k + 1])
					else:
						chunk.indices.append_array([k, k + fine + 1, k + 1, k + 1, k + fine + 1, k + fine + 2])


static func _get_grid_normals(points: PackedVector3Array, width: int, rows: int, is_closed: bool) -> PackedVector3Array:
	var normals := PackedVector3Array()
	normals.resize(points.size())
	for j in rows:
		for i in width:
			var left := i - 1
			var right := i + 1
			if is_closed:
				left = width - 2 if i == 0 else i - 1
				right = 1 if i == width - 1 else i + 1
			var across := points[j * width + mini(right, width - 1)] - points[j * width + maxi(left, 0)]
			var along := points[mini(j + 1, rows - 1) * width + i] - points[maxi(j - 1, 0) * width + i]
			var normal := across.cross(along)
			# Wo das Gitter zu einem Punkt zusammenläuft, gilt die Richtung der Reihe darunter.
			if normal.length_squared() < 0.00001:
				normal = normals[(j - 1) * width + i] if j > 0 else Vector3.UP
			normals[j * width + i] = normal.normalized()
	return normals


## Verschiebung in Metern, überwiegend in den Fels hinein, damit niemand hineinläuft.
static func get_rock_relief(p: Vector3) -> float:
	if _relief.is_empty():
		for k in 3:
			_relief.append(FastNoiseLite.new())
			_relief[k].seed = 7 + k
		_relief[0].frequency = 0.075
		_relief[0].fractal_type = FastNoiseLite.FRACTAL_RIDGED
		_relief[0].fractal_octaves = 3
		_relief[1].noise_type = FastNoiseLite.TYPE_CELLULAR
		_relief[1].cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
		_relief[1].cellular_jitter = 0.9
		_relief[1].frequency = 0.23
		_relief[1].fractal_type = FastNoiseLite.FRACTAL_NONE
		_relief[2].frequency = 0.05
	var ridge := _relief[0].get_noise_3dv(p * Vector3(1.2, 0.6, 1.2))
	var block := _relief[1].get_noise_3dv(p * Vector3(1.0, 0.75, 1.0))
	var bend := _relief[2].get_noise_3dv(p)
	# Schichten: Jede Bank springt oben zurück und kragt unten vor.
	var layer := fposmod(p.y * 0.27 + bend * 1.3, 1.0)
	var ledge := smoothstep(0.0, 0.18, layer) * (1.0 - layer * 0.75)
	return -0.55 + ridge * 0.42 + block * 0.34 + ledge * 0.55 + bend * 0.5


## Geländefläche. [param height] liefert zu (x, z) die Höhe.
func terrain(surface: Surface, area: Rect2, step: float, height: Callable, solid := true,
		color := tint) -> void:
	var nx := ceili(area.size.x / step)
	var nz := ceili(area.size.y / step)
	var at := func(i: float, j: float) -> Vector3:
		var x := area.position.x + i * area.size.x / nx
		var z := area.position.y + j * area.size.y / nz
		return Vector3(x, height.call(x, z), z)
	var hull := PackedVector3Array()
	var fine := clampi(roundi(step / 1.5), 1, 4)
	for j in nz:
		for i in nx:
			var a: Vector3 = at.call(i, j + 1)
			var b: Vector3 = at.call(i + 1, j + 1)
			var c: Vector3 = at.call(i + 1, j)
			var d: Vector3 = at.call(i, j)
			for corner: Vector3 in [a, c, b, a, d, c]:
				hull.append(_transform * corner)
			var chunk := _get_chunk(surface, (a + c) * 0.5)
			var start := chunk.positions.size()
			for v in fine + 1:
				for u in fine + 1:
					# Genau auf den Dreiecken der Kollision, damit Füße nicht einsinken
					var s := float(u) / fine
					var t := float(v) / fine
					var point := a + (b - a) * s + (c - b) * t if s >= t else a + (c - d) * s + (d - a) * t
					var e := step * 0.5
					var x := point.x
					var z := point.z
					var slope := Vector3(height.call(x - e, z) - height.call(x + e, z), e * 2.0,
							height.call(x, z - e) - height.call(x, z + e)).normalized()
					_add_rock_vertex(chunk, _transform * point, (_transform.basis * slope).normalized(), color)
					chunk.uvs[-1] = Vector2(x, z)
			for v in fine:
				for u in fine:
					var k := start + v * (fine + 1) + u
					chunk.indices.append_array([k, k + fine + 2, k + 1, k, k + fine + 1, k + fine + 2])
	if solid:
		var shape := ConcavePolygonShape3D.new()
		shape.set_faces(hull)
		_add_solid(Transform3D.IDENTITY, shape)


## Karte mit eigenem Ausschnitt einer Bildertafel, für Blätter und Schilder. Ecken wie bei
## [method quad], [param cell] ist der Ausschnitt in UV-Koordinaten.
func card(surface: Surface, p: Array[Vector3], n: Array[Vector3], cell: Rect2, low: Color,
		high: Color, rows := 1, columns := 1) -> void:
	var chunk := _get_chunk(surface, (p[0] + p[2]) * 0.5)
	var start := chunk.positions.size()
	var right := (_transform.basis * (p[1] - p[0] + p[2] - p[3])).normalized()
	for j in rows + 1:
		var v := float(j) / rows
		for i in columns + 1:
			var u := float(i) / columns
			chunk.positions.append(_transform * p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v))
			chunk.normals.append((_transform.basis * n[0].lerp(n[1], u).lerp(n[3].lerp(n[2], u), v)).normalized())
			chunk.tangents.append_array([right.x, right.y, right.z, 1.0])
			chunk.colors.append(low.lerp(high, v))
			chunk.uvs.append(cell.position + cell.size * Vector2(u, 1.0 - v))
	for j in rows:
		for i in columns:
			var k := start + j * (columns + 1) + i
			chunk.indices.append_array([k, k + columns + 1, k + columns + 2, k, k + columns + 2, k + 1])


func add_box_solid(center: Vector3, size: Vector3) -> void:
	var key := size.snappedf(0.001)
	if not _box_shapes.has(key):
		_box_shapes[key] = BoxShape3D.new()
		_box_shapes[key].size = key
	_add_solid(_transform * Transform3D(Basis.IDENTITY, center), _box_shapes[key])


## Unsichtbare Sperre am Rand des Geländes.
func add_barrier(center: Vector3, size: Vector3) -> void:
	add_box_solid(center, size)
	barriers.append(solids.pop_back())


func add_player_barrier(center: Vector3, size: Vector3) -> void:
	add_box_solid(center, size)
	player_barriers.append(solids.pop_back())


## Merkt sich eine Pflanze, durch die man laufen kann.
func add_plant(position: Vector3, radius := 0.0) -> void:
	var middle := _transform * position
	var reach := ceili(radius / LevelEnvironment.PLANT_CELL)
	for x in range(-reach, reach + 1):
		for z in range(-reach, reach + 1):
			var shift := Vector3(x, 0, z) * LevelEnvironment.PLANT_CELL
			if shift.length() <= radius:
				plants[LevelEnvironment.get_plant_cell(middle + shift)] = true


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
	var size := CHUNK if is_detail else chunk_size
	var key := Vector3i(floori(world.x / size), floori(world.z / size), layer)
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

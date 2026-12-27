class_name ModelBuilder
extends RefCounted
## Baut bewegliche Modelle aus starren Teilen. Jedes Teil ist ein Knoten mit eigenem
## Mesh und eigenem Drehpunkt, alle teilen sich ein Material.
##
## Maße in Metern, Blick nach -Z. Läuft nur beim Backen (tools/bake_models.gd).

const Finish := MeshSculptor.Finish
const MATERIAL := preload("res://src/models/machine_material.tres")

var root := Node3D.new()
var triangles := 0

var _parts: Dictionary[String, Node3D] = {}
var _sculptor: MeshSculptor
var _target: Node3D


func _init(name: String) -> void:
	root.name = name


## Beginnt ein neues Teil. Alle folgenden Formen gehören dazu, bis das nächste beginnt.
func part(name: String, position := Vector3.ZERO, parent := "", rotation := Vector3.ZERO) -> void:
	_commit()
	_target = Node3D.new()
	_target.name = name
	_target.position = position
	_target.rotation = rotation
	_target.unique_name_in_owner = true
	(_parts[parent] if parent else root).add_child(_target)
	_target.owner = root
	_parts[name] = _target
	_sculptor = MeshSculptor.new()


## Leerer Punkt am aktuellen Teil, zum Beispiel eine Mündung.
func marker(name: String, position: Vector3) -> void:
	var node := Marker3D.new()
	node.name = name
	node.position = position
	node.unique_name_in_owner = true
	_target.add_child(node)
	node.owner = root


func box(center: Vector3, size: Vector3, finish: Finish, rotation := Vector3.ZERO,
		taper := Vector2.ONE, bevel := 0.02) -> void:
	_sculptor.plate(center, size, finish, {}, rotation, taper, bevel)


func ball(center: Vector3, radii: Vector3, finish: Finish, rotation := Vector3.ZERO,
		from := -1.0, to := 1.0, segments := 14, rows := 8) -> void:
	_sculptor.ellipsoid(center, radii, finish, {}, rotation, from, to, segments, rows)


## Kegelstumpf von [param from] nach [param to] mit geschlossenen Enden.
func tube(from: Vector3, to: Vector3, radius: float, finish: Finish, radius_to := -1.0,
		segments := 12) -> void:
	var end := radius if radius_to < 0.0 else radius_to
	var length := from.distance_to(to)
	lathe(_along(from, to), [Vector2(0, 0), Vector2(radius, 0), Vector2(end, length),
			Vector2(0, length)], finish, segments)


## Drehkörper. [param profile] sind Punkte (Radius, Höhe) entlang der Y-Achse von [param frame].
func lathe(frame: Transform3D, profile: Array[Vector2], finish: Finish, segments := 14) -> void:
	for k in profile.size() - 1:
		if profile[k].is_equal_approx(profile[k + 1]):
			continue
		var grid: Array[PackedVector3Array] = []
		for point: Vector2 in [profile[k], profile[k + 1]]:
			var row := PackedVector3Array()
			for segment in segments + 1:
				var angle := TAU * segment / segments
				var radius := maxf(point.x, 0.0005)
				row.append(frame * Vector3(sin(angle) * radius, point.y, -cos(angle) * radius))
			grid.append(row)
		_sculptor.surface(grid, [{}, {}], func(_r: int, _c: int) -> Finish: return finish, true)


## Ring um die Y-Achse von [param frame].
func torus(frame: Transform3D, radius: float, thickness: float, finish: Finish,
		segments := 22, sides := 6) -> void:
	var grid: Array[PackedVector3Array] = []
	var weights := []
	for row in sides + 1:
		var angle := -TAU * row / sides
		var line := PackedVector3Array()
		for segment in segments + 1:
			var turn := TAU * segment / segments
			var reach := radius + cos(angle) * thickness
			line.append(frame * Vector3(sin(turn) * reach, sin(angle) * thickness, -cos(turn) * reach))
		grid.append(line)
		weights.append({})
	# Senkrecht gestapelte Ringe: Die Normalen zeigen durch die Laufrichtung nach außen.
	_sculptor.surface(grid, weights, func(_r: int, _c: int) -> Finish: return finish, true)


## Schlauch durch mehrere Punkte.
func hose(points: PackedVector3Array, radius: float, finish: Finish, steps := 10, segments := 6) -> void:
	_sculptor.hose(points, radius, func(_c: Vector3) -> Dictionary: return {},
			func(_r: int) -> Finish: return finish, steps, segments)


## Prisma mit beliebigem Umriss (x, y), entlang Z um [param depth] ausgezogen.
func prism(frame: Transform3D, outline: PackedVector2Array, depth: float, finish: Finish,
		bevel := 0.0) -> void:
	outline = _from_outer_corner(outline)
	var middle := Vector2.ZERO
	for point in outline:
		middle += point / outline.size()
	var center := frame * Vector3(middle.x, middle.y, 0.0)
	var half := depth * 0.5
	var inner := PackedVector2Array()
	for point in outline:
		inner.append(point.move_toward(middle, bevel))
	var count := outline.size()
	for side: float in [-1.0, 1.0]:
		var cap: Array[Vector3] = []
		for point in inner:
			cap.append(frame * Vector3(point.x, point.y, side * half))
		_sculptor._flat(cap, finish, {}, center)
		if bevel > 0.0:
			for k in count:
				var n := (k + 1) % count
				_sculptor._flat([frame * Vector3(inner[k].x, inner[k].y, side * half),
						frame * Vector3(inner[n].x, inner[n].y, side * half),
						frame * Vector3(outline[n].x, outline[n].y, side * (half - bevel)),
						frame * Vector3(outline[k].x, outline[k].y, side * (half - bevel))],
						finish, {}, center)
	var flank := half - bevel
	for k in count:
		var n := (k + 1) % count
		_sculptor._flat([frame * Vector3(outline[k].x, outline[k].y, -flank),
				frame * Vector3(outline[n].x, outline[n].y, -flank),
				frame * Vector3(outline[n].x, outline[n].y, flank),
				frame * Vector3(outline[k].x, outline[k].y, flank)], finish, {}, center)


## Dreht den Umriss so, dass seine zweite Ecke nach außen zeigt. Aus den ersten drei Ecken
## folgt, wo die Deckfläche oben hat; auf einem Innenbogen käme sie verkehrt herum heraus.
static func _from_outer_corner(outline: PackedVector2Array) -> PackedVector2Array:
	var count := outline.size()
	var area := 0.0
	for k in count:
		area += outline[k].cross(outline[(k + 1) % count])
	for k in count:
		var here := outline[(k + 1) % count]
		if (here - outline[k]).cross(outline[(k + 2) % count] - here) * area > 0.0:
			return outline.slice(k) + outline.slice(0, k)
	return outline


## Leicht gebogener Dorn von [param base] nach [param tip]. Er wölbt sich zu [param up].
func spike(base: Vector3, tip: Vector3, width: float, up: Vector3, finish: Finish) -> void:
	var forward := (tip - base).normalized()
	var side := forward.cross(up).normalized() * width
	var lift := side.cross(forward).normalized() * width * 0.6
	var middle := base.lerp(tip, 0.48) + lift * 0.7
	var start: Array[Vector3] = [base - side, base + lift, base + side, base - lift]
	var center: Array[Vector3] = [middle - side * 0.75, middle + lift * 0.8, middle + side * 0.75, middle - lift * 0.8]
	for k in 4:
		var n := (k + 1) % 4
		_sculptor._flat([start[k], start[n], center[n]], finish, {}, (base + middle) * 0.5)
		_sculptor._flat([start[k], center[n], center[k]], finish, {}, (base + middle) * 0.5)
		_sculptor._flat([center[k], center[n], tip], finish, {}, middle)
	_sculptor._flat([start[0], start[1], start[2], start[3]], finish, {}, middle)


func save(path: String) -> void:
	_commit()
	var scene := PackedScene.new()
	scene.pack(root)
	var error := ResourceSaver.save(scene, path, ResourceSaver.FLAG_COMPRESS)
	print("%-34s %6d Dreiecke, %2d Teile  %s" % [path.get_file(), triangles, _parts.size(), error_string(error)])
	root.free()


func _commit() -> void:
	if _sculptor == null or _sculptor.get_triangle_count() == 0:
		return
	triangles += _sculptor.get_triangle_count()
	var instance := MeshInstance3D.new()
	instance.name = _target.name + "Mesh"
	instance.mesh = _sculptor.build(false)
	instance.material_override = MATERIAL
	instance.layers = 2
	_target.add_child(instance)
	instance.owner = root
	_sculptor = null


static func _along(from: Vector3, to: Vector3) -> Transform3D:
	var up := (to - from).normalized()
	var side := up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.RIGHT).normalized()
	return Transform3D(Basis(side, up, side.cross(up)), from)


## Achse zeigt in [param direction]. Für Drehkörper und Ringe.
static func facing(position: Vector3, direction: Vector3) -> Transform3D:
	return _along(position, position + direction)

class_name LevelLighting
extends RefCounted
## Berechnet je Vertex, was zur Laufzeit zu teuer wäre: Licht aller Lampen mit
## Schatten, sichtbaren Himmel und Nässe. Das Format steht in baked_light.gdshaderinc.

const SKY_RAYS := 14
## Kleinteile kommen mit halb so vielen Strahlen aus.
const DETAIL_RAYS := 7
const SKY_DISTANCE := 45.0
const LAMP_CELL := 10.0
const WORLD_LAYER := 1

## Nässe unter einem Dach.
var damp := 0.3
## Nässe unter offenem Himmel.
var wet := 1.0
## Rest an Umgebungslicht, damit kein Winkel ganz schwarz wird.
var min_sky := 0.13
var lamp_scale := 1.0
## Farbanteil des Lampenlichts, 1 = unverändert.
var lamp_purity := 1.0
## Weiche Obergrenze für das Lampenlicht, 0 = keine.
var lamp_limit := 0.0

var _space: PhysicsDirectSpaceState3D
var _lamps: Dictionary[Vector3i, Array] = {}
var _directions := _spread(SKY_RAYS)
var _detail_directions := _spread(DETAIL_RAYS)


func _init(space: PhysicsDirectSpaceState3D, lamps: Array[LevelGeometry.Lamp]) -> void:
	_space = space
	for lamp in lamps:
		var low := Vector3i(((lamp.position - Vector3.ONE * lamp.reach) / LAMP_CELL).floor())
		var high := Vector3i(((lamp.position + Vector3.ONE * lamp.reach) / LAMP_CELL).floor())
		for x in range(low.x, high.x + 1):
			for y in range(low.y, high.y + 1):
				for z in range(low.z, high.z + 1):
					_lamps.get_or_add(Vector3i(x, y, z), []).append(lamp)


## Gleichmäßig verteilte Richtungen über einer Fläche, nach Lambert gewichtet.
static func _spread(count: int) -> PackedVector3Array:
	var directions := PackedVector3Array()
	for k in count:
		var radius := sqrt((k + 0.5) / count)
		var angle := k * 2.399963
		directions.append(Vector3(cos(angle) * radius, sin(angle) * radius, sqrt(1.0 - radius * radius)))
	return directions


## Berechnet alle Teilstücke auf mehreren Kernen. Zwei bleiben frei, damit der Rechner
## bedienbar bleibt. Reihenfolge und Werte entsprechen genau der Rechnung nacheinander.
func bake_all(chunks: Array[LevelGeometry.Chunk]) -> Array[Array]:
	var results: Array[Array] = []
	results.resize(chunks.size())
	if chunks.is_empty():
		return results
	# Die erste Abfrage baut den Suchbaum der Physik auf und muss allein laufen.
	_is_blocked(_create_ray(), Vector3.ZERO, Vector3.UP)
	var lock := Mutex.new()
	var work := func(index: int) -> void:
		var baked := bake(chunks[index])
		lock.lock()
		results[index] = baked
		lock.unlock()
	var group := WorkerThreadPool.add_group_task(work, chunks.size(), maxi(1, OS.get_processor_count() - 2), true)
	WorkerThreadPool.wait_for_group_task_completion(group)
	return results


## Liefert CUSTOM0 und CUSTOM1 als halbgenaue Werte.
func bake(chunk: LevelGeometry.Chunk) -> Array[PackedByteArray]:
	var query := _create_ray()
	var count := chunk.positions.size()
	var light_data := PackedByteArray()
	var direction_data := PackedByteArray()
	light_data.resize(count * 8)
	direction_data.resize(count * 8)
	for k in count:
		var normal := chunk.normals[k]
		var origin: Vector3 = chunk.light_origins.get(k, chunk.positions[k]) + normal * 0.07
		var toward := Vector3.ZERO
		var light := Vector3.ZERO
		var weight := 0.0
		for lamp: LevelGeometry.Lamp in _lamps.get(Vector3i((origin / LAMP_CELL).floor()), []):
			var offset := lamp.position - origin
			var distance := offset.length()
			if distance >= lamp.reach:
				continue
			var ray := offset / maxf(distance, 0.01)
			var window := 1.0 - pow(distance / lamp.reach, 2.0)
			var strength := lamp.energy * lamp_scale * window * window \
					/ (maxf(0.6, (lamp.energy - 40.0) * 0.25) + distance * distance)
			if lamp.direction:
				strength *= 0.2 + 0.8 * maxf(-ray.dot(lamp.direction), 0.0)
			var color := Vector3(lamp.color.r, lamp.color.g, lamp.color.b)
			if lamp_purity < 1.0:
				color = Vector3.ONE * lamp.color.get_luminance() * (1.0 - lamp_purity) + color * lamp_purity
			# Ein kleiner Anteil streut im Raum und erreicht auch abgewandte Flächen.
			var received := strength * 0.10
			var facing := normal.dot(ray)
			if facing > 0.0 and strength * facing > 0.004 \
					and not _is_blocked(query, origin, lamp.position - ray * 0.2):
				received += strength * facing
				toward += ray * strength * facing
				weight += strength * facing
			light += color * received
		if weight > 0.0:
			toward /= weight
		var peak := maxf(light.x, maxf(light.y, light.z))
		if lamp_limit > 0.0 and peak > lamp_limit:
			light *= lamp_limit * (2.0 - exp(1.0 - peak / lamp_limit)) / peak
		var values: Array[float] = [light.x, light.y, light.z, _get_sky(query, origin, normal, _detail_directions if chunk.is_detail else _directions),
				toward.x, toward.y, toward.z, _get_wetness(query, origin, normal)]
		for v in 4:
			light_data.encode_half(k * 8 + v * 2, values[v])
			direction_data.encode_half(k * 8 + v * 2, values[v + 4])
	return [light_data, direction_data]


## Höhe der obersten Fläche je Quadratmeter. Regen endet dort.
func bake_cover(area: Rect2i, lowest: float) -> Image:
	var image := Image.create_empty(area.size.x, area.size.y, false, Image.FORMAT_RF)
	var query := _create_ray()
	query.hit_from_inside = false
	for z in area.size.y:
		for x in area.size.x:
			var point := Vector3(area.position.x + x + 0.5, 90.0, area.position.y + z + 0.5)
			query.from = point
			query.to = Vector3(point.x, lowest, point.z)
			var hit := _space.intersect_ray(query)
			image.set_pixel(x, z, Color(hit.position.y if hit else lowest, 0.0, 0.0))
	return image


## Jede Aufgabe braucht eine eigene Abfrage, sonst überschreiben sie sich gegenseitig.
func _create_ray() -> PhysicsRayQueryParameters3D:
	var query := PhysicsRayQueryParameters3D.new()
	query.collision_mask = WORLD_LAYER
	query.hit_from_inside = true
	return query


func _is_blocked(query: PhysicsRayQueryParameters3D, from: Vector3, to: Vector3) -> bool:
	query.from = from
	query.to = to
	return not _space.intersect_ray(query).is_empty()


func _get_sky(query: PhysicsRayQueryParameters3D, origin: Vector3, normal: Vector3, directions: PackedVector3Array) -> float:
	var side := normal.cross(Vector3.UP if absf(normal.y) < 0.95 else Vector3.RIGHT).normalized()
	var up := side.cross(normal)
	var sum := 0.0
	query.from = origin
	for d in directions:
		var direction := side * d.x + up * d.y + normal * d.z
		query.to = origin + direction * SKY_DISTANCE
		var hit := _space.intersect_ray(query)
		if hit.is_empty():
			sum += 1.0
		else:
			# Getroffene Flächen werfen etwas Licht zurück, nahe weniger als ferne.
			sum += 0.34 * minf(origin.distance_to(hit.position) / 7.0, 1.0)
	return lerpf(min_sky, 1.0, sum / directions.size())


func _get_wetness(query: PhysicsRayQueryParameters3D, origin: Vector3, normal: Vector3) -> float:
	if normal.y < -0.3:
		return damp
	var open := 0.0
	for offset: Vector3 in [Vector3(0, 40, 0), Vector3(7, 40, 3), Vector3(-5, 40, 6), Vector3(-2, 40, -8)]:
		if not _is_blocked(query, origin, origin + offset):
			open += 0.25
	return lerpf(damp, wet, open)

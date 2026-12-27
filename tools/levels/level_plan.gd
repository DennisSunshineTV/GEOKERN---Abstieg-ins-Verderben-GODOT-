class_name LevelPlan
extends RefCounted
## Gemeinsame Grundlage der neueren Baupläne: legt die Baukästen an, baut die Strecke
## über [LevelRoute] und übergibt am Ende alles dem Baker.

const Surface := LevelGeometry.Surface
const DARK := LevelKit.DARK
const LIGHT := LevelKit.LIGHT
const AMBER := LevelKit.AMBER
const TEAL := LevelKit.TEAL
const RED := LevelKit.RED
const WHITE := LevelKit.WHITE
const YELLOW := LevelKit.YELLOW
const HAZARD := LevelKit.HAZARD
const LAVA := LevelMantle.LAVA
const GOLD := LevelMantle.GOLD
const PLASMA := LevelMantle.PLASMA
## Abstand der Spiegelungsbereiche entlang des Weges.
const PROBE_STEP := 52.0

var g: LevelGeometry
var kit: LevelKit
var works: LevelIndustry
var station: LevelStation
var depths: LevelDepths
var mantle: LevelMantle
var crust: LevelCrust
var labs: LevelLabs
var reactor: LevelReactor
var route: LevelRoute


func _setup(geometry: LevelGeometry, number: int, start: Vector3, base: float) -> void:
	g = geometry
	g.random.seed = number
	kit = LevelKit.new(g)
	works = LevelIndustry.new(g, kit)
	station = LevelStation.new(g, kit, works)
	depths = LevelDepths.new(g)
	mantle = LevelMantle.new(g, kit, works)
	crust = LevelCrust.new(g, kit, works)
	labs = LevelLabs.new(g, kit, works, mantle)
	reactor = LevelReactor.new(g, kit, works, mantle)
	route = LevelRoute.new(g, kit, works, start)
	route.crust = crust
	route.base = base


## Projektion im aktuellen Koordinatensystem.
func _hologram(kind: Hologram.Kind, position: Vector3, yaw := 0.0, size := 1.0) -> void:
	var spot := g.to_world(position)
	route.path.holograms.append(Vector4(spot.x, spot.y, spot.z, yaw + g.get_yaw()))
	route.path.hologram_kinds.append(Vector2(kind, size))


## Stellt die Maschine GEOKERN in den Hintergrund (siehe [GeokernMachine]).
func _place_machine(center: Vector3, size := 1.0) -> void:
	route.path.machine = Vector4(center.x, center.y, center.z, size)


func _finish(baker: LevelBaker) -> void:
	baker.path = route.path
	if baker.lamp_purity >= 1.0:
		baker.lamp_purity = 0.75
	baker.checkpoints = route.checkpoints
	baker.cover_area = Rect2i(0, 0, 1, 1)
	var length := route.path.get_length()
	var last := -INF
	for k in floori(length / 4.0):
		var point := route.path.sample(k * 4.0)
		if point.distance_to(route.path.arena) < route.path.arena_radius + 10.0:
			break
		if k * 4.0 - last >= PROBE_STEP:
			last = k * 4.0
			baker.probes.append([point + Vector3(0, 12, 0), Vector3(64, 46, 64), point.y + 3.0])
	var wide := route.path.arena_radius * 2.0 + 6.0
	baker.probes.append([route.path.arena + Vector3(0, 14, 0), Vector3(wide, 44, wide), route.path.arena.y + 3.0])


## Verteilt Bauten in der Umgebung, mit Abstand zum Weg, zur Arena und untereinander.
## [param build] bekommt den Fußpunkt und den Blick zum Weg.
func _scatter(box: AABB, count: int, clearance: float, spacing: float, build: Callable) -> void:
	var line := PackedVector3Array()
	for k in roundi(route.path.get_length() / 5.0):
		line.append(route.path.sample(k * 5.0))
	var placed: Array[Vector3] = []
	for attempt in count * 30:
		if placed.size() >= count:
			return
		var spot := Vector3(g.random.randf_range(box.position.x, box.end.x), route.base, g.random.randf_range(box.position.z, box.end.z))
		var nearest := Vector3.ZERO
		var distance := INF
		for point in line:
			var d := Vector2(point.x - spot.x, point.z - spot.z).length()
			if d < distance:
				distance = d
				nearest = point
		if distance < clearance or Vector2(spot.x - route.path.arena.x, spot.z - route.path.arena.z).length() < route.path.arena_radius + clearance * 0.8 + 4.0:
			continue
		if route.is_tunnel(Vector3(spot.x, route.position.y, spot.z)):
			continue
		var is_free := true
		for other in placed:
			if other.distance_to(spot) < spacing:
				is_free = false
		if is_free:
			placed.append(spot)
			build.call(spot, atan2(nearest.x - spot.x, nearest.z - spot.z))

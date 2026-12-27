class_name LevelDresser
extends RefCounted
## Lässt ein fertig gebautes Level altern: Geröll und Staubwehen an den Wänden, Steinchen,
## Blech, Papier und Laub auf den Wegen, Bewuchs an feuchten Stellen, hängende Kabel und
## Ranken unter Decken.
##
## Sucht seine Plätze mit Strahlen entlang des Weges und in der Arena, kennt also weder
## Bauplan noch Baukasten. Nichts davon hat eine Kollision. Was mitten im Weg liegt, ist
## flach, größere Haufen liegen nur an Wänden.

const Surface := LevelGeometry.Surface
const Plant := LevelNature.Plant
## Abstand der Suchpunkte entlang des Weges.
const STEP := 1.5
## So weit reicht die Suche zu beiden Seiten.
const REACH := 9.0
const WORLD_LAYER := 1


## Was herumliegt, jeweils als Menge von 0 (nichts) bis etwa 1,5 (viel).
class Style:
	var stones := 1.0
	var stone_tint := Color(0.86, 0.84, 0.80)
	## Flache Wehen aus Staub, Sand oder Asche.
	var drifts := 0.6
	var drift_tint := Color(0.80, 0.74, 0.66)
	var scrap := 0.6
	var paper := 0.4
	var shards := 0.0
	var litter := 0.0
	var plants := 0.0
	var plant_kinds: Array[Plant] = [Plant.GRASS, Plant.FERN, Plant.DRY_GRASS]
	## Efeu und Ranken an Wänden und Kanten.
	var ivy := 0.0
	## Lose Kabel unter Decken.
	var cables := 0.7


var g: LevelGeometry
var kit: LevelKit
var style: Style
var random := RandomNumberGenerator.new()

var _space: PhysicsDirectSpaceState3D
var _path: LevelPath
var _ray := PhysicsRayQueryParameters3D.new()


func _init(geometry: LevelGeometry, space: PhysicsDirectSpaceState3D, path: LevelPath, wanted: Style) -> void:
	g = geometry
	kit = LevelKit.new(g)
	style = wanted
	random.seed = 4711
	_space = space
	_path = path
	_ray.collision_mask = WORLD_LAYER


# --- Vorlagen ----------------------------------------------------------------

## Bergwerk und Baustellen in der Erdkruste.
static func mine() -> Style:
	return Style.new()


## Anlagen, in die noch Wasser und Tageslicht gelangen: Gras, Farn und Ranken.
static func overgrown() -> Style:
	var s := Style.new()
	s.drift_tint = Color(0.62, 0.60, 0.46)
	s.litter = 0.8
	s.plants = 1.0
	s.ivy = 0.9
	return s


## Labore und Stationen: Scherben und Papier statt Fels.
static func station() -> Style:
	var s := Style.new()
	s.stones = 0.5
	s.stone_tint = Color(1.0, 0.98, 0.95)
	s.drifts = 0.35
	s.scrap = 1.0
	s.paper = 1.0
	s.shards = 0.8
	s.cables = 1.2
	return s


## Feuchte Höhlen: Farn, Moos, runde Steine.
static func grotto() -> Style:
	var s := Style.new()
	s.drifts = 0.4
	s.drift_tint = Color(0.52, 0.54, 0.48)
	s.scrap = 0.35
	s.paper = 0.2
	s.plants = 0.5
	s.plant_kinds = [Plant.FERN, Plant.FERN, Plant.GRASS]
	s.ivy = 0.35
	return s


## Erdmantel: Asche, schwarzes Gestein, verzogenes Blech.
static func ash() -> Style:
	var s := Style.new()
	s.stones = 1.3
	s.stone_tint = Color(0.50, 0.47, 0.46)
	s.drifts = 1.0
	s.drift_tint = Color(0.52, 0.49, 0.48)
	s.scrap = 0.8
	s.paper = 0.1
	return s


## Vereiste Anlagen: Schneewehen statt Staub.
static func frost() -> Style:
	var s := Style.new()
	s.stones = 0.5
	s.stone_tint = Color(1.25, 1.32, 1.40)
	s.drifts = 1.3
	s.drift_tint = Color(1.75, 1.82, 1.90)
	s.paper = 0.3
	return s


## Bauten unter freiem Himmel: trockenes Gras in den Fugen, Sand an den Mauern.
static func outpost() -> Style:
	var s := Style.new()
	s.drifts = 0.8
	s.drift_tint = Color(0.78, 0.72, 0.64)
	s.scrap = 0.7
	s.paper = 0.3
	s.plants = 0.35
	s.plant_kinds = [Plant.DRY_GRASS, Plant.DRY_GRASS, Plant.TWIGS]
	return s


# --- Ablauf ------------------------------------------------------------------

func dress() -> void:
	var length := _path.get_length()
	for k in floori(length / STEP):
		var point := _path.sample(k * STEP)
		var along := _path.sample(minf(k * STEP + 0.6, length)) - _path.sample(maxf(k * STEP - 0.6, 0.0))
		along.y = 0.0
		if along.length() < 0.2:
			continue
		var side := along.normalized().cross(Vector3.UP)
		for half: float in [-1.0, 1.0]:
			_scatter_floor(point + side * half * REACH * sqrt(random.randf()), point)
			_follow_wall(point, side * half)
		if k % 3 == 0:
			_hang_below_ceiling(point, side)
	var arena := _path.arena
	for k in roundi(_path.arena_radius * 5.0):
		var spot := arena + LevelGeometry.polar(_path.arena_radius * sqrt(random.randf()), random.randf() * TAU)
		_scatter_floor(spot, arena, _path.arena_radius * 1.5)
	for k in roundi(_path.arena_radius * 1.6):
		_follow_wall(arena, LevelGeometry.polar(1.0, random.randf() * TAU), _path.arena_radius * 1.25)


## Kleinkram auf freiem Boden. [param middle] ist der Punkt, an dem gelaufen wird. Ab
## [param calm] Metern davon dürfen die Dinge größer sein.
func _scatter_floor(spot: Vector3, middle: Vector3, calm := 5.0) -> void:
	var floor_hit := _find_floor(spot + Vector3.UP * 2.2, 3.6)
	if floor_hit.is_empty() or _is_busy(floor_hit.position):
		return
	var p: Vector3 = floor_hit.position
	var away := clampf(Vector2(p.x - middle.x, p.z - middle.z).length() / calm, 0.0, 1.0)
	var choice := random.randf()
	if choice < 0.34 * style.stones:
		_stones(p, random.randi_range(2, 5), 0.45 + away * 0.4, 0.05, lerpf(0.10, 0.22, away))
	choice = random.randf()
	if choice < 0.16 * style.paper:
		_paper(p, random.randi_range(1, 4))
	choice = random.randf()
	if choice < 0.18 * style.scrap:
		_scrap(p, away)
	choice = random.randf()
	if choice < 0.16 * style.shards:
		_shards(p, random.randi_range(3, 8))
	choice = random.randf()
	if choice < 0.30 * style.litter:
		kit.nature.carpet(p, random.randf_range(0.9, 1.8), Plant.LITTER if random.randf() < 0.65 else Plant.CREEPER)
	choice = random.randf()
	if choice < 0.30 * style.plants * away * away:
		_plants(p, 0.7)


## Sucht zur Seite eine Wand oder eine Kante und lagert dort größere Haufen ab.
func _follow_wall(point: Vector3, side: Vector3, reach := REACH) -> void:
	var from := point + Vector3.UP * 0.55
	var hit := _cast(from, from + side * reach)
	if hit.is_empty() or absf(hit.normal.y) > 0.5:
		_grow_over_edge(point, side)
		return
	var outward := Vector3(hit.normal.x, 0, hit.normal.z).normalized()
	var foot := _find_floor(hit.position + outward * 0.35 + Vector3.UP * 0.4, 1.6)
	if foot.is_empty() or _is_busy(foot.position):
		return
	var p: Vector3 = foot.position
	var along := outward.cross(Vector3.UP)
	if random.randf() < 0.42 * style.drifts:
		_drift(p + outward * random.randf_range(-0.2, 0.25), atan2(along.x, along.z))
	if random.randf() < 0.34 * style.stones:
		_stones(p + outward * 0.1, random.randi_range(5, 10), 0.8, 0.08, 0.42)
	if random.randf() < 0.10 * style.stones:
		_slab(p + outward * 0.15, outward)
	if random.randf() < 0.22 * style.scrap:
		_scrap(p + outward * 0.2, 1.0)
	if random.randf() < 0.45 * style.plants:
		_plants(p + outward * random.randf_range(0.0, 0.3), 1.0)
	if random.randf() < 0.30 * style.ivy and _cast(hit.position + outward * 0.6 + Vector3.UP * 2.0, hit.position - outward * 0.5 + Vector3.UP * 2.0):
		var half := along * random.randf_range(0.8, 2.0)
		var base: Vector3 = Vector3(hit.position.x, p.y, hit.position.z) + outward * 0.03
		kit.nature.ivy(base - half, base + half, random.randf_range(1.8, 5.0), outward, 0.75)


## Ranken und lose Kabel über die Kante eines Stegs.
func _grow_over_edge(point: Vector3, side: Vector3) -> void:
	if style.ivy <= 0.0 or random.randf() > 0.14 * style.ivy:
		return
	var last := 0.0
	for k in range(1, 14):
		var spot := point + side * k * 0.5
		var hit := _find_floor(spot + Vector3.UP * 0.5, 1.0)
		if hit.is_empty() or absf(hit.position.y - point.y) > 0.4:
			break
		last = k * 0.5
	if last < 1.0 or last > 6.0:
		return
	# Genaue Kante: vom Leeren zurück gegen die Stirnseite
	var from := point + side * (last + 0.8) + Vector3.DOWN * 0.12
	var edge := _cast(from, from - side * 1.2)
	if edge.is_empty():
		return
	var outward := Vector3(edge.normal.x, 0, edge.normal.z).normalized()
	if outward.length() < 0.5:
		return
	var half := outward.cross(Vector3.UP) * random.randf_range(0.5, 1.3)
	var top: Vector3 = edge.position + Vector3.UP * 0.1
	kit.nature.hang(top - half, top + half, outward, random.randf_range(1.2, 3.2), 0.8)


func _hang_below_ceiling(point: Vector3, side: Vector3) -> void:
	if random.randf() > 0.55 * maxf(style.cables, style.ivy):
		return
	var a := _find_ceiling(point + side * random.randf_range(-3.5, 3.5))
	var b := _find_ceiling(point + LevelGeometry.polar(random.randf_range(1.8, 4.5), random.randf() * TAU))
	if a == Vector3.INF or b == Vector3.INF or absf(a.y - b.y) > 2.5:
		return
	# Kopffreiheit: Nichts hängt tiefer als drei Meter über dem Weg.
	var room := minf(a.y, b.y) - point.y - 3.0
	if room < 0.4:
		return
	if style.cables > 0.0:
		for k in random.randi_range(1, 3):
			var shift := Vector3(random.randf_range(-0.2, 0.2), 0, random.randf_range(-0.2, 0.2))
			kit.cable(a + shift, b - shift, minf(random.randf_range(0.3, 1.5), room), random.randf_range(0.018, 0.045))
	if random.randf() < 0.5 * style.ivy:
		var half := (b - a) * 0.3
		kit.nature.hang(a, a + half, side, minf(random.randf_range(0.8, 2.2), room), 1.0)


# --- Bausteine ---------------------------------------------------------------

func _stones(center: Vector3, count: int, radius: float, smallest: float, largest: float) -> void:
	g.is_detail = true
	for k in count:
		var spot := center + LevelGeometry.polar(radius * random.randf(), random.randf() * TAU)
		var hit := _find_floor(spot + Vector3.UP * 0.5, 0.9)
		if hit.is_empty():
			continue
		var size := lerpf(smallest, largest, pow(random.randf(), 2.2)) * 1.5
		var tone := random.randf_range(0.75, 1.15)
		g.push(hit.position + Vector3.UP * size * 0.14, random.randf() * TAU, random.randf_range(-0.5, 0.5), random.randf_range(-0.5, 0.5))
		g.rock(Vector3.ZERO, Vector3(size, size * random.randf_range(0.5, 0.85), size * random.randf_range(0.7, 1.0)), 900 + random.randi() % 40,
				false, style.stone_tint * tone, Surface.ROCK, 0 if size < 0.30 else 1)
		g.pop()
	g.is_detail = false


## Abgelagerter Staub oder Asche am Fuß einer Wand.
func _drift(position: Vector3, yaw: float) -> void:
	var length := random.randf_range(1.6, 3.8)
	g.is_detail = true
	g.push(position + Vector3.UP * 0.01, yaw)
	g.rock(Vector3.ZERO, Vector3(random.randf_range(0.7, 1.5), random.randf_range(0.10, 0.34), length), 940 + random.randi() % 12, false,
			style.drift_tint * random.randf_range(0.85, 1.05), Surface.ROCK, 1)
	g.pop()
	g.is_detail = false


## Herabgestürzte Platte, lehnt an der Wand.
func _slab(position: Vector3, outward: Vector3) -> void:
	var size := Vector3(random.randf_range(0.7, 1.5), random.randf_range(0.10, 0.18), random.randf_range(0.5, 1.0))
	g.push(position + Vector3.UP * size.z * 0.28, atan2(outward.x, outward.z) + random.randf_range(-0.5, 0.5), random.randf_range(0.5, 1.0), random.randf_range(-0.2, 0.2))
	g.box(Surface.CONCRETE, Vector3.ZERO, size, 0.03, false, LevelKit.LIGHT * random.randf_range(0.5, 0.72))
	g.pop()


func _paper(center: Vector3, count: int) -> void:
	g.is_detail = true
	for k in count:
		var spot := center + LevelGeometry.polar(random.randf() * 0.9, random.randf() * TAU)
		var hit := _find_floor(spot + Vector3.UP * 0.4, 0.7)
		if hit.is_empty():
			continue
		g.push(hit.position + Vector3.UP * 0.008, random.randf() * TAU)
		var h := random.randf_range(0.26, 0.34)
		var lift := random.randf_range(0.0, 0.05)
		var n := Vector3.UP
		var tone := random.randf_range(0.7, 1.15)
		# Die Bekanntmachung füllt nur die Mitte ihres Feldes, daher größer gezeichnet
		g.card(Surface.SIGN, [Vector3(-h, 0, h), Vector3(h, lift, h), Vector3(h, 0, -h), Vector3(-h, lift * 0.5, -h)],
				[n, n, n, n], LevelRuins.get_cell(LevelRuins.Sign.NOTICE), Color(tone, tone, tone * 0.95, 0.0), Color(tone, tone, tone * 0.95, 0.0))
		g.pop()
	g.is_detail = false


## Verbogenes Blech, Rohrstück, Kabelrest oder Dose.
func _scrap(position: Vector3, away: float) -> void:
	g.is_detail = true
	var rust := Color(1.0, 0.95, 0.9) * random.randf_range(0.7, 1.1)
	g.push(position, random.randf() * TAU)
	match random.randi() % 5:
		0:
			var w := lerpf(0.18, 0.5, away * random.randf())
			g.push(Vector3(0, 0.03, 0), 0.0, random.randf_range(-0.10, 0.10), random.randf_range(-0.08, 0.08))
			g.box(Surface.RUST, Vector3.ZERO, Vector3(w * 1.6, 0.012, w), 0.0, false, rust)
			g.box(Surface.RUST, Vector3(w * 0.8, 0.03, 0), Vector3(0.012, 0.07, w), 0.0, false, rust)
			g.pop()
		1:
			var reach := lerpf(0.25, 0.9, away * random.randf())
			g.tube(Surface.RUST, [Vector3(-reach, 0.045, 0), Vector3(reach * 0.3, 0.045, 0.03), Vector3(reach, 0.05 + 0.1 * away, 0.18)], 0.04, 7, rust)
		2:
			var points := PackedVector3Array()
			for k in 9:
				points.append(Vector3(k * 0.16 - 0.6, 0.02, sin(k * 1.1 + position.x) * 0.22))
			g.tube(Surface.STEEL, points, 0.017, 5, Color(0.13, 0.13, 0.14))
		3:
			g.cylinder(Surface.RUST, Vector3(0, 0, 0), 0.05, 0.05, 0.14, 8, false, rust)
			g.push(Vector3(0.22, 0.05, 0.1), 0.0, 0.0, PI * 0.5)
			g.cylinder(Surface.STEEL, Vector3.ZERO, 0.05, 0.05, 0.14, 8, false, LevelKit.LIGHT * 0.6)
			g.pop()
		4:
			for k in 4:
				g.box(Surface.STEEL, Vector3(random.randf_range(-0.3, 0.3), 0.015, random.randf_range(-0.3, 0.3)), Vector3(0.05, 0.03, 0.05), 0.0, false, LevelKit.DARK)
	g.pop()
	g.is_detail = false


func _shards(center: Vector3, count: int) -> void:
	g.is_detail = true
	for k in count:
		var p := center + LevelGeometry.polar(random.randf() * 0.6, random.randf() * TAU) + Vector3.UP * 0.012
		var turn := random.randf() * TAU
		var size := random.randf_range(0.05, 0.19)
		g.triangle(Surface.GLASS, p + LevelGeometry.polar(size, turn), p + LevelGeometry.polar(size * 0.8, turn - 1.7) + Vector3.UP * 0.01,
				p + LevelGeometry.polar(size * 0.6, turn - 3.6), Color(0.9, 1.0, 1.0))
	g.is_detail = false


func _plants(position: Vector3, size: float) -> void:
	g.is_detail = true
	for k in random.randi_range(1, 3):
		var kind: Plant = style.plant_kinds[random.randi() % style.plant_kinds.size()]
		var spot := position + LevelGeometry.polar(random.randf() * 0.5, random.randf() * TAU)
		var tall := size * random.randf_range(0.35, 0.8)
		var bright := random.randf_range(0.8, 1.2)
		kit.nature.plant(kind, spot, Vector2(tall * 1.35, tall), 2, Color(bright, bright, bright * 0.9))
	g.is_detail = false


# --- Suche -------------------------------------------------------------------

func _cast(from: Vector3, to: Vector3) -> Dictionary:
	_ray.from = from
	_ray.to = to
	return _space.intersect_ray(_ray)


func _find_floor(from: Vector3, depth: float) -> Dictionary:
	var hit := _cast(from, from + Vector3.DOWN * depth)
	return hit if hit and hit.normal.y > 0.88 else {}


func _find_ceiling(point: Vector3) -> Vector3:
	var hit := _cast(point + Vector3.UP * 2.0, point + Vector3.UP * 16.0)
	return hit.position if hit and hit.normal.y < -0.8 else Vector3.INF


## Laufbänder und schaltende Bodenplatten bleiben frei.
func _is_busy(p: Vector3) -> bool:
	for k in _path.plates.size():
		var plate := _path.plates[k]
		var reach := maxf(_path.plate_sizes[k].x, _path.plate_sizes[k].y) * 0.6
		if Vector3(plate.x, plate.y, plate.z).distance_to(p) < reach:
			return true
	for k in range(0, _path.belts.size() - 1, 2):
		var nearest := Geometry3D.get_closest_point_to_segment(p, _path.belts[k], _path.belts[k + 1])
		if nearest.distance_to(p) < _path.belt_motion[k / 2].x * 0.6 + 0.3:
			return true
	return false

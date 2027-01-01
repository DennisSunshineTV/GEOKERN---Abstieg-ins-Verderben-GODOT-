class_name LevelNature
extends RefCounted
## Bewuchs aus der gezeichneten Blättertafel (tools/textures/leaf_atlas.gd): Gras, Büsche,
## Efeu, Ranken, Bäume. Nur Efeu an Wänden hält die Spielfigur auf.

const Surface := LevelGeometry.Surface

## Reihenfolge = Felder der Tafel.
enum Plant { GRASS, TALL_GRASS, FLOWERS, FERN, IVY, IVY_LOOSE, STRANDS, STRANDS_LOOSE, BUSH,
		AUTUMN_BUSH, TWIGS, BRANCH, DRY_GRASS, LITTER, NETTLES, CREEPER }

const COLUMNS := 4
## So weit hält Efeu die Figur von der Wand fern.
const IVY_DEPTH := 0.3
const BARK := Color(0.62, 0.52, 0.42)

var g: LevelGeometry
## Eigener Zufall: Neuer Bewuchs verschiebt keine Trümmer und Kisten.
var random := RandomNumberGenerator.new()

var _clumps := FastNoiseLite.new()


func _init(geometry: LevelGeometry) -> void:
	g = geometry
	random.seed = 77
	_clumps.seed = 5
	_clumps.frequency = 0.11
	_clumps.fractal_octaves = 2


## Büschel aus gekreuzten Karten, steht auf [param position].
func plant(kind: Plant, position: Vector3, size: Vector2, cards := 2, tone := Color.WHITE,
		wind := 0.6) -> void:
	g.add_plant(position)
	var yaw := random.randf() * TAU
	for k in cards:
		var side := LevelGeometry.polar(size.x * 0.5, yaw + PI * k / cards)
		var facing := side.normalized().cross(Vector3.UP)
		var up := Vector3.UP * size.y + facing * random.randf_range(-0.14, 0.14) * size.y
		var foot := position + Vector3.DOWN * 0.03 + facing * random.randf_range(-0.12, 0.12) * size.x
		# Normalen nach oben: Gras fängt das Licht des Himmels, nicht das der Seite.
		var n := (Vector3.UP + facing * 0.3).normalized()
		_card(kind, [foot - side, foot + side, foot + side + up, foot - side + up], n, tone * 0.62, tone, wind)


## Wiese in einem Rechteck. [param density] liefert zu (x, z) einen Wert von 0 bis 1.
func meadow(area: Rect2, count: int, density: Callable, height := Callable(), scale := 1.0) -> void:
	g.is_detail = true
	for k in count:
		var x := random.randf_range(area.position.x, area.end.x)
		var z := random.randf_range(area.position.y, area.end.y)
		var amount: float = density.call(x, z)
		var clump := _clumps.get_noise_2d(x * 1.7, z * 1.7) * 0.5 + 0.5
		if random.randf() > amount * smoothstep(0.12, 0.48, clump):
			continue
		var y: float = height.call(x, z) if height.is_valid() else 0.0
		var spot := Vector3(x, y, z)
		var size := scale * random.randf_range(0.55, 1.05) * (0.65 + amount * 0.5)
		var tone := _get_tone()
		var choice := random.randf() + _clumps.get_noise_2d(x * 0.6 + 90.0, z * 0.6) * 0.5
		if choice < 0.42:
			plant(Plant.GRASS, spot, Vector2(size * 1.25, size), 2, tone)
		elif choice < 0.56:
			plant(Plant.DRY_GRASS, spot, Vector2(size * 1.3, size * 1.1), 2, tone)
		elif choice < 0.68:
			plant(Plant.TALL_GRASS, spot, Vector2(size * 1.2, size * 1.35), 2, tone, 0.9)
		elif choice < 0.80:
			plant(Plant.NETTLES, spot, Vector2(size * 1.1, size * 1.05), 2, tone, 0.35)
		elif choice < 0.90:
			plant(Plant.FERN, spot, Vector2(size * 1.35, size * 0.95), 2, tone, 0.3)
		else:
			plant(Plant.FLOWERS, spot, Vector2(size * 1.25, size * 1.25), 2, tone, 0.6)
	g.is_detail = false


## Büschel am Fuß von Mauern und Trümmern.
func tuft(position: Vector3, radius := 0.6, count := 5, scale := 1.0) -> void:
	g.is_detail = true
	for k in count:
		var spot := position + LevelGeometry.polar(radius * sqrt(random.randf()), random.randf() * TAU)
		var size := random.randf_range(0.45, 0.85) * scale
		var kind: Plant = [Plant.GRASS, Plant.GRASS, Plant.DRY_GRASS, Plant.NETTLES, Plant.FERN, Plant.TALL_GRASS][random.randi() % 6]
		plant(kind, spot, Vector2(size * 1.25, size), 2, _get_tone())
	g.is_detail = false


func bush(position: Vector3, size := 2.0, autumn := false) -> void:
	var kind := Plant.AUTUMN_BUSH if autumn else Plant.BUSH
	g.add_plant(position, size * 0.5)
	for k in 7:
		var offset := LevelGeometry.polar(size * random.randf_range(0.05, 0.42), k * 2.4)
		var part := size * random.randf_range(0.62, 0.95)
		var yaw := random.randf() * PI
		var side := LevelGeometry.polar(part * 0.58, yaw)
		var facing := side.normalized().cross(Vector3.UP)
		if facing.dot(offset) < 0.0:
			facing = -facing
			side = -side
		var foot := position + offset + Vector3.DOWN * part * 0.10
		var up := (Vector3.UP + facing * random.randf_range(0.05, 0.45)).normalized() * part
		var n := (Vector3.UP * 0.9 + facing * 0.7).normalized()
		_card(kind, [foot - side, foot + side, foot + side + up, foot - side + up], n, _get_tone() * 0.55, _get_tone(), 0.30)


## Junger Baum, der durch den Beton gebrochen ist. Am Stamm kommt niemand vorbei, durch die
## Zweige schon.
func tree(position: Vector3, height := 7.0, autumn := false) -> void:
	var lean := LevelGeometry.polar(random.randf_range(0.2, 0.9), random.randf() * TAU)
	var trunk := PackedVector3Array()
	for k in 6:
		var t := k / 5.0
		trunk.append(position + Vector3.UP * (height * 0.78 * t - 0.2) + lean * t * t + LevelGeometry.polar(0.10, k * 2.1) * t)
	for k in 5:
		g.tube(Surface.SOIL, [trunk[k], trunk[k + 1]], lerpf(height * 0.024, height * 0.007, k / 5.0), 8, BARK)
	var width := height * 0.044
	g.add_box_solid(position + Vector3.UP * 1.4 + lean * 0.06, Vector3(width, 3.2, width))
	var crown := trunk[5]
	for k in 14:
		var t := random.randf_range(0.38, 1.0)
		var from := trunk[clampi(int(t * 5.0), 0, 4)].lerp(trunk[mini(int(t * 5.0) + 1, 5)], fposmod(t * 5.0, 1.0))
		var reach := height * lerpf(0.50, 0.20, t) * random.randf_range(0.8, 1.2)
		var to := from + LevelGeometry.polar(reach, k * 2.4 + random.randf() * 0.5) + Vector3.UP * reach * random.randf_range(0.25, 0.8)
		g.tube(Surface.SOIL, [from, from.lerp(to, 0.5) + Vector3.UP * reach * 0.06, to], height * 0.0045, 5, BARK)
		for m in 3:
			_leaf_cluster(from.lerp(to, 0.55 + m * 0.25), height * random.randf_range(0.15, 0.25), crown - Vector3.UP * height * 0.25, autumn)


## Überhängender Ast mit Laub von [param from] nach [param to].
func bough(from: Vector3, to: Vector3, size := 1.6, autumn := false) -> void:
	var middle := (from + to) * 0.5 + Vector3.UP * from.distance_to(to) * 0.12
	g.tube(Surface.SOIL, [from, middle, to], from.distance_to(to) * 0.009, 6, BARK)
	for k in 9:
		var t := 0.25 + k * 0.09
		var spot := from.lerp(middle, t * 2.0) if t < 0.5 else middle.lerp(to, t * 2.0 - 1.0)
		_leaf_cluster(spot + LevelGeometry.polar(size * 0.3, k * 2.4), size, from + Vector3.UP * size, autumn)


func _leaf_cluster(center: Vector3, size: float, heart: Vector3, autumn: bool) -> void:
	var outward := (center - heart).normalized()
	for k in 2:
		var side := LevelGeometry.polar(size * 0.5, random.randf() * TAU, random.randf_range(-0.2, 0.2) * size)
		var up := side.cross(LevelGeometry.polar(1.0, random.randf() * TAU, 0.4)).normalized() * size * 0.5
		if up.y < 0.0:
			up = -up
			side = -side
		var kind := Plant.AUTUMN_BUSH if autumn or random.randf() < 0.12 else Plant.BUSH if random.randf() < 0.45 else Plant.BRANCH
		_card(kind, [center - side - up, center + side - up, center + side + up, center - side + up],
				(outward + Vector3.UP * 0.6).normalized(), _get_tone() * 0.8, _get_tone(), 0.55)


## Efeu an einer Wand, von [param from] nach [param to] (Unterkante). [param outward] zeigt
## von der Wand weg. Wächst je nach Stelle verschieden hoch.
func ivy(from: Vector3, to: Vector3, height: float, outward: Vector3, density := 1.0) -> void:
	var length := from.distance_to(to)
	var along := (to - from) / length
	outward = outward.normalized()
	var columns := maxi(1, roundi(length / 0.85))
	var shift := random.randf() * 90.0
	var tops := PackedFloat32Array()
	for c in columns:
		var x := (c + random.randf()) / columns * length
		var reach := height * clampf(_clumps.get_noise_2d(x * 1.6 + shift, shift) * 1.7 + 0.42 + density * 0.12, 0.0, 1.0)
		var rows := roundi(reach / 0.75)
		tops.append(rows * 0.75 + 0.3 if rows > 0 else 0.0)
		for r in rows:
			var t := float(r) / maxi(rows, 1)
			if random.randf() > density * (1.05 - t * 0.55):
				continue
			var size := random.randf_range(1.3, 2.1) * (1.0 - t * 0.25)
			var center := from + along * x + Vector3.UP * (r * 0.75 + 0.3) + outward * random.randf_range(0.04, 0.17)
			var turn := random.randf() * TAU
			var side := (along * cos(turn) + Vector3.UP * sin(turn)) * size * 0.5
			var up := outward.cross(side)
			side += outward * random.randf_range(-0.05, 0.05)
			_card(Plant.IVY if t < 0.55 or random.randf() < 0.4 else Plant.IVY_LOOSE,
					[center - side - up, center + side - up, center + side + up, center - side + up],
					(outward + Vector3.UP * 0.35).normalized(), _get_tone() * 0.9, _get_tone(), 0.10)

	_add_ivy_barriers(from, along, outward, length / columns, tops)


## Ohne Sperre würde die Figur in den Blättern verschwinden. Benachbarte Spalten teilen sich eine.
func _add_ivy_barriers(from: Vector3, along: Vector3, outward: Vector3, step: float, tops: PackedFloat32Array) -> void:
	if absf(along.y) > 0.1 or absf(outward.y) > 0.1:
		return
	var first := 0
	while first < tops.size():
		var last := first
		var top := tops[first]
		while top > 0.0 and last + 1 < tops.size() and tops[last + 1] > 0.0:
			last += 1
			top = maxf(top, tops[last])
		if top > 0.0:
			g.push(from + along * step * (first + last + 1) * 0.5, atan2(outward.x, outward.z))
			g.add_player_barrier(Vector3(0, top * 0.5, IVY_DEPTH * 0.5 - 0.15), Vector3(step * (last - first + 1), top, IVY_DEPTH + 0.3))
			g.pop()
		first = last + 1


## Ranken, die von einer Kante herabhängen, oben mit einem dichten Polster.
func hang(from: Vector3, to: Vector3, outward: Vector3, length := 3.0, density := 1.0) -> void:
	var distance := from.distance_to(to)
	var along := (to - from) / maxf(distance, 0.01)
	outward = outward.normalized()
	var n := (outward + Vector3.UP * 0.4).normalized()
	for k in maxi(1, roundi(distance * density * 1.3)):
		var top := from.lerp(to, random.randf()) + outward * random.randf_range(0.03, 0.22) + Vector3.UP * 0.12
		var reach := length * random.randf_range(0.35, 1.0)
		var width := clampf(reach * 0.75, 0.9, 1.9)
		var side := along * width * 0.5
		var parts := maxi(1, roundi(reach / 2.4))
		for part in parts:
			var high := top + Vector3.DOWN * reach * part / parts + outward * 0.02 * part
			var low := top + Vector3.DOWN * reach * (part + 1.12) / parts + outward * random.randf_range(0.0, 0.12)
			if along.cross(Vector3.UP).dot(outward) < 0.0:
				side = -along * width * 0.5
			_card(Plant.STRANDS if random.randf() < 0.6 else Plant.STRANDS_LOOSE, [low - side, low + side, high + side, high - side],
					n, Color(_get_tone(), 0.5), Color(_get_tone(), 0.04 + 0.4 * part / parts), -1.0)
	for k in maxi(1, roundi(distance * density * 0.8)):
		var center := from.lerp(to, random.randf()) + outward * random.randf_range(-0.1, 0.12) + Vector3.UP * random.randf_range(-0.2, 0.15)
		var size := random.randf_range(0.9, 1.5)
		var side := along * size * 0.5
		var up := (Vector3.UP * 0.75 - outward * random.randf_range(0.1, 0.9)).normalized() * size * 0.5
		if side.cross(up).dot(outward) < 0.0:
			side = -side
		_card(Plant.IVY, [center - side - up, center + side - up, center + side + up, center - side + up], n, _get_tone() * 0.85, _get_tone(), 0.08)


## Laub oder Bodendecker, flach auf dem Boden.
func carpet(position: Vector3, size := 1.6, kind := Plant.CREEPER) -> void:
	var side := LevelGeometry.polar(size * 0.5, random.randf() * TAU)
	var up := Vector3.UP.cross(side)
	var center := position + Vector3.UP * random.randf_range(0.02, 0.05)
	g.is_detail = true
	_card(kind, [center - side - up, center + side - up, center + side + up, center - side + up], Vector3.UP, _get_tone(), _get_tone(), 0.0)
	g.is_detail = false


func _get_tone() -> Color:
	var bright := random.randf_range(0.80, 1.25)
	return Color(bright * random.randf_range(0.95, 1.15), bright, bright * random.randf_range(0.8, 1.0))


## [param wind] unter 0: Die Farben bringen ihre Windstärke im Alpha selbst mit.
func _card(kind: Plant, p: Array[Vector3], normal: Vector3, low: Color, high: Color, wind: float) -> void:
	var cell := Rect2(Vector2(kind % COLUMNS, kind / COLUMNS) / COLUMNS, Vector2.ONE / COLUMNS).grow(-0.002)
	if random.randf() < 0.5:
		cell = Rect2(cell.end.x, cell.position.y, -cell.size.x, cell.size.y)
	if wind >= 0.0:
		low.a = 0.0 if wind > 0.2 else wind
		high.a = wind
	g.card(Surface.LEAVES, p, [normal, normal, normal, normal], cell, low, high)

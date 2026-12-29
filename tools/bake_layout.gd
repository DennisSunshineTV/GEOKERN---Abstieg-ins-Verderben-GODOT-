extends SceneTree
## Verteilt Gegner, Sammelstücke, Fallen und Plattformen in fertigen Levels.
##
## godot --headless --path . --script res://tools/bake_layout.gd -- 1 2 3
## Ohne Angabe: alle Level. Nach jedem Backen eines Levels neu ausführen.

const PLAYER_HEIGHT := 1.9
## So weit darf die Mitte einer Kampfzone höchstens neben dem Weg liegen.
const MAX_ASIDE := 3.5

var _space: PhysicsDirectSpaceState3D
var _path: LevelPath
var _layout: LevelLayout
var _length := 0.0
var _random := RandomNumberGenerator.new()
## Weg in Schritten von einem Meter.
var _way := PackedVector3Array()
var _checkpoints: Array[Transform3D] = []
## Belegte Stellen als x, y, z und Radius.
var _taken: Array[Vector4] = []


func _initialize() -> void:
	_bake.call_deferred(OS.get_cmdline_user_args())


func _bake(arguments: PackedStringArray) -> void:
	var numbers: Array = Array(arguments).map(func(text: String) -> int: return text.to_int())
	if numbers.is_empty():
		numbers = range(1, 51)
	for number: int in numbers:
		if not DirAccess.dir_exists_absolute("res://src/levels/level_%02d" % number):
			continue
		var folder := "res://src/levels/level_%02d/level_%02d" % [number, number]
		var environment: LevelEnvironment = load(folder + "_environment.scn").instantiate()
		root.add_child(environment)
		for k in 3:
			await physics_frame
		_space = environment.get_world_3d().direct_space_state
		_path = load(folder + "_path.tres")
		_checkpoints = environment.checkpoints
		_random.seed = number * 7919
		_layout = LevelLayout.new()
		_taken.clear()
		_plan()
		var error := ResourceSaver.save(_layout, folder + "_layout.tres")
		print("%2d: %d Kämpfe %s, %d Streifen, %d Kerne, %d Leben, %d Daten, %d Kisten, %d Felder, %d Lifte, %d Laser, %d Düsen  %s" % [
				number, _layout.encounters.size(), _layout.encounters.map(func(e: EncounterSpot) -> String: return "%.0f/%d" % [e.radius, e.spawns.size()]),
				_layout.patrols.size(), _layout.cores.size(), _layout.health.size(), _layout.data.size(),
				_layout.crates.size(), _layout.pads.size(), _layout.movers_from.size(), _layout.lasers_from.size(),
				_layout.vents.size(), error_string(error)])
		root.remove_child(environment)
		environment.free()
	quit()


func _plan() -> void:
	_length = _path.get_length()
	_way.clear()
	for step in int(_length):
		var point := _path.sample(step)
		var ground := _floor(point, 1.6, 2.5)
		if not is_nan(ground):
			point.y = ground
		_way.append(point)
	for checkpoint in _checkpoints:
		_take(checkpoint.origin, 3.0)
	for plate in _path.plates:
		_take(Vector3(plate.x, plate.y, plate.z), 3.0)
	for wall in _path.holo_gates:
		_take(Vector3(wall.x, wall.y, wall.z), 3.0)
	for spot in _path.loads:
		_take(Vector3(spot.x, spot.y, spot.z), 3.5)
	_plan_gate()
	_plan_encounters()
	_plan_platforms()
	_plan_lasers()
	_plan_vents()
	_plan_patrols()
	_plan_crates()
	_plan_cores()


# --- Bereiche -----------------------------------------------------------------

func _plan_gate() -> void:
	for step in range(_way.size() - 1, 0, -1):
		if _flat_distance(_way[step], _path.arena) > _path.arena_radius + 0.5:
			var toward := _path.arena - _way[step]
			_layout.gate = Vector4(_way[step].x, _way[step].y, _way[step].z, atan2(toward.x, toward.z) + PI)
			return


func _plan_encounters() -> void:
	for field in _path.fields:
		var center := Vector3(field.x, field.y, field.z)
		var step := _nearest_step(center)
		if field.w < 4.0 or step < 16 or _flat_distance(center, _path.arena) < _path.arena_radius + field.w + 4.0:
			continue
		# Liegt das Feld neben dem Weg, rückt der Kampf heran: Wer dem Weg folgt, muss ihn auslösen.
		var aside := _way[step] - center
		aside.y = 0.0
		center += aside.limit_length(maxf(aside.length() - MAX_ASIDE, 0.0))
		var spot := EncounterSpot.new()
		spot.center = Vector3(center.x, _floor(center, 1.5, 3.0), center.z)
		if is_nan(spot.center.y):
			continue
		# Das Kraftfeld reicht höchstens 13,5 m weit, siehe Encounter.get_reach().
		spot.radius = minf(field.w, 12.0)
		spot.distance = step
		_fill(spot)
		if spot.spawns.size() >= 6:
			_layout.encounters.append(spot)
			_take(spot.center, field.w + 1.5)
	_layout.encounters.sort_custom(func(a: EncounterSpot, b: EncounterSpot) -> bool: return a.distance < b.distance)


## Sucht Stellen für Gegner und Aufbauten.
func _fill(spot: EncounterSpot) -> void:
	for k in 40:
		var out := Vector3.RIGHT.rotated(Vector3.UP, k * 2.39996) * sqrt((k + 0.5) / 40.0) * (spot.radius - 0.6)
		var place := _stand(spot.center + out, 0.55, 1.2)
		if not place.is_equal_approx(Vector3.INF) and _sees(spot.center + Vector3.UP * 1.4, place + Vector3.UP * 1.2):
			spot.spawns.append(place)
	# Aufbauten stehen am Rand, möglichst weit auseinander und nicht auf dem Weg.
	for k in 12:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 12.0) * spot.radius * 0.68
		var place := _stand(spot.center + out, 0.8, 1.0)
		if not place.is_equal_approx(Vector3.INF) and _way_distance(place) > 1.7 \
				and _all_far(spot.posts, place, 3.2):
			spot.posts.append(place)


## Sprungfeld am Weg, darüber eine Plattform mit Datenkern. Bei genug Platz führt eine
## bewegte Plattform zu einer zweiten.
func _plan_platforms() -> void:
	var sections := 3
	for section in sections:
		var from := int(lerpf(14, _length - _path.arena_radius - 12, float(section) / sections))
		var to := int(lerpf(14, _length - _path.arena_radius - 12, float(section + 1) / sections))
		if not _find_platform(from, to, section % 2 == 1):
			# Findet der Abschnitt keine Nische, darf es eine irgendwo am Weg sein.
			if not _find_nook(from, to):
				_find_nook(14, int(_length - _path.arena_radius - 12))
	# Gezählt wird in der Reihenfolge des Wegs, auch wenn ein Abschnitt ausweichen musste.
	var order := Array(_layout.data)
	order.sort_custom(func(a: Vector3, b: Vector3) -> bool: return _nearest_step(a) < _nearest_step(b))
	_layout.data = PackedVector3Array(order)


func _find_platform(from: int, to: int, wants_mover: bool) -> bool:
	var best := {}
	for step in range(from, to, 2):
		for side: float in [-1.0, 1.0]:
			for shift: float in [2.6, 4.0, 5.5]:
				var pad := _stand(_beside(step, side * shift), 1.2, 0.9)
				if pad.is_equal_approx(Vector3.INF) or not _is_free(pad, 2.0) or absf(pad.y - _way[step].y) > 1.0:
					continue
				for turn in 8:
					var away := Vector3.RIGHT.rotated(Vector3.UP, TAU * turn / 8.0)
					var top := pad + away * 5.5 + Vector3.UP * 4.6
					if not _box_is_free(top + Vector3.UP * 1.0, Vector3(4.2, 3.4, 4.2)) \
							or not _box_is_free(pad + away * 2.4 + Vector3.UP * 4.4, Vector3(2.4, 6.4, 2.4)) \
							or not _sees(pad + Vector3.UP * 1.0, pad + Vector3.UP * 7.0):
						continue
					var score := _way_distance(top) + _random.randf() * 3.0
					if score > float(best.get("score", -INF)):
						best = {"score": score, "pad": pad, "top": top, "away": away}
	if best.is_empty():
		return false
	var top: Vector3 = best.top
	_layout.pads.append(best.pad)
	_layout.pad_targets.append(top)
	_take(best.pad, 2.2)
	if wants_mover:
		for turn: float in [0.0, 0.8, -0.8, 1.57, -1.57]:
			var away: Vector3 = (best.away as Vector3).rotated(Vector3.UP, turn)
			var start := top + away * 4.6
			var end := start + away * 7.0 + Vector3.UP * 1.5
			if _box_is_free((start + end) * 0.5 + Vector3.UP, Vector3(3.6, 5.0, 3.6)) and _box_is_free(end + Vector3.UP, Vector3(4.0, 3.6, 4.0)) \
					and _box_is_free(start + Vector3.UP, Vector3(3.6, 3.6, 3.6)):
				_layout.movers_from.append(start)
				_layout.movers_to.append(end)
				_layout.data.append(end + Vector3.UP * 3.0)
				for k in 3:
					_layout.cores.append(top + away * (k - 1.0) * 0.8 + Vector3.UP * 0.9)
				return true
	_layout.data.append(top + Vector3.UP * 1.1)
	for k in 4:
		_layout.cores.append(top + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 4.0 + 0.8) * 1.15 + Vector3.UP * 0.8)
	return true


## Ohne Platz nach oben: Versteck so weit wie möglich abseits des Wegs.
func _find_nook(from: int, to: int) -> bool:
	var best := Vector3.INF
	var best_score := 0.0
	for step in range(from, to, 2):
		for side: float in [-1.0, 1.0]:
			var last := Vector3.INF
			for shift in range(2, 14):
				var place := _stand(_beside(step, side * shift), 0.5, 1.0)
				if place.is_equal_approx(Vector3.INF) or absf(place.y - _way[step].y) > 1.2:
					break
				last = place
			if last.is_equal_approx(Vector3.INF) or not _is_free(last, 1.0):
				continue
			var score := _way_distance(last)
			if score > best_score:
				best_score = score
				best = last
	if best_score <= 0.0:
		return false
	_layout.data.append(best + Vector3.UP * 1.0)
	_take(best, 1.5)
	return true


## Laserschranken quer zum Weg, mit Anlauf davor und dahinter.
func _plan_lasers() -> void:
	var last := -100
	for step in range(20, _way.size() - int(_path.arena_radius) - 10):
		if step - last < 26 or _layout.lasers_from.size() >= 4:
			continue
		if not _is_free(_way[step], 3.5) or not _is_straight(step, 5):
			continue
		var a := _edge(step, -1.0)
		var b := _edge(step, 1.0)
		if a.is_equal_approx(Vector3.INF) or b.is_equal_approx(Vector3.INF) or a.distance_to(b) > 11.0 or a.distance_to(b) < 2.6:
			continue
		_layout.lasers_from.append(a)
		_layout.lasers_to.append(b)
		_take(_way[step], 4.0)
		last = step


## Rand des begehbaren Bodens neben dem Weg.
func _edge(step: int, side: float) -> Vector3:
	var last := Vector3.INF
	for k in range(2, 14):
		var spot := _beside(step, side * k * 0.45)
		var ground := _floor(spot, 0.8, 1.2)
		if is_nan(ground) or absf(ground - _way[step].y) > 0.3 or not _sees(_way[step] + Vector3.UP * 0.6, spot + Vector3.UP * 0.6):
			return last
		last = Vector3(spot.x, ground, spot.z)
	return Vector3.INF


func _plan_vents() -> void:
	var last := -100
	for step in range(26, _way.size() - int(_path.arena_radius) - 10):
		if step - last < 34 or _layout.vents.size() >= 9 or not _is_free(_way[step], 4.0) or not _is_straight(step, 5):
			continue
		var group := PackedVector3Array()
		for k in 3:
			var spot := _stand(_beside(step - 3 + k * 3, 0.9 if k % 2 == 0 else -0.9), 1.0, 0.5)
			if not spot.is_equal_approx(Vector3.INF):
				group.append(spot)
		if group.size() == 3:
			_layout.vents.append_array(group)
			_take(_way[step], 5.0)
			last = step


func _plan_patrols() -> void:
	var last := 0
	for step in range(24, _way.size() - int(_path.arena_radius) - 8):
		if step - last < 24 or not _is_free(_way[step], 7.0) or _layout.patrols.size() >= 6:
			continue
		var spot := _stand(_way[step], 0.6, 1.0)
		var open := 0
		for k in 8:
			if not _stand(spot + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0) * 2.2, 0.5, 0.8).is_equal_approx(Vector3.INF):
				open += 1
		if open >= 5:
			_layout.patrols.append(spot)
			last = step


func _plan_crates() -> void:
	for step in range(10, _way.size() - int(_path.arena_radius) - 6, 3):
		if _layout.crates.size() >= 18:
			break
		if _random.randf() > 0.55:
			continue
		var side := 1.0 if _random.randf() < 0.5 else -1.0
		var last := Vector3.INF
		# So weit an den Rand wie möglich.
		for shift in range(5, 16):
			var place := _stand(_beside(step, side * shift * 0.55), 0.85, 0.9)
			if place.is_equal_approx(Vector3.INF) or absf(place.y - _way[step].y) > 0.6:
				break
			last = place
		if last.is_equal_approx(Vector3.INF) or _way_distance(last) < 2.4 or not _is_clear_of_taken(last, 1.6, true):
			continue
		_layout.crates.append(Vector4(last.x, last.y, last.z, _random.randf_range(-0.3, 0.3)))
		_take(last, 1.3)
	# Lebenskapseln liegen gleichmäßig verteilt am Weg.
	for k in 3:
		var step := int(_length * (0.25 + 0.22 * k))
		for shift: float in [1.6, -1.6, 0.9, 0.0]:
			var place := _stand(_beside(step, shift), 0.4, 0.8)
			if not place.is_equal_approx(Vector3.INF):
				_layout.health.append(place + Vector3.UP * 0.9)
				break


## Reihen auf dem Weg. Über Lücken liegen die Kerne im Bogen und zeigen den Sprung.
func _plan_cores() -> void:
	var step := 8
	while step < _way.size() - int(_path.arena_radius) - 4 and _layout.cores.size() < 90:
		var is_jump := false
		for k in 5:
			var point := _path.sample(step + k * 1.5)
			var ground := _floor(point, 1.6, 1.8)
			if is_nan(ground):
				is_jump = true
				point.y += 1.5
			else:
				point.y = ground + 0.9
			_layout.cores.append(point)
		step += 11 if is_jump else 15
	for spot in _layout.encounters:
		for k in mini(spot.posts.size(), 3):
			_layout.cores.append(spot.posts[k] + Vector3.UP * 0.9)


# --- Messen -------------------------------------------------------------------

## Fester Boden mit Platz für einen Körper. Sonst Vector3.INF.
func _stand(point: Vector3, radius: float, tolerance: float) -> Vector3:
	var ground := _floor(point, tolerance, tolerance)
	if is_nan(ground):
		return Vector3.INF
	var spot := Vector3(point.x, ground, point.z)
	for k in 6:
		var near := _floor(spot + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 6.0) * radius, 0.5, 0.5)
		if is_nan(near) or absf(near - ground) > 0.3:
			return Vector3.INF
	return spot if _box_is_free(spot + Vector3.UP * (0.45 + PLAYER_HEIGHT * 0.5), Vector3(radius * 1.7, PLAYER_HEIGHT, radius * 1.7)) else Vector3.INF


func _floor(point: Vector3, above: float, below: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * above, point + Vector3.DOWN * below, 1)
	var hit := _space.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() and hit.normal.y > 0.8 else NAN


func _sees(from: Vector3, to: Vector3) -> bool:
	return _space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1)).is_empty()


func _box_is_free(center: Vector3, size: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	query.shape = shape
	query.transform.origin = center
	query.collision_mask = 1
	return _space.intersect_shape(query, 1).is_empty()


func _beside(step: int, shift: float) -> Vector3:
	var at := _way[clampi(step, 0, _way.size() - 1)]
	var ahead := _way[mini(step + 2, _way.size() - 1)] - _way[maxi(step - 2, 0)]
	return at + Vector3(-ahead.z, 0, ahead.x).normalized() * shift


func _is_straight(step: int, reach: int) -> bool:
	var before := _way[step] - _way[step - reach]
	var after := _way[mini(step + reach, _way.size() - 1)] - _way[step]
	if before.normalized().dot(after.normalized()) < 0.97:
		return false
	for k in range(-reach, reach + 1):
		if is_nan(_floor(_way[step + k], 0.6, 0.6)) or absf(_way[step + k].y - _way[step].y) > 0.25:
			return false
	return true


func _way_distance(point: Vector3) -> float:
	var best := INF
	for spot in _way:
		if absf(spot.y - point.y) < 6.0:
			best = minf(best, _flat_distance(spot, point))
	return best


func _nearest_step(point: Vector3) -> int:
	var best := 0
	for step in _way.size():
		if _way[step].distance_to(point) < _way[best].distance_to(point):
			best = step
	return best


func _all_far(spots: PackedVector3Array, point: Vector3, distance: float) -> bool:
	for spot in spots:
		if spot.distance_to(point) < distance:
			return false
	return true


func _take(point: Vector3, radius: float) -> void:
	_taken.append(Vector4(point.x, point.y, point.z, radius))


func _is_free(point: Vector3, radius: float) -> bool:
	return _is_clear_of_taken(point, radius, false)


## [param allow_fields] erlaubt Stellen in Kampfflächen, etwa für Kisten als Deckung.
func _is_clear_of_taken(point: Vector3, radius: float, allow_fields: bool) -> bool:
	for item in _taken:
		if allow_fields and item.w > 5.0:
			continue
		if Vector3(item.x, item.y, item.z).distance_to(point) < item.w + radius:
			return false
	return true


static func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

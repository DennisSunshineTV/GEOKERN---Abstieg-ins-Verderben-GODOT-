extends SceneTree
## Leitet für die Level 1 bis 4 und 11 bis 14 den [LevelPath] aus ihrem Laufweg ab. Freie Flächen für
## Kämpfe findet das Werkzeug selbst. Bei allen anderen schreibt
## tools/bake_level.gd den Verlauf.
##
## godot --headless --path . --script res://tools/bake_paths.gd -- 1 2
## Ohne Nummern kommen alle an die Reihe.

const LEVELS := {
	1: {"arena": Vector3(0, 0, -322), "radius": 33.0, "route": [
		Vector3(-2, 0, -20),
		Vector3(-3.5, 0, -36),
		Vector3(-2.5, 0, -54),
		Vector3(1, 0, -75),
		Vector3(0, 0, -90),
		Vector3(0, 0, -122),
		Vector3(4, 0, -133),
		Vector3(9.6, 0, -141.5),
		Vector3(20.8, 4.2, -136.2),
		Vector3(22.6, 4.2, -146.2),
		Vector3(16.1, 4.2, -161.6),
		Vector3(6.9, 4.2, -167.9),
		Vector3(0.3, 4.2, -169),
		Vector3(0, 0, -181),
		Vector3(-0.6, 0, -189),
		Vector3(-0.6, 0, -193.5),
		Vector3(-3, 0, -196),
		Vector3(-3, 0, -201),
		Vector3(-3.2, 0, -207.5),
		Vector3(-1.9, 0, -211.5),
		Vector3(-1.6, 0, -216),
		Vector3(0.4, 0, -218.8),
		Vector3(0.9, 0, -223.5),
		Vector3(2.4, 0, -226),
		Vector3(2.6, 0, -231),
		Vector3(2.4, 0, -235),
		Vector3(2.2, 0, -239.5),
		Vector3(0.8, 0, -242),
		Vector3(0.8, 0, -247),
		Vector3(0, 0, -256),
		Vector3(0, 0, -266),
		Vector3(0, 0, -290),
		Vector3(0, 0, -322),
	]},
	2: {"arena": Vector3(-20, 0, -330), "radius": 33.0, "route": [
		Vector3(-1, 0, 0),
		Vector3(-1.5, 0, -14),
		Vector3(-1, 0, -34),
		Vector3(4.2, 0, -42),
		Vector3(4.2, 0, -56),
		Vector3(1, 0, -70),
		Vector3(5.5, 0, -97),
		Vector3(6, 0, -112),
		Vector3(4, 0, -124),
		Vector3(4, 0, -138),
		Vector3(-8, 0, -142),
		Vector3(-26, 0, -157.6),
		Vector3(-28, 0, -164),
		Vector3(-28, 0, -176.5),
		Vector3(-28, 2.85, -186),
		Vector3(-16, 2.85, -186.1),
		Vector3(-9, 3.3, -186.4),
		Vector3(-5.2, 3.3, -186.3),
		Vector3(0, 3.9, -186.2),
		Vector3(6.5, 3.4, -186),
		Vector3(19.5, 3.4, -187),
		Vector3(20, 3.4, -195),
		Vector3(20, 3.4, -203),
		Vector3(20, 3.4, -207),
		Vector3(20, 0, -216),
		Vector3(18, 0, -226),
		Vector3(4, 0, -231),
		Vector3(-14, 0, -230),
		Vector3(-20, 0, -246),
		Vector3(-20, 0, -262),
		Vector3(-20, 0, -290),
		Vector3(-20, 0, -320),
	]},
	3: {"arena": Vector3(0, -36, -190), "radius": 33.5, "route": [
		Vector3(-7, 0, -8),
		Vector3(-7, 0, -34),
		Vector3(-7.5, 0, -46),
		Vector3(-10.5, 0, -47),
		Vector3(-22.71, -4, -56.94),
		Vector3(-25.66, -4, -60.47),
		Vector3(-28.62, -4, -63.99),
		Vector3(-33.77, -9, -80.34),
		Vector3(-33.37, -9, -84.92),
		Vector3(-32.97, -9, -89.5),
		Vector3(-25.06, -14, -104.71),
		Vector3(-21.53, -14, -107.66),
		Vector3(-18.01, -14, -110.62),
		Vector3(-19.22, -14, -104.9),
		Vector3(-8.84, -15.62, -92.54),
		Vector3(0, -17, -82),
		Vector3(9.61, -18.5, -70.55),
		Vector3(19.22, -20, -59.1),
		Vector3(21.53, -20, -56.34),
		Vector3(25.06, -20, -59.29),
		Vector3(32.97, -25, -74.5),
		Vector3(33.37, -25, -79.08),
		Vector3(33.77, -25, -83.66),
		Vector3(26.94, -31, -102.44),
		Vector3(23.69, -31, -105.69),
		Vector3(20.44, -31, -108.94),
		Vector3(0, -36, -115.5),
		Vector3(0, -36, -124),
		Vector3(0, -36, -148),
		Vector3(0, -36, -180),
	]},
	4: {"arena": Vector3(0, -9, -334), "radius": 30.0, "route": [
		Vector3(7, 0, -4),
		Vector3(5.8, 0, -20),
		Vector3(8.4, 0, -40),
		Vector3(10, 0, -56),
		Vector3(10.6, 0, -66),
		Vector3(10.6, 0, -88),
		Vector3(9.6, 0, -98),
		Vector3(10.6, 0, -106),
		Vector3(6, 0.25, -116),
		Vector3(-1, 0.25, -118.5),
		Vector3(-24, 0.3, -126.6),
		Vector3(-28, 0.3, -131),
		Vector3(-30, 0.3, -144),
		Vector3(-29.5, 0.3, -157),
		Vector3(-25, 0.3, -160),
		Vector3(-12, 0.3, -160),
		Vector3(-6, 0.7, -160.3),
		Vector3(3, 0.7, -160.4),
		Vector3(8, 0.3, -160),
		Vector3(32.5, 0.3, -160),
		Vector3(34.2, 0.3, -166),
		Vector3(33.6, 0.3, -179),
		Vector3(25, -4.5, -183),
		Vector3(14, -9, -184.5),
		Vector3(8, -9, -183),
		Vector3(1, -9, -188),
		Vector3(1, -9, -232),
		Vector3(0, -9, -254),
		Vector3(-1, -9, -268),
		Vector3(0, -9, -292),
		Vector3(0, -9, -306),
		Vector3(0, -9, -325),
	]},
	11: {"arena": Vector3(6, 5, -236), "radius": 33.0, "route": [
		Vector3(-2, 0, 0),
		Vector3(1, 0, -12),
		Vector3(1, 0, -24),
		Vector3(0, 0, -36),
		Vector3(1, 0, -47),
		Vector3(1, 0, -67),
		Vector3(-2, 0, -78),
		Vector3(-1, 0, -104),
		Vector3(8, 0, -108),
		Vector3(8, 0, -115),
		Vector3(-3.6, 5, -115),
		Vector3(-7, 5, -115.6),
		Vector3(-13, 5, -116),
		Vector3(-16, 5, -117.6),
		Vector3(-16, 5, -124),
		Vector3(-16, 5, -134),
		Vector3(-16, 5.4, -140),
		Vector3(-16, 5.4, -150),
		Vector3(-11, 5.3, -150),
		Vector3(-2, 5, -150),
		Vector3(0.3, 5, -155.7),
		Vector3(6, 5, -158),
		Vector3(6, 5.5, -164.3),
		Vector3(6, 5, -171),
		Vector3(6, 5, -182),
		Vector3(6, 5, -205),
		Vector3(6, 5, -220),
	]},
	12: {"arena": Vector3(0, -4, -272), "radius": 33.0, "route": [
		Vector3(0, 0, 0),
		Vector3(-2.5, 0, -4),
		Vector3(-10.6, 1.1, -24),
		Vector3(-12, 1.1, -34),
		Vector3(-9.5, 1.1, -41),
		Vector3(-5.5, 1.2, -43.6),
		Vector3(21.5, 3, -61.5),
		Vector3(25.5, 3, -66),
		Vector3(26, 3, -73),
		Vector3(23.8, -2.8, -90),
		Vector3(20, -3, -98),
		Vector3(10.3, -3.3, -105.9),
		Vector3(3.7, -2.7, -107.9),
		Vector3(-1.2, -3.2, -112.6),
		Vector3(-7.7, -2.8, -114.7),
		Vector3(-14, -3, -121),
		Vector3(-18.2, -3, -132),
		Vector3(-11.6, -0.1, -152.4),
		Vector3(-5, -4, -171),
		Vector3(0, -4, -178),
		Vector3(0, -4, -196),
		Vector3(0, -4, -230),
		Vector3(0, -4, -245),
	]},
	13: {"arena": Vector3(4, 6, -270), "radius": 29.5, "route": [
		Vector3(-14, 0, 0),
		Vector3(-14, 3, -10),
		Vector3(-14, 3, -40),
		Vector3(-14, 3, -66),
		Vector3(-18.3, 3, -76),
		Vector3(-31.3, 3, -95.3),
		Vector3(-27.7, 3, -100),
		Vector3(-27.2, 3, -105.9),
		Vector3(-7.5, 3, -109.4),
		Vector3(-2.1, 3.5, -110.2),
		Vector3(3.5, 3, -110.9),
		Vector3(27.2, 3, -115.8),
		Vector3(27.6, 3, -121.6),
		Vector3(30.9, 3, -126.4),
		Vector3(11.1, 3, -149.6),
		Vector3(14.6, 3, -155.3),
		Vector3(14.1, 3, -162.3),
		Vector3(9.9, 3, -167.3),
		Vector3(4, 3, -169),
		Vector3(4, 3, -179),
		Vector3(4, 6, -188),
		Vector3(4, 6, -198),
		Vector3(4, 6, -235),
		Vector3(4, 6, -250),
	]},
	14: {"arena": Vector3(0, 0, -257), "radius": 33.0, "route": [
		Vector3(0, 0, 0),
		Vector3(0, 0, -20),
		Vector3(-14, 0, -32),
		Vector3(-20, 0, -44),
		Vector3(-20, 4.2, -57),
		Vector3(-20, 4.2, -104),
		Vector3(-19, 4.2, -108),
		Vector3(4.2, 4.2, -122.4),
		Vector3(3, 4.2, -127.5),
		Vector3(5.5, 4.2, -133.2),
		Vector3(12, 4.2, -136),
		Vector3(12, 4.2, -140),
		Vector3(12, 4.7, -145.8),
		Vector3(12, 4.2, -152),
		Vector3(12, 0, -163),
		Vector3(6, 0, -176),
		Vector3(0, 0, -186),
		Vector3(0, 0, -215),
		Vector3(0, 0, -235),
	]},
}
## Abstand der Kampfflächen auf dem Weg.
const FIELD_SPACING := 30.0
const FIELD_RADIUS := Vector2(4.0, 13.0)

var _space: PhysicsDirectSpaceState3D


func _initialize() -> void:
	_bake.call_deferred()


func _bake() -> void:
	var wanted := OS.get_cmdline_user_args()
	for number: int in LEVELS:
		if not wanted.is_empty() and str(number) not in wanted:
			continue
		var folder := "res://src/levels/level_%02d/level_%02d" % [number, number]
		var environment: Node3D = load(folder + "_environment.scn").instantiate()
		root.add_child(environment)
		for k in 3:
			await physics_frame
		_space = environment.get_world_3d().direct_space_state
		var path := _build(LEVELS[number])
		print("%d: %d Punkte, %.0f m, Flächen %s: %s" % [number, path.points.size(), path.get_length(),
				path.fields, error_string(ResourceSaver.save(path, folder + "_path.tres"))])
		root.remove_child(environment)
		environment.free()
	quit()


func _build(source: Dictionary) -> LevelPath:
	var path := LevelPath.new()
	path.arena = source.arena
	path.arena_radius = source.radius
	var height := 0.0
	for spot: Vector3 in source.route:
		# Level 1 kennt keine Höhen: Die Figur bleibt nah an der vorigen.
		var from := maxf(height, spot.y)
		var ground := _find_floor(spot + Vector3.UP * (from - spot.y), 1.6, 9.0)
		height = spot.y if is_nan(ground) else ground
		path.points.append(Vector3(spot.x, height, spot.z))
	path.arena_yaw = 0.0
	path.fields = _find_fields(path)
	return path


## Bewertet jeden Meter des Wegs und nimmt die geräumigsten Stellen mit Abstand.
func _find_fields(path: LevelPath) -> PackedVector4Array:
	var found: Array[Dictionary] = []
	var length := path.get_length() - path.arena_radius - 14.0
	for step in range(18, int(length), 2):
		var on_way := path.sample(step)
		var ahead := path.sample(step + 1.0) - on_way
		var side := Vector3(-ahead.z, 0, ahead.x).normalized()
		for shift: float in [0.0, -3.0, 3.0, -6.0, 6.0]:
			var spot := on_way + side * shift
			var radius := _measure(spot)
			if radius >= FIELD_RADIUS.x:
				found.append({"at": step, "spot": spot, "radius": radius, "score": radius - absf(shift) * 0.25})
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score)
	var chosen: Array[Dictionary] = []
	for item in found:
		if chosen.size() < 6 and chosen.all(func(other: Dictionary) -> bool:
				return absf(other.at - item.at) >= FIELD_SPACING and other.spot.distance_to(item.spot) > other.radius + item.radius + 4.0):
			chosen.append(item)
	chosen.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at < b.at)
	var fields := PackedVector4Array()
	for item in chosen:
		fields.append(Vector4(item.spot.x, _find_floor(item.spot, 1.5, 3.0), item.spot.z, item.radius))
	return fields


## Größter Kreis mit ebenem Boden und ohne Wände. Einzelne Hindernisse sind erlaubt.
func _measure(center: Vector3) -> float:
	var ground := _find_floor(center, 1.5, 3.0)
	if is_nan(ground):
		return 0.0
	center.y = ground
	var radius := 0.0
	var reach := 3.0
	while reach <= FIELD_RADIUS.y:
		var open := 0
		for k in 16:
			var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 16.0) * reach
			var here := _find_floor(center + out, 1.0, 1.5)
			var ray := PhysicsRayQueryParameters3D.create(center + Vector3.UP * 1.2, center + out + Vector3.UP * 1.2, 1)
			if not is_nan(here) and absf(here - ground) < 0.7 and _space.intersect_ray(ray).is_empty():
				open += 1
		if open < 14:
			break
		radius = reach
		reach += 0.5
	return radius


func _find_floor(point: Vector3, above: float, below: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * above, point + Vector3.DOWN * below, 1)
	var hit := _space.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else NAN

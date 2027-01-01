class_name Cinematic
extends Node3D
## Kamera für Zwischensequenzen. Jede Fahrt lässt sich überspringen, außer nach
## dem Finale ([Ending]).

signal skipped

var is_playing := false

var _camera := Camera3D.new()
## Weiches Licht neben der Kamera, beleuchtet nur Figuren.
var _film_light := OmniLight3D.new()
var _is_skipped := false
var _is_skippable := true
var _hold := 0.0


func _ready() -> void:
	_camera.fov = 58.0
	_camera.far = 600.0
	_camera.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_camera)
	_film_light.position = Vector3(-1.6, 1.0, 0.3)
	_film_light.light_color = Color(1.0, 0.93, 0.85)
	_film_light.light_energy = 1.6
	_film_light.light_specular = 0.35
	_film_light.light_cull_mask = 2
	_film_light.omni_range = 26.0
	_film_light.omni_attenuation = 0.6
	_film_light.hide()
	_camera.add_child(_film_light)


func begin(is_skippable := true) -> void:
	_is_skippable = is_skippable
	is_playing = true
	_is_skipped = false
	_hold = 0.25
	var player := Battle.current.player
	player.is_controllable = false
	player.velocity = Vector3(0, player.velocity.y, 0)
	var previous := get_viewport().get_camera_3d()
	if previous:
		_camera.global_transform = previous.global_transform
	_camera.make_current()
	_film_light.show()


## Gibt Kamera und Steuerung an die Figur zurück.
func end() -> void:
	is_playing = false
	var battle := Battle.current
	battle.camera.make_current()
	_film_light.hide()
	if not battle.player.is_down:
		battle.player.is_controllable = true


## Fährt in [param seconds] entlang der Punkte und blickt dabei auf [param look].
## [param look] liefert je Fortschritt von 0 bis 1 einen Blickpunkt.
func fly(points: PackedVector3Array, look: Callable, seconds: float) -> void:
	var time := 0.0
	while time < seconds and not _is_skipped:
		var t := smoothstep(0.0, 1.0, time / seconds)
		_place(_sample(points, t), look.call(t))
		await get_tree().process_frame
		time += get_process_delta_time()
	if not _is_skipped:
		_place(points[-1], look.call(1.0))


## Fährt entlang der Punkte rückwärts auf die Figur zu und blickt dabei durchgehend nach vorn
## auf [param aims]. Endet genau in [param goal], der Ansicht hinter der Figur.
## Von [param anchors] aus, je einem Punkt im Freien, bleibt die Kamera vor Wänden und Decken.
func fly_back(points: PackedVector3Array, anchors: PackedVector3Array, aims: PackedVector3Array,
		goal: Transform3D, seconds: float) -> void:
	var time := 0.0
	var to := _get_angles(-goal.basis.z)
	var room := _measure_room(points, anchors)
	while time < seconds and not _is_skipped:
		var t := smoothstep(0.0, 1.0, time / seconds)
		var spot := t * (room.size() - 1)
		var index := mini(int(spot), room.size() - 2)
		var at := _sample(anchors, t).lerp(_sample(points, t), lerpf(room[index], room[index + 1], spot - index))
		var from := _get_angles(_sample(aims, t) - at)
		# Gedreht wird über Winkel, damit die Ansicht ruhig in die der Figur übergeht.
		var share := smoothstep(0.5, 0.95, t)
		_camera.global_transform = Transform3D(Basis.from_euler(
				Vector3(lerpf(from.x, to.x, share), lerp_angle(from.y, to.y, share), 0.0)), at)
		await get_tree().process_frame
		time += get_process_delta_time()
	if not _is_skipped:
		_camera.global_transform = goal


## Wie weit die Kamera auf ihrer Fahrt vom Weg aus nach oben oder hinten ausweichen kann, als
## Anteil von 0 bis 1. Vor Hindernissen gibt sie früh und weich nach, statt zu springen.
func _measure_room(points: PackedVector3Array, anchors: PackedVector3Array) -> PackedFloat32Array:
	const STEPS := 90
	const REACH := 4
	var space := get_world_3d().direct_space_state
	var raw := PackedFloat32Array()
	for k in STEPS + 1:
		var t := float(k) / STEPS
		var anchor := _sample(anchors, t)
		var at := _sample(points, t)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(anchor, at, 1))
		var length := maxf(anchor.distance_to(at), 0.01)
		raw.append(1.0 if hit.is_empty() else clampf((anchor.distance_to(hit.position) - 0.4) / length, 0.0, 1.0))
	# Erst der engste Wert der Umgebung, dann der Durchschnitt davon.
	var tight := PackedFloat32Array()
	for k in raw.size():
		var least := 1.0
		for near in range(maxi(k - REACH, 0), mini(k + REACH + 1, raw.size())):
			least = minf(least, raw[near])
		tight.append(least)
	var result := PackedFloat32Array()
	for k in tight.size():
		var sum := 0.0
		for near in range(k - REACH, k + REACH + 1):
			sum += tight[clampi(near, 0, tight.size() - 1)]
		result.append(sum / (REACH * 2 + 1))
	return result


static func _get_angles(direction: Vector3) -> Vector2:
	return Vector2(atan2(direction.y, Vector2(direction.x, direction.z).length()), atan2(-direction.x, -direction.z))


## Weicher Übergang zur Kamera der Figur.
func blend_back(seconds := 0.9) -> void:
	var from := _camera.global_transform
	var from_fov := _camera.fov
	var goal := Battle.current.camera
	var time := 0.0
	while time < seconds and not _is_skipped:
		var t := smoothstep(0.0, 1.0, time / seconds)
		_camera.global_transform = from.interpolate_with(goal.global_transform, t)
		_camera.fov = lerpf(from_fov, goal.fov, t)
		await get_tree().process_frame
		time += get_process_delta_time()
	_camera.fov = 58.0


func wait(seconds: float) -> void:
	var time := 0.0
	while time < seconds and not _is_skipped:
		await get_tree().process_frame
		time += get_process_delta_time()


func is_skipped() -> bool:
	return _is_skipped


func _process(delta: float) -> void:
	_hold -= delta


func _unhandled_input(event: InputEvent) -> void:
	if is_playing and _is_skippable and _hold <= 0.0 and (event.is_action_pressed(InputActions.JUMP) or event.is_action_pressed(&"ui_accept")):
		get_viewport().set_input_as_handled()
		_is_skipped = true
		skipped.emit()


func _place(at: Vector3, look: Vector3) -> void:
	# Kameras fahren nicht durch Wände: Vom Blickpunkt aus vor dem Hindernis bleiben.
	var ray := PhysicsRayQueryParameters3D.create(look, at, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and look.distance_to(hit.position) > 3.0:
		at = hit.position + (look - at).normalized() * 0.4
	if at.distance_to(look) > 0.1:
		_camera.look_at_from_position(at, look, Vector3.UP)


## Setzt die Kamera für frei gesteuerte Fahrten ohne Rücksicht auf Wände.
func place(at: Vector3, look: Vector3) -> void:
	_camera.look_at_from_position(at, look, Vector3.UP)


static func _sample(points: PackedVector3Array, t: float) -> Vector3:
	if points.size() == 1:
		return points[0]
	var at := t * (points.size() - 1)
	var k := mini(int(at), points.size() - 2)
	var before := points[maxi(k - 1, 0)]
	var after := points[mini(k + 2, points.size() - 1)]
	return points[k].cubic_interpolate(points[k + 1], before, after, at - k)

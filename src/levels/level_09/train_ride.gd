class_name TrainRide
extends Node3D
## Fahrt des Tiefenexpress: Der Zug steht, der Tunnel zieht vorbei. Stücke, die hinten
## aus dem Bild sind, kommen vorn wieder an.
##
## Der Zug fährt an, sobald der erste Auftrag erledigt ist, und rollt nach dem Bosskampf
## aus. Dazu gehören Funken, vorbeihuschende Lampen, Steinschlag und Fahrgeräusch.

const LENGTH := 60.0
const TOP_SPEED := 27.0
const ACCELERATION := 3.4
const BRAKING := 5.0
## Abstand der Lampen im Tunnel.
const LAMP_STEP := 12.0
const ROCKS := 7
const ROCK_COLOR := Color(0.13, 0.135, 0.15)
const ROCK_PAUSE := Vector2(5.0, 11.0)
const SPARK := preload("res://src/levels/level_09/spark.gdshader")

## Reihenfolge der Stücke von hinten nach vorn. Sie wiederholt sich.
@export var pieces: Array[PackedScene] = []
@export var count := 9
## Hinteres Ende des ersten Stücks.
@export var start := 78.0
## Quellen der Funken an den Rädern.
@export var spark_spots: PackedVector3Array = []
@export var rock_material: Material
@export var rumble: AudioStream

var speed := 0.0

var _level: Level
var _segments: Array[Node3D] = []
var _travel := 0.0
var _is_running := false
var _is_bound := false
var _sparks := ShaderMaterial.new()
var _lamp := OmniLight3D.new()
var _voice := AudioStreamPlayer.new()
var _rocks: Array[MeshInstance3D] = []
var _falls: Array[Vector3] = []
var _next_rock := 6.0


func _ready() -> void:
	# Bewegt sich in _process, zwischen Physikschritten gibt es nichts zu glätten.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_level = get_parent() as Level
	for k in count:
		var piece := pieces[k % pieces.size()].instantiate() as Node3D
		add_child(piece)
		_segments.append(piece)
	_add_sparks()
	_add_rocks()
	_lamp.light_color = Color(0.8, 0.9, 1.0)
	_lamp.omni_range = 17.0
	_lamp.light_cull_mask = 2
	add_child(_lamp)
	if rumble is AudioStreamWAV:
		var loop: AudioStreamWAV = rumble.duplicate()
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_end = int(loop.get_length() * loop.mix_rate)
		_voice.stream = loop
		_voice.bus = &"SFX"
		_voice.volume_db = -60.0
		add_child(_voice)
	_place(0.0)


## Lässt den Zug anfahren. [param at_once] beim Fortsetzen mitten im Level.
func depart(at_once := false) -> void:
	_is_running = true
	if at_once:
		speed = TOP_SPEED
	if _voice.stream and not _voice.playing:
		_voice.play()


func _process(delta: float) -> void:
	if not _is_bound:
		_bind()
	var is_over := _level.director != null and _level.director.stage == LevelDirector.Stage.VICTORY
	var goal := TOP_SPEED if _is_running and not is_over else 0.0
	speed = move_toward(speed, goal, (ACCELERATION if goal > speed else BRAKING) * delta)
	var share := speed / TOP_SPEED
	_sparks.set_shader_parameter(&"strength", share)
	if _voice.playing:
		_voice.volume_db = lerpf(-34.0, -13.0, sqrt(share))
		_voice.pitch_scale = lerpf(0.55, 1.0, share)
	_place(speed * delta)
	_move_rocks(delta)


func _bind() -> void:
	var director := _level.director
	if director == null or director.encounters.is_empty():
		return
	_is_bound = true
	var first := director.encounters[0]
	if first.state == Encounter.State.DONE:
		depart(true)
	else:
		first.finished.connect(func(_encounter: Encounter) -> void: depart())


func _place(step: float) -> void:
	_travel += step
	for k in _segments.size():
		_segments[k].position.z = start - fposmod(k * LENGTH - _travel, count * LENGTH)
	if _level.player:
		# Lampenschein, der über die Figur streicht.
		var pass_by := fposmod(_travel, LAMP_STEP) - LAMP_STEP * 0.5
		_lamp.position = _level.player.global_position + Vector3(4.0, 8.0, pass_by * 1.8)
		_lamp.light_energy = 2.2 * (1.0 - absf(pass_by) / (LAMP_STEP * 0.5))


func _add_sparks() -> void:
	_sparks.shader = SPARK
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = quad
	var each := 12
	for index in spark_spots.size():
		var group := batch.duplicate() as MultiMesh
		group.instance_count = each
		for k in each:
			group.set_instance_transform(k, Transform3D.IDENTITY)
			group.set_instance_custom_data(k, Color(randf(), randf(), randf(), randf()))
		var node := MultiMeshInstance3D.new()
		node.multimesh = group
		node.material_override = _sparks
		node.position = spark_spots[index]
		node.layers = 2
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Die Flugbahn entsteht erst im Shader.
		node.custom_aabb = AABB(Vector3(-6, -6, -4), Vector3(12, 14, 24))
		add_child(node)


func _add_rocks() -> void:
	var ball := _create_rock()
	for k in ROCKS:
		var rock := MeshInstance3D.new()
		rock.mesh = ball
		rock.material_override = rock_material
		rock.layers = 2
		rock.visible = false
		add_child(rock)
		_rocks.append(rock)
		_falls.append(Vector3.ZERO)


## Grobe Kugel, dunkel eingefärbt: Das Felsmaterial nimmt den Farbton aus den Eckpunkten.
func _create_rock() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 1.7
	ball.radial_segments = 7
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(ROCK_COLOR)
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Brocken lösen sich vor dem Zug aus der Decke und schlagen neben ihm ein. Sie treffen
## niemanden, das Deck bleibt immer frei.
func _move_rocks(delta: float) -> void:
	if speed > TOP_SPEED * 0.8 and _level.player:
		_next_rock -= delta
		if _next_rock <= 0.0:
			_next_rock = randf_range(ROCK_PAUSE.x, ROCK_PAUSE.y)
			var side := 1.0 if randf() < 0.5 else -1.0
			for k in ROCKS:
				_rocks[k].visible = true
				_rocks[k].position = Vector3(side * randf_range(11.0, 17.0), randf_range(13.0, 17.0), _level.player.global_position.z - randf_range(38.0, 62.0))
				_rocks[k].scale = Vector3(randf_range(0.5, 1.6), randf_range(0.5, 1.3), randf_range(0.5, 1.6))
				_falls[k] = Vector3(side * randf_range(-0.5, 2.0), randf_range(-2.0, 0.0), 0.0)
			Sound.play(&"explosion", _rocks[0].position, -6.0)
			if Battle.current:
				Battle.current.camera.add_shake(0.22)
	for k in ROCKS:
		var rock := _rocks[k]
		if not rock.visible:
			continue
		_falls[k].y -= 12.0 * delta
		rock.position += (_falls[k] + Vector3(0, 0, speed)) * delta
		rock.rotation += Vector3(1.7, 0.6, 1.1) * delta * (1.0 + k * 0.2)
		if rock.position.y < -26.0:
			rock.visible = false

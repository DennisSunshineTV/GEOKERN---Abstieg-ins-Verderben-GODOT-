class_name MenuStage
extends Node3D
## Bühne hinter dem Hauptmenü: Taven auf einem Felsvorsprung, hinter ihm bricht der
## Erdkern auf. Alle paar Sekunden folgt ein neuer Ausbruch mit Druckwelle.

const EXPLOSION := Vector3(5.6, 3.6, -34.0)
const FIGURE := Vector3(1.72, 0.0, 0.0)
const BURST_PAUSE := Vector2(6.5, 10.0)
const FIRE := Color(1.0, 0.48, 0.16)
const TEXTURES := "res://src/levels/environment/textures/"
const WEAPON := preload("res://src/combat/weapons/models/pulse_rifle.scn")
const Bone := TavenRig.Bone

var _time := 0.0
var _burst := 100.0
var _next_burst := 1.2
var _shake := 0.0
var _gust := 0.0
var _camera := Camera3D.new()
var _model := TavenModel.new()
var _weapon: Node3D
var _pose := TavenPose.new()
var _fire_light := OmniLight3D.new()
var _rim_light := SpotLight3D.new()
var _backdrop := ShaderMaterial.new()
var _debris := ShaderMaterial.new()
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_random.seed = 11
	_add_environment()
	_add_backdrop()
	_add_debris()
	_add_ledge()
	_add_ruins()
	_add_figure()
	_add_lights()
	_add_embers()
	_camera.fov = 34.0
	_camera.far = 160.0
	add_child(_camera)
	_camera.make_current()
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta
	_burst += delta
	if _time > _next_burst:
		_next_burst = _time + randf_range(BURST_PAUSE.x, BURST_PAUSE.y)
		_burst = 0.0
	# Die Welle erreicht die Klippe kurz nach dem Blitz.
	var hit := smoothstep(0.55, 0.85, _burst) * exp(-maxf(_burst - 0.85, 0.0) * 1.1)
	_gust = lerpf(_gust, hit, 1.0 - exp(-7.0 * delta))
	_shake = hit * 0.02
	_backdrop.set_shader_parameter(&"burst", _burst)
	_debris.set_shader_parameter(&"burst", _burst)
	var flicker := 0.9 + 0.07 * sin(_time * 9.1) + 0.05 * sin(_time * 15.7 + 1.0)
	var flash := exp(-_burst * 1.4)
	_fire_light.light_energy = 5.5 * flicker + flash * 9.0
	_rim_light.light_energy = 7.0 * flicker + flash * 9.0
	_pose_figure()
	_move_camera()


## Kurzer Ausbruch auf Wunsch, etwa beim Start einer neuen Kampagne.
func erupt() -> void:
	_next_burst = _time


func _move_camera() -> void:
	var drift := Vector3(sin(_time * 0.13) * 0.16, sin(_time * 0.21) * 0.05, sin(_time * 0.09) * 0.12)
	var jolt := Vector3(sin(_time * 61.0), sin(_time * 53.0 + 1.0), 0.0) * _shake
	_camera.position = Vector3(-0.15, 1.12, 4.7) + drift + jolt
	_camera.look_at(Vector3(0.42, 1.18, 0.0) + jolt * 0.5)


# --- Figur ---------------------------------------------------------------------

func _add_figure() -> void:
	add_child(_model)
	_model.position = FIGURE
	var stage := 0
	if GameSession.progress:
		stage = GameSession.CAMPAIGN.get_chapter_index(GameSession.progress.last_played_level)
	_model.set_modules(maxi(stage, 0))
	_model.set_visibility(1.0)
	_weapon = WEAPON.instantiate()
	_model.add_child(_weapon)


## Breitbeinig, die Waffe quer vor dem Körper, Blick zur Kamera. Der Mantel weht vom
## Feuer weg.
func _pose_figure() -> void:
	var breath := sin(_time * 1.6)
	var sway := sin(_time * 0.5)
	_pose.hips_offset = Vector3(0.018 + 0.01 * sway, -0.045 + breath * 0.003 - _gust * 0.025, 0.0)
	_pose.hips = Vector3(-_gust * 0.05, 0.10, 0.02)
	_pose.spine = Vector3(-0.03 + breath * 0.008 - _gust * 0.05, 0.05, 0.0)
	_pose.chest = Vector3(0.04 + breath * 0.014 - _gust * 0.04, 0.06, 0.0)
	_pose.head = Vector3(-0.02 + _gust * 0.05, -0.36 + sin(_time * 0.31) * 0.12, 0.02 * sway)
	_pose.arm_left = Vector3(0.02, 0.0, 0.2)
	_pose.arm_right = Vector3(0.0, 0.0, 0.2)
	_pose.elbow_left = 0.35
	_pose.elbow_right = 0.35
	_pose.foot_left = Vector3(-0.24, TavenRig.ANKLE_HEIGHT, -0.12)
	_pose.foot_right = Vector3(0.23, TavenRig.ANKLE_HEIGHT, 0.12)
	_model.set_root(PI - 0.08, 0.0, 0.0, 0.0)
	_model.apply_pose(_pose, Vector3.UP)
	var flutter := sin(_time * 3.1) * 0.06 + sin(_time * 5.3 + 0.8) * 0.035
	var wind := 0.22 + 0.08 * sin(_time * 0.7) + _gust * 0.55
	_model.set_coat(-wind * 0.7 + flutter, -wind * 0.9 - flutter, 0.05 + flutter * 0.5, flutter * 1.6 - wind * 0.35, 0.16 + wind * 0.45)
	_model.set_helmet(flutter * 0.4, flutter * 0.5)
	_hold_weapon(breath)


func _hold_weapon(breath: float) -> void:
	var chest := _model.get_bone_global_pose(Bone.CHEST)
	var frame := chest * Transform3D(Basis.from_euler(Vector3(-0.5, 0.95, 0.15)), Vector3(0.13, -0.15 + breath * 0.006, -0.27))
	_weapon.transform = frame
	var hand := frame.basis * Basis(Vector3.RIGHT, 1.25)
	_model.solve_arm(Bone.UPPER_ARM_R, Transform3D(hand, frame.origin + hand.y * WeaponRig.HAND_LENGTH), chest.basis * Vector3(0.75, -1.0, 0.45), 1.0)
	var support := _weapon.get_node(^"%Support") as Node3D
	var palm := frame.basis * Basis.from_euler(Vector3(0.5, 0.35, 1.45))
	_model.solve_arm(Bone.UPPER_ARM_L, Transform3D(palm, frame * support.position + palm.y * WeaponRig.HAND_LENGTH), chest.basis * Vector3(-0.8, -1.0, 0.25), 1.0)


# --- Kulisse -------------------------------------------------------------------

func _add_environment() -> void:
	var authored := Environment.new()
	authored.background_mode = Environment.BG_COLOR
	authored.background_color = Color(0.012, 0.02, 0.03)
	authored.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	authored.ambient_light_color = Color(0.34, 0.50, 0.58)
	authored.ambient_light_energy = 0.55
	authored.tonemap_mode = Environment.TONE_MAPPER_ACES
	authored.tonemap_white = 6.0
	authored.glow_enabled = true
	authored.glow_intensity = 0.6
	authored.glow_bloom = 0.04
	authored.glow_hdr_threshold = 0.95
	var node := WorldEnvironment.new()
	node.environment = authored.duplicate()
	add_child(node)
	var refresh := func() -> void: Graphics.apply_to_environment(node.environment, authored)
	refresh.call()
	Graphics.preset_changed.connect(refresh)
	tree_exiting.connect(func() -> void: Graphics.preset_changed.disconnect(refresh))


func _add_backdrop() -> void:
	var plane := QuadMesh.new()
	plane.size = Vector2(130, 76)
	_backdrop.shader = preload("res://src/ui/main_menu/stage/explosion.gdshader")
	_backdrop.set_shader_parameter(&"noise", _create_noise())
	_backdrop.set_shader_parameter(&"size", plane.size)
	_backdrop.set_shader_parameter(&"radius", 7.4)
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.material_override = _backdrop
	node.position = EXPLOSION
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Eigenes Rauschen: Die komprimierte Textur der Level zeigt so stark vergrößert ihr
## Blockmuster.
func _create_noise() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 21
	noise.frequency = 0.016
	noise.fractal_octaves = 5
	return ImageTexture.create_from_image(noise.get_seamless_image(256, 256))


func _add_debris() -> void:
	_debris.shader = preload("res://src/ui/main_menu/stage/debris.gdshader")
	_add_swarm(_create_rock(), _debris, 90, func(_k: int) -> Color:
		return Color(_random.randf(), _random.randf(), _random.randf(), pow(_random.randf(), 2.5) * 1.5 + 0.12)
	).position = EXPLOSION + Vector3(0, 0, 2.0)


func _add_embers() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/ui/main_menu/stage/ember.gdshader")
	_add_swarm(quad, material, 170, func(_k: int) -> Color:
		return Color(_random.randf(), _random.randf(), _random.randf(), _random.randf())
	).position = Vector3(1.0, 1.6, -1.4)


func _add_swarm(mesh: Mesh, material: Material, count: int, pick: Callable) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = mesh
	batch.instance_count = count
	for k in count:
		batch.set_instance_transform(k, Transform3D.IDENTITY)
		batch.set_instance_custom_data(k, pick.call(k))
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	node.material_override = material
	# Die Bewegung entsteht erst im Shader, deshalb der große Rahmen.
	node.custom_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Kantiger Brocken aus einer verbeulten Kugel.
func _create_rock() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for k in points.size():
		var p := points[k]
		# Gleiche Stelle, gleiche Beule: sonst reißt die Naht auf.
		var bump := sin(p.x * 9.0 + 1.0) * 0.16 + cos(p.y * 11.0) * 0.14 + sin(p.z * 8.0 + 2.0) * 0.16
		points[k] = p * Vector3(1.25, 0.8, 1.0) * (1.0 + bump)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Felsvorsprung unter der Figur, nach hinten bricht er ab.
func _add_ledge() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 4
	noise.frequency = 0.35
	noise.fractal_octaves = 3
	var height := func(x: float, z: float) -> float:
		var from_figure := Vector2(x - FIGURE.x, z - FIGURE.z).length()
		var rough := noise.get_noise_2d(x, z) * 0.55 * smoothstep(0.5, 2.6, from_figure)
		var edge := -1.7 + noise.get_noise_1d(x * 1.7 + 30.0) * 1.8
		return rough - smoothstep(edge, edge - 0.9, z) * 7.0 + smoothstep(2.6, 7.0, absf(x - 1.2)) * 0.45
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var step := 0.24
	for i in 62:
		for j in 38:
			var corners: Array[Vector3] = []
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var x := -6.4 + (i + c.x) * step
				var z := -4.6 + (j + c.y) * step
				corners.append(Vector3(x, height.call(x, z), z))
			for k: int in ([0, 1, 2, 0, 2, 3] if (i + j) % 2 else [0, 1, 3, 1, 2, 3]):
				tool.set_uv(Vector2(corners[k].x, corners[k].z) * 0.4)
				tool.add_vertex(corners[k])
	tool.generate_normals()
	tool.generate_tangents()
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = _create_material("rock", Color(0.36, 0.40, 0.46), 0.4)
	node.layers = 2
	add_child(node)


## Geborstene Bohrtürme als Silhouette vor dem Feuer.
func _add_ruins() -> void:
	var material := _create_material("steel", Color(0.16, 0.17, 0.19), 0.3)
	for part: Array in [
		[Vector3(-3.4, -7.0, -20.0), 17.0, 0.10, 0.5], [Vector3(14.5, -8.0, -23.0), 21.0, -0.24, 0.2],
		[Vector3(-11.5, -9.0, -27.0), 24.0, -0.07, 0.9]]:
		var tower := Node3D.new()
		tower.position = part[0]
		tower.rotation = Vector3(0.05, part[3], part[2])
		add_child(tower)
		_build_tower(tower, part[1], material)


func _build_tower(parent: Node3D, height: float, material: Material) -> void:
	var tool := SurfaceTool.new()
	var floors := roundi(height / 2.4)
	var beam := func(a: Vector3, b: Vector3, width: float) -> void:
		var box := BoxMesh.new()
		box.size = Vector3(width, width, a.distance_to(b))
		var way := (b - a).normalized()
		tool.append_from(box, 0, Transform3D(Basis.looking_at(way, Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT), (a + b) * 0.5))
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in floors:
		var low := lerpf(2.1, 0.7, float(k) / floors)
		var high := lerpf(2.1, 0.7, float(k + 1) / floors)
		var y := height * k / floors
		var top := height * (k + 1) / floors
		for side in 4:
			var a := Basis(Vector3.UP, side * PI * 0.5) * Vector3(1, 0, 1)
			var b := Basis(Vector3.UP, (side + 1) * PI * 0.5) * Vector3(1, 0, 1)
			# Oben fehlen Streben: abgerissen.
			if k == floors - 1 and side > 1:
				continue
			beam.call(a * low + Vector3.UP * y, a * high + Vector3.UP * top, 0.24)
			beam.call(a * low + Vector3.UP * y, b * high + Vector3.UP * top, 0.12)
			beam.call(a * high + Vector3.UP * top, b * high + Vector3.UP * top, 0.14)
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)


func _create_material(texture: String, color: Color, scale_factor: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.albedo_texture = load(TEXTURES + texture + "_albedo.png")
	material.normal_enabled = true
	material.normal_texture = load(TEXTURES + texture + "_normal.png")
	material.roughness = 0.75
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * scale_factor
	return material


func _add_lights() -> void:
	# Feuer von hinten, kühles Licht von vorn links: So hebt sich die Figur ab.
	_fire_light.position = FIGURE + Vector3(1.5, 2.6, -3.4)
	_fire_light.light_color = FIRE
	_fire_light.omni_range = 12.0
	add_child(_fire_light)
	_rim_light.position = FIGURE + Vector3(-2.6, 2.3, -2.6)
	_rim_light.light_color = Color(1.0, 0.58, 0.26)
	_rim_light.spot_range = 9.0
	_rim_light.spot_angle = 38.0
	add_child(_rim_light)
	_rim_light.look_at(FIGURE + Vector3.UP * 1.1)
	var key := SpotLight3D.new()
	key.light_color = Color(0.72, 0.92, 1.0)
	key.light_energy = 5.0
	key.spot_range = 12.0
	key.spot_angle = 30.0
	key.position = FIGURE + Vector3(-2.2, 2.4, 4.6)
	add_child(key)
	key.look_at(FIGURE + Vector3.UP * 1.15)

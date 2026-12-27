class_name MenuStage
extends Node3D
## Bühne hinter dem Hauptmenü: Taven im Gegenlicht vor der zerstörten Stadt, in der Ferne
## schlagen Geschosse ein. Jede Menüseite hat eine eigene Kameraeinstellung.
##
## Die Stadt baut tools/levels/level_menu.gd.

const CITY := preload("res://src/ui/main_menu/stage/menu_city.scn")
const WEAPON := preload("res://src/combat/weapons/models/pulse_rifle.scn")
const NOISE := preload("res://src/levels/environment/textures/noise.png")
const Bone := TavenRig.Bone

## Ebene für alles Bewegliche: Lampen wirken nur dort (siehe LevelBaker).
const FIGURE_LAYER := 2
const FIGURE := Vector3(0.66, 0.0, -3.05)
## Richtung zur Sonne: knapp links der Bildmitte, tief über der Straße.
const SUN := Vector3(-0.085, 0.215, -1.0)
const SUN_COLOR := Color(1.0, 0.76, 0.52)
const DERRICK := Vector3(8.0, 0.0, -176.0)
const DERRICK_HEIGHT := 61.0

## Standort, Blickziel, Öffnungswinkel, Unschärfe. „mission“ steht vor der Figur, dort
## braucht die Seite die ganze Breite.
const VIEWS: Dictionary[StringName, Array] = {
	&"main": [Vector3(0.08, 1.46, -0.98), Vector3(0.03, 1.535, -3.0), 31.5, 4.5],
	&"mission": [Vector3(-0.45, 1.8, -3.5), Vector3(-0.8, 2.25, -6.5), 42.0, 5.0],
	&"workshop": [Vector3(0.0, 1.32, -0.7), Vector3(-0.40, 1.30, -3.05), 34.0, 5.0],
}
const VIEW_SPEED := 3.6

## Einschläge: Ort und Größe.
const TARGETS: Array[Vector4] = [Vector4(-13, 8, -168, 62), Vector4(20, 9, -190, 70), Vector4(-30, 10, -150, 56), Vector4(3, 6, -210, 74), Vector4(31, 12, -170, 52)]
const BLAST_PAUSE := Vector2(3.5, 7.5)

var _time := 0.0
var _blasts: Array[MeshInstance3D] = []
var _ages: Array[float] = []
var _next_blast := 1.4
var _next_target := 0
var _shake := 0.0
var _gust := 0.0
var _view: Array = VIEWS[&"main"].duplicate()
var _goal: Array = VIEWS[&"main"]
var _camera := Camera3D.new()
var _sun := DirectionalLight3D.new()
var _model := TavenModel.new()
var _weapon: Node3D
var _pose := TavenPose.new()
var _flash := OmniLight3D.new()
var _blur := ShaderMaterial.new()
var _film: FilmLook


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	add_child(CITY.instantiate())
	_add_sun()
	_add_environment()
	_add_figure()
	_add_lights()
	_add_smoke()
	_add_blasts()
	_add_tracers()
	_add_beacons()
	_add_air()
	_camera.far = 600.0
	add_child(_camera)
	_camera.make_current()
	_add_blur()
	_add_film()
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta
	if _time > _next_blast:
		_next_blast = _time + randf_range(BLAST_PAUSE.x, BLAST_PAUSE.y)
		_strike()
	var flash := 0.0
	var hit := 0.0
	for k in _blasts.size():
		_ages[k] += delta
		_blasts[k].set_instance_shader_parameter(&"age", _ages[k])
		flash = maxf(flash, exp(-_ages[k] * 3.0))
		# Der Schall kommt deutlich nach dem Blitz an.
		hit = maxf(hit, smoothstep(0.55, 0.75, _ages[k]) * exp(-maxf(_ages[k] - 0.75, 0.0) * 1.6))
	_gust = lerpf(_gust, hit, 1.0 - exp(-5.0 * delta))
	_shake = hit * 0.006
	_flash.light_energy = flash * 2.2
	_pose_figure()
	_move_camera(delta)


## Wechselt die Kameraeinstellung: main, mission oder workshop.
func show_view(view: StringName) -> void:
	_goal = VIEWS[view]


func set_active(is_active: bool) -> void:
	visible = is_active
	_film.visible = is_active


func _strike() -> void:
	var slot := _ages.find(_ages.max())
	var target := TARGETS[_next_target]
	_next_target = (_next_target + 1 + randi() % 3) % TARGETS.size()
	_blasts[slot].position = Vector3(target.x, target.y, target.z)
	_blasts[slot].scale = Vector3.ONE * target.w
	_blasts[slot].set_instance_shader_parameter(&"shift", randf())
	_ages[slot] = 0.0


func _move_camera(delta: float) -> void:
	var weight := 1.0 - exp(-VIEW_SPEED * delta)
	for k in _view.size():
		_view[k] = lerp(_view[k], _goal[k], weight)
	var drift := Vector3(sin(_time * 0.17) * 0.07, sin(_time * 0.23) * 0.025, sin(_time * 0.11) * 0.06)
	var jolt := Vector3(sin(_time * 61.0), sin(_time * 53.0 + 1.0), 0.0) * _shake
	_camera.position = _view[0] + drift + jolt
	_camera.look_at(_view[1] + drift * 0.25 + jolt * 0.4)
	_camera.fov = _view[2]
	_blur.set_shader_parameter(&"strength", _view[3])


# --- Figur ---------------------------------------------------------------------

func _add_figure() -> void:
	add_child(_model)
	_model.position = FIGURE
	var stage := 0
	if GameSession.progress:
		stage = GameSession.CAMPAIGN.get_chapter_index(GameSession.progress.last_played_level)
	_model.set_modules(maxi(stage, 0))
	_model.set_visibility(1.0)
	_model.set_head_detail(6.0)
	_weapon = WEAPON.instantiate()
	_model.add_child(_weapon)


## Breitbeinig, die Waffe quer vor dem Körper, Blick an der Kamera vorbei.
func _pose_figure() -> void:
	var breath := sin(_time * 1.5)
	var sway := sin(_time * 0.45)
	_pose.hips_offset = Vector3(0.018 + 0.008 * sway, -0.045 + breath * 0.003 - _gust * 0.012, 0.0)
	_pose.hips = Vector3(-_gust * 0.03, 0.10, 0.02)
	_pose.spine = Vector3(-0.02 + breath * 0.008 - _gust * 0.03, 0.05, 0.0)
	_pose.chest = Vector3(0.05 + breath * 0.014 - _gust * 0.02, 0.06, 0.0)
	_pose.head = Vector3(0.03 + _gust * 0.03, -0.16 + sin(_time * 0.27) * 0.14, 0.02 * sway)
	_pose.arm_left = Vector3(0.02, 0.0, 0.2)
	_pose.arm_right = Vector3(0.0, 0.0, 0.2)
	_pose.elbow_left = 0.35
	_pose.elbow_right = 0.35
	_pose.foot_left = Vector3(-0.24, TavenRig.ANKLE_HEIGHT, -0.12)
	_pose.foot_right = Vector3(0.23, TavenRig.ANKLE_HEIGHT, 0.12)
	_model.set_root(PI - 0.30, 0.0, 0.0, 0.0)
	_model.apply_pose(_pose, Vector3.UP)
	var flutter := sin(_time * 2.9) * 0.05 + sin(_time * 5.1 + 0.8) * 0.03
	var wind := 0.16 + 0.07 * sin(_time * 0.7) + _gust * 0.4
	_model.set_coat(-wind * 0.7 + flutter, -wind * 0.9 - flutter, 0.05 + flutter * 0.5, flutter * 1.6 - wind * 0.35, 0.12 + wind * 0.4)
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


# --- Licht ---------------------------------------------------------------------

func _add_sun() -> void:
	_sun.light_color = SUN_COLOR
	_sun.light_energy = 2.5
	_sun.shadow_enabled = true
	_sun.shadow_opacity = 0.95
	# Sonst liegt die Grenze der ersten Schattenstufe als gerade Kante quer über der Straße.
	_sun.directional_shadow_blend_splits = true
	# Bei so tiefer Sonne entsteht sonst an der Schattengrenze eine helle Naht.
	_sun.directional_shadow_pancake_size = 150.0
	add_child(_sun)
	_sun.look_at_from_position(Vector3.ZERO, -SUN)


func _add_environment() -> void:
	var sky_material := ShaderMaterial.new()
	sky_material.shader = preload("res://src/levels/environment/shaders/sunset_sky.gdshader")
	sky_material.set_shader_parameter(&"noise_map", NOISE)
	sky_material.set_shader_parameter(&"horizon", Color(0.74, 0.58, 0.46))
	sky_material.set_shader_parameter(&"sun_color", SUN_COLOR)
	sky_material.set_shader_parameter(&"energy", 0.80)
	sky_material.set_shader_parameter(&"cloudiness", 0.68)
	var authored := Environment.new()
	authored.background_mode = Environment.BG_SKY
	authored.sky = Sky.new()
	authored.sky.sky_material = sky_material
	authored.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	authored.sky.radiance_size = Sky.RADIANCE_SIZE_128
	authored.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	authored.ambient_light_color = Color(0.56, 0.62, 0.70)
	authored.ambient_light_energy = 0.95
	authored.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	authored.tonemap_mode = Environment.TONE_MAPPER_ACES
	authored.tonemap_white = 6.0
	# Ohne SSAO: Es würde erst nach der Unschärfe gerechnet und zeichnete dort Sprenkel.
	authored.glow_enabled = true
	authored.glow_intensity = 0.45
	authored.glow_bloom = 0.02
	authored.glow_hdr_threshold = 0.95
	authored.fog_enabled = true
	authored.fog_light_color = Color(0.40, 0.375, 0.355)
	authored.fog_sun_scatter = 0.06
	authored.fog_density = 0.0052
	authored.fog_sky_affect = 0.0
	authored.fog_height = 1.0
	authored.fog_height_density = 0.03
	var node := WorldEnvironment.new()
	node.environment = authored.duplicate()
	add_child(node)
	var refresh := func() -> void:
		Graphics.apply_to_environment(node.environment, authored)
		Graphics.apply_to_sun(_sun)
	refresh.call()
	Graphics.preset_changed.connect(refresh)
	tree_exiting.connect(func() -> void: Graphics.preset_changed.disconnect(refresh))


## Nur für die Figur, wie im Vorbild docs/referenz/taven_rhyl.png: kühler Himmel von links,
## warmer Feuerschein von rechts, dazu ein Licht von schräg oben, das das Gesicht formt.
func _add_lights() -> void:
	_add_spot(Vector3(-1.9, 1.9, -1.0), Color(0.58, 0.86, 1.0), 3.6, 1.45)
	_add_spot(Vector3(2.0, 1.9, -1.0), Color(1.0, 0.70, 0.46), 3.8, 1.40)
	_add_spot(Vector3(0.75, 2.75, 1.9), Color(1.0, 0.86, 0.72), 1.9, 1.45)
	_share_shadow_map()
	_flash.light_color = Color(1.0, 0.55, 0.22)
	_flash.omni_range = 7.0
	_flash.light_cull_mask = FIGURE_LAYER
	_flash.position = FIGURE + Vector3(-1.2, 2.2, -2.4)
	add_child(_flash)


## Gibt jeder der drei Lampen ein ganzes Viertel der Schattenkarte statt nur eines Sechzehntels.
## Sonst sind die Schatten im Gesicht klobig. Die Level erhalten ihre Aufteilung zurück.
func _share_shadow_map() -> void:
	var view := get_viewport()
	var before: Array[Viewport.PositionalShadowAtlasQuadrantSubdiv] = []
	for quadrant in 3:
		before.append(view.get_positional_shadow_atlas_quadrant_subdiv(quadrant))
		view.set_positional_shadow_atlas_quadrant_subdiv(quadrant, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	tree_exiting.connect(func() -> void:
		for quadrant in 3:
			view.set_positional_shadow_atlas_quadrant_subdiv(quadrant, before[quadrant]))


func _add_spot(offset: Vector3, color: Color, energy: float, aim: float) -> void:
	var light := SpotLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.spot_range = 7.0
	# Eng auf den Oberkörper gerichtet, damit die Schatten im Gesicht fein bleiben
	light.spot_angle = 23.0
	light.shadow_blur = 1.6
	light.light_cull_mask = FIGURE_LAYER
	# Ohne Schatten schiene das Gegenlicht durch den Kopf bis auf die Nase.
	light.shadow_enabled = true
	light.shadow_bias = 0.02
	light.shadow_normal_bias = 0.6
	add_child(light)
	light.look_at_from_position(FIGURE + offset, FIGURE + Vector3.UP * aim)


# --- Rauch, Einschläge, Luft ---------------------------------------------------

func _add_quad(shader: Shader, priority := 0) -> MeshInstance3D:
	var quad := QuadMesh.new()
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(&"noise_map", NOISE)
	material.render_priority = priority
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Die Form entsteht erst im Shader.
	node.custom_aabb = AABB(Vector3.ONE * -2.0, Vector3.ONE * 4.0)
	add_child(node)
	return node


func _add_smoke() -> void:
	# Ort, Breite, Höhe, Dunst, Glut, Neigung
	for s: Array in [[Vector3(-16, 0, -172), 62.0, 74.0, 0.42, 1.2, 0.42], [Vector3(25, 0, -200), 78.0, 92.0, 0.52, 0.8, 0.36], [Vector3(-46, 0, -200), 70.0, 80.0, 0.55, 0.5, 0.40], [Vector3(50, 0, -150), 58.0, 66.0, 0.45, 0.6, 0.38]]:
		var node := _add_quad(preload("res://src/ui/main_menu/stage/smoke.gdshader"), -2)
		node.position = s[0]
		node.scale = Vector3(s[1], s[2], 1.0)
		node.set_instance_shader_parameter(&"shift", s[0].x * 0.137)
		node.set_instance_shader_parameter(&"haze", s[3])
		node.set_instance_shader_parameter(&"heat", s[4])
		node.set_instance_shader_parameter(&"lean", s[5])


func _add_blasts() -> void:
	for k in 3:
		_blasts.append(_add_quad(preload("res://src/ui/main_menu/stage/blast.gdshader"), -1))
		_ages.append(100.0 + k)


func _add_tracers() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 8
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = QuadMesh.new()
	batch.instance_count = 42
	for k in batch.instance_count:
		# Sechs Salven zu je sieben Schuss
		var salvo := k / 7
		var from := Vector3([-38.0, 14.0, 34.0, -12.0, 52.0, -60.0][salvo], 6.0, -190.0)
		var aim := Basis.from_euler(Vector3(0.62 + salvo * 0.05, [-0.5, 0.35, 0.7, -0.2, 0.5, -0.8][salvo], 0)) * Basis.from_euler(Vector3(random.randf_range(-0.03, 0.03), random.randf_range(-0.03, 0.03), 0))
		batch.set_instance_transform(k, Transform3D(aim, from))
		batch.set_instance_custom_data(k, Color(salvo * 0.171 + (k % 7) * 0.012, random.randf_range(0.6, 1.0), 0, 0))
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/ui/main_menu/stage/tracer.gdshader")
	node.material_override = material
	node.custom_aabb = AABB(Vector3(-200, 0, -400), Vector3(400, 200, 400))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Rote Warnlichter am Bohrturm.
func _add_beacons() -> void:
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(3.0, 0.35, 0.15)
	glow.disable_fog = true
	for height: float in [22.0, 42.0, DERRICK_HEIGHT]:
		var bulb := SphereMesh.new()
		bulb.radius = 0.55
		bulb.height = 1.1
		var node := MeshInstance3D.new()
		node.mesh = bulb
		node.material_override = glow
		node.position = DERRICK + Vector3.UP * height
		add_child(node)
		var pulse := node.create_tween().set_loops()
		pulse.tween_property(node, ^"scale", Vector3.ONE * 0.05, 0.5).set_delay(0.7)
		pulse.tween_property(node, ^"scale", Vector3.ONE, 0.12).set_delay(0.7)


func _add_air() -> void:
	var dust := Motes.new()
	dust.count = 450
	dust.color = Color(1.0, 0.78, 0.5)
	dust.opacity = 0.55
	dust.size = 0.012
	dust.drift = Vector3(0.28, 0.05, 0.12)
	add_child(dust)
	var birds := MeshInstance3D.new()
	birds.set_script(preload("res://src/levels/environment/birds.gd"))
	birds.position = Vector3(-14, 34, -120)
	add_child(birds)


func _add_blur() -> void:
	_blur.shader = preload("res://src/ui/main_menu/stage/focus_blur.gdshader")
	# Vor allem Durchsichtigen, damit Rauch und Staub nicht verschwinden.
	_blur.render_priority = -10
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = _blur
	node.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_camera.add_child(node)


func _add_film() -> void:
	var look := FilmLookSettings.new()
	look.shafts = 0.30
	look.shadow_tint = Color(0.455, 0.50, 0.545)
	look.light_tint = Color(0.53, 0.50, 0.46)
	look.contrast = 1.04
	look.vignette = 0.42
	look.grain = 0.035
	_film = FilmLook.create(look, _sun)
	add_child(_film)
	# Hinter die Bedienelemente des Menüs.
	_film.layer = -1

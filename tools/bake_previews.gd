extends SceneTree
## Fotografiert die Level für die Vorschaubilder im Hauptmenü. Neu aufnehmen, wenn sich
## die Grafik eines Levels geändert hat, danach --import.
##
## godot --path . --resolution 1280x720 --script res://tools/bake_previews.gd -- 1 2 3
## (braucht ein Fenster, ohne Nummern kommen alle gebauten Level an die Reihe)
## Mit dem Zusatz "bosses" entstehen stattdessen die Bilder der Bosse für die Bossauswahl,
## mit "weapons" die freigestellten Bilder der Waffen für die Seite „Waffen“ ([WeaponCard]).

const TARGET := "res://src/campaign/previews/level_%02d.jpg"
const BOSS_TARGET := "res://src/campaign/previews/boss_%02d.jpg"
const WEAPON_TARGET := "res://src/campaign/previews/weapon_%s.png"
const SIZE := Vector2i(960, 540)
## Doppelt so groß wie auf der Karte. Aufgenommen wird noch einmal doppelt so groß.
const WEAPON_SIZE := Vector2i(600, 260)
## Blick auf die linke Seite, etwas von vorn und von oben, in Grad.
const WEAPON_VIEW := Vector2(-11.0, 24.0)
const QUALITY := 0.86
## Standpunkt je Level: Meter auf dem Laufweg, Drehung in Grad, Höhe. Sonst START.
const START := Vector3(4.0, 0.0, 0.4)
## Hier steht der Boss im Bild, von der Mitte aus gemessen (1 = Rand): rechts oben. Links und
## unten liegt im Menü die Schrift.
const BOSS_PLACE := Vector2(0.39, 0.42)
## So viel von Höhe und Breite des Bilds füllt er höchstens.
const BOSS_SHARE := 0.5
const BOSS_FOV := 46.0
## Näher heran an Bosse, die nur teilweise zu sehen sind.
const BOSS_ZOOM: Dictionary[int, float] = {13: 0.8}
## Fester Standpunkt für Bosse, die sich über die ganze Arena spannen: Abstand zur Mitte und
## Höhe über dem Boden in Metern. Im Blick liegt dann ihre Schwachstelle.
const BOSS_STAND: Dictionary[int, Vector2] = {7: Vector2(19.0, 2.2)}
const BOSS_STAND_FOV := 64.0
const VIEWS: Dictionary[int, Vector3] = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var session: Node = root.get_node(^"GameSession")
	if "weapons" in OS.get_cmdline_user_args():
		for weapon: Resource in load("res://src/player/player_combat.gd").WEAPONS:
			await _photograph_weapon(weapon)
		quit()
		return
	var numbers: Array[int] = []
	var has_bosses := "bosses" in OS.get_cmdline_user_args()
	for argument in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			numbers.append(argument.to_int())
	if numbers.is_empty():
		for chapter: Resource in session.CAMPAIGN.chapters:
			for level: Resource in chapter.levels:
				if level.is_built():
					numbers.append(level.number)
	for number in numbers:
		session.current_level = number
		if has_bosses:
			await _photograph_boss(number)
		else:
			await _photograph(number)
	quit()


func _photograph(number: int) -> void:
	var level: Node = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	root.add_child(level)
	for k in 6:
		await process_frame
	var director: Node = level.director
	for k in 400:
		if director == null or director.stage != 0:
			break
		director.cinematic._is_skipped = true
		await process_frame
	# Alle Anzeigen ausblenden, nur die Bildstimmung bleibt.
	for layer: CanvasLayer in root.find_children("*", "CanvasLayer", true, false):
		layer.visible = layer is FilmLook
	var view: Vector3 = VIEWS.get(number, START)
	var path: LevelPath = level.path
	var from := path.sample(view.x) + Vector3.UP * (2.0 + view.z)
	var toward := path.sample(view.x + 12.0) + Vector3.UP * 2.6 - from
	level.player.teleport(Transform3D(Basis.IDENTITY, path.sample(view.x) + Vector3.UP * 0.2))
	level.player.model.visible = false
	var camera := Camera3D.new()
	camera.fov = 62.0
	camera.far = 600.0
	root.add_child(camera)
	camera.global_position = from
	camera.look_at(from + toward.rotated(Vector3.UP, deg_to_rad(view.y)))
	await _save(camera, TARGET % number)
	level.queue_free()
	await process_frame
	await process_frame


## Der Boss steht in seiner Arena und blickt zum Eingang, also zur Kamera.
func _photograph_boss(number: int) -> void:
	var session: Node = root.get_node(^"GameSession")
	session.is_boss_fight = true
	# Erst hier laden: Beim Start des Werkzeugs fehlen die Autoloads noch.
	session.progress = load("res://src/core/save/save_data.gd").new()
	var level: Node = load("res://src/levels/level_%02d/level_%02d.tscn" % [number, number]).instantiate()
	root.add_child(level)
	level.player.model.visible = false
	var director: Node = level.director
	director._spawn_boss()
	# Der Boss baut sich erst sichtbar auf.
	await create_timer(2.5).timeout
	for layer: CanvasLayer in root.find_children("*", "CanvasLayer", true, false):
		layer.visible = layer is FilmLook
	var boss: Node3D = director.boss
	var box := AABB(boss.get_aim_position(), Vector3.ZERO)
	for mesh: MeshInstance3D in boss.model.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree():
			box = box.merge(mesh.global_transform * mesh.get_aabb())
	# Was unter dem Boden steckt, zählt nicht mit.
	var hidden := maxf(level.path.arena.y - box.position.y, 0.0)
	box = AABB(box.position + Vector3.UP * hidden, box.size - Vector3.UP * hidden)
	var gate: Vector4 = director.layout.gate
	var entrance: Vector3 = (Vector3(gate.x, 0, gate.z) - level.path.arena) * Vector3(1, 0, 1)
	var camera := Camera3D.new()
	camera.fov = BOSS_FOV
	camera.far = 600.0
	root.add_child(camera)
	var half := tan(deg_to_rad(camera.fov * 0.5))
	var width := Vector2(box.size.x, box.size.z).length() * 0.8
	var gap: float = maxf(box.size.y / (2.0 * half * BOSS_SHARE), width / (2.0 * half * 1.78 * BOSS_SHARE)) + width * 0.22
	# Nicht weiter weg als bis kurz vor den Rand der Arena.
	var room: float = level.path.arena_radius - 2.0 + (boss.global_position - level.path.arena).length()
	gap = clampf(gap * BOSS_ZOOM.get(number, 1.0), 6.0, room)
	var center := box.get_center()
	var spot: Vector3 = center + entrance.normalized().rotated(Vector3.UP, 0.42) * gap
	spot.y = maxf(center.y, level.path.arena.y + 1.6)
	if BOSS_STAND.has(number):
		var stand: Vector2 = BOSS_STAND[number]
		camera.fov = BOSS_STAND_FOV
		half = tan(deg_to_rad(camera.fov * 0.5))
		center = boss.get_aim_position()
		spot = level.path.arena + entrance.normalized().rotated(Vector3.UP, 0.2) * stand.x + Vector3.UP * stand.y
	camera.global_position = spot
	camera.look_at(center)
	camera.rotate_y(atan(half * 1.78 * BOSS_PLACE.x))
	camera.rotate_object_local(Vector3.RIGHT, -atan(half * BOSS_PLACE.y))
	# Dasselbe weiche Licht wie in den Zwischensequenzen.
	var light := OmniLight3D.new()
	light.position = Vector3(-3.0, 2.5, 0.0)
	light.light_color = Color(1.0, 0.93, 0.85)
	light.light_energy = 6.0
	light.light_cull_mask = 2
	light.omni_range = gap * 2.5
	light.omni_attenuation = 0.5
	camera.add_child(light)
	await _save(camera, BOSS_TARGET % number)
	level.queue_free()
	await process_frame
	await process_frame


func _save(camera: Camera3D, target: String) -> void:
	for k in 24:
		camera.current = true
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	print("%s: %s" % [target, error_string(image.save_jpg(target, QUALITY))])
	camera.free()


## Die Waffe allein vor durchsichtigem Grund, Mündung links, wie im Fotostudio beleuchtet.
func _photograph_weapon(weapon: Resource) -> void:
	var studio := SubViewport.new()
	studio.own_world_3d = true
	studio.transparent_bg = true
	studio.size = WEAPON_SIZE * 2
	studio.msaa_3d = Viewport.MSAA_8X
	studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(studio)
	var model: Node3D = weapon.model.instantiate()
	studio.add_child(model)
	_light_studio(studio, weapon.color)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.basis = Basis.from_euler(Vector3(deg_to_rad(WEAPON_VIEW.x), deg_to_rad(-90.0 - WEAPON_VIEW.y), 0.0))
	studio.add_child(camera)
	# Genau so groß, dass die Waffe das Bild füllt.
	var box := Rect2()
	var has_box := false
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for corner in 8:
			var point: Vector3 = mesh.global_transform * mesh.get_aabb().get_endpoint(corner) * camera.basis
			box = box.expand(Vector2(point.x, point.y)) if has_box else Rect2(point.x, point.y, 0, 0)
			has_box = true
	var ratio := float(WEAPON_SIZE.x) / WEAPON_SIZE.y
	camera.size = maxf(box.size.y, box.size.x / ratio) * 1.04
	var middle := box.get_center()
	camera.position = camera.basis * Vector3(middle.x, middle.y, 3.0)
	for k in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := studio.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	image.resize(WEAPON_SIZE.x, WEAPON_SIZE.y, Image.INTERPOLATE_LANCZOS)
	var target := WEAPON_TARGET % weapon.id
	print("%s: %s" % [target, error_string(image.save_png(target))])
	studio.queue_free()


## Warmes Hauptlicht von vorn oben, kühles Gegenlicht, dazu ein Streiflicht in Waffenfarbe.
func _light_studio(studio: SubViewport, color: Color) -> void:
	for setup: Array in [[Vector3(-38, -60, 0), Color(1.0, 0.94, 0.86), 2.4], [Vector3(-12, -150, 0), Color(0.6, 0.75, 1.0), 0.9], [Vector3(-50, 90, 0), color.lerp(Color.WHITE, 0.35), 1.8]]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = setup[0]
		lamp.light_color = setup[1]
		lamp.light_energy = setup[2]
		studio.add_child(lamp)
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.75, 0.8, 0.88)
	sky.sky_horizon_color = Color(0.42, 0.44, 0.48)
	sky.ground_horizon_color = Color(0.2, 0.2, 0.22)
	sky.ground_bottom_color = Color(0.06, 0.06, 0.07)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.sky = Sky.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.ambient_light_energy = 0.8
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = environment
	studio.add_child(world)

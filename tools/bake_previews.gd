extends SceneTree
## Fotografiert die Level für die Vorschaubilder im Hauptmenü. Neu aufnehmen, wenn sich
## die Grafik eines Levels geändert hat, danach --import.
##
## godot --path . --resolution 1280x720 --script res://tools/bake_previews.gd -- 1 2 3
## (braucht ein Fenster, ohne Nummern kommen alle gebauten Level an die Reihe)

const TARGET := "res://src/campaign/previews/level_%02d.jpg"
const SIZE := Vector2i(960, 540)
const QUALITY := 0.86
## Standpunkt je Level: Meter auf dem Laufweg, Drehung in Grad, Höhe. Sonst START.
const START := Vector3(4.0, 0.0, 0.4)
const VIEWS: Dictionary[int, Vector3] = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var session: Node = root.get_node(^"GameSession")
	var numbers: Array[int] = []
	for argument in OS.get_cmdline_user_args():
		numbers.append(argument.to_int())
	if numbers.is_empty():
		for chapter: Resource in session.CAMPAIGN.chapters:
			for level: Resource in chapter.levels:
				if level.is_built():
					numbers.append(level.number)
	for number in numbers:
		session.current_level = number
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
	for k in 24:
		camera.current = true
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	print("%s: %s" % [TARGET % number, error_string(image.save_jpg(TARGET % number, QUALITY))])
	camera.free()
	level.queue_free()
	await process_frame
	await process_frame

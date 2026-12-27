extends SceneTree
## Malt die Texturen für Tavens Kopf nach src/player/model/: Hautfarbe mit Rauheit im
## Alphakanal, Neigung der Haut, Haarsträhnen und Augapfel.
##
## Braucht ein Fenster, weil die Grafikkarte rechnet:
## godot --path . --script res://tools/bake_face.gd
## Einzelne Texturen: … -- face_albedo eye
## Danach einmal importieren: godot --headless --path . --import

const OUTPUT := "res://src/player/model/"
const MAPS: Dictionary[String, int] = {"face_albedo": 0, "face_relief": 1, "hair_strands": 2, "eye": 3}
const SIZES: Dictionary[String, int] = {"face_albedo": 1024, "face_relief": 1024, "hair_strands": 1024, "eye": 256}
## So viele Felder je Seite, damit die Grafikkarte je Bild wenig zu tun hat.
const TILES := 8
const TILE_SIZE := 256
## Raster, in dem die Form vermessen wird.
const GRID := Vector2i(320, 264)

var _viewport := SubViewport.new()
var _material := ShaderMaterial.new()


func _initialize() -> void:
	_bake.call_deferred()


func _bake() -> void:
	_viewport.size = Vector2i.ONE * TILE_SIZE
	_viewport.disable_3d = true
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	var rect := ColorRect.new()
	rect.size = Vector2.ONE * TILE_SIZE
	_material.shader = load("res://tools/textures/face_map.gdshader")
	var wanted := OS.get_cmdline_user_args()
	if wanted.is_empty() or wanted.has("face_albedo") or wanted.has("face_relief"):
		_measure()
	_material.set_shader_parameter(&"extent", Vector2(TavenFace.MAP_ANGLE * 2.0 * TavenFace.SIDE_REACH, TavenFace.MAP_TO - TavenFace.MAP_FROM))
	_material.set_shader_parameter(&"lowest", TavenFace.MAP_FROM)
	_material.set_shader_parameter(&"ear_spot", _to_vector(TavenFace.EAR_SPOT))
	_material.set_shader_parameter(&"neck_spot", _to_vector(TavenFace.NECK_SPOT))
	rect.material = _material
	_viewport.add_child(rect)
	for file in MAPS:
		if wanted.is_empty() or wanted.has(file):
			await _paint(file)
	quit()


func _to_vector(rect: Rect2) -> Vector4:
	return Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y)


## Überträgt die Form auf drei Bilder, siehe die Uniforms in face_map.gdshader.
func _measure() -> void:
	var lines := []
	lines.resize(GRID.y)
	var trace := func(row: int) -> void:
		lines[row] = _measure_line(lerpf(TavenFace.MAP_TO, TavenFace.MAP_FROM, (row + 0.5) / GRID.y))
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(trace, GRID.y))
	var names: Array[StringName] = [&"form_map", &"depth_map", &"way_map"]
	for index in names.size():
		var image := Image.create_empty(GRID.x, GRID.y, false, Image.FORMAT_RGBAF)
		for row in GRID.y:
			for column in GRID.x:
				image.set_pixel(column, row, lines[row][index][column])
		_material.set_shader_parameter(names[index], ImageTexture.create_from_image(image))


func _measure_line(row: float) -> Array[PackedColorArray]:
	const NEAR := 4.0
	var form := PackedColorArray()
	var depth := PackedColorArray()
	var ways := PackedColorArray()
	for column in GRID.x:
		var angle := ((column + 0.5) / GRID.x * 2.0 - 1.0) * TavenFace.MAP_ANGLE
		var spot := TavenFace.point(row, angle)
		var normal := TavenHeadForm.get_normal(spot)
		var bend := (TavenHeadForm.distance(spot - normal * NEAR) + NEAR + TavenHeadForm.distance(spot + normal * NEAR) - NEAR) / NEAR
		form.append(Color(spot.x, spot.y, spot.y - TavenHair.get_hairline(atan2(spot.x, spot.z)), TavenFace.get_beard(spot, angle)))
		depth.append(Color(TavenHeadForm.get_openness(spot, normal), bend, TavenFace.get_brow(spot), spot.z))
		var beard := TavenFace.get_beard_way(spot, angle)
		var brow := TavenFace.get_brow_way(spot)
		ways.append(Color(beard.x, beard.y, brow.x, brow.y))
	return [form, depth, ways]


func _paint(file: String) -> void:
	_material.set_shader_parameter(&"map", MAPS[file])
	var size: int = SIZES[file]
	var tiles := 2 if size < 1024 else TILES
	var sheet := Image.create_empty(TILE_SIZE * tiles, TILE_SIZE * tiles, false, Image.FORMAT_RGBA8)
	for k in tiles * tiles:
		var cell := Vector2i(k % tiles, k / tiles)
		_material.set_shader_parameter(&"tile", Vector4(cell.x, cell.y, 1.0, 1.0) / tiles)
		for i in 2:
			await RenderingServer.frame_post_draw
		sheet.blit_rect(_viewport.get_texture().get_image(), Rect2i(Vector2i.ZERO, Vector2i.ONE * TILE_SIZE), cell * TILE_SIZE)
	if sheet.get_width() != size:
		sheet.resize(size, size, Image.INTERPOLATE_LANCZOS)
	print("%s: %s" % [file, error_string(sheet.save_png(OUTPUT + file + ".png"))])

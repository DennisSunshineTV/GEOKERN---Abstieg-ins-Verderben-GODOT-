extends SceneTree
## Berechnet alle Oberflächentexturen nach src/levels/environment/textures/.
##
## Braucht ein Fenster, weil die Grafikkarte rechnet:
## godot --path . --script res://tools/bake_textures.gd
## Nur eine Oberfläche: Namen anhängen, zum Beispiel -- armor
## Danach einmal importieren: godot --headless --path . --import

const OUTPUT := "res://src/levels/environment/textures/"
const SHADER := preload("res://tools/textures/surfaces.gdshader")
## Reihenfolge = "kind" im Shader. Wert = Kantenlänge einer Kachel in Metern.
const KINDS: Dictionary[String, float] = {
	"concrete": 4.0, "steel": 2.0, "plates": 4.0, "grate": 1.0, "rock": 6.0, "asphalt": 4.0,
	"armor": 5.0, "hull": 1.6, "fabric": 0.5, "soil": 4.0, "rust": 2.0,
}
## Kantenlänge in Pixeln, sonst 2048.
const SIZES: Dictionary[String, int] = {"grate": 1024, "steel": 1024, "hull": 1024, "fabric": 512}
## Ohne eigene Rauheit: Ihre Farbkanäle tragen Werte für Figuren und Maschinen.
const DETAIL_ONLY: Array[String] = ["hull", "fabric"]
const MAPS: Array[String] = ["albedo", "normal", "orm"]
## Gezeichnete Bildertafeln: Farbe und Deckkraft, doppelt so groß gezeichnet wie gespeichert.
const ATLASES: Dictionary[String, String] = {
	"leaves": "res://tools/textures/leaf_atlas.gd", "signs": "res://tools/textures/sign_atlas.gd",
	"screens": "res://tools/textures/screen_atlas.gd",
}
const ATLAS_SIZE := 2048
## Nur Helligkeit, ohne eigene Deckkraft.
const GRAY_ATLASES: Array[String] = ["screens"]

var _viewport := SubViewport.new()
var _material := ShaderMaterial.new()


func _initialize() -> void:
	_bake.call_deferred()


func _bake() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.transparent_bg = true
	_viewport.disable_3d = true
	root.add_child(_viewport)
	var rect := ColorRect.new()
	rect.material = _material
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_viewport.add_child(rect)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var only := OS.get_cmdline_user_args()
	for kind: String in KINDS:
		if not only.is_empty() and kind not in only:
			continue
		for map in 2 if kind in DETAIL_ONLY else MAPS.size():
			await _render(KINDS.keys().find(kind), map, KINDS[kind], SIZES.get(kind, 2048), "%s_%s" % [kind, MAPS[map]])
	if only.is_empty() or "noise" in only:
		await _render(KINDS.size(), 0, 1.0, 512, "noise")
	rect.queue_free()
	for atlas: String in ATLASES:
		if only.is_empty() or atlas in only:
			await _draw_atlas(atlas)
	quit()


func _draw_atlas(file: String) -> void:
	_viewport.size = Vector2i.ONE * ATLAS_SIZE * 2
	_viewport.transparent_bg = false
	var images: Array[Image] = []
	for is_mask: bool in [false, true]:
		var backdrop := ColorRect.new()
		backdrop.color = Color.BLACK
		backdrop.size = Vector2.ONE * ATLAS_SIZE * 2
		_viewport.add_child(backdrop)
		var drawing: Node2D = load(ATLASES[file]).new()
		drawing.mask = is_mask
		_viewport.add_child(drawing)
		for i in 3:
			await RenderingServer.frame_post_draw
		var image := _viewport.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		image.resize(ATLAS_SIZE, ATLAS_SIZE, Image.INTERPOLATE_LANCZOS)
		images.append(image)
		backdrop.free()
		drawing.free()
	if file in GRAY_ATLASES:
		images[0].convert(Image.FORMAT_L8)
		print("%s: %s" % [file, error_string(images[0].save_png(OUTPUT + file + ".png"))])
		return
	var colors := images[0].get_data()
	var cover := images[1].get_data()
	var pixels := PackedByteArray()
	pixels.resize(ATLAS_SIZE * ATLAS_SIZE * 4)
	for k in ATLAS_SIZE * ATLAS_SIZE:
		pixels[k * 4] = colors[k * 3]
		pixels[k * 4 + 1] = colors[k * 3 + 1]
		pixels[k * 4 + 2] = colors[k * 3 + 2]
		pixels[k * 4 + 3] = cover[k * 3]
	var result := Image.create_from_data(ATLAS_SIZE, ATLAS_SIZE, false, Image.FORMAT_RGBA8, pixels)
	print("%s: %s" % [file, error_string(result.save_png(OUTPUT + file + ".png"))])


func _render(kind: int, map: int, meters: float, size: int, file: String) -> void:
	_viewport.size = Vector2i(size, size)
	# Als feste Werte eingesetzt, damit die Grafikkarte nur diese eine Oberfläche übersetzt.
	# Alle zusammen sind für den Compatibility-Renderer zu viel.
	var shader := Shader.new()
	shader.code = SHADER.code.replace("uniform int kind;", "const int kind = %d;" % kind) \
			.replace("uniform int map;", "const int map = %d;" % map)
	_material.shader = shader
	_material.set_shader_parameter("meters", meters)
	_material.set_shader_parameter("size", float(size))
	for i in 2:
		await RenderingServer.frame_post_draw
	var image := _viewport.get_texture().get_image()
	var error := image.save_png(OUTPUT + file + ".png")
	print("%s: %s" % [file, error_string(error)])

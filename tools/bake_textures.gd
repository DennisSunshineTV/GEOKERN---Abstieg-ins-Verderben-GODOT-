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
	"concrete": 4.0, "steel": 2.0, "plates": 4.0, "grate": 1.0, "rock": 4.0, "asphalt": 4.0,
	"armor": 5.0,
}
const MAPS: Array[String] = ["albedo", "normal", "orm"]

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
	_material.shader = SHADER
	rect.material = _material
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_viewport.add_child(rect)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var only := OS.get_cmdline_user_args()
	for kind: String in KINDS:
		if not only.is_empty() and kind not in only:
			continue
		for map in MAPS.size():
			await _render(KINDS.keys().find(kind), map, KINDS[kind], 1024, "%s_%s" % [kind, MAPS[map]])
	if only.is_empty() or "noise" in only:
		await _render(KINDS.size(), 0, 1.0, 512, "noise")
	quit()


func _render(kind: int, map: int, meters: float, size: int, file: String) -> void:
	_viewport.size = Vector2i(size, size)
	_material.set_shader_parameter("kind", kind)
	_material.set_shader_parameter("map", map)
	_material.set_shader_parameter("meters", meters)
	_material.set_shader_parameter("size", float(size))
	for i in 2:
		await RenderingServer.frame_post_draw
	var image := _viewport.get_texture().get_image()
	var error := image.save_png(OUTPUT + file + ".png")
	print("%s: %s" % [file, error_string(error)])

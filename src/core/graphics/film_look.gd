class_name FilmLook
extends CanvasLayer
## Bildstimmung eines Levels: Sonnenstrahlen, Farbton, Kontrast, Vignette, Korn.
##
## Liegt über der 3D-Szene und unter allen Anzeigen. Das Level legt die Werte über eine
## [FilmLookSettings] fest, der Sonnenstand kommt vom Licht des Levels.

const SHADER := preload("res://src/core/graphics/film_look.gdshader")
const LAYER := 1

var settings: FilmLookSettings
var sun: DirectionalLight3D

var _material := ShaderMaterial.new()


static func create(look: FilmLookSettings, light: DirectionalLight3D) -> FilmLook:
	var film := FilmLook.new()
	film.settings = look
	film.sun = light
	return film


func _ready() -> void:
	layer = LAYER
	_material.shader = SHADER
	for key: StringName in [&"shaft_color", &"shadow_tint", &"light_tint", &"contrast", &"vignette",
			&"grain", &"sharpness"]:
		_material.set_shader_parameter(key, settings.get(key))
	var rect := ColorRect.new()
	rect.material = _material
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"shafts", _get_shafts())


## Stärke der Strahlen. Null, sobald die Sonne weit außerhalb des Bildes steht.
func _get_shafts() -> float:
	var camera := get_viewport().get_camera_3d()
	if camera == null or sun == null or settings.shafts <= 0.0:
		return 0.0
	var toward := sun.global_basis.z
	var facing := -camera.global_basis.z.dot(toward)
	if facing < 0.15:
		return 0.0
	var spot := camera.unproject_position(camera.global_position + toward * 100.0)
	_material.set_shader_parameter(&"sun_position", spot / Vector2(get_viewport().get_visible_rect().size))
	return settings.shafts * smoothstep(0.15, 0.75, facing)

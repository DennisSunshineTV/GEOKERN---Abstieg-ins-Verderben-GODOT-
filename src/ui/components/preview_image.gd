class_name PreviewImage
extends TextureRect
## Levelbild mit dunklem Verlauf für die Schrift. Neue Bilder blenden weich über.

const FADE_TIME := 0.22

var _old := TextureRect.new()
var _motion: Tween


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	_setup(self)
	_setup(_old)
	_old.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_old)
	_old.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func show_picture(picture: Texture2D, animated := true) -> void:
	if _motion:
		_motion.kill()
	_old.texture = texture if animated else null
	_old.modulate.a = 1.0
	texture = picture
	_motion = create_tween()
	_motion.tween_property(_old, ^"modulate:a", 0.0, FADE_TIME)


## Dunkler Verlauf über dem Bild, [param from] und [param to] als Anteil der Fläche.
func add_shade(from: Vector2, to: Vector2, strength := 0.9) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(UiPalette.INK, strength))
	gradient.set_color(1, Color(UiPalette.INK, 0.0))
	var fill := GradientTexture2D.new()
	fill.gradient = gradient
	fill.width = 128
	fill.height = 128
	fill.fill_from = from
	fill.fill_to = to
	var shade := TextureRect.new()
	shade.texture = fill
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _setup(target: TextureRect) -> void:
	target.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	target.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	target.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

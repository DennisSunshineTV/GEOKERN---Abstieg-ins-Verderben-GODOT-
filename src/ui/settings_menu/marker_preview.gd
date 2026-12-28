class_name MarkerPreview
extends HudDrawing
## Zeigt die Zielmarke in der eingestellten Größe. Im Spiel liegt sie meist genau hinter dem Menü.

const HEIGHT := 130.0


func _ready() -> void:
	super()
	custom_minimum_size.y = HEIGHT
	Settings.changed.connect(func(key: StringName) -> void:
		if key == Settings.MARKER_SIZE:
			queue_redraw())


func _draw() -> void:
	_draw_target(Vector2(size.x * 0.5, 50.0), "47 m")

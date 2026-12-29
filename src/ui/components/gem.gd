class_name Gem
extends RefCounted
## Geschliffener Kristall als Zeichen der Sammelstücke, in Menüs und in der Anzeige im Level.
## Das Licht kommt von links oben.

## Halbe Breite im Verhältnis zur halben Höhe.
const WIDTH := 0.86


## [param width] macht den Kristall schmaler, siehe [constant UiPalette.SHARD_WIDTH].
static func draw(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width := WIDTH) -> void:
	var top := center + Vector2(0, -radius)
	var right := center + Vector2(radius * width, 0)
	var bottom := center + Vector2(0, radius)
	var left := center + Vector2(-radius * width, 0)
	for k in 3:
		_draw_shape(canvas, center, radius + 6.0 - k * 1.5, width, Color(color, color.a * 0.09))
	_draw_shape(canvas, center + Vector2(0, 1), radius + 2.0, width, Color(UiPalette.INK, 0.6 * color.a))
	# Der Grat liegt etwas links der Mitte, sonst wirkt der Schliff wie ein Schachbrett.
	var ridge := center + Vector2(-radius * width * 0.12, -radius * 0.1)
	canvas.draw_colored_polygon([top, ridge, left], color.lightened(0.5))
	canvas.draw_colored_polygon([top, right, ridge], color.lightened(0.12))
	canvas.draw_colored_polygon([left, ridge, bottom], color.darkened(0.08))
	canvas.draw_colored_polygon([ridge, right, bottom], color.darkened(0.26))


static func _draw_shape(canvas: CanvasItem, center: Vector2, radius: float, width: float, color: Color) -> void:
	canvas.draw_colored_polygon([center + Vector2(0, -radius), center + Vector2(radius * width, 0),
			center + Vector2(0, radius), center + Vector2(-radius * width, 0)], color)

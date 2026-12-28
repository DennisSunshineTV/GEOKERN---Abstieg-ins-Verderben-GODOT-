class_name WeaponIcons
extends RefCounted
## Umrisse der Waffen für die Anzeige, Mündung links. Je Waffe eine Liste einfacher Flächen
## in einem Feld von [constant SIZE] Bildpunkten.

const SIZE := Vector2(132, 40)

static var _shapes: Dictionary[StringName, Array] = {
	&"pulse_rifle": [
		_box(0, 13, 9, 8), _box(9, 15, 26, 4),
		[Vector2(32, 11), Vector2(66, 9), Vector2(66, 24), Vector2(36, 24)],
		[Vector2(66, 8), Vector2(101, 8), Vector2(105, 21), Vector2(66, 24)],
		_box(70, 1, 20, 5), _box(75, 6, 4, 3),
		[Vector2(70, 25), Vector2(82, 24), Vector2(79, 39), Vector2(67, 39)],
		[Vector2(90, 23), Vector2(99, 22), Vector2(104, 37), Vector2(95, 38)],
		[Vector2(103, 9), Vector2(132, 11), Vector2(132, 28), Vector2(124, 28), Vector2(107, 20)],
	],
	&"shotgun": [
		_box(0, 9, 76, 4), _box(2, 6, 3, 3), _box(8, 15, 66, 4),
		[Vector2(28, 14), Vector2(62, 14), Vector2(62, 24), Vector2(31, 24)],
		[Vector2(74, 6), Vector2(100, 6), Vector2(105, 13), Vector2(101, 23), Vector2(74, 23)],
		[Vector2(91, 23), Vector2(100, 21), Vector2(108, 36), Vector2(98, 38)],
		[Vector2(103, 10), Vector2(132, 15), Vector2(132, 32), Vector2(125, 32), Vector2(103, 19)],
	],
	&"scattergun": [
		_box(0, 9, 62, 5), _box(0, 16, 62, 5), _box(20, 14, 30, 13),
		[Vector2(62, 7), Vector2(92, 7), Vector2(98, 14), Vector2(96, 24), Vector2(62, 24)],
		[Vector2(84, 24), Vector2(94, 24), Vector2(101, 38), Vector2(91, 38)],
		[Vector2(98, 11), Vector2(132, 17), Vector2(132, 32), Vector2(99, 21)],
	],
	&"plasma_thrower": [
		[Vector2(0, 4), Vector2(12, 8), Vector2(12, 24), Vector2(0, 28)],
		_box(14, 7, 48, 18), _box(20, 3, 5, 26), _box(32, 3, 5, 26), _box(44, 3, 5, 26),
		[Vector2(64, 6), Vector2(104, 6), Vector2(110, 14), Vector2(106, 24), Vector2(64, 24)],
		[Vector2(62, 27), Vector2(82, 27), Vector2(86, 32), Vector2(82, 38), Vector2(62, 38), Vector2(58, 32)],
		[Vector2(92, 24), Vector2(101, 24), Vector2(106, 38), Vector2(97, 38)], _box(110, 10, 22, 5),
		_box(126, 10, 6, 18),
	],
	&"arc_caster": [
		[Vector2(0, 7), Vector2(44, 5), Vector2(44, 10), Vector2(4, 11)],
		[Vector2(0, 25), Vector2(4, 21), Vector2(44, 22), Vector2(44, 27)],
		_box(18, 11, 4, 10), _box(28, 10, 4, 12), _box(38, 10, 4, 12),
		[Vector2(46, 4), Vector2(98, 6), Vector2(104, 14), Vector2(98, 26), Vector2(46, 28)],
		[Vector2(86, 26), Vector2(95, 26), Vector2(101, 39), Vector2(92, 39)],
		[Vector2(104, 10), Vector2(132, 12), Vector2(132, 27), Vector2(104, 20)],
	],
	&"lance": [
		_box(0, 10, 76, 4), _box(0, 17, 76, 4), _box(14, 14, 4, 3), _box(34, 14, 4, 3), _box(54, 14, 4, 3),
		[Vector2(76, 7), Vector2(106, 7), Vector2(110, 14), Vector2(106, 24), Vector2(70, 24)],
		_box(74, 0, 26, 5), [Vector2(30, 21), Vector2(33, 21), Vector2(26, 36), Vector2(23, 36)],
		[Vector2(92, 24), Vector2(100, 24), Vector2(105, 37), Vector2(97, 37)],
		[Vector2(110, 9), Vector2(132, 9), Vector2(132, 28), Vector2(125, 28), Vector2(110, 18)],
	],
}


## Zeichnet das Symbol mit der linken oberen Ecke bei [param at].
static func draw(canvas: CanvasItem, id: StringName, at: Vector2, color: Color) -> void:
	for shape: PackedVector2Array in _shapes.get(id, []):
		canvas.draw_colored_polygon(Transform2D(0.0, at) * shape, color)


static func _box(x: float, y: float, width: float, height: float) -> PackedVector2Array:
	return [Vector2(x, y), Vector2(x + width, y), Vector2(x + width, y + height), Vector2(x, y + height)]

class_name CameraProbe
extends RefCounted
## Findet heraus, wie weit die Kamera von der Figur entfernt stehen darf.
##
## Eine Kugel tastet den Weg ab. Ein Fächer aus Fühlern links und rechts davon sieht
## Wände, bevor sie die Sicht verdecken, sodass die Kamera rechtzeitig und weich
## heranrückt. Schmale Säulen erkennt er daran, dass beide Seiten daneben frei sind.

const RADIUS := 0.22
const WORLD_LAYER := 1
## Winkel zwischen zwei Fühlern und Anzahl je Seite.
const FAN_STEP := 0.21
const FAN_SIDE := 4
## Wie stark der Treffer eines Fühlers die Entfernung begrenzt, von innen nach außen.
## Die äußeren ohne Gewicht dienen nur dazu, Säulen von Wänden zu unterscheiden.
const WHISKER_WEIGHTS: Array[float] = [0.75, 0.4]
## Trifft ein Hindernis höchstens so viele benachbarte Fühler, gilt es als Säule.
const PILLAR_WIDTH := 2
## So lange darf eine Säule die Figur verdecken, bevor die Kamera doch heranrückt.
const PILLAR_PATIENCE := 0.45

## Größte Entfernung ohne Durchdringung.
var hard_limit := 0.0
## Empfohlene Entfernung, die nahende Wände schon berücksichtigt.
var soft_limit := 0.0
## -1 bis 1: Seite mit mehr Platz. Positiv = die Kamera sollte nach links drehen.
var free_side := 0.0

var _hidden_time := 0.0
var _query := PhysicsShapeQueryParameters3D.new()


func _init() -> void:
	var sphere := SphereShape3D.new()
	sphere.radius = RADIUS
	_query.shape = sphere
	_query.collision_mask = WORLD_LAYER


## Verschiebt [param from] in Richtung [param offset], höchstens bis zur nächsten Wand.
func slide(space: PhysicsDirectSpaceState3D, from: Vector3, offset: Vector3) -> Vector3:
	return from + offset * _cast(space, from, offset)


## [param backward] zeigt vom Drehpunkt zur Kamera. [param body] ist die Figur, die neben
## dem Drehpunkt steht und deshalb auch verdeckt sein kann, wenn dessen Weg frei ist.
func update(space: PhysicsDirectSpaceState3D, body: Vector3, pivot: Vector3, backward: Vector3,
		distance: float, delta: float) -> void:
	var reach := PackedFloat32Array()
	for i in range(-FAN_SIDE, FAN_SIDE + 1):
		var direction := backward.rotated(Vector3.UP, FAN_STEP * i)
		reach.append(_cast(space, pivot, direction * distance))
	hard_limit = distance * reach[FAN_SIDE]
	var walls := _without_pillars(reach)

	soft_limit = distance
	var left := 1.0
	var right := 1.0
	for i in WHISKER_WEIGHTS.size():
		left = minf(left, walls[FAN_SIDE - 1 - i])
		right = minf(right, walls[FAN_SIDE + 1 + i])
		soft_limit = minf(soft_limit, distance * lerpf(1.0, minf(left, right), WHISKER_WEIGHTS[i]))
	free_side = right - left

	# Eine Säule verdeckt im Vorbeilaufen nur kurz. Heranspringen würde mehr stören.
	# Erst wer dahinter stehen bleibt, bekommt die Kamera weich herangeholt.
	var is_pillar := reach[FAN_SIDE] < 1.0 and walls[FAN_SIDE] == 1.0
	var eye := pivot + backward * distance
	var sight := _cast(space, body, eye - body) if reach[FAN_SIDE] == 1.0 else 1.0
	if sight < 1.0 or is_pillar and not _is_blocked(space, eye):
		_hidden_time += delta
		if _hidden_time > PILLAR_PATIENCE:
			soft_limit = minf(soft_limit, minf(hard_limit, distance * sight))
		hard_limit = distance
	else:
		_hidden_time = 0.0
		soft_limit = minf(soft_limit, hard_limit)


## Setzt alle Treffer auf frei, die zu einem schmalen Hindernis mit Platz auf beiden
## Seiten gehören. Was über den Rand des Fächers reicht, zählt als Wand.
func _without_pillars(reach: PackedFloat32Array) -> PackedFloat32Array:
	var walls := reach.duplicate()
	var last_free := -1
	for i in reach.size():
		if reach[i] < 1.0:
			continue
		if last_free >= 0 and i - last_free - 1 <= PILLAR_WIDTH:
			for k in range(last_free + 1, i):
				walls[k] = 1.0
		last_free = i
	return walls


func _cast(space: PhysicsDirectSpaceState3D, from: Vector3, motion: Vector3) -> float:
	_query.transform = Transform3D(Basis.IDENTITY, from)
	_query.motion = motion
	return space.cast_motion(_query)[0]


func _is_blocked(space: PhysicsDirectSpaceState3D, position: Vector3) -> bool:
	_query.transform = Transform3D(Basis.IDENTITY, position)
	_query.motion = Vector3.ZERO
	return not space.intersect_shape(_query, 1).is_empty()

class_name LevelPath
extends Resource
## Verlauf eines Levels: Laufweg, freie Flächen und Arena. Daraus entstehen Gegner,
## Sammelobjekte und der automatische Durchlauf in den Tests.

## Wegpunkte auf Bodenhöhe, vom Start bis in die Arena.
@export var points := PackedVector3Array()
## Freie Flächen am Weg: x, y, z und Radius.
@export var fields := PackedVector4Array()
## Mitte der Arena auf Bodenhöhe.
@export var arena := Vector3.ZERO
@export var arena_radius := 30.0
## Drehung der Arena, der Eingang liegt bei lokal +Z.
@export var arena_yaw := 0.0
## Laufende Förderbänder: je zwei Einträge für Anfang und Ende der Oberkante.
@export var belts := PackedVector3Array()
## Breite und Tempo je Förderband. Negatives Tempo läuft dem Weg entgegen.
@export var belt_motion := PackedVector2Array()
## Bodenflächen, die im Takt unter Strom stehen oder glühen: Mitte und Versatz im Takt.
@export var plates := PackedVector4Array()
## Dazu Breite, Länge und Drehung.
@export var plate_sizes := PackedVector3Array()
## Holowände quer zum Weg: Mitte des Fußes und Versatz im Takt.
@export var holo_gates := PackedVector4Array()
## Dazu Breite, Höhe und Drehung.
@export var holo_sizes := PackedVector3Array()
## Projektionen als Kulisse: Fußpunkt und Drehung.
@export var holograms := PackedVector4Array()
## Dazu Art ([enum Hologram.Kind]) und Größe.
@export var hologram_kinds := PackedVector2Array()


func get_length() -> float:
	var sum := 0.0
	for k in points.size() - 1:
		sum += points[k].distance_to(points[k + 1])
	return sum


## Punkt nach [param distance] Metern auf dem Weg.
func sample(distance: float) -> Vector3:
	for k in points.size() - 1:
		var length := points[k].distance_to(points[k + 1])
		if distance <= length:
			return points[k].lerp(points[k + 1], distance / maxf(length, 0.001))
		distance -= length
	return points[-1]

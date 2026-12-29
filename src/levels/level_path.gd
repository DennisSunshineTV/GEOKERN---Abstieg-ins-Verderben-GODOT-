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
## Platten, die nach dem Betreten wegbrechen: Mitte der Oberseite und Drehung.
@export var crumbles := PackedVector4Array()
## Dazu das Aussehen ([enum CrumblingPlate.Kind]).
@export var crumble_kinds := PackedInt32Array()
## Zonen mit dichtem Dunst: x, y, z und Radius (siehe [AshHaze]).
@export var haze := PackedVector4Array()
## Zonen, in denen Druckwellen auftreten: x, y, z und Radius (siehe [PressureField]).
@export var pressure := PackedVector4Array()
## Schutzfelder dagegen: Mitte am Boden und Radius.
@export var shelters := PackedVector4Array()
## Dazu 1, wenn sich das Feld mit anderen abwechselt.
@export var shelter_shifts := PackedInt32Array()
## Metallblöcke, die quer zum Weg pendeln: Mitte am Boden und Drehung (siehe [MagnetBlock]).
@export var magnets := PackedVector4Array()
## Dazu Ausschlag und Versatz im Takt.
@export var magnet_motion := PackedVector2Array()
## Container am Kranseil, die quer über den Weg pendeln: Punkt auf dem Weg und Drehung
## (siehe [CraneLoad]).
@export var loads := PackedVector4Array()
## Dazu der Versatz im Takt.
@export var load_phases := PackedFloat32Array()
## Zonen, in denen Trümmer herabstürzen: x, y, z und Radius (siehe [DebrisFall]).
@export var debris := PackedVector4Array()
## Standort der Maschine GEOKERN: Mitte und Größe, 1 = Originalgröße (siehe
## [GeokernMachine]). Größe 0 = sie ist hier nicht zu sehen.
@export var machine := Vector4.ZERO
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

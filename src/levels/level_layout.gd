class_name LevelLayout
extends Resource
## Verteilung aller Spielelemente eines Levels. Entsteht mit tools/bake_layout.gd aus
## dem [LevelPath] und der Geometrie. Nicht von Hand bearbeiten.

## Kampfflächen in der Reihenfolge des Wegs.
@export var encounters: Array[EncounterSpot] = []
## Letzter Kampf in der Arena. Leer am Kapitelende, dort wartet der Boss.
@export var finale: EncounterSpot
## Einzelne Gegner zwischen den Kampfflächen.
@export var patrols := PackedVector3Array()
@export var cores := PackedVector3Array()
@export var health := PackedVector3Array()
## Drei Datenkerne je Level.
@export var data := PackedVector3Array()
## x, y, z und Drehung.
@export var crates := PackedVector4Array()
## Sprungfelder und die Plattform, auf der man landet.
@export var pads := PackedVector3Array()
@export var pad_targets := PackedVector3Array()
## Bewegte Plattformen: Anfang und Ende.
@export var movers_from := PackedVector3Array()
@export var movers_to := PackedVector3Array()
## Laserschranken: beide Pfosten.
@export var lasers_from := PackedVector3Array()
@export var lasers_to := PackedVector3Array()
@export var vents := PackedVector3Array()
## Eingang der Arena: Mitte und Drehung.
@export var gate := Vector4.ZERO

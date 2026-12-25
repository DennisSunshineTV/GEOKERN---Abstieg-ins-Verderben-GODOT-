class_name EncounterSpot
extends Resource
## Eine Kampffläche mit geprüften Stellen für Gegner und Aufbauten.

@export var center := Vector3.ZERO
@export var radius := 8.0
## Entfernung vom Start entlang des Wegs.
@export var distance := 0.0
@export var spawns := PackedVector3Array()
## Stellen für Terminal oder Generatoren, abseits der Laufwege.
@export var posts := PackedVector3Array()

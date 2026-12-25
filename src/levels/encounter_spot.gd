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


## Verteilt [param count] Aufbauten möglichst weit auseinander.
func pick_posts(count: int) -> PackedVector3Array:
	var result := PackedVector3Array()
	var stride := maxi(posts.size() / maxi(count, 1), 1)
	for k in mini(count, posts.size()):
		result.append(posts[(k * stride) % posts.size()])
	# Auf engen Flächen reichen die Stellen am Rand nicht: weiter auf geprüftem Boden.
	while result.size() < count and not spawns.is_empty():
		var best := spawns[0]
		var best_gap := -1.0
		for place in spawns:
			var gap := INF
			for other in result:
				gap = minf(gap, place.distance_to(other))
			if gap > best_gap:
				best = place
				best_gap = gap
		result.append(best)
	return result

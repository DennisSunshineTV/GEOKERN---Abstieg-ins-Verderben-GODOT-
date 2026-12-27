class_name DifficultyRules
extends RefCounted
## Was ein Schwierigkeitsgrad verändert. Leicht ist die Grundlage mit lauter Einsen.

## Schaden, den die Figur erleidet.
var damage_taken := 1.0
var enemy_health := 1.0
## Eigener Wert, damit Bosskämpfe stärker wachsen als das Gefecht davor.
var boss_health := 1.0
## Tempo der Geschosse und Bodenwellen.
var enemy_speed := 1.0
## So viele Gegner greifen gleichzeitig an.
var attackers := 3
## Anteil der Heilpakete, die im Level liegen oder fallen.
var healing := 1.0


static func create(difficulty: SaveData.Difficulty) -> DifficultyRules:
	var rules := DifficultyRules.new()
	match difficulty:
		SaveData.Difficulty.NORMAL:
			rules.damage_taken = 1.5
			rules.enemy_health = 1.3
			rules.boss_health = 1.5
			rules.enemy_speed = 1.2
			rules.attackers = 4
			rules.healing = 0.6
		SaveData.Difficulty.HARD:
			rules.damage_taken = 2.0
			rules.enemy_health = 1.6
			rules.boss_health = 2.1
			rules.enemy_speed = 1.35
			rules.attackers = 5
			rules.healing = 0.35
	return rules

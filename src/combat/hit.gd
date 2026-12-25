class_name Hit
extends RefCounted
## Ein einzelner Treffer. Ziele nehmen ihn über [code]take_hit(hit: Hit) -> bool[/code]
## entgegen und melden, ob er Schaden angerichtet hat.

enum Team { PLAYER, ENEMY, HAZARD }

var team := Team.ENEMY
var damage := 0.0
var position := Vector3.ZERO
## Flugrichtung des Treffers, für Rückstoß und Funken.
var direction := Vector3.FORWARD
## Rückstoß in m/s.
var force := 0.0
## Explosionen und Druckwellen: Schilde halten sie nicht auf.
var is_blast := false
## Trifft eine Schwachstelle. Setzt die [HitZone].
var is_critical := false


static func create(p_team: Team, p_damage: float, p_position: Vector3, p_direction: Vector3,
		p_force := 0.0, p_blast := false) -> Hit:
	var hit := Hit.new()
	hit.team = p_team
	hit.damage = p_damage
	hit.position = p_position
	hit.direction = p_direction
	hit.force = p_force
	hit.is_blast = p_blast
	return hit

class_name WeaponData
extends Resource
## Werte einer Waffe. Neue Waffen brauchen nur eine weitere Ressource und ein Modell.

enum Mode {
	## Sichtbares Geschoss.
	PROJECTILE,
	## Sofortiger Strahl, durchschlägt alle Ziele.
	RAIL,
	## Dauerstrahl, der auf nahe Ziele überspringt.
	ARC,
}

@export var id: StringName
@export var display_name := ""
## Steht im Hauptmenü unter „Geschichte“, siehe [WeaponCard].
@export_multiline var description := ""
@export var mode := Mode.PROJECTILE
## Ab diesem Level im Besitz.
@export var unlock_level := 1
@export var model: PackedScene
@export var sound: StringName

@export_group("Schaden")
@export var damage := 10.0
@export var pellets := 1
@export var fire_interval := 0.12
@export var is_automatic := true
## Streuung in Grad, frei aus der Hüfte und beim Zielen.
@export var hip_spread := 2.0
@export var aim_spread := 0.5
@export var force := 1.5
@export var blast_radius := 0.0
@export var reach := 70.0
## Teilt [member reach] in so viele gleich lange Stufen. In jeder trifft ein Geschoss
## schwächer als in der davor, dahinter gar nicht mehr. 0 = auf jede Entfernung gleich.
@export var range_steps := 0
## So lange dauert der Wechsel zu dieser Waffe. Erst danach lässt sie sich abfeuern.
@export var switch_time := 0.34

@export_group("Geschoss")
@export var projectile_speed := 75.0
@export var projectile_size := 0.09
@export var projectile_gravity := 0.0
## Feuerstoß statt einer leuchtenden Kugel.
@export var is_fiery := false
@export var color := Color(0.3, 0.95, 0.95)

@export_group("Magazin")
@export var magazine := 30
@export var reload_time := 1.4

@export_group("Gefühl")
@export var kick := 0.3
@export var shake := 0.05
@export var rumble := 0.2


## Anteil des Schadens, der nach [param distance] Metern noch übrig ist.
func get_damage_share(distance: float) -> float:
	if range_steps == 0:
		return 1.0
	return maxf(1.0 - floorf(distance / reach * range_steps) / range_steps, 0.0)

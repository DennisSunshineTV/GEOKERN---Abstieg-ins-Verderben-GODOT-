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

@export_group("Geschoss")
@export var projectile_speed := 75.0
@export var projectile_size := 0.09
@export var projectile_gravity := 0.0
@export var color := Color(0.3, 0.95, 0.95)

@export_group("Magazin")
@export var magazine := 30
@export var reload_time := 1.4

@export_group("Gefühl")
@export var kick := 0.3
@export var shake := 0.05
@export var rumble := 0.2

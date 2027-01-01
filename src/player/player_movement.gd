class_name PlayerMovement
extends Resource
## Alle Werte für das Laufgefühl. Einheiten: Meter und Sekunden.

@export_group("Laufen")
@export var run_speed := 5.3
@export var sprint_speed := 6.8
@export var aim_speed := 3.6
@export var sneak_speed := 2.4
@export var acceleration := 52.0
@export var deceleration := 46.0
## Greift beim Umkehren der Laufrichtung.
@export var reverse_acceleration := 95.0
## Abbau von Überschuss, zum Beispiel nach einer Rolle. Niedrig = Schwung bleibt.
@export var overspeed_deceleration := 16.0
## Wie schnell die Laufrichtung dem Stick folgt (1/s).
@export var steering := 20.0

@export_group("Springen")
@export var jump_height := 1.35
@export var time_to_apex := 0.285
## Stärkere Schwerkraft beim Fallen: der Sprung wirkt knackig statt schwebend.
@export var fall_gravity_scale := 1.55
## Greift, wenn die Taste vor dem Scheitelpunkt losgelassen wird.
@export var short_jump_gravity_scale := 3.0
## Kurzes Schweben am Scheitelpunkt erleichtert das Zielen der Landung.
@export var apex_gravity_scale := 0.6
@export var apex_speed := 1.6
@export var max_fall_speed := 28.0
## So lange ist nach dem Verlassen einer Kante noch ein Sprung möglich.
@export var coyote_time := 0.11
## So früh vor der Landung darf Springen oder Rollen gedrückt werden.
@export var input_buffer := 0.14

@export_group("Luftkontrolle")
@export var air_acceleration := 30.0
@export var air_deceleration := 7.0

@export_group("Ausweichrolle")
@export var dodge_speed := 11.5
@export var dodge_duration := 0.5
@export var dodge_cooldown := 0.28
## Ab diesem Anteil der Rolle kann ein Sprung sie abbrechen.
@export_range(0.0, 1.0) var dodge_cancel_point := 0.5

@export_group("Drehen und Stufen")
@export var turn_rate := 18.0
@export var air_turn_rate := 9.0
@export var step_height := 0.35


func get_jump_velocity() -> float:
	return 2.0 * jump_height / time_to_apex


func get_gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)

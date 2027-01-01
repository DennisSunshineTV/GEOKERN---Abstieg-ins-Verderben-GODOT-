class_name InputActions
extends RefCounted
## Namen aller Aktionen aus der Input Map. Verhindert Tippfehler in Zeichenketten.

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const MOVE_FORWARD := &"move_forward"
const MOVE_BACK := &"move_back"
const LOOK_LEFT := &"look_left"
const LOOK_RIGHT := &"look_right"
const LOOK_UP := &"look_up"
const LOOK_DOWN := &"look_down"
const CAMERA_RESET := &"camera_reset"

const JUMP := &"jump"
const DODGE := &"dodge"
const SPRINT := &"sprint"
const SNEAK := &"sneak"
const INTERACT := &"interact"

const AIM := &"aim"
const FIRE := &"fire"
const RELOAD := &"reload"
const WEAPON_NEXT := &"weapon_next"
const WEAPON_PREVIOUS := &"weapon_previous"
## Zahlentasten 1 bis 6, in der Reihenfolge von [constant PlayerCombat.WEAPONS]. Nur Tastatur.
const WEAPON_SLOTS: Array[StringName] = [&"weapon_1", &"weapon_2", &"weapon_3", &"weapon_4", &"weapon_5", &"weapon_6"]
const ABILITY_PRIMARY := &"ability_primary"
const ABILITY_SECONDARY := &"ability_secondary"

const PAUSE := &"pause"
const OBJECTIVES := &"objectives"
const DEBUG_OVERLAY := &"debug_overlay"

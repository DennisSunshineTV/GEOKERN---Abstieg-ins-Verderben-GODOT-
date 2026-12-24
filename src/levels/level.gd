class_name Level
extends Node3D
## Basis jedes Levels: Umgebung, Startpunkt, Pausenmenü und Levelende.

const PAUSE_MENU := preload("res://src/ui/pause_menu/pause_menu.tscn")

@export var world_environment: WorldEnvironment
@export var sun: DirectionalLight3D
@export var spawn_point: Marker3D

@export_group("Nur Forward+")
## In der Umgebung selbst bleiben diese Effekte aus (siehe Graphics).
@export var use_ssil := false
@export var use_volumetric_fog := false

var _authored_environment: Environment


func _ready() -> void:
	# Kopie, damit Grafikstufen die gespeicherte Ressource nicht verändern.
	_authored_environment = world_environment.environment
	world_environment.environment = _authored_environment.duplicate()
	Graphics.preset_changed.connect(_apply_graphics)
	_apply_graphics()
	add_child(PAUSE_MENU.instantiate())
	GameInput.gameplay_active = true
	GameSession.begin_level()


func _apply_graphics() -> void:
	Graphics.apply_to_environment(world_environment.environment, _authored_environment)
	Graphics.apply_forward_plus_effects(
			world_environment.environment, use_ssil, use_volumetric_fog)
	if sun:
		Graphics.apply_to_sun(sun)

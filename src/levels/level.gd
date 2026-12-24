class_name Level
extends Node3D
## Basis jedes Levels: Umgebung, Startpunkt, Pausenmenü und Levelende.

const PAUSE_MENU := preload("res://src/ui/pause_menu/pause_menu.tscn")
const CHECKPOINT_RADIUS := 5.0
const PLAYER := preload("res://src/player/player.tscn")
const CAMERA := preload("res://src/player/camera/player_camera.tscn")

@export var world_environment: WorldEnvironment
@export var sun: DirectionalLight3D
@export var spawn_point: Marker3D
## Unterhalb dieser Höhe gilt die Figur als abgestürzt.
@export var fall_limit := -15.0
## Wer tiefer unter den zuletzt berührten Boden fällt, gilt ebenfalls als abgestürzt.
@export var max_fall := 13.0

@export_group("Nur Forward+")
## In der Umgebung selbst bleiben diese Effekte aus (siehe Graphics).
@export var use_ssil := false
@export var use_volumetric_fog := false

var player: Player
var camera: PlayerCamera

var _authored_environment: Environment
var _checkpoints: Array[Transform3D] = []
var _reached := -1
var _floor_height := 0.0


func _ready() -> void:
	# Kopie, damit Grafikstufen die gespeicherte Ressource nicht verändern.
	_authored_environment = world_environment.environment
	world_environment.environment = _authored_environment.duplicate()
	Graphics.preset_changed.connect(_apply_graphics)
	_apply_graphics()
	for environment: LevelEnvironment in find_children("*", "LevelEnvironment", false):
		_checkpoints = environment.checkpoints
	_spawn_player()
	add_child(PAUSE_MENU.instantiate())
	GameInput.gameplay_active = true
	GameSession.begin_level()


## Läuft hinter der Ladeblende (siehe SceneRouter). Solange steht die Figur still.
func prepare() -> void:
	GameInput.gameplay_active = false
	for environment: LevelEnvironment in find_children("*", "LevelEnvironment", false):
		await environment.capture_reflections()
	GameInput.gameplay_active = true


func _physics_process(_delta: float) -> void:
	if player.is_on_floor():
		_floor_height = player.global_position.y
		_update_checkpoint()
	elif player.global_position.y < maxf(fall_limit, _floor_height - max_fall):
		respawn_player()


## Setzt die Figur an den zuletzt erreichten Rücksetzpunkt.
func respawn_player() -> void:
	var target := spawn_point.global_transform if _reached < 0 else _checkpoints[_reached]
	player.teleport(target)
	_floor_height = target.origin.y
	camera.snap_to_target()


func _update_checkpoint() -> void:
	for k in range(_reached + 1, _checkpoints.size()):
		if player.global_position.distance_to(_checkpoints[k].origin) < CHECKPOINT_RADIUS:
			_reached = k


func _spawn_player() -> void:
	player = PLAYER.instantiate()
	add_child(player)
	camera = CAMERA.instantiate()
	camera.target = player
	add_child(camera)
	camera.make_current()
	respawn_player()


func _apply_graphics() -> void:
	Graphics.apply_to_environment(world_environment.environment, _authored_environment)
	Graphics.apply_forward_plus_effects(
			world_environment.environment, use_ssil, use_volumetric_fog)
	if sun:
		Graphics.apply_to_sun(sun)

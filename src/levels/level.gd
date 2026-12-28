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
## Verlauf des Levels für Gegner, Sammelobjekte und Tests.
@export var path: LevelPath
## Bildstimmung (Sonnenstrahlen, Farbton, Korn). Leer = unverändertes Bild.
@export var film_look: FilmLookSettings

@export_group("Nur Forward+")
## In der Umgebung selbst bleiben diese Effekte aus (siehe Graphics).
@export var use_ssil := false
@export var use_volumetric_fog := false

signal checkpoint_reached(index: int)

## Tests für Laufwege schalten Gegner und Fallen ab.
static var with_gameplay := true

var player: Player
var battle: Battle
var camera: PlayerCamera
## Null auf dem Testgelände und in Laufweg-Tests.
var director: LevelDirector
## Die Maschine GEOKERN, falls sie in diesem Level zu sehen ist.
var machine: GeokernMachine
## Rücksetzpunkt, an dem ein angefangenes Level fortgesetzt wird. -1 = von vorn.
var start_index := -1
## Fortsetzung am Steuerstand von Level 50, siehe [FinalRepair].
var starts_finale := false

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
	if film_look:
		add_child(FilmLook.create(film_look, sun))
	for environment: LevelEnvironment in find_children("*", "LevelEnvironment", false):
		_checkpoints = environment.checkpoints
	var wanted := GameSession.take_start_index()
	starts_finale = wanted >= FinalRepair.SAVE_INDEX and GameSession.current_level == SaveData.LEVEL_COUNT
	start_index = mini(wanted, _checkpoints.size() - 1)
	# Im einzelnen Bosskampf gibt es keine Rücksetzpunkte.
	_reached = _checkpoints.size() - 1 if GameSession.is_boss_fight else start_index
	battle = Battle.new()
	add_child(battle)
	if path:
		for k in path.belt_motion.size():
			add_child(ConveyorBelt.create(path.belts[k * 2], path.belts[k * 2 + 1], path.belt_motion[k]))
		for k in path.crumbles.size():
			var spot := path.crumbles[k]
			add_child(CrumblingPlate.create(Vector3(spot.x, spot.y, spot.z), spot.w, path.crumble_kinds[k] as CrumblingPlate.Kind))
		for k in path.magnets.size():
			var spot := path.magnets[k]
			add_child(MagnetBlock.create(Vector3(spot.x, spot.y, spot.z), spot.w, path.magnet_motion[k].x, path.magnet_motion[k].y))
	if path and path.machine.w > 0.0:
		_add_machine()
	_spawn_player()
	if with_gameplay and path and GameSession.current_level > 0:
		_create_director()
	add_child(PAUSE_MENU.instantiate())
	GameInput.gameplay_active = true
	GameSession.begin_level()


## Läuft hinter der Ladeblende (siehe SceneRouter). Solange steht die Figur still.
func prepare() -> void:
	GameInput.gameplay_active = false
	for environment: LevelEnvironment in find_children("*", "LevelEnvironment", false):
		await environment.capture_reflections()
	if director:
		await Prewarm.run(self, director.get_models())
	else:
		battle.effects.prewarm(player.global_position + Vector3(0, 1, -4))
	GameInput.gameplay_active = true
	if director:
		director.begin()


func get_checkpoints() -> Array[Transform3D]:
	return _checkpoints


func _physics_process(_delta: float) -> void:
	if player.is_grounded():
		_floor_height = player.global_position.y
		_update_checkpoint()
	elif player.global_position.y < maxf(fall_limit, _floor_height - max_fall):
		respawn_player()
		if director:
			director.on_player_fell()


## Setzt die Figur an den zuletzt erreichten Rücksetzpunkt.
func respawn_player() -> void:
	var target := spawn_point.global_transform if _reached < 0 else _checkpoints[_reached]
	var nearby: Variant = director.get_respawn() if director else null
	if nearby is Transform3D:
		target = nearby
	player.teleport(target)
	_floor_height = target.origin.y
	camera.snap_to_target()


func _update_checkpoint() -> void:
	for k in range(_reached + 1, _checkpoints.size()):
		if player.global_position.distance_to(_checkpoints[k].origin) < CHECKPOINT_RADIUS \
				and (director == null or director.allows_checkpoint(_checkpoints[k].origin)):
			_reached = k
			checkpoint_reached.emit(k)


func _spawn_player() -> void:
	player = PLAYER.instantiate()
	add_child(player)
	battle.player = player
	camera = CAMERA.instantiate()
	camera.target = player
	battle.camera = camera
	add_child(camera)
	camera.make_current()
	var progress := GameSession.progress
	# Level 1 beginnt immer mit der ersten Waffe, außer man setzt es mittendrin fort.
	var is_first := GameSession.current_level == 1 and start_index < 0 and not GameSession.is_boss_fight
	player.combat.setup(GameSession.get_weapon_level(), progress.weapon if progress and not is_first else &"")
	if progress:
		progress.weapon = player.combat.weapon.id
		player.combat.weapon_changed.connect(func() -> void: progress.weapon = player.combat.weapon.id)
	Upgrades.apply(player, GameSession.progress)
	player.model.set_modules(GameSession.CAMPAIGN.get_chapter_index(GameSession.current_level))
	respawn_player()


func _add_machine() -> void:
	machine = GeokernMachine.new()
	machine.position = Vector3(path.machine.x, path.machine.y, path.machine.z)
	machine.scale = Vector3.ONE * path.machine.w
	machine.has_lightning = with_gameplay
	add_child(machine)


func _create_director() -> void:
	var file := path.resource_path.replace("_path.tres", "_layout.tres")
	director = LevelDirector.new(self, load(file))
	add_child(director)


func _apply_graphics() -> void:
	Graphics.apply_to_environment(world_environment.environment, _authored_environment)
	Graphics.apply_forward_plus_effects(
			world_environment.environment, use_ssil, use_volumetric_fog)
	if sun:
		Graphics.apply_to_sun(sun)

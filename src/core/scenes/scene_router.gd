extends CanvasLayer
## Autoload "SceneRouter": Szenenwechsel mit Blende und Laden im Hintergrund.

const FADE_TIME := 0.25

var is_busy := false

## Bereits kompilierte Skripte. Die Referenz hält sie im Speicher.
var _scripts: Dictionary[String, Script] = {}

@onready var _curtain: Control = %Curtain
@onready var _title: Label = %Title
@onready var _progress: ProgressBar = %Progress
@onready var _loading: Control = %Loading
@onready var _picture: PreviewImage = %Picture


func _ready() -> void:
	_curtain.hide()
	_picture.add_shade(Vector2(0.0, 1.0), Vector2(0.0, 0.3), 1.0)


## Wechselt zu [param path]. Ein leerer [param title] zeigt nur die Blende, sonst steht er
## über dem Ladebalken, auf Wunsch vor einem Bild.
func go_to(path: String, title := "", picture: Texture2D = null) -> void:
	if is_busy:
		return
	_set_busy(true)
	var was_playing := GameInput.gameplay_active
	GameInput.gameplay_active = false
	_title.text = title.to_upper()
	_picture.visible = picture != null
	_picture.show_picture(picture, false)
	_loading.visible = not title.is_empty()
	_progress.value = 0.0
	await _fade(1.0)

	var scene := await _load_scene(path)
	if scene == null or get_tree().change_scene_to_packed(scene) != OK:
		push_error("Szene konnte nicht geladen werden: %s" % path)
		get_tree().paused = false
		GameInput.gameplay_active = was_playing
		_set_busy(false)
		await _fade(0.0)
		return
	get_tree().paused = false
	await get_tree().scene_changed
	# Szenen können sich verdeckt vorbereiten, bevor aufgeblendet wird.
	var current := get_tree().current_scene
	if current.has_method(&"prepare"):
		await current.call(&"prepare")
	# Der erste Frame übersetzt Shader. Das passiert verdeckt, damit nichts ruckelt.
	# Zwei Prozessframes statt frame_post_draw, denn das Signal fehlt ohne Bildausgabe.
	for i in 2:
		await get_tree().process_frame
	_set_busy(false)
	await _fade(0.0)


## Sperrt Eingaben während des Wechsels, damit kein Menüpunkt doppelt auslöst.
func _set_busy(busy: bool) -> void:
	is_busy = busy
	get_viewport().gui_disable_input = busy


func _load_scene(path: String) -> PackedScene:
	_compile_scripts(path, {})
	if ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
		return null
	var progress: Array = []
	while true:
		match ResourceLoader.load_threaded_get_status(path, progress):
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_progress.value = progress[0]
				await get_tree().process_frame
			ResourceLoader.THREAD_LOAD_LOADED:
				_progress.value = 1.0
				return ResourceLoader.load_threaded_get(path)
			_:
				return null
	return null


## Kompiliert alle Skripte der Szene vorab im Haupt-Thread.
##
## Kompiliert Godot 4.8 GDScript in einem Lade-Thread, kann sich das selten mit dem
## Haupt-Thread verklemmen, und der Ladebildschirm endet nie (vgl. godot#125416).
## Szenen, Meshes und Materialien laden weiterhin im Hintergrund.
func _compile_scripts(path: String, visited: Dictionary) -> void:
	if visited.has(path):
		return
	visited[path] = true
	for dependency in ResourceLoader.get_dependencies(path):
		# Format: "uid::typ::pfad" oder nur der Pfad.
		var file := dependency.get_slice("::", 2) if dependency.contains("::") else dependency
		match file.get_extension():
			"gd":
				if not _scripts.has(file):
					_scripts[file] = load(file)
			"tscn", "tres":
				_compile_scripts(file, visited)


func _fade(target: float) -> void:
	_curtain.show()
	var tween := create_tween()
	tween.tween_property(_curtain, ^"modulate:a", target, FADE_TIME)
	await tween.finished
	_curtain.visible = target > 0.0

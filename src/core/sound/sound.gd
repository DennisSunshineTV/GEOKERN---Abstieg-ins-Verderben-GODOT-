extends Node
## Autoload "Sound": spielt Klänge aus src/audio/sounds ab, wahlweise an einem Ort.
##
## Alle Klänge entstehen mit tools/bake_sounds.gd. Abspieler werden wiederverwendet.

const FOLDER := "res://src/audio/sounds/"
const MUSIC_FOLDER := "res://src/audio/music/"
const VOICES := 24
const SILENT := -60.0
## Musik bleibt etwas leiser als die Kampfgeräusche.
const MUSIC_LEVEL := -5.0
## Lautstärkewechsel der Musik in Dezibel je Sekunde.
const FADE_IN := 45.0
const FADE_OUT := 26.0
## Derselbe Klang startet frühestens nach dieser Zeit erneut. Verhindert Übersteuern.
const REPEAT_GAP := 0.03

var _streams: Dictionary[StringName, AudioStream] = {}
var _spatial: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _last_played: Dictionary[StringName, float] = {}
var _next_spatial := 0
var _next_flat := 0
## Musikspuren: Grundspur, Kampfspur, Einzelstück und Umgebung.
var _tracks: Dictionary[StringName, AudioStreamPlayer] = {}
var _goals: Dictionary[StringName, float] = {}
var _mood := &""
var _loading: Dictionary[StringName, String] = {}
var _last_focus: Control


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() == "res":
			_streams[StringName(file.get_basename())] = load(FOLDER + file)
	for k in VOICES:
		var player := AudioStreamPlayer3D.new()
		player.bus = &"SFX"
		player.unit_size = 9.0
		player.max_distance = 90.0
		player.attenuation_filter_cutoff_hz = 9000.0
		player.max_db = 2.0
		player.process_mode = PROCESS_MODE_PAUSABLE
		add_child(player)
		_spatial.append(player)
	for k in 10:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		_flat.append(player)
	for track: StringName in [&"explore", &"combat", &"solo", &"ambience"]:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX" if track == &"ambience" else &"Music"
		player.volume_db = SILENT
		add_child(player)
		_tracks[track] = player
		_goals[track] = SILENT
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	get_tree().node_added.connect(_on_node_added)


## Klang an einem Ort. [param spread] verändert die Tonhöhe zufällig um diesen Anteil.
func play(id: StringName, at: Vector3, volume_db := 0.0, spread := 0.06) -> void:
	var stream := _get_stream(id)
	if stream == null:
		return
	var player := _spatial[_next_spatial]
	_next_spatial = (_next_spatial + 1) % _spatial.size()
	player.stream = stream
	player.global_position = at
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	player.play()


## Klang ohne Ort: Oberfläche und eigene Waffen.
func play_ui(id: StringName, volume_db := 0.0, spread := 0.0, pitch := 1.0) -> void:
	var stream := _get_stream(id)
	if stream == null:
		return
	var player := _flat[_next_flat]
	_next_flat = (_next_flat + 1) % _flat.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch * randf_range(1.0 - spread, 1.0 + spread)
	player.play()


## Musik je Stimmung: explore, combat, boss, victory, menu. Leer = ausblenden.
## Jedes Level hat eigene Spuren. Bossmusik gilt je Kapitel, außer das Level bringt eine mit.
## Erkunden und Kampf sind zwei gleich lange Spuren, die zusammen laufen. So setzt der
## Kampf im Takt ein, statt ein neues Stück zu beginnen.
func play_music(mood: StringName, level := 1) -> void:
	_mood = mood
	var is_level := mood == &"explore" or mood == &"combat"
	_goals[&"explore"] = (MUSIC_LEVEL - 3.0 if mood == &"combat" else MUSIC_LEVEL) if is_level else SILENT
	_goals[&"combat"] = MUSIC_LEVEL if mood == &"combat" else SILENT
	_goals[&"solo"] = SILENT if is_level or mood.is_empty() else MUSIC_LEVEL
	if is_level:
		_request(&"explore", "level_%02d_explore" % level)
		_request(&"combat", "level_%02d_combat" % level)
	elif mood == &"boss":
		var own := "level_%02d_boss" % level
		var has_own := ResourceLoader.exists(MUSIC_FOLDER + own + ".res")
		_request(&"solo", own if has_own else "boss_%d" % ((level - 1) / 10 + 1))
	elif not mood.is_empty():
		_request(&"solo", mood)


## Dauergeräusch der Umgebung. -1 = aus.
func play_ambience(chapter: int) -> void:
	_goals[&"ambience"] = -9.0 if chapter >= 0 else SILENT
	if chapter >= 0:
		_request(&"ambience", "ambience_%d" % (chapter + 1))


func _process(delta: float) -> void:
	for track: StringName in _loading.keys():
		var path := _loading[track]
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_loading.erase(track)
		var stream := ResourceLoader.load_threaded_get(path) as AudioStream
		var player := _tracks[track]
		if stream and player.stream != stream:
			player.stream = stream
			player.volume_db = SILENT
	# Beide Levelspuren starten im selben Augenblick, damit sie im Takt bleiben.
	var pair: Array[AudioStreamPlayer] = [_tracks[&"explore"], _tracks[&"combat"]]
	if _goals[&"explore"] > SILENT and not _loading.has(&"explore") and not _loading.has(&"combat") \
			and pair[0].stream and pair[1].stream and not (pair[0].playing and pair[1].playing):
		pair[0].play()
		pair[1].play()
	for track in _tracks:
		var player := _tracks[track]
		var goal := _goals[track]
		var speed := FADE_IN if goal > player.volume_db else FADE_OUT
		player.volume_db = move_toward(player.volume_db, goal, speed * delta)
		if track == &"solo" or track == &"ambience":
			if goal > SILENT and not player.playing and player.stream and not _loading.has(track):
				# Die Siegesmusik läuft nur einmal.
				if _mood != &"victory" or player.volume_db < goal - 1.0:
					player.volume_db = goal if track == &"solo" else player.volume_db
					player.play()
		if player.playing and player.volume_db <= SILENT and goal <= SILENT and track != &"combat":
			player.stop()
			if track == &"explore":
				pair[1].stop()


func _request(track: StringName, id: String) -> void:
	var path := MUSIC_FOLDER + id + ".res"
	var player := _tracks[track]
	if player.stream and player.stream.resource_path == path or not ResourceLoader.exists(path):
		if player.stream and not player.playing:
			player.volume_db = SILENT
		return
	player.stop()
	player.stream = null
	_loading[track] = path
	ResourceLoader.load_threaded_request(path)


# --- Oberfläche ---------------------------------------------------------------

func _on_focus_changed(control: Control) -> void:
	# Der erste Fokus einer Seite kommt vom Spiel, nicht von der Hand am Controller.
	if is_instance_valid(_last_focus) and _last_focus.is_visible_in_tree() and _last_focus != control:
		play_ui(&"ui_move", -10.0, 0.02)
	_last_focus = control


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(play_ui.bind(&"ui_accept", -8.0))


func _get_stream(id: StringName) -> AudioStream:
	var now := Time.get_ticks_msec() * 0.001
	if not _streams.has(id) or now - _last_played.get(id, -1.0) < REPEAT_GAP:
		return null
	_last_played[id] = now
	return _streams[id]


## Beim Beenden alles loslassen, sonst meldet Godot benutzte Ressourcen.
func _exit_tree() -> void:
	for track in _tracks:
		_tracks[track].stop()
		_tracks[track].stream = null

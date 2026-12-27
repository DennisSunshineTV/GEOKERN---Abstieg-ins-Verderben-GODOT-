class_name LevelRide
extends Node3D
## Fahrt eines Levels: Das Gefährt steht fest, die Umgebung zieht vorbei. So steuert sich
## die Figur an Bord genau wie auf festem Boden.
##
## Die Fahrt beginnt, sobald der Auftrag [member start_after] erledigt ist, und endet nach
## dem Bosskampf. Was sich dabei bewegt, legt die Unterklasse in [method _advance] fest.

## Nummer des Auftrags, nach dem es losgeht.
@export var start_after := 0
@export var top_speed := 27.0
@export var acceleration := 3.4
@export var braking := 5.0
@export var rumble: AudioStream

var speed := 0.0

var _level: Level
var _is_running := false
var _is_bound := false
var _is_arriving := false
var _voice := AudioStreamPlayer.new()


func _ready() -> void:
	# Bewegt sich in _process, zwischen Physikschritten gibt es nichts zu glätten.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_level = get_parent() as Level
	if rumble is AudioStreamWAV:
		var loop: AudioStreamWAV = rumble.duplicate()
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		loop.loop_end = int(loop.get_length() * loop.mix_rate)
		_voice.stream = loop
		_voice.bus = &"SFX"
		_voice.volume_db = -60.0
		add_child(_voice)


## Fährt an. [param at_once] beim Fortsetzen mitten im Level.
func depart(at_once := false) -> void:
	_is_running = true
	if at_once:
		speed = top_speed
	if _voice.stream and not _voice.playing:
		_voice.play()


func _process(delta: float) -> void:
	if not _is_bound:
		_bind()
	if not _is_arriving and _level.director and _level.director.stage == LevelDirector.Stage.VICTORY:
		_is_arriving = true
		_arrive()
	var goal := top_speed if _is_running and not _is_arriving else 0.0
	speed = move_toward(speed, goal, (acceleration if goal > speed else braking) * delta)
	if _voice.playing:
		var share := speed / top_speed
		_voice.volume_db = lerpf(-34.0, -13.0, sqrt(share))
		_voice.pitch_scale = lerpf(0.55, 1.0, share)
	_advance(speed * delta, delta)


func _bind() -> void:
	var director := _level.director
	if director == null or director.encounters.is_empty():
		return
	_is_bound = true
	var signal_box := director.encounters[mini(start_after, director.encounters.size() - 1)]
	if signal_box.state == Encounter.State.DONE:
		depart(true)
	else:
		signal_box.finished.connect(func(_encounter: Encounter) -> void: depart())


## Weg, den das Gefährt beim Ausrollen noch zurücklegt.
func _get_braking_distance() -> float:
	return speed * speed / (2.0 * braking)


## Rückt die Umgebung um [param _step] Meter weiter.
func _advance(_step: float, _delta: float) -> void:
	pass


## Wird einmal aufgerufen, wenn das Gefährt am Ziel abbremst.
func _arrive() -> void:
	pass

class_name CapsuleRide
extends LevelRide
## Fahrt der Abstiegskapsel: Die Kapsel steht, die Schachtwand zieht nach oben vorbei.
## Stücke, die oben aus dem Bild sind, kommen unten wieder an.
##
## Beim Ablegen bleibt der Einstiegsring oben zurück. Nach dem Bosskampf steigt die
## Ankunftsplattform aus der Tiefe herauf und rastet genau an der Kapsel ein. Das Leuchten
## von GEOKERN rückt während der ganzen Fahrt näher.

const HEIGHT := 56.0
## Oberkante des ersten Stücks über der Kapsel.
const TOP := 140.0
## Außerhalb dieses Bereichs verdeckt der Dunst die Ringe.
const DOCK_RANGE := 230.0
const CORE_FAR := -330.0
const CORE_NEAR := -150.0
## Tempo beim Einrasten.
const CREEP := 0.3
## Nach so vielen Metern ist der Rest des Abstands auf ein Drittel geschrumpft.
const CORE_PACE := 2600.0
## Abstand der Lampenringe im Schacht.
const LAMP_STEP := 14.0

## Stücke des Schachts von oben nach unten. Die Reihenfolge wiederholt sich.
@export var pieces: Array[PackedScene] = []
@export var count := 6
@export var dock_scene: PackedScene
@export var core_scene: PackedScene

var _segments: Array[Node3D] = []
var _dock: Node3D
var _core: Node3D
var _lamp := OmniLight3D.new()
var _travel := 0.0
## Fahrweg, bei dem der Ring auf Höhe der Kapsel steht.
var _dock_at := 0.0


func _ready() -> void:
	super()
	for k in count:
		var piece := pieces[k % pieces.size()].instantiate() as Node3D
		piece.rotation.y = TAU * k / 5.0
		add_child(piece)
		_segments.append(piece)
	_dock = dock_scene.instantiate()
	add_child(_dock)
	_core = core_scene.instantiate()
	add_child(_core)
	_lamp.light_color = Color(1.0, 0.72, 0.42)
	_lamp.omni_range = 18.0
	_lamp.light_cull_mask = 2
	add_child(_lamp)
	_advance(0.0, 0.0)


func depart(at_once := false) -> void:
	super(at_once)
	if at_once:
		_travel = DOCK_RANGE * 2.0
	elif Battle.current:
		Battle.current.camera.add_shake(0.6)


func _arrive() -> void:
	_dock_at = _travel + _get_braking_distance()


func _advance(step: float, delta: float) -> void:
	_travel += step
	if _is_arriving and speed < CREEP:
		# Das letzte Stück langsam, damit Ring und Kapsel genau auf einer Höhe stehen.
		_travel = move_toward(_travel, _dock_at, CREEP * delta)
	for k in _segments.size():
		_segments[k].position.y = TOP - fposmod(k * HEIGHT - _travel, count * HEIGHT)
	_dock.position.y = _travel - _dock_at
	_dock.visible = absf(_dock.position.y) < DOCK_RANGE
	_core.position.y = lerpf(CORE_NEAR, CORE_FAR, exp(-_travel / CORE_PACE))
	if _level.player:
		# Lampenschein, der von unten nach oben über die Figur streicht.
		var pass_by := fposmod(_travel, LAMP_STEP) - LAMP_STEP * 0.5
		var away := (_level.player.global_position - global_position) * Vector3(1, 0, 1)
		_lamp.global_position = _level.player.global_position + away.normalized() * 6.0 + Vector3.UP * (pass_by * 1.8 + 1.0)
		_lamp.light_energy = 2.4 * (1.0 - absf(pass_by) / (LAMP_STEP * 0.5)) * speed / top_speed

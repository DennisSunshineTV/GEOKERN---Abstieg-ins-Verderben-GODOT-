class_name Undergrowth
extends Node
## Pflanzen am Boden reagieren auf die Spielfigur: Sie biegen sich zur Seite
## (leaves.gdshader) und rascheln beim Hindurchlaufen.

signal rustled

## So viele Meter liegen zwischen zwei Geräuschen.
const STRIDE := 1.1
const FAR_AWAY := Vector4(0.0, -10000.0, 0.0, 0.0)

var _player: Player
var _cells: Dictionary[Vector3i, bool] = {}
## Das erste Rascheln kommt sofort.
var _way := STRIDE
var _speed := 0.0


static func create(player: Player, cells: Array[Vector3i]) -> Undergrowth:
	var undergrowth := Undergrowth.new()
	undergrowth._player = player
	for cell in cells:
		undergrowth._cells[cell] = true
	return undergrowth


func is_overgrown(point: Vector3) -> bool:
	var cell := LevelEnvironment.get_plant_cell(point)
	return _cells.has(cell) or _cells.has(cell + Vector3i.UP) or _cells.has(cell + Vector3i.DOWN)


func _process(delta: float) -> void:
	var speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	_speed = lerpf(_speed, clampf(speed / 5.0, 0.0, 1.0), 1.0 - exp(-8.0 * delta))
	var spot := _player.get_visual_position()
	RenderingServer.global_shader_parameter_set(&"walker", Vector4(spot.x, spot.y, spot.z, _speed))


func _physics_process(delta: float) -> void:
	var speed := Vector2(_player.get_real_velocity().x, _player.get_real_velocity().z).length()
	if speed < 0.5 or not _player.is_grounded() or not is_overgrown(_player.global_position):
		return
	_way += speed * delta
	if _way >= STRIDE:
		_way = 0.0
		Sound.play_ui(&"rustle", remap(clampf(speed, 1.0, 7.0), 1.0, 7.0, -20.0, -10.0) - (8.0 if _player.is_sneaking else 0.0), 0.18)
		rustled.emit()


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"walker", FAR_AWAY)

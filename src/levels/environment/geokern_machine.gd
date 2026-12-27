class_name GeokernMachine
extends Node3D
## Die Maschine GEOKERN: eine glühende Panzerkugel in drei drehenden Riesenringen. Ab
## Level 44 steht sie im Hintergrund, in Level 50 ist sie das Ziel der Reise.
##
## [member strain] steht für ihre Unruhe, [member calm] führt sie am Ende von Rot nach Blau.
## Die Stücke baut tools/levels/level_geokern.gd.

const RINGS: Array[PackedScene] = [
	preload("res://src/levels/geokern/ring_a.scn"), preload("res://src/levels/geokern/ring_b.scn"),
	preload("res://src/levels/geokern/ring_c.scn"),
]
const RING_SIZES: Array[float] = [47.0, 57.0, 68.0]
const SPHERE := preload("res://src/levels/geokern/sphere.scn")
const GLOW := preload("res://src/levels/environment/materials/glow.tres")
const NOISE := preload("res://src/levels/environment/textures/noise.png")
const RADIUS := 35.4
## Drehtempo der Ringe, Neigung und Richtung ihrer Achsen.
const SPIN: Array[float] = [0.105, -0.075, 0.052]
const TILT: Array[Vector2] = [Vector2(0.42, 0.3), Vector2(1.05, 2.2), Vector2(0.24, 4.4)]
## Durchmesser des Lichthofs in Kugelhalbmessern.
const HALO := 5.6
const BOLT := Color(1.0, 0.62, 0.36)

@export_range(0.0, 1.0) var strain := 0.4:
	set(value):
		strain = value
		_apply()
@export_range(0.0, 1.0) var calm := 0.0:
	set(value):
		calm = value
		_apply()
## Im fernen Hintergrund reichen Kugel und Ringe ohne Entladungen.
@export var has_lightning := false

var _rings: Array[Node3D] = []
var _turn: Array[float] = [0.0, 1.0, 2.0]
var _time := 0.0
var _pace := 1.0
var _next_bolt := 2.0
var _glow := ShaderMaterial.new()
var _plasma := ShaderMaterial.new()
var _halo := ShaderMaterial.new()


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	_glow.shader = preload("res://src/levels/environment/shaders/reactor_glow.gdshader")
	_plasma.shader = preload("res://src/levels/environment/shaders/reactor_core.gdshader")
	_plasma.set_shader_parameter(&"noise_map", NOISE)
	_add(SPHERE)
	for scene in RINGS:
		_rings.append(_add(scene))
	var core := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = RADIUS
	ball.height = RADIUS * 2.0
	ball.radial_segments = 40
	ball.rings = 20
	core.mesh = ball
	core.material_override = _plasma
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(core)
	_add_halo()
	_apply()
	_process(0.0)


func _add(scene: PackedScene) -> Node3D:
	var piece := scene.instantiate() as Node3D
	add_child(piece)
	for mesh: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Riesig und weit weg: nie wegen der Entfernung ausblenden.
		mesh.visibility_range_end = 0.0
		for k in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(k) == GLOW:
				mesh.set_surface_override_material(k, _glow)
	return piece


## Schein um die Kugel, der sie auch im Dunst aus der Ferne leuchten lässt.
func _add_halo() -> void:
	_halo.shader = preload("res://src/levels/environment/shaders/reactor_halo.gdshader")
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * RADIUS * HALO
	var view := MeshInstance3D.new()
	view.mesh = quad
	view.material_override = _halo
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.custom_aabb = AABB(-Vector3.ONE * RADIUS * HALO * 0.5, Vector3.ONE * RADIUS * HALO)
	add_child(view)


func _apply() -> void:
	for material: ShaderMaterial in [_glow, _plasma, _halo]:
		material.set_shader_parameter(&"calm", calm)
		material.set_shader_parameter(&"strain", strain)


func _process(delta: float) -> void:
	# Ruhig drehen die Ringe langsam, überlastet schneller und mit leichtem Schlag.
	_pace = move_toward(_pace, lerpf(0.7 + strain * 1.5, 0.22, calm), delta * 0.6)
	_time += delta * _pace
	for k in _rings.size():
		_turn[k] += SPIN[k] * _pace * delta
		var wobble := sin(_time * 0.31 + k * 2.1) * 0.10 * (1.0 - calm * 0.7)
		var axis := Vector3.RIGHT.rotated(Vector3.UP, TILT[k].y + _time * 0.02)
		_rings[k].basis = Basis(axis, TILT[k].x + wobble) * Basis(Vector3.UP, _turn[k])
	if not has_lightning or Battle.current == null:
		return
	_next_bolt -= delta * (0.3 + strain) * (1.0 - calm)
	if _next_bolt <= 0.0:
		_next_bolt = randf_range(0.3, 1.1)
		_discharge()


## Blitz von der Kugel zu einem der Ringe, auf der Seite, die man sieht.
func _discharge() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var toward := (camera.global_position - global_position).normalized()
	var way := (toward + Vector3(randf_range(-0.9, 0.9), randf_range(-0.5, 0.9), randf_range(-0.9, 0.9))).normalized()
	var k := randi() % _rings.size()
	var out := way.slide(_rings[k].global_basis.y.normalized()).normalized()
	Battle.current.effects.lightning(global_position + way * RADIUS * 1.08 * scale.x, global_position + out * RING_SIZES[k] * scale.x, BOLT, 0.5, 0.22)

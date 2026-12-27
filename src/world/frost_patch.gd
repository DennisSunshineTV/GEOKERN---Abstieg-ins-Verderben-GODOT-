class_name FrostPatch
extends Node3D
## Vereiste Bodenfläche, rund oder als Kreisausschnitt. Kündigt sich an, friert zu,
## bremst und schadet, solange man darauf steht, und zerspringt am Ende.

const PULSE := 0.6
const GROW_TIME := 0.35
const COLOR := Color(0.45, 0.82, 1.0)

var warn_time := 1.1
var life := 7.0
var damage := 8.0

var _inner := 0.0
var _outer := 3.0
## Halber Öffnungswinkel. PI = ganzer Kreis.
var _half := PI
var _age := 0.0
var _next_pulse := 0.0
var _is_frozen := false
var _view := MeshInstance3D.new()
var _crystals := MultiMeshInstance3D.new()

static var _spike_mesh: Mesh
static var _spike_material: StandardMaterial3D


## Runde Fläche.
static func disc(at: Vector3, radius: float, p_warn: float, p_life: float) -> FrostPatch:
	return _spawn(at, 0.0, 0.0, radius, PI, p_warn, p_life)


## Ausschnitt um [param at] in Richtung [param yaw] (0 = -Z).
static func sector(at: Vector3, yaw: float, inner: float, outer: float, half: float, p_warn: float, p_life: float) -> FrostPatch:
	return _spawn(at, yaw, inner, outer, half, p_warn, p_life)


static func _spawn(at: Vector3, yaw: float, inner: float, outer: float, half: float, p_warn: float, p_life: float) -> FrostPatch:
	var patch := FrostPatch.new()
	patch.position = at
	patch.rotation.y = yaw
	patch._inner = inner
	patch._outer = outer
	patch._half = half
	patch.warn_time = p_warn
	patch.life = p_life
	Battle.current.add_child(patch)
	return patch


func _ready() -> void:
	_view.mesh = build_floor(_inner, _outer, _half)
	_view.position.y = 0.04
	_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/world/shaders/frost.gdshader")
	material.set_shader_parameter(&"noise_map", preload("res://src/levels/environment/textures/noise.png"))
	_view.material_override = material
	add_child(_view)
	_view.set_instance_shader_parameter(&"warning", 1.0)
	_build_crystals()


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < warn_time:
		return
	if not _is_frozen:
		_freeze()
	var t := _age - warn_time
	var left := life - t
	_view.set_instance_shader_parameter(&"frozen", clampf(t / GROW_TIME, 0.0, 1.0) * clampf(left / 0.3, 0.0, 1.0))
	var grow := clampf(t / GROW_TIME, 0.01, 1.0) * clampf(left / 0.25, 0.01, 1.0)
	_crystals.scale = Vector3(1.0, grow, 1.0)
	if left <= 0.0:
		_shatter()
		return
	var player := Battle.current.player
	if not contains(player.global_position):
		return
	# Festgefroren: Jeder Schritt kostet Schwung.
	var flat := Vector3(player.velocity.x, 0, player.velocity.z)
	if player.is_grounded():
		player.push(-flat * minf(5.5 * delta, 0.5))
	if _age > _next_pulse:
		_next_pulse = _age + PULSE
		player.take_hit(Hit.create(Hit.Team.HAZARD, damage, player.global_position, Vector3.UP))


func contains(point: Vector3) -> bool:
	var local := global_transform.affine_inverse() * point
	var reach := Vector2(local.x, local.z).length()
	return absf(local.y) < 0.9 and reach > _inner and reach < _outer \
			and absf(atan2(-local.x, -local.z)) < _half


func _freeze() -> void:
	_is_frozen = true
	_next_pulse = _age + 0.1
	_view.set_instance_shader_parameter(&"warning", 0.0)
	_crystals.visible = true
	var middle := global_transform * Vector3(0, 0.4, -(_inner + _outer) * 0.5 if _half < PI else 0.0)
	Battle.current.effects.wave(middle, minf(_outer, 6.0), 0.4, COLOR)
	Battle.current.effects.smoke(middle, 3.0, Color(0.75, 0.88, 1.0, 0.5))
	Sound.play(&"crate_break", middle, 1.0, 0.2)


func _shatter() -> void:
	var middle := global_transform * Vector3(0, 0.4, -(_inner + _outer) * 0.5 if _half < PI else 0.0)
	Battle.current.effects.debris(middle, Color(0.7, 0.86, 0.96), 1.4)
	Sound.play(&"crate_break", middle, -4.0, 0.2)
	queue_free()


## Flacher Ring oder Kreisausschnitt in Richtung -Z. UV.x läuft von innen nach außen.
static func build_floor(inner: float, outer: float, half: float) -> ArrayMesh:
	var points := PackedVector3Array()
	var coords := PackedVector2Array()
	var normals := PackedVector3Array()
	var steps := maxi(6, roundi(half * 2.0 * outer / 1.2))
	for k in steps:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var t := (k + corner.y) / steps
			var angle := lerpf(-half, half, t)
			var reach := lerpf(inner, outer, corner.x)
			points.append(Vector3(-sin(angle), 0, -cos(angle)) * reach)
			# Ein voller Kreis hat keinen seitlichen Rand.
			coords.append(Vector2(corner.x, t if half < PI else 0.5))
			normals.append(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = coords
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Eiszapfen am Rand und verstreut in der Fläche.
func _build_crystals() -> void:
	if _spike_mesh == null:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.24
		cone.height = 1.0
		cone.radial_segments = 6
		cone.rings = 0
		_spike_mesh = cone
		_spike_material = StandardMaterial3D.new()
		_spike_material.albedo_color = Color(0.62, 0.84, 0.97)
		_spike_material.roughness = 0.12
		_spike_material.emission_enabled = true
		_spike_material.emission = Color(0.12, 0.34, 0.5)
	var count := clampi(roundi((_outer * _outer - _inner * _inner) * _half * 0.22), 8, 60)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = _spike_mesh
	batch.instance_count = count
	for k in count:
		var angle := randf_range(-_half, _half)
		var reach := sqrt(lerpf(_inner * _inner, _outer * _outer, randf()))
		if k % 3 == 0:
			reach = _outer * randf_range(0.93, 1.0)
		var tall := randf_range(0.35, 1.0) * (1.25 if k % 3 == 0 else 0.7)
		var tilt := Basis.from_euler(Vector3(randf_range(-0.35, 0.35), randf() * TAU, randf_range(-0.35, 0.35)))
		batch.set_instance_transform(k, Transform3D(tilt.scaled_local(Vector3(1.0, tall, 1.0)), Vector3(-sin(angle), 0, -cos(angle)) * reach + Vector3.UP * tall * 0.4))
	_crystals.multimesh = batch
	_crystals.material_override = _spike_material
	_crystals.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_crystals.visible = false
	add_child(_crystals)

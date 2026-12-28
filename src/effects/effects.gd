class_name Effects
extends Node3D
## Alle kurzlebigen Effekte: Funken, Trümmer, Rauch, Blitze, Bodenkreise und Strahlen.
##
## Alles ist vorab angelegt und wird wiederverwendet. Im Kampf entstehen keine Knoten.

const GRAVITY := 18.0
const FLAMES := 96

class Flare:
	var position: Vector3
	var color: Color
	var size: float
	var age := 0.0
	var life: float
	var spin: float

## Eine Flammenzunge. Sie wächst, treibt weiter und verlischt.
class Flame:
	var position: Vector3
	var drift: Vector3
	var color: Color
	var size: float
	var age := 0.0
	var life: float
	var shift: float

class Mark:
	var position: Vector3
	var normal := Vector3.UP
	var color: Color
	var radius: float
	var age := 0.0
	var life: float
	## True: wachsende Druckwelle. False: Warnfläche, die sich füllt.
	var is_wave := false
	## Folgt einem Ziel, solange die Warnung läuft.
	var target: Node3D

class Beam:
	var node: MeshInstance3D
	var color: Color
	var width: float
	var age := 1.0
	var life := 1.0

var _flares: Array[Flare] = []
var _flames: Array[Flame] = []
var _marks: Array[Mark] = []
var _beams: Array[Beam] = []
var _flare_batch: InstanceBatch
var _flame_batch: InstanceBatch
var _mark_batch: InstanceBatch
var _sparks: Array[CPUParticles3D] = []
var _debris: Array[CPUParticles3D] = []
var _smoke: Array[CPUParticles3D] = []
var _next: Dictionary[StringName, int] = {}


func _ready() -> void:
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	_flare_batch = InstanceBatch.new(quad, _shader(preload("res://src/combat/shaders/flare.gdshader")), 96)
	add_child(_flare_batch)
	var fire := _shader(preload("res://src/effects/flame.gdshader"))
	fire.set_shader_parameter(&"noise_map", preload("res://src/levels/environment/textures/noise.png"))
	_flame_batch = InstanceBatch.new(quad, fire, FLAMES)
	add_child(_flame_batch)
	var plane := PlaneMesh.new()
	plane.size = Vector2(2, 2)
	_mark_batch = InstanceBatch.new(plane, _shader(preload("res://src/combat/shaders/ground_mark.gdshader")), 48)
	add_child(_mark_batch)
	for k in 14:
		_sparks.append(_add_emitter(_create_sparks()))
	for k in 6:
		_debris.append(_add_emitter(_create_debris()))
		_smoke.append(_add_emitter(_create_smoke()))
	var tube := CylinderMesh.new()
	tube.top_radius = 1.0
	tube.bottom_radius = 1.0
	tube.height = 1.0
	tube.radial_segments = 8
	tube.rings = 0
	tube.cap_top = false
	tube.cap_bottom = false
	var beam_material := _shader(preload("res://src/combat/shaders/beam.gdshader"))
	for k in 20:
		var beam := Beam.new()
		beam.node = MeshInstance3D.new()
		beam.node.mesh = tube
		beam.node.material_override = beam_material
		beam.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.node.visible = false
		add_child(beam.node)
		_beams.append(beam)


## Zeigt jeden Effekt einmal, damit Shader hinter der Ladeblende übersetzt werden.
func prewarm(at: Vector3) -> void:
	explosion(at, 1.0, Color.ORANGE)
	mark(at, 1.0, 0.1, Color.RED)
	beam(at, at + Vector3.UP, Color.CYAN, 0.05, 0.1)
	lightning(at, at + Vector3.UP, Color.CYAN)
	smoke(at, 0.5)
	debris(at, Color.GRAY)
	flame(at, Vector3.ZERO, 0.5, Color.RED)


func _process(delta: float) -> void:
	_update_flares(delta)
	_update_flames(delta)
	_update_marks(delta)
	for item in _beams:
		if not item.node.visible:
			continue
		item.age += delta
		var t := item.age / item.life
		item.node.visible = t < 1.0
		if t < 1.0:
			_apply_beam(item, 1.0 - t)


# --- Bausteine ---------------------------------------------------------------

## Kurzer Lichtblitz, der immer zur Kamera zeigt.
func flare(at: Vector3, size: float, color: Color, life := 0.12) -> void:
	if _flares.size() >= 96:
		_flares.pop_front()
	var item := Flare.new()
	item.position = at
	item.size = size
	item.color = color
	item.life = life
	item.spin = randf() * TAU
	_flares.append(item)


## Flammenzunge, die mit [param drift] Metern je Sekunde weitertreibt.
func flame(at: Vector3, drift: Vector3, size: float, color: Color, life := 0.2) -> void:
	if _flames.size() >= FLAMES:
		_flames.pop_front()
	var item := Flame.new()
	item.position = at
	item.drift = drift
	item.size = size
	item.color = color
	item.life = life
	item.shift = randf()
	_flames.append(item)


## Warnfläche auf dem Boden. Sie füllt sich in [param time] Sekunden.
func mark(at: Vector3, radius: float, time: float, color: Color, target: Node3D = null) -> Mark:
	var item := Mark.new()
	item.position = at
	item.radius = radius
	item.life = time
	item.color = color
	item.target = target
	_marks.append(item)
	return item


## Sich ausbreitender Ring auf dem Boden.
func wave(at: Vector3, radius: float, time: float, color: Color) -> void:
	var item := mark(at, radius, time, color)
	item.is_wave = true


func sparks(at: Vector3, direction: Vector3, color: Color, strength := 1.0, spread := 65.0) -> void:
	var node := _take(_sparks, &"sparks")
	node.spread = spread
	node.global_position = at
	node.direction = direction
	node.color = color
	node.initial_velocity_min = 2.0 * strength
	node.initial_velocity_max = 8.0 * strength
	node.restart()


func debris(at: Vector3, color: Color, strength := 1.0) -> void:
	var node := _take(_debris, &"debris")
	node.global_position = at
	node.color = color
	node.initial_velocity_min = 3.0 * strength
	node.initial_velocity_max = 9.0 * strength
	node.scale_amount_min = 0.5 * strength
	node.scale_amount_max = 1.3 * strength
	node.restart()


func smoke(at: Vector3, size: float, color := Color(0.16, 0.15, 0.15, 0.7)) -> void:
	var node := _take(_smoke, &"smoke")
	node.global_position = at
	node.color = color
	node.emission_sphere_radius = size * 0.4
	node.scale_amount_min = size * 0.5
	node.scale_amount_max = size * 1.1
	node.restart()


## Staub unter den Füßen.
func dust(at: Vector3, size: float) -> void:
	smoke(at + Vector3.UP * 0.12, size, Color(0.5, 0.48, 0.46, 0.28))


## Strahl zwischen zwei Punkten, der in [param life] Sekunden verblasst.
func beam(from: Vector3, to: Vector3, color: Color, width := 0.05, life := 0.18) -> void:
	var item: Beam = _beams[0]
	for candidate in _beams:
		if not candidate.node.visible:
			item = candidate
			break
		if candidate.age / candidate.life > item.age / item.life:
			item = candidate
	item.age = 0.0
	item.life = life
	item.color = color
	item.width = width
	item.node.visible = true
	item.node.global_position = (from + to) * 0.5
	item.node.set_meta(&"axis", to - from)
	_apply_beam(item, 1.0)


## Gezackter Blitz aus mehreren Strahlen.
func lightning(from: Vector3, to: Vector3, color: Color, width := 0.03, life := 0.09) -> void:
	var length := from.distance_to(to)
	var steps := clampi(int(length / 1.6), 2, 5)
	var previous := from
	for k in range(1, steps + 1):
		var point := from.lerp(to, float(k) / steps)
		if k < steps:
			point += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * length * 0.05
		beam(previous, point, color, width, life)
		previous = point


# --- Fertige Effekte ---------------------------------------------------------

func muzzle(at: Vector3, direction: Vector3, color: Color, size := 0.35) -> void:
	flare(at + direction * 0.1, size, color, 0.07)


## Mündungsfeuer der Shotgun: ein Flammenkegel mit Funken und etwas Pulverdampf.
func fire_burst(at: Vector3, direction: Vector3, color: Color) -> void:
	var hot := color.lerp(Color(1.0, 0.75, 0.35), 0.65)
	flare(at + direction * 0.15, 0.75, hot, 0.09)
	for k in 14:
		var reach := k / 13.0
		var side := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.3 * reach
		flame(at + direction * (0.1 + reach * 1.7) + side, direction * lerpf(2.0, 6.0, reach) + side * 4.0,
				lerpf(0.13, 0.34, reach) * randf_range(0.8, 1.25), color, lerpf(0.2, 0.28, reach) * randf_range(0.8, 1.2))
	sparks(at + direction * 0.3, direction, hot, 3.0, 13.0)
	sparks(at + direction * 0.3, direction, color, 2.0, 24.0)
	smoke(at + direction * 0.5, 0.3, Color(0.3, 0.28, 0.27, 0.3))


## Feuerschweif hinter dem Schuss. Er wird mit der Entfernung dünner, so wie der Schaden.
func fire_trail(at: Vector3, direction: Vector3, color: Color, distance: float, reach: float) -> void:
	var left := pow(1.0 - clampf(distance / reach, 0.0, 1.0), 1.6)
	var side := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.2
	flame(at + side, direction * 5.0 + side * 3.0, lerpf(0.07, 0.3, left) * randf_range(0.6, 1.3), color, lerpf(0.07, 0.17, left))


## Der Feuerstoß trifft.
func fire_hit(at: Vector3, normal: Vector3, color: Color) -> void:
	for k in 4:
		var side := Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1))
		flame(at + normal * 0.15 + side * 0.15, (normal + side) * 2.5, randf_range(0.3, 0.5), color, randf_range(0.18, 0.3))


func impact(at: Vector3, normal: Vector3, color: Color) -> void:
	flare(at, 0.42, color, 0.13)
	sparks(at, normal, color, 0.7)


func explosion(at: Vector3, radius: float, color: Color) -> void:
	flare(at, radius * 1.5, Color(1.0, 0.85, 0.6).lerp(color, 0.4), 0.22)
	flare(at, radius * 0.8, Color.WHITE, 0.1)
	wave(at + Vector3.UP * 0.12, radius * 1.15, 0.38, color.lerp(Color(1, 0.7, 0.4), 0.3))
	sparks(at, Vector3.UP, color, 1.0 + radius * 0.35)
	debris(at, Color(0.25, 0.24, 0.24), clampf(radius * 0.4, 0.5, 1.6))
	smoke(at, radius * 0.7)


## Aufblitzen beim Erscheinen oder Verschwinden durch Energie.
func warp(at: Vector3, color: Color, size := 1.2) -> void:
	flare(at, size, color, 0.35)
	wave(Vector3(at.x, at.y - 0.6, at.z), size, 0.45, color)
	sparks(at, Vector3.UP, color, 0.8)


func pickup(at: Vector3, color: Color) -> void:
	flare(at, 0.7, color, 0.2)
	sparks(at, Vector3.UP, color, 0.5)


# --- Umsetzung ---------------------------------------------------------------

func _update_flares(delta: float) -> void:
	_flare_batch.begin()
	var kept := 0
	for item in _flares:
		item.age += delta
		if item.age >= item.life:
			continue
		_flares[kept] = item
		kept += 1
		var t := item.age / item.life
		var size := item.size * lerpf(0.75, 1.15, sqrt(t))
		_flare_batch.add(Transform3D(Basis.from_scale(Vector3.ONE * size), item.position),
				Color(item.color, (1.0 - t) * (1.0 - t)), item.spin)
	_flares.resize(kept)
	_flare_batch.finish()


func _update_flames(delta: float) -> void:
	_flame_batch.begin()
	var kept := 0
	for item in _flames:
		item.age += delta
		if item.age >= item.life:
			continue
		_flames[kept] = item
		kept += 1
		var t := item.age / item.life
		item.position += item.drift * (1.0 - t) * delta
		_flame_batch.add(Transform3D(Basis.from_scale(Vector3.ONE * item.size * lerpf(0.7, 1.3, sqrt(t))), item.position),
				item.color, item.shift, t)
	_flames.resize(kept)
	_flame_batch.finish()


func _update_marks(delta: float) -> void:
	_mark_batch.begin()
	var kept := 0
	for item in _marks:
		item.age += delta
		if item.age >= item.life:
			continue
		_marks[kept] = item
		kept += 1
		var t := item.age / item.life
		if is_instance_valid(item.target):
			item.position.x = item.target.global_position.x
			item.position.z = item.target.global_position.z
		var radius := item.radius * (sqrt(t) if item.is_wave else 1.0)
		var alpha := (1.0 - t) if item.is_wave else minf(item.age * 8.0, 1.0)
		_mark_batch.add(Transform3D(Basis.from_scale(Vector3(radius, 1.0, radius)),
				item.position + Vector3.UP * 0.05), Color(item.color, alpha), t,
				1.0 if item.is_wave else 0.0)
	_marks.resize(kept)
	_mark_batch.finish()


func _apply_beam(item: Beam, strength: float) -> void:
	var axis: Vector3 = item.node.get_meta(&"axis")
	var length := maxf(axis.length(), 0.01)
	var up := axis / length
	var side := up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.RIGHT).normalized()
	var width := item.width * (0.35 + 0.65 * strength)
	item.node.global_basis = Basis(side * width, axis, side.cross(up) * width)
	item.node.set_instance_shader_parameter(&"beam_color", Color(item.color, strength))


func _take(pool: Array[CPUParticles3D], key: StringName) -> CPUParticles3D:
	var index: int = _next.get(key, 0)
	_next[key] = (index + 1) % pool.size()
	return pool[index]


func _add_emitter(node: CPUParticles3D) -> CPUParticles3D:
	node.emitting = false
	node.one_shot = true
	node.explosiveness = 1.0
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_aabb = AABB(Vector3.ONE * -9.0, Vector3.ONE * 18.0)
	add_child(node)
	return node


func _create_sparks() -> CPUParticles3D:
	var node := CPUParticles3D.new()
	node.amount = 14
	node.lifetime = 0.42
	node.spread = 65.0
	node.gravity = Vector3.DOWN * GRAVITY
	node.particle_flag_align_y = true
	node.scale_amount_curve = _curve(1.0, 0.0)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.022, 0.24, 0.022)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mesh.material = material
	node.mesh = mesh
	return node


func _create_debris() -> CPUParticles3D:
	var node := CPUParticles3D.new()
	node.amount = 12
	node.lifetime = 0.9
	node.direction = Vector3.UP
	node.spread = 80.0
	node.gravity = Vector3.DOWN * GRAVITY
	node.particle_flag_rotate_y = true
	node.angular_velocity_max = 700.0
	node.scale_amount_curve = _curve(1.0, 0.2)
	node.layers = 2
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.18, 0.15, 0.12)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.metallic = 0.4
	material.roughness = 0.6
	mesh.material = material
	node.mesh = mesh
	return node


func _create_smoke() -> CPUParticles3D:
	var node := CPUParticles3D.new()
	node.amount = 7
	node.lifetime = 1.1
	node.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	node.direction = Vector3.UP
	node.spread = 60.0
	node.gravity = Vector3.UP * 0.8
	node.initial_velocity_min = 0.3
	node.initial_velocity_max = 1.6
	node.angle_max = 360.0
	node.scale_amount_curve = _curve(0.5, 1.3)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.75))
	fade.set_color(1, Color(1, 1, 1, 0))
	node.color_ramp = fade
	var mesh := QuadMesh.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/effects/smoke.gdshader")
	mesh.material = material
	node.mesh = mesh
	return node


static func _curve(from: float, to: float) -> Curve:
	var curve := Curve.new()
	curve.max_value = 2.0
	curve.add_point(Vector2(0, from))
	curve.add_point(Vector2(1, to))
	return curve


static func _shader(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

class_name LevelBaker
extends RefCounted
## Macht aus LevelGeometry eine fertige Szene: Meshes, Kollision, vorberechnetes Licht
## und einige echte Lampen, die nur Figuren beleuchten.

const Surface := LevelGeometry.Surface
const MATERIALS: Dictionary[Surface, String] = {
	Surface.CONCRETE: "concrete", Surface.STEEL: "steel", Surface.PLATES: "plates",
	Surface.GRATE: "grate", Surface.ROCK: "rock", Surface.ASPHALT: "asphalt",
	Surface.PAINT: "paint", Surface.FOLIAGE: "foliage", Surface.GLOW: "glow",
	Surface.GLASS: "glass", Surface.BEAM: "beam", Surface.ENERGY: "energy",
	Surface.CRYSTAL: "crystal", Surface.WATER: "water", Surface.PANE: "pane",
	Surface.FALL: "fall", Surface.ARMOR: "armor", Surface.MAGMA: "magma",
	Surface.LEAVES: "leaves", Surface.RUST: "rust", Surface.SOIL: "soil", Surface.SIGN: "sign",
	Surface.SHAFT: "shaft", Surface.SCREEN: "screen",
}
## Hier darf die Farbe bis 2 reichen. Gespeichert wird die Hälfte, im Alpha steht der
## Vorrang aus LevelOverlaps (siehe surface.gdshader).
const TINTED: Array[Surface] = [Surface.CONCRETE, Surface.STEEL, Surface.PLATES,
		Surface.GRATE, Surface.ROCK, Surface.ASPHALT, Surface.ARMOR, Surface.MAGMA,
		Surface.RUST, Surface.SOIL]
const COVERED: Array[Surface] = [Surface.CONCRETE, Surface.PLATES, Surface.ROCK, Surface.ASPHALT,
		Surface.SOIL]
const NO_SHADOW: Array[Surface] = [Surface.PAINT, Surface.FOLIAGE, Surface.GLOW,
		Surface.BEAM, Surface.ENERGY, Surface.CRYSTAL, Surface.WATER, Surface.PANE,
		Surface.FALL, Surface.LEAVES, Surface.SIGN, Surface.SHAFT, Surface.SCREEN]
## Leuchten selbst und brauchen kein vorberechnetes Licht.
const UNLIT: Array[Surface] = [Surface.GLOW, Surface.BEAM, Surface.ENERGY,
		Surface.CRYSTAL, Surface.WATER, Surface.PANE, Surface.FALL, Surface.SHAFT, Surface.SCREEN]
## Render-Ebene für alles Bewegliche. Echte Lampen wirken nur dort, weil ihr Licht in
## der Umgebung schon enthalten ist.
const CHARACTER_LAYER := 2
const LAMP_SPACING := 5.0
const LOWEST := -30.0
## Gemessen ab der Mitte eines Teilstücks.
const DETAIL_DISTANCE := 62.0

var cover_area := Rect2i()
## Bereiche mit eigener Spiegelung auf nassen Böden: [Mitte, Größe, Höhe der Aufnahme].
var probes: Array[Array] = []
## Rücksetzpunkte: [Position, Blickziel] in der Reihenfolge des Weges.
var checkpoints: Array[Array] = []
## Verlauf des Levels, wird neben der Umgebung gespeichert.
var path: LevelPath
var damp := 0.3
var wet := 1.0
## Erde, Moos oder Staub auf Böden und Fels. Alpha = Menge.
var ground_cover := Color.TRANSPARENT
## Spuren des Verfalls entlang des Weges, siehe [LevelDresser]. null = keine.
var dress: LevelDresser.Style
## Umgebungslicht, das auch in geschlossene Räume dringt.
var min_sky := 0.13
var lamp_scale := 1.0
## Wie farbig das Lampenlicht auf Flächen fällt. Unter 1 bleibt die Eigenfarbe der Oberflächen
## besser sichtbar, die Leuchten selbst behalten ihre Farbe.
var lamp_purity := 1.0
## Ab diesem Wert wird Lampenlicht weich begrenzt, damit helle Räume nicht überstrahlen.
## 0 = keine Grenze.
var lamp_limit := 0.0


## [param host] muss im Baum hängen, weil die Lichtberechnung die Physik benutzt.
func bake(geometry: LevelGeometry, host: Node3D) -> LevelEnvironment:
	var root := LevelEnvironment.new()
	root.name = "Environment"
	host.add_child(root)
	_add_solids(root, "Collision", geometry.solids)
	await host.get_tree().physics_frame
	await host.get_tree().physics_frame
	if dress and path:
		LevelDresser.new(geometry, host.get_world_3d().direct_space_state, path, dress).dress()
	for line in LevelOverlaps.resolve(geometry):
		push_warning("Flackert, Abstand zu klein: ", line)

	var lighting := LevelLighting.new(host.get_world_3d().direct_space_state, geometry.lamps)
	lighting.damp = damp
	lighting.wet = wet
	lighting.min_sky = min_sky
	lighting.lamp_scale = lamp_scale
	lighting.lamp_purity = lamp_purity
	lighting.lamp_limit = lamp_limit
	var visuals := _add_group(root, root, "Visuals")
	var lit: Array[LevelGeometry.Chunk] = []
	for key: Vector3i in geometry.chunks:
		if geometry.chunks[key].surface not in UNLIT:
			lit.append(geometry.chunks[key])
	var baked := lighting.bake_all(lit)
	for key: Vector3i in geometry.chunks:
		var chunk: LevelGeometry.Chunk = geometry.chunks[key]
		_add_mesh(root, visuals, key, chunk, [] if chunk.surface in UNLIT else baked[lit.find(chunk)])
	_add_lamps(root, geometry.lamps)
	_add_occluder(root, geometry.occluders)
	_add_probes(root)
	root.cover_area = cover_area
	for point in checkpoints:
		var toward: Vector3 = point[1] - point[0]
		root.checkpoints.append(Transform3D(Basis(Vector3.UP, atan2(-toward.x, -toward.z)), point[0]))
	root.cover_map = ImageTexture.create_from_image(lighting.bake_cover(cover_area, LOWEST))
	if not geometry.barriers.is_empty():
		_add_solids(root, "Barriers", geometry.barriers)
	if not geometry.player_barriers.is_empty():
		_add_solids(root, "PlayerBarriers", geometry.player_barriers)
		for body: StaticBody3D in root.get_node(^"PlayerBarriers").get_children():
			body.collision_layer = HologramMap.BARRIER_LAYER
			body.collision_mask = 0
	root.plants.assign(geometry.plants.keys())
	return root


func _add_mesh(root: Node, parent: Node, key: Vector3i, chunk: LevelGeometry.Chunk,
		baked: Array) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = chunk.positions
	arrays[Mesh.ARRAY_NORMAL] = chunk.normals
	var colors := chunk.colors
	if chunk.surface in TINTED:
		for k in colors.size():
			colors[k] = Color(colors[k] * 0.5, 1.0 - chunk.priorities[k] * 0.1)
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = chunk.indices
	var format := 0
	if chunk.surface in [Surface.SHAFT, Surface.SCREEN]:
		arrays[Mesh.ARRAY_TEX_UV] = chunk.uvs
	if chunk.surface not in UNLIT:
		arrays[Mesh.ARRAY_TANGENT] = chunk.tangents
		arrays[Mesh.ARRAY_TEX_UV] = chunk.uvs
		arrays[Mesh.ARRAY_CUSTOM0] = baked[0]
		arrays[Mesh.ARRAY_CUSTOM1] = baked[1]
		format = Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT \
				| Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
	var material: String = MATERIALS[chunk.surface]
	mesh.surface_set_material(0, load("res://src/levels/environment/materials/%s.tres" % material))
	var instance := MeshInstance3D.new()
	instance.name = "%s_%s%d_%d" % [material.capitalize(), "Detail_" if chunk.is_detail else "", key.x, key.y]
	instance.mesh = mesh
	if chunk.is_detail:
		instance.visibility_range_end = DETAIL_DISTANCE
	if chunk.surface == Surface.SHAFT:
		# Die Flächen stehen erst im Shader, das Mesh selbst ist nur eine Linie.
		instance.extra_cull_margin = 16.0
	if ground_cover.a > 0.0 and chunk.surface in COVERED:
		instance.set_instance_shader_parameter(&"ground_cover", ground_cover)
	if chunk.surface in NO_SHADOW or chunk.is_detail:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif chunk.surface in [Surface.ROCK, Surface.MAGMA]:
		# Höhlenwände zeigen nach innen und müssen trotzdem Licht von außen abhalten.
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_add_child(root, parent, instance)


## Ein Körper je Rasterfeld. Viele kleine Körper wären teurer als wenige große.
func _add_solids(root: Node, title: String, solids: Array[LevelGeometry.Solid]) -> void:
	var group := _add_group(root, root, title)
	var bodies: Dictionary[Vector2i, StaticBody3D] = {}
	for solid in solids:
		var cell := Vector2i((Vector2(solid.transform.origin.x, solid.transform.origin.z)
				/ LevelGeometry.CHUNK).floor())
		if not bodies.has(cell):
			var body := StaticBody3D.new()
			body.name = "Body_%d_%d" % [cell.x, cell.y]
			_add_child(root, group, body)
			bodies[cell] = body
		var shape := CollisionShape3D.new()
		shape.shape = solid.shape
		shape.transform = solid.transform
		_add_child(root, bodies[cell], shape)


## Fasst benachbarte Lampen zusammen: Für Figuren genügen wenige Lichter.
func _add_lamps(root: Node, lamps: Array[LevelGeometry.Lamp]) -> void:
	var group := _add_group(root, root, "CharacterLights")
	var lights: Array[OmniLight3D] = []
	for lamp in lamps:
		var position := lamp.position + lamp.direction * 0.4
		var is_covered := false
		for light in lights:
			if light.position.distance_to(position) < LAMP_SPACING:
				is_covered = true
				break
		if is_covered:
			continue
		var omni := OmniLight3D.new()
		omni.position = position
		omni.light_color = lamp.color
		omni.light_energy = clampf(lamp.energy * 0.16, 0.3, 4.0)
		omni.omni_range = lamp.reach
		omni.light_cull_mask = 1 << (CHARACTER_LAYER - 1)
		lights.append(omni)
		omni.name = "Light%d" % lights.size()
		_add_child(root, group, omni)


func _add_occluder(root: Node, triangles: PackedVector3Array) -> void:
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(triangles, PackedInt32Array(range(triangles.size())))
	var instance := OccluderInstance3D.new()
	instance.name = "Occluder"
	instance.occluder = shape
	_add_child(root, root, instance)


## Nehmen die Umgebung beim Laden einmal auf und kosten danach fast nichts.
func _add_probes(root: Node) -> void:
	var group := _add_group(root, root, "Reflections")
	for probe in probes:
		var reflection := ReflectionProbe.new()
		reflection.name = "Probe%d" % (group.get_child_count() + 1)
		reflection.position = probe[0]
		reflection.size = probe[1]
		reflection.origin_offset = Vector3(0.0, probe[2] - probe[0].y, 0.0)
		reflection.box_projection = true
		reflection.max_distance = 400.0
		reflection.cull_mask = 1
		reflection.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		reflection.update_mode = ReflectionProbe.UPDATE_ONCE
		_add_child(root, group, reflection)


static func _add_group(root: Node, parent: Node, title: String) -> Node3D:
	var group := Node3D.new()
	group.name = title
	_add_child(root, parent, group)
	return group


static func _add_child(root: Node, parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = root

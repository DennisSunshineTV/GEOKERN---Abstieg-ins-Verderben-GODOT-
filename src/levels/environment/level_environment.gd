class_name LevelEnvironment
extends Node3D
## Wurzel einer gebackenen Levelumgebung (siehe tools/bake_level.gd). Nicht von Hand
## bearbeiten: Der nächste Backvorgang überschreibt die Szene.

## Höhe der obersten Fläche je Quadratmeter. Hier endet der Regen.
@export var cover_map: Texture2D
## Vom [member cover_map] abgedeckter Bereich in Weltkoordinaten (x, z).
@export var cover_area := Rect2()
## Hier geht es nach einem Sturz weiter, in der Reihenfolge des Weges.
@export var checkpoints: Array[Transform3D] = []
## Rasterfelder mit Pflanzen am Boden, siehe [Undergrowth].
@export var plants: Array[Vector3i] = []

## Kantenlänge eines Rasterfelds in [member plants].
const PLANT_CELL := 0.6
## Godot verteilt jede Aufnahme auf mehrere Bilder: sechs Seiten, dann das Weichzeichnen.
const FRAMES_PER_REFLECTION := 9
## Eigene Ebene, damit die Hilfsansicht nur die Spiegelungsbereiche sieht.
const REFLECTION_LAYER := 1 << 19


static func get_plant_cell(point: Vector3) -> Vector3i:
	return Vector3i(floori(point.x / PLANT_CELL), roundi(point.y), floori(point.z / PLANT_CELL))


## Nimmt alle Spiegelungen auf und wartet, bis sie fertig sind. Ohne diesen Schritt
## entstehen sie erst, wenn ein Bereich ins Bild kommt, und tauchen dann sichtbar auf.
func capture_reflections() -> void:
	var probes := find_children("*", "ReflectionProbe")
	if probes.is_empty():
		return
	var bounds := AABB(to_global(probes[0].position), Vector3.ZERO)
	for probe: ReflectionProbe in probes:
		probe.layers |= REFLECTION_LAYER
		bounds = bounds.merge(probe.global_transform * AABB(probe.size * -0.5, probe.size))

	var camera := Camera3D.new()
	camera.cull_mask = REFLECTION_LAYER
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(bounds.size.x, bounds.size.z) + 20.0
	camera.far = bounds.size.y + 40.0
	var view := SubViewport.new()
	view.size = Vector2i(16, 16)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.add_child(camera)
	add_child(view)
	var above := bounds.get_center() + Vector3.UP * (bounds.size.y * 0.5 + 20.0)
	camera.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), above)

	# Das Hauptbild ist verdeckt und muss solange nicht gezeichnet werden.
	get_viewport().disable_3d = true
	for i in probes.size() * FRAMES_PER_REFLECTION:
		await get_tree().process_frame
	get_viewport().disable_3d = false
	view.queue_free()

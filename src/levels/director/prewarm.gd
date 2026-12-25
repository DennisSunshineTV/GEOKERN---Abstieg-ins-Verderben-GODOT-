class_name Prewarm
extends Node3D
## Zeigt hinter der Ladeblende einmal alles, was erst im Kampf auftaucht. So übersetzt
## Godot die Shader beim Laden und nicht mitten im Gefecht.

const SHADER_FOLDERS: Array[String] = ["res://src/combat/shaders", "res://src/world/shaders", "res://src/effects"]
const FRAMES := 4
## Abstand der Blicke entlang des Wegs in Metern.
const VIEW_SPACING := 25


## [param models] sind Szenen, die im Level später erscheinen.
static func run(level: Level, models: Array[PackedScene]) -> void:
	var stage := Prewarm.new()
	level.add_child(stage)
	var view := level.camera.global_transform
	var spot := view.origin - view.basis.z * 7.0
	stage._show_shaders(spot, view.basis)
	for index in models.size():
		var model := MachineModel.new(models[index])
		stage.add_child(model)
		model.global_position = spot + view.basis.x * (index - models.size() * 0.5) * 1.4
		model.flash(0.5)
	var battle := level.battle
	battle.effects.prewarm(spot)
	for team: Hit.Team in [Hit.Team.PLAYER, Hit.Team.ENEMY]:
		var shot := battle.projectiles.fire(team, spot, Vector3.UP * 0.1, 0.0, 0.2, Color.WHITE)
		shot.life = 0.1
	for k in FRAMES:
		await level.get_tree().process_frame
	var hero := TavenModel.new()
	stage.add_child(hero)
	hero.global_position = spot
	await stage._look_along(level.path, battle.effects)
	level.camera.make_current()
	stage.queue_free()


## Blickt an mehreren Stellen ins Level, damit auch dessen Materialien bereitstehen.
## Die gezeigten Dinge wandern mit: Je nach Lampen in der Nähe braucht Godot für
## dasselbe Material einen anderen Shader.
func _look_along(path: LevelPath, effects: Effects) -> void:
	var camera := Camera3D.new()
	camera.fov = 75.0
	camera.far = 600.0
	add_child(camera)
	camera.make_current()
	var props: Array[Node3D] = []
	for child in get_children():
		if child is Node3D and child != camera:
			props.append(child)
	for step in range(0, int(path.get_length()), VIEW_SPACING):
		var at := path.sample(step) + Vector3.UP * 3.0
		var ahead := path.sample(step + 6.0) + Vector3.UP * 2.6
		if at.distance_to(ahead) < 0.5:
			continue
		# Auch zurück: Die Startfahrt und jede Kehrtwende zeigen das Level von dort.
		for goal: Vector3 in [ahead, at * 2.0 - ahead]:
			camera.look_at_from_position(at, goal)
			var spot := at - camera.global_basis.z * 6.0
			for index in props.size():
				props[index].global_position = spot + camera.global_basis.x * (index % 5 - 2) * 1.1
			effects.prewarm(spot)
			await get_tree().process_frame


func _show_shaders(spot: Vector3, facing: Basis) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.4
	for folder in SHADER_FOLDERS:
		for file in ResourceLoader.list_directory(folder):
			if file.get_extension() != "gdshader":
				continue
			var material := ShaderMaterial.new()
			material.shader = load(folder.path_join(file))
			var view := MeshInstance3D.new()
			view.mesh = quad
			view.material_override = material
			view.layers = 2
			add_child(view)
			view.global_transform = Transform3D(facing, spot)

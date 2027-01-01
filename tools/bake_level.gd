extends SceneTree
## Baut die Umgebung eines Levels aus tools/levels/level_XX.gd und speichert sie neben
## der Levelszene.
##
## godot --headless --path . --script res://tools/bake_level.gd -- 1
## Die Kulisse des Hauptmenüs: -- menu
## Die Maschine GEOKERN und die Erdschichten der Schlusssequenz: -- geokern [Stück]

func _initialize() -> void:
	_bake.call_deferred(OS.get_cmdline_user_args())


func _bake(arguments: PackedStringArray) -> void:
	if arguments.is_empty():
		printerr("Levelnummer fehlt, zum Beispiel: -- 1")
		quit(1)
		return
	var id := "level_%s" % (arguments[0].lpad(2, "0") if arguments[0].is_valid_int() else arguments[0])
	var started := Time.get_ticks_msec()
	var host := Node3D.new()
	root.add_child(host)
	var geometry := LevelGeometry.new()
	var baker := LevelBaker.new()
	var script: GDScript = load("res://tools/levels/%s.gd" % id)
	var plan: Object = script.new()
	if not plan.has_method(&"build"):
		# Nur bewegliche Stücke mit eigenem Ordner.
		host.free()
		DirAccess.make_dir_recursive_absolute(plan.FOLDER)
		for part: String in plan.get_parts():
			if arguments.size() == 1 or part in arguments:
				await _bake_part(script.new(), part, "%s/%s.scn" % [plan.FOLDER, part])
		quit()
		return
	plan.build(geometry, baker)
	var built := Time.get_ticks_msec()
	var folder := "res://src/levels/%s" % id
	var has_own_path := baker.path != null
	if not has_own_path and ResourceLoader.exists("%s/%s_path.tres" % [folder, id]):
		baker.path = load("%s/%s_path.tres" % [folder, id])
	var environment := await baker.bake(geometry, host)
	var path := "%s/%s_environment.scn" % [folder, id]
	if &"TARGET" in script.get_script_constant_map():
		# Reine Kulisse ohne Spieler braucht keine Kollision.
		path = script.TARGET
		for group: String in ["Collision", "Barriers", "PlayerBarriers"]:
			if environment.has_node(group):
				environment.get_node(group).free()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var scene := PackedScene.new()
	scene.pack(environment)
	var error := ResourceSaver.save(scene, path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %s" % [path, error_string(error)])
	if has_own_path:
		ResourceSaver.save(baker.path, "%s/%s_path.tres" % [folder, id])
	print("%d Vertices, %d Teilstücke, %d Kollisionskörper, %d Lampen" % [
			geometry.get_vertex_count(), geometry.chunks.size(), geometry.solids.size(),
			geometry.lamps.size()])
	print("Bauen %.1f s, Licht und Speichern %.1f s" % [(built - started) / 1000.0,
			(Time.get_ticks_msec() - built) / 1000.0])
	host.free()
	if plan.has_method(&"get_parts"):
		for part: String in plan.get_parts():
			await _bake_part(script.new(), part, "%s/%s_part_%s.scn" % [folder, id, part])
	quit(0 if error == OK else 1)


## Bewegliches Stück der Umgebung: nur die Meshes samt Licht, ohne Kollision und Lampen.
func _bake_part(plan: Object, part: String, path: String) -> void:
	var host := Node3D.new()
	root.add_child(host)
	var geometry := LevelGeometry.new()
	var baker := LevelBaker.new()
	plan.build_part(part, geometry, baker)
	var piece := await baker.bake(geometry, host)
	for child in piece.get_children():
		if child.name != &"Visuals":
			child.free()
	piece.set_script(null)
	piece.name = part.capitalize()
	var scene := PackedScene.new()
	scene.pack(piece)
	var error := ResourceSaver.save(scene, path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %s, %d Vertices" % [path, error_string(error), geometry.get_vertex_count()])
	host.free()

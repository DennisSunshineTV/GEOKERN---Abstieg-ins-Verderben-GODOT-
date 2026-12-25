extends SceneTree
## Baut die Umgebung eines Levels aus tools/levels/level_XX.gd und speichert sie neben
## der Levelszene.
##
## godot --headless --path . --script res://tools/bake_level.gd -- 1

func _initialize() -> void:
	_bake.call_deferred(OS.get_cmdline_user_args())


func _bake(arguments: PackedStringArray) -> void:
	if arguments.is_empty():
		printerr("Levelnummer fehlt, zum Beispiel: -- 1")
		quit(1)
		return
	var id := "level_%02d" % arguments[0].to_int()
	var started := Time.get_ticks_msec()
	var host := Node3D.new()
	root.add_child(host)
	var geometry := LevelGeometry.new()
	var baker := LevelBaker.new()
	load("res://tools/levels/%s.gd" % id).new().build(geometry, baker)
	var built := Time.get_ticks_msec()
	var environment := await baker.bake(geometry, host)

	var scene := PackedScene.new()
	scene.pack(environment)
	var folder := "res://src/levels/%s" % id
	DirAccess.make_dir_recursive_absolute(folder)
	var path := "%s/%s_environment.scn" % [folder, id]
	var error := ResourceSaver.save(scene, path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %s" % [path, error_string(error)])
	if baker.path:
		ResourceSaver.save(baker.path, "%s/%s_path.tres" % [folder, id])
	print("%d Vertices, %d Teilstücke, %d Kollisionskörper, %d Lampen" % [
			geometry.get_vertex_count(), geometry.chunks.size(), geometry.solids.size(),
			geometry.lamps.size()])
	print("Bauen %.1f s, Licht und Speichern %.1f s" % [(built - started) / 1000.0,
			(Time.get_ticks_msec() - built) / 1000.0])
	quit(0 if error == OK else 1)

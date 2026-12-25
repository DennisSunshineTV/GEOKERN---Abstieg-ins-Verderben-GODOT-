extends SceneTree
## Erzeugt src/player/model/taven_mesh.res aus TavenSculpture.
##
## Nach Änderungen am Aussehen ausführen:
## godot --headless --path . --script res://tools/bake_taven.gd

const OUTPUT := "res://src/player/model/taven_mesh.res"
const MODULES := "res://src/player/model/taven_modules_%d.res"


func _initialize() -> void:
	var is_ok := _save(TavenSculpture.new().sculpt(), OUTPUT)
	for stage in range(1, 5):
		is_ok = _save(TavenSculpture.new().sculpt_modules(stage), MODULES % stage) and is_ok
	quit(0 if is_ok else 1)


func _save(sculptor: MeshSculptor, path: String) -> bool:
	var mesh := sculptor.build()
	# Animationen reichen über die Ruhelage hinaus. Großzügig, damit nichts verschwindet.
	mesh.custom_aabb = AABB(Vector3(-1.1, -0.6, -1.1), Vector3(2.2, 3.0, 2.2))
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %d Dreiecke, %s" % [path, sculptor.get_triangle_count(), error_string(error)])
	return error == OK

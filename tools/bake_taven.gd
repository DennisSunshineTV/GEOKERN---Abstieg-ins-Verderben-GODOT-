extends SceneTree
## Erzeugt src/player/model/taven_mesh.res aus TavenSculpture.
##
## Nach Änderungen am Aussehen ausführen:
## godot --headless --path . --script res://tools/bake_taven.gd

const OUTPUT := "res://src/player/model/taven_mesh.res"


func _initialize() -> void:
	var sculptor := TavenSculpture.new().sculpt()
	var mesh := sculptor.build()
	# Animationen reichen über die Ruhelage hinaus. Großzügig, damit nichts verschwindet.
	mesh.custom_aabb = AABB(Vector3(-1.1, -0.6, -1.1), Vector3(2.2, 3.0, 2.2))
	var error := ResourceSaver.save(mesh, OUTPUT, ResourceSaver.FLAG_COMPRESS)
	print("%s: %d Dreiecke, %s" % [OUTPUT, sculptor.get_triangle_count(), error_string(error)])
	quit(0 if error == OK else 1)

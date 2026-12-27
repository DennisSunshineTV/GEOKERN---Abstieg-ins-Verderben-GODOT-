extends SceneTree
## Erzeugt src/player/model/taven_mesh.res aus TavenSculpture und taven_head.res aus
## TavenFace und TavenHair. Nur eines davon: … -- body oder … -- head
##
## Nach Änderungen am Aussehen ausführen:
## godot --headless --path . --script res://tools/bake_taven.gd

const OUTPUT := "res://src/player/model/taven_mesh.res"
const HEAD := "res://src/player/model/taven_head.res"
const SKIN := preload("res://src/player/model/taven_skin.tres")
const HAIR := preload("res://src/player/model/taven_hair.tres")
const MODULES := "res://src/player/model/taven_modules_%d.res"


func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	var is_ok := true
	if wanted.is_empty() or wanted.has("head"):
		is_ok = _bake_head()
	if wanted.is_empty() or wanted.has("body"):
		is_ok = _bake_body(TavenSculpture.new().sculpt(), OUTPUT) and is_ok
		for stage in range(1, 5):
			is_ok = _bake_body(TavenSculpture.new().sculpt_modules(stage), MODULES % stage) and is_ok
	quit(0 if is_ok else 1)


func _bake_head() -> bool:
	var skin := MeshSculptor.new()
	TavenFace.new().sculpt(skin)
	var hair := MeshSculptor.new()
	TavenHair.new().sculpt(hair)
	return _save(MeshSculptor.combine([skin, hair], [SKIN, HAIR]), HEAD, skin.get_triangle_count() + hair.get_triangle_count())


func _bake_body(sculptor: MeshSculptor, path: String) -> bool:
	return _save(sculptor.build(), path, sculptor.get_triangle_count())


func _save(mesh: ArrayMesh, path: String, triangles: int) -> bool:
	# Animationen reichen über die Ruhelage hinaus. Großzügig, damit nichts verschwindet.
	mesh.custom_aabb = AABB(Vector3(-1.1, -0.6, -1.1), Vector3(2.2, 3.0, 2.2))
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	print("%s: %d Dreiecke, %s" % [path, triangles, error_string(error)])
	return error == OK

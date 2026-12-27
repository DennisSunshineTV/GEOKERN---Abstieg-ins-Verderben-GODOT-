class_name LevelData
extends Resource
## Beschreibung eines Levels, ohne dessen Szene zu laden.

## Vorschaubilder aus tools/bake_previews.gd.
const PREVIEW := "res://src/campaign/previews/level_%02d.jpg"

@export_range(1, 50) var number := 1
@export var title := ""
## Leer, solange das Level noch nicht gebaut ist.
@export_file("*.tscn") var scene_path := ""


func is_built() -> bool:
	return not scene_path.is_empty()


func get_display_name() -> String:
	return "Level %d" % number if title.is_empty() else "%d. %s" % [number, title]


## Null, wenn es zu dem Level kein Bild gibt.
func get_preview() -> Texture2D:
	var path := PREVIEW % number
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

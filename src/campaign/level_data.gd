class_name LevelData
extends Resource
## Beschreibung eines Levels, ohne dessen Szene zu laden.

## Vorschaubilder aus tools/bake_previews.gd.
const PREVIEW := "res://src/campaign/previews/level_%02d.jpg"

## In jedem Level liegen gleich viele.
const DATA_CORES := 3

@export_range(1, 50) var number := 1
@export var title := ""
## Leer, solange das Level noch nicht gebaut ist.
@export_file("*.tscn") var scene_path := ""

var _shards := -1


func is_built() -> bool:
	return not scene_path.is_empty()


func get_display_name() -> String:
	return "Level %d" % number if title.is_empty() else "%d. %s" % [number, title]


## Anzahl der Kernsplitter, die im Level liegen. Was Gegner und Kisten fallen lassen,
## zählt nicht mit.
func count_shards() -> int:
	if _shards < 0:
		var path := scene_path.replace(".tscn", "_layout.tres")
		_shards = (load(path) as LevelLayout).cores.size() if is_built() and ResourceLoader.exists(path) else 0
	return _shards


## Null, wenn es zu dem Level kein Bild gibt.
func get_preview() -> Texture2D:
	var path := PREVIEW % number
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

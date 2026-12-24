extends TestCase
## Vergleicht importierte Oberflächentexturen mit ihren Quelldateien.
## Alte Grafiktreiber können beim Komprimieren Datenmüll erzeugen.

const FOLDER := "res://src/levels/environment/textures"
const SAMPLES := 2000
const MAX_DEVIATION := 0.05


func test_imported_textures_match_source() -> void:
	var count := 0
	for file in DirAccess.get_files_at(FOLDER):
		if not file.ends_with(".png"):
			continue
		count += 1
		var path := FOLDER.path_join(file)
		var deviation := _deviation(path)
		check(deviation < MAX_DEVIATION, "%s weicht um %.3f ab" % [file, deviation])
	check(count > 0, "Keine Texturen gefunden")


func _deviation(path: String) -> float:
	var source := Image.load_from_file(ProjectSettings.globalize_path(path))
	var texture: Texture2D = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	var imported := texture.get_image()
	if imported.is_compressed():
		imported.decompress()
	var total := 0.0
	for i in SAMPLES:
		var x := (i * 131) % source.get_width()
		var y := (i * 577) % source.get_height()
		var expected := source.get_pixel(x, y)
		var actual := imported.get_pixel(x, y)
		# Normalen speichern nur Rot und Grün.
		total += absf(expected.r - actual.r) + absf(expected.g - actual.g)
	return total / (SAMPLES * 2.0)

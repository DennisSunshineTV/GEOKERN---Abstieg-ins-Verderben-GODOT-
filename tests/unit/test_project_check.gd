extends TestCase
## Startprüfung nach einem Pull.


func test_finds_missing_classes() -> void:
	var known: Dictionary[String, String] = ProjectCheck.get_known()
	check_equal(ProjectCheck.find_missing("res://src", known).size(), 0, "Die Liste ist vollständig")
	known.erase("ResultRow")
	check_equal(ProjectCheck.find_missing("res://src", known), PackedStringArray(["ResultRow"]), "Eine neue Klasse fällt auf")
	known["ResultRow"] = "res://src/alt.gd"
	check_equal(ProjectCheck.find_missing("res://src", known), PackedStringArray(["ResultRow"]), "Eine umgezogene auch")


func test_class_name_is_on_top() -> void:
	for path: String in ProjectCheck.get_known().values():
		check(FileAccess.get_file_as_string(path).trim_prefix("@tool").strip_edges().begins_with("class_name "), path)


func test_finds_outdated_pictures() -> void:
	check_equal(ProjectCheck.find_outdated("res://src").size(), 0, "Alles ist eingelesen")
	var noise := "res://src/levels/environment/textures/noise.png"
	check(ProjectCheck._is_outdated(noise, ["res://.godot/imported/fehlt.ctex"]), "Ein neues Bild fällt auf")

extends Node
## Autoload "ProjectCheck": liest das Projekt nach einem Pull neu ein, wenn es nötig ist.
##
## Klassenliste und umgewandelte Bilder liegen in .godot und damit nicht in Git. Wer nach
## einem Pull direkt aus dem Projektmanager startet, spielt sonst mit dem alten Stand: Skripte
## mit neuen Klassen laden nicht, Gegner und Auswertung fehlen, Bilder sind veraltet.
## Steht an erster Stelle und benutzt selbst keine Klassen des Projekts.

const ROOT := "res://src"
## Steht beim Neustart in den Argumenten, damit es bei einem Versuch bleibt.
const DONE := "project-refreshed"


func _init() -> void:
	# Im exportierten Spiel ist die Liste immer vollständig.
	if not OS.has_feature("editor") or DisplayServer.get_name() == "headless" or DONE in OS.get_cmdline_user_args():
		return
	var changes := find_missing(ROOT, get_known())
	changes.append_array(find_outdated(ROOT))
	if changes.is_empty():
		return
	print("Projekt wird neu eingelesen: ", ", ".join(changes))
	OS.alert("Das Projekt wurde aktualisiert und muss einmal neu eingelesen werden.\nDas dauert etwa eine halbe Minute. Danach startet das Spiel von selbst.", "GEOKERN")
	var project := ProjectSettings.globalize_path("res://")
	OS.execute(OS.get_executable_path(), ["--headless", "--path", project, "--import"])
	OS.create_process(OS.get_executable_path(), ["--path", project, "--", DONE])
	OS.kill(OS.get_process_id())


## Pfade aller Klassen, die Godot kennt.
static func get_known() -> Dictionary[String, String]:
	var known: Dictionary[String, String] = {}
	for entry in ProjectSettings.get_global_class_list():
		known[entry.class] = entry.path
	return known


## Namen der Klassen unter [param folder], die in [param known] fehlen oder umgezogen sind.
static func find_missing(folder: String, known: Dictionary[String, String]) -> PackedStringArray:
	var missing := PackedStringArray()
	for child in DirAccess.get_directories_at(folder):
		missing.append_array(find_missing(folder.path_join(child), known))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "gd":
			continue
		var path := folder.path_join(file)
		# class_name steht in diesem Projekt immer ganz oben, höchstens hinter @tool.
		var source := FileAccess.open(path, FileAccess.READ)
		var line := source.get_line()
		if line.begins_with("@tool"):
			line = source.get_line()
		if line.begins_with("class_name "):
			var title := line.get_slice(" ", 1).strip_edges()
			if known.get(title, "") != path:
				missing.append(title)
	return missing


## Bilder und Klänge unter [param folder], die Godot noch nicht oder nur in einer älteren
## Fassung umgewandelt hat.
static func find_outdated(folder: String) -> PackedStringArray:
	var outdated := PackedStringArray()
	for child in DirAccess.get_directories_at(folder):
		outdated.append_array(find_outdated(folder.path_join(child)))
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "import":
			continue
		var settings := ConfigFile.new()
		if settings.load(folder.path_join(file)) != OK or not settings.has_section_key("deps", "dest_files"):
			continue
		if _is_outdated(folder.path_join(file.get_basename()), settings.get_value("deps", "dest_files")):
			outdated.append(file.get_basename())
	return outdated


static func _is_outdated(source: String, targets: Array) -> bool:
	for target: String in targets:
		if not FileAccess.file_exists(target):
			return true
	if targets.is_empty() or FileAccess.get_modified_time(source) <= FileAccess.get_modified_time(targets[0]):
		return false
	# Ein Pull ändert auch das Datum gleicher Dateien. Erst der Inhalt entscheidet.
	var record := ConfigFile.new()
	var base: String = ".godot/imported/%s-%s.md5" % [source.get_file(), source.md5_text()]
	return record.load("res://" + base) != OK or record.get_value("", "source_md5", "") != FileAccess.get_md5(source)

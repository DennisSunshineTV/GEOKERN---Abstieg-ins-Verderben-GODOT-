extends Node
## Autoload "SaveService": liest und schreibt den Spielstand ausfallsicher.
##
## Geschrieben wird zuerst in eine temporäre Datei. Der vorherige Stand bleibt als
## Sicherung erhalten, damit ein Absturz beim Speichern nie den Fortschritt kostet.

signal saved

var directory := "user://saves"


func has_save() -> bool:
	return load_campaign() != null


func load_campaign() -> SaveData:
	for path: String in [_main_path(), _backup_path()]:
		var data := _read(path)
		if data:
			return data
	return null


func save_campaign(data: SaveData) -> Error:
	var error := DirAccess.make_dir_recursive_absolute(directory)
	if error != OK:
		return _fail(error)
	var temporary := directory.path_join("campaign.tmp")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return _fail(FileAccess.get_open_error())
	file.store_string(JSON.stringify(data.to_dictionary(), "\t"))
	error = file.get_error()
	file.close()
	if error != OK:
		return _fail(error)
	# Nur einen lesbaren Stand sichern. Eine defekte Datei darf die Sicherung nicht ersetzen.
	if _read(_main_path()):
		error = DirAccess.rename_absolute(_main_path(), _backup_path())
		if error != OK:
			return _fail(error)
	error = DirAccess.rename_absolute(temporary, _main_path())
	if error != OK:
		return _fail(error)
	saved.emit()
	return OK


func _main_path() -> String:
	return directory.path_join("campaign.json")


func _backup_path() -> String:
	return directory.path_join("campaign.backup.json")


func _read(path: String) -> SaveData:
	if not FileAccess.file_exists(path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("Spielstand beschädigt: %s" % path)
		return null
	var data := SaveData.from_dictionary(json.data)
	if data == null:
		push_warning("Spielstand hat ein unbekanntes Format: %s" % path)
	return data


func _fail(error: Error) -> Error:
	push_error("Speichern fehlgeschlagen: %s" % error_string(error))
	return error

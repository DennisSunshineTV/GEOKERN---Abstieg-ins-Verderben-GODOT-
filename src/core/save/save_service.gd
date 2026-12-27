extends Node
## Autoload "SaveService": liest und schreibt den Spielstand ausfallsicher.
##
## Geschrieben wird zuerst in eine temporäre Datei. Der vorherige Stand bleibt als
## Sicherung erhalten, damit ein Absturz beim Speichern nie den Fortschritt kostet.
##
## "campaign" ist der laufende Durchgang und wird automatisch gespeichert. Daneben gibt es
## [constant SLOT_COUNT] Plätze, die nur der Spieler selbst belegt.

signal saved

const CAMPAIGN := "campaign"
const SLOT_COUNT := 5

var directory := "user://saves"


func has_save() -> bool:
	return load_campaign() != null


## True, wenn mindestens ein Speicherplatz belegt ist.
func has_slots() -> bool:
	return range(1, SLOT_COUNT + 1).any(func(slot: int) -> bool: return load_slot(slot) != null)


func load_campaign() -> SaveData:
	return _load(CAMPAIGN)


func save_campaign(data: SaveData) -> Error:
	var error := _save(CAMPAIGN, data)
	if error == OK:
		saved.emit()
	return error


## Spielstand auf Platz 1 bis [constant SLOT_COUNT], null = leer.
func load_slot(slot: int) -> SaveData:
	return _load(_slot_name(slot))


func save_slot(slot: int, data: SaveData) -> Error:
	return _save(_slot_name(slot), data)


func delete_slot(slot: int) -> Error:
	return _delete(_slot_name(slot))


func delete_campaign() -> Error:
	return _delete(CAMPAIGN)


## Löscht auch die Sicherung, sonst käme der Stand beim nächsten Lesen zurück.
func _delete(title: String) -> Error:
	for path: String in [_main_path(title), _backup_path(title)]:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(path)
			if error != OK:
				return _fail(error)
	return OK


func _slot_name(slot: int) -> String:
	return "slot_%d" % slot


func _load(title: String) -> SaveData:
	for path: String in [_main_path(title), _backup_path(title)]:
		var data := _read(path)
		if data:
			return data
	return null


func _save(title: String, data: SaveData) -> Error:
	data.saved_at = int(Time.get_unix_time_from_system())
	var error := DirAccess.make_dir_recursive_absolute(directory)
	if error != OK:
		return _fail(error)
	var temporary := directory.path_join(title + ".tmp")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return _fail(FileAccess.get_open_error())
	file.store_string(JSON.stringify(data.to_dictionary(), "\t"))
	error = file.get_error()
	file.close()
	if error != OK:
		return _fail(error)
	# Nur einen lesbaren Stand sichern. Eine defekte Datei darf die Sicherung nicht ersetzen.
	if _read(_main_path(title)):
		error = DirAccess.rename_absolute(_main_path(title), _backup_path(title))
		if error != OK:
			return _fail(error)
	error = DirAccess.rename_absolute(temporary, _main_path(title))
	return OK if error == OK else _fail(error)


func _main_path(title: String) -> String:
	return directory.path_join(title + ".json")


func _backup_path(title: String) -> String:
	return directory.path_join(title + ".backup.json")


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

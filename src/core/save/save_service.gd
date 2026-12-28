extends Node
## Autoload "SaveService": liest und schreibt den Spielstand ausfallsicher.
##
## Geschrieben wird zuerst in eine temporäre Datei. Der vorherige Stand bleibt als
## Sicherung erhalten, damit ein Absturz beim Speichern nie den Fortschritt kostet.
##
## "campaign" ist der laufende Durchgang und wird automatisch gespeichert, in einem eigenen
## Ordner. Daneben gibt es [constant SLOT_COUNT] Plätze, die nur der Spieler selbst belegt:
## savegame01.json bis savegame05.json. Diese Dateien kann er auf einen anderen PC in
## denselben Ordner kopieren. "Fortsetzen" gibt es dort erst, wenn er einen Platz geladen hat.

signal saved

const CAMPAIGN := "campaign"
const BEST_TIMES := "best_times.json"
const BOSS_TIMES := "boss_times.json"
const SLOT_COUNT := 5

var directory := "user://saves"


func _ready() -> void:
	rename_old_slots()
	move_old_campaign()


## True, wenn es unter "Fortsetzen" etwas gibt.
func has_save() -> bool:
	return load_continue() != null


## Der Stand unter "Fortsetzen", null = keiner. Er gilt nur, solange sein Speicherplatz
## belegt ist. Ein Stand ohne Speicherzeit stammt aus der Zeit vor den Plätzen und zählt nie.
func load_continue() -> SaveData:
	var campaign := load_campaign()
	if campaign == null or campaign.saved_at == 0:
		return null
	if campaign.slot > 0:
		return campaign if is_slot_used(campaign.slot) else null
	return campaign if range(1, SLOT_COUNT + 1).any(is_slot_used) else null


## Auch ein beschädigter Platz zählt als belegt, sonst nähme er "Fortsetzen" mit.
func is_slot_used(slot: int) -> bool:
	var title := get_slot_name(slot)
	return FileAccess.file_exists(_main_path(title)) or FileAccess.file_exists(_backup_path(title))


func load_campaign() -> SaveData:
	return _load(CAMPAIGN)


func save_campaign(data: SaveData) -> Error:
	var error := _save(CAMPAIGN, data)
	if error == OK:
		saved.emit()
	return error


## Spielstand auf Platz 1 bis [constant SLOT_COUNT], null = leer.
func load_slot(slot: int) -> SaveData:
	return _load(get_slot_name(slot))


func save_slot(slot: int, data: SaveData) -> Error:
	return _save(get_slot_name(slot), data)


func delete_slot(slot: int) -> Error:
	return _delete(get_slot_name(slot))


## Dateiname eines Platzes ohne Endung.
func get_slot_name(slot: int) -> String:
	return "savegame%02d" % slot


## Öffnet den Ordner mit den Spielständen im Dateimanager.
func open_folder() -> Error:
	var error := DirAccess.make_dir_recursive_absolute(directory)
	return OS.shell_open(ProjectSettings.globalize_path(directory)) if error == OK else _fail(error)


## Früher hießen die Plätze slot_1 bis slot_5. Vorhandene neue Dateien bleiben unberührt.
func rename_old_slots() -> void:
	for slot in range(1, SLOT_COUNT + 1):
		var old := "slot_%d" % slot
		var title := get_slot_name(slot)
		if FileAccess.file_exists(_main_path(title)):
			continue
		# Die Sicherung zuerst: Bricht es dazwischen ab, holt der nächste Start den Rest nach.
		for paths: Array in [[_backup_path(old), _backup_path(title)], [_main_path(old), _main_path(title)]]:
			if FileAccess.file_exists(paths[0]):
				var error := DirAccess.rename_absolute(paths[0], paths[1])
				if error != OK:
					_fail(error)


## Ordner des laufenden Durchgangs. Er liegt neben [member directory], damit niemand
## "Fortsetzen" zusammen mit den Speicherplätzen auf einen anderen PC kopiert.
func get_autosave_directory() -> String:
	return directory.get_base_dir().path_join("autosave")


## Früher lag der laufende Durchgang bei den Speicherplätzen. Er zieht nur einmal um: Was
## später dort auftaucht, kommt von einem anderen PC und zählt nicht.
func move_old_campaign() -> void:
	var folder := get_autosave_directory()
	if DirAccess.dir_exists_absolute(folder):
		return
	var error := DirAccess.make_dir_recursive_absolute(folder)
	for path: String in [_main_path(CAMPAIGN), _backup_path(CAMPAIGN)]:
		var old := directory.path_join(path.get_file())
		if error == OK and FileAccess.file_exists(old):
			error = DirAccess.rename_absolute(old, path)
	if error != OK:
		# Gelingt nur, solange der Ordner leer ist. Dann versucht es der nächste Start noch einmal.
		DirAccess.remove_absolute(folder)
		_fail(error)


func delete_campaign() -> Error:
	return _delete(CAMPAIGN)


## Bestenliste, ergänzt um die Zeiten aller vorhandenen Spielstände. Eine fehlende oder
## defekte Datei ist deshalb kein Verlust, solange die Spielstände noch da sind.
func load_best_times() -> BestTimes:
	var result := _read_times(BEST_TIMES)
	result.merge(load_campaign())
	for slot in range(1, SLOT_COUNT + 1):
		result.merge(load_slot(slot))
	return result


func save_best_times(times: BestTimes) -> Error:
	return _write_times(BEST_TIMES, times)


## Bestzeiten der einzelnen Bosskämpfe.
func load_boss_times() -> BestTimes:
	return _read_times(BOSS_TIMES)


func save_boss_times(times: BestTimes) -> Error:
	return _write_times(BOSS_TIMES, times)


func _read_times(file_name: String) -> BestTimes:
	var path := directory.path_join(file_name)
	if FileAccess.file_exists(path):
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
			return BestTimes.from_dictionary(json.data)
		push_warning("Bestenliste beschädigt: %s" % path)
	return BestTimes.new()


func _write_times(file_name: String, times: BestTimes) -> Error:
	var error := DirAccess.make_dir_recursive_absolute(directory)
	if error != OK:
		return _fail(error)
	var path := directory.path_join(file_name)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return _fail(FileAccess.get_open_error())
	file.store_string(JSON.stringify(times.to_dictionary(), "\t"))
	error = file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(path + ".tmp", path)
	return OK if error == OK else _fail(error)


## Löscht auch die Sicherung, sonst käme der Stand beim nächsten Lesen zurück.
func _delete(title: String) -> Error:
	for path: String in [_main_path(title), _backup_path(title)]:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(path)
			if error != OK:
				return _fail(error)
	return OK


func _load(title: String) -> SaveData:
	for path: String in [_main_path(title), _backup_path(title)]:
		var data := _read(path)
		if data:
			return data
	return null


func _save(title: String, data: SaveData) -> Error:
	data.saved_at = int(Time.get_unix_time_from_system())
	var folder := _get_folder(title)
	var error := DirAccess.make_dir_recursive_absolute(folder)
	if error != OK:
		return _fail(error)
	var temporary := folder.path_join(title + ".tmp")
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


func _get_folder(title: String) -> String:
	return get_autosave_directory() if title == CAMPAIGN else directory


func _main_path(title: String) -> String:
	return _get_folder(title).path_join(title + ".json")


func _backup_path(title: String) -> String:
	return _get_folder(title).path_join(title + ".backup.json")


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

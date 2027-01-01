class_name SaveData
extends RefCounted
## Kampagnenfortschritt als typisiertes Objekt.

enum Difficulty { EASY, NORMAL, HARD }

## Bei Formatänderungen erhöhen und in [method from_dictionary] umwandeln.
const VERSION := 3
const LEVEL_COUNT := 50
## Anteil eines Datenkerns am Fortschritt seines Levels.
const DATA_CORE_PERCENT := 10
## Eintrag in [member loot]: In diesem Level gibt es nichts mehr zu holen.
const ALL_LOOT := "all"

var difficulty := Difficulty.NORMAL
var highest_unlocked_level := 1
var last_played_level := 1
## Gesamte Zeit in Leveln, ohne Pausen und Ladezeiten.
var play_time_seconds := 0.0
## Levelnummer -> Bestzeit in Sekunden. Enthält nur abgeschlossene Level.
var best_times: Dictionary[int, float] = {}
## Energiekerne, die Währung der Werkstatt.
var cores := 0
## Kennung aus [Upgrades] -> gekaufte Stufe.
var upgrades: Dictionary[StringName, int] = {}
## Kennung der Waffe, die zuletzt in der Hand lag. Leer = noch keine.
var weapon := &""
## Levelnummer -> gefundene Datenkerne als Bits 0 bis 2.
var data_cores: Dictionary[int, int] = {}
## Levelnummer -> Nummern der Kernsplitter, die dort schon einmal eingesammelt wurden.
var shards: Dictionary[int, PackedInt32Array] = {}
## Levelnummer -> Quellen, die ihre Energiekerne schon hergegeben haben: Gegner, Kisten,
## Kampfzonen und Boss. Jede zahlt nur einmal je Kampagne.
var loot: Dictionary[int, PackedStringArray] = {}
## Letzter Rücksetzpunkt eines angefangenen Levels. Level 0 = keiner.
var checkpoint_level := 0
var checkpoint_index := -1
## Levelzeit beim letzten Speichern in diesem Level. Nach dem Laden läuft die Uhr hier weiter.
var checkpoint_time := 0.0
## Niederlagen in diesem Level bis zum letzten Speichern.
var checkpoint_deaths := 0
## True, sobald das letzte Level geschafft ist.
var is_campaign_finished := false
## Zeitpunkt des letzten Speicherns (Unixzeit in Sekunden).
var saved_at := 0
## Speicherplatz, auf dem dieser Durchgang zuletzt lag. 0 = keiner, -1 = unbekannt, weil
## der Stand aus einer Zeit vor dieser Angabe stammt.
var slot := 0


func get_difficulty_name() -> String:
	return ["LEICHT", "MITTEL", "SCHWER"][difficulty]


func is_level_unlocked(number: int) -> bool:
	return number >= 1 and number <= highest_unlocked_level or is_level_completed(number)


func is_level_completed(number: int) -> bool:
	return best_times.has(number)


## Fortschritt über mehrere Level, der Durchschnitt aus [method get_level_percent]. Alle
## Level zusammen ergeben den Gesamtfortschritt. Abgerundet auf zwei Nachkommastellen.
func get_percent(levels: Array[LevelData]) -> float:
	var hundredths := 0
	for level in levels:
		hundredths += roundi(get_level_percent(level) * 100.0)
	return (hundredths / maxi(levels.size(), 1)) / 100.0


## Fortschritt in einem Level: Jeder Datenkern zählt [constant DATA_CORE_PERCENT], den Rest
## teilen sich die Kernsplitter zu gleichen Teilen. 100 gibt es erst, wenn alles
## eingesammelt ist. Abgerundet auf zwei Nachkommastellen.
func get_level_percent(level: LevelData) -> float:
	var total := maxi(level.count_shards(), 1)
	var found := mini(count_shards(level.number), total)
	var rest := 100 - DATA_CORE_PERCENT * LevelData.DATA_CORES
	# In ganzen Hundertsteln, damit am Ende genau 100 herauskommt.
	return (DATA_CORE_PERCENT * 100 * count_data_cores(level.number) + rest * 100 * found / total) / 100.0


## [param next] ist das Level, das dadurch frei wird. 0 = das folgende. Wer im Admin-Modus
## vorgesprungen ist, schaltet damit keine übersprungenen Level frei.
func complete_level(number: int, seconds: float, next := 0) -> void:
	next = mini(next if next > 0 else number + 1, LEVEL_COUNT)
	best_times[number] = minf(seconds, best_times.get(number, INF))
	if number <= highest_unlocked_level:
		highest_unlocked_level = maxi(highest_unlocked_level, next)
	last_played_level = next
	is_campaign_finished = is_campaign_finished or number == LEVEL_COUNT
	clear_checkpoint()


func set_checkpoint(level: int, index: int) -> void:
	checkpoint_level = level
	checkpoint_index = index


func clear_checkpoint() -> void:
	set_checkpoint(0, -1)
	checkpoint_time = 0.0
	checkpoint_deaths = 0


func has_data_core(level: int, index: int) -> bool:
	return data_cores.get(level, 0) & (1 << index) != 0


func add_data_core(level: int, index: int) -> void:
	data_cores[level] = data_cores.get(level, 0) | (1 << index)


func count_data_cores(level := 0) -> int:
	var count := 0
	for number in data_cores:
		if level == 0 or number == level:
			for bit in 3:
				count += (data_cores[number] >> bit) & 1
	return count


func add_shard(level: int, index: int) -> void:
	var found: PackedInt32Array = shards.get(level, PackedInt32Array())
	if not found.has(index):
		found.append(index)
		shards[level] = found


func has_shard(level: int, index: int) -> bool:
	return shards.has(level) and shards[level].has(index)


## Liefert true, wenn [param source] ihre Energiekerne noch nicht hergegeben hat, und merkt sie sich.
func claim_loot(level: int, source: String) -> bool:
	var claimed: PackedStringArray = loot.get(level, PackedStringArray())
	if claimed.has(ALL_LOOT) or claimed.has(source):
		return false
	claimed.append(source)
	loot[level] = claimed
	return true


func count_shards(level: int) -> int:
	return shards[level].size() if shards.has(level) else 0


func count_shards_in(levels: Array[LevelData]) -> int:
	var count := 0
	for level in levels:
		count += count_shards(level.number)
	return count


func to_dictionary() -> Dictionary:
	var splinters := {}
	for number in shards:
		splinters[str(number)] = Array(shards[number])
	var claimed := {}
	for number in loot:
		claimed[str(number)] = Array(loot[number])
	var times := {}
	for number in best_times:
		times[str(number)] = best_times[number]
	var found := {}
	for number in data_cores:
		found[str(number)] = data_cores[number]
	var bought := {}
	for id in upgrades:
		bought[str(id)] = upgrades[id]
	return {
		"version": VERSION,
		"difficulty": difficulty,
		"highest_unlocked_level": highest_unlocked_level,
		"last_played_level": last_played_level,
		"play_time_seconds": play_time_seconds,
		"best_times": times,
		"cores": cores,
		"upgrades": bought,
		"weapon": str(weapon),
		"data_cores": found,
		"shards": splinters,
		"loot": claimed,
		"checkpoint_level": checkpoint_level,
		"checkpoint_index": checkpoint_index,
		"checkpoint_time": checkpoint_time,
		"checkpoint_deaths": checkpoint_deaths,
		"is_campaign_finished": is_campaign_finished,
		"saved_at": saved_at,
		"slot": slot,
	}


## Liefert null, wenn die Daten unbrauchbar sind oder aus einer neueren
## Spielversion stammen. Einzelne Werte außerhalb des Bereichs werden begrenzt.
static func from_dictionary(source: Dictionary) -> SaveData:
	var version := _read_int(source, "version", 0)
	if version < 1 or version > VERSION:
		return null
	if version < 3:
		source = _renumber(source)
	var data := SaveData.new()
	data.difficulty = clampi(_read_int(source, "difficulty", Difficulty.NORMAL),
			Difficulty.EASY, Difficulty.HARD) as Difficulty
	data.highest_unlocked_level = clampi(
			_read_int(source, "highest_unlocked_level", 1), 1, LEVEL_COUNT)
	data.last_played_level = clampi(
			_read_int(source, "last_played_level", 1), 1, LEVEL_COUNT)
	data.play_time_seconds = maxf(_read_float(source, "play_time_seconds", 0.0), 0.0)
	var times: Variant = source.get("best_times")
	if times is Dictionary:
		for key: Variant in times:
			var number := str(key).to_int()
			if number >= 1 and number <= LEVEL_COUNT:
				data.best_times[number] = maxf(_read_float(times, key, 0.0), 0.0)
	# Ab Version 2. Ältere Stände beginnen hier mit den Vorgaben.
	data.cores = maxi(_read_int(source, "cores", 0), 0)
	var bought: Variant = source.get("upgrades")
	if bought is Dictionary:
		for key: Variant in bought:
			var id := StringName(str(key))
			if Upgrades.ENTRIES.has(id):
				data.upgrades[id] = clampi(_read_int(bought, key, 0), 0, Upgrades.ENTRIES[id].max)
			else:
				data.cores += Upgrades.get_refund(id, _read_int(bought, key, 0))
	# Eine unbekannte Waffe übergeht [method PlayerCombat.setup].
	data.weapon = StringName(str(source.get("weapon", "")))
	var found: Variant = source.get("data_cores")
	if found is Dictionary:
		for key: Variant in found:
			var number := str(key).to_int()
			if number >= 1 and number <= LEVEL_COUNT:
				data.data_cores[number] = _read_int(found, key, 0) & 7
	var splinters: Variant = source.get("shards")
	if splinters is Dictionary:
		for key: Variant in splinters:
			var number := str(key).to_int()
			if number >= 1 and number <= LEVEL_COUNT and splinters[key] is Array:
				for index: Variant in splinters[key]:
					if (index is float or index is int) and index >= 0:
						data.add_shard(number, int(index))
	data.checkpoint_level = clampi(_read_int(source, "checkpoint_level", 0), 0, LEVEL_COUNT)
	data.checkpoint_index = _read_int(source, "checkpoint_index", -1)
	data.checkpoint_time = maxf(_read_float(source, "checkpoint_time", 0.0), 0.0)
	data.checkpoint_deaths = maxi(_read_int(source, "checkpoint_deaths", 0), 0)
	data._read_loot(source.get("loot"))
	data.is_campaign_finished = source.get("is_campaign_finished") == true
	data.saved_at = maxi(_read_int(source, "saved_at", 0), 0)
	data.slot = _read_int(source, "slot", -1)
	return data


## Ältere Stände kennen die Liste nicht. Dort gelten geschaffte Level als leer geräumt.
func _read_loot(source: Variant) -> void:
	if source is not Dictionary:
		for number in best_times:
			loot[number] = PackedStringArray([ALL_LOOT])
		return
	for key: Variant in source:
		var number := str(key).to_int()
		if number >= 1 and number <= LEVEL_COUNT and source[key] is Array:
			loot[number] = PackedStringArray((source[key] as Array).map(func(entry: Variant) -> String: return str(entry)))


## Bis Version 2 hatte die Kampagne 20 Level mit vier Leveln je Kapitel.
static func _renumber(source: Dictionary) -> Dictionary:
	var result := source.duplicate()
	for key: String in ["highest_unlocked_level", "last_played_level", "checkpoint_level"]:
		if source.has(key):
			result[key] = _get_new_number(_read_int(source, key, 0))
	for key: String in ["best_times", "data_cores"]:
		if source.get(key) is Dictionary:
			var entries := {}
			for number: Variant in source[key]:
				entries[str(_get_new_number(str(number).to_int()))] = source[key][number]
			result[key] = entries
	return result


static func _get_new_number(old: int) -> int:
	return old + floori((old - 1) / 4.0) * 6 if old >= 1 and old <= 20 else old


static func _read_int(source: Dictionary, key: Variant, fallback: int) -> int:
	return int(_read_float(source, key, fallback))


static func _read_float(source: Dictionary, key: Variant, fallback: float) -> float:
	var value: Variant = source.get(key)
	return float(value) if value is float or value is int else fallback

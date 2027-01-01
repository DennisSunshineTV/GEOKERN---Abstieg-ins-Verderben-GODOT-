class_name BestTimes
extends RefCounted
## Bestzeiten je Schwierigkeitsgrad und Level, über alle Durchgänge hinweg. Sie bleiben
## erhalten, wenn ein Spielstand überschrieben oder gelöscht wird. Für einzelne Bosskämpfe
## gibt es eine zweite Liste derselben Art.

## Schwierigkeitsgrad -> Levelnummer -> Sekunden
var _times: Dictionary[int, Dictionary] = {}


func add(difficulty: SaveData.Difficulty, level: int, seconds: float) -> void:
	var times: Dictionary = _times.get_or_add(difficulty, {})
	times[level] = minf(seconds, times.get(level, INF))


## Übernimmt die Zeiten eines Spielstands, null wird übergangen.
func merge(data: SaveData) -> void:
	if data:
		for level in data.best_times:
			add(data.difficulty, level, data.best_times[level])


## Sekunden oder -1, wenn das Level so noch nie geschafft wurde.
func get_time(difficulty: SaveData.Difficulty, level: int) -> float:
	return _times.get(difficulty, {}).get(level, -1.0)


## Nur Minuten und Sekunden, zum Beispiel „1:23“. Ohne Zeit steht ein Strich.
static func format_short(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60] if seconds >= 0.0 else "–"


## Mit Tausendsteln für die Bosskämpfe, zum Beispiel „1:23,456“. Ohne Zeit steht ein Strich.
static func format(seconds: float) -> String:
	if seconds < 0.0:
		return "–"
	var total := int(seconds * 1000.0 + 0.001)
	return "%d:%02d,%03d" % [total / 60000, total / 1000 % 60, total % 1000]


func to_dictionary() -> Dictionary:
	var result := {}
	for difficulty in _times:
		var times := {}
		for level: int in _times[difficulty]:
			times[str(level)] = _times[difficulty][level]
		result[str(difficulty)] = times
	return result


## Unbrauchbare Einträge werden übergangen.
static func from_dictionary(source: Dictionary) -> BestTimes:
	var result := BestTimes.new()
	for difficulty: int in SaveData.Difficulty.values():
		var times: Variant = source.get(str(difficulty))
		if not times is Dictionary:
			continue
		for key: Variant in times:
			var level := str(key).to_int()
			var seconds: Variant = times[key]
			if level >= 1 and level <= SaveData.LEVEL_COUNT and seconds is float and seconds >= 0.0:
				result.add(difficulty as SaveData.Difficulty, level, seconds)
	return result

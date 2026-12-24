class_name SaveData
extends RefCounted
## Kampagnenfortschritt als typisiertes Objekt.

enum Difficulty { EASY, NORMAL, HARD }

## Bei Formatänderungen erhöhen und in [method from_dictionary] umwandeln.
const VERSION := 1
const LEVEL_COUNT := 20

var difficulty := Difficulty.NORMAL
var highest_unlocked_level := 1
var last_played_level := 1
var play_time_seconds := 0.0
## Levelnummer -> Bestzeit in Sekunden. Enthält nur abgeschlossene Level.
var best_times: Dictionary[int, float] = {}


func is_level_unlocked(number: int) -> bool:
	return number >= 1 and number <= highest_unlocked_level


func is_level_completed(number: int) -> bool:
	return best_times.has(number)


func complete_level(number: int, seconds: float) -> void:
	best_times[number] = minf(seconds, best_times.get(number, INF))
	highest_unlocked_level = clampi(number + 1, highest_unlocked_level, LEVEL_COUNT)
	last_played_level = mini(number + 1, LEVEL_COUNT)


func to_dictionary() -> Dictionary:
	var times := {}
	for number in best_times:
		times[str(number)] = best_times[number]
	return {
		"version": VERSION,
		"difficulty": difficulty,
		"highest_unlocked_level": highest_unlocked_level,
		"last_played_level": last_played_level,
		"play_time_seconds": play_time_seconds,
		"best_times": times,
	}


## Liefert null, wenn die Daten unbrauchbar sind oder aus einer neueren
## Spielversion stammen. Einzelne Werte außerhalb des Bereichs werden begrenzt.
static func from_dictionary(source: Dictionary) -> SaveData:
	var version := _read_int(source, "version", 0)
	if version < 1 or version > VERSION:
		return null
	var data := SaveData.new()
	data.difficulty = clampi(_read_int(source, "difficulty", Difficulty.NORMAL),
			Difficulty.EASY, Difficulty.HARD) as Difficulty
	data.highest_unlocked_level = clampi(
			_read_int(source, "highest_unlocked_level", 1), 1, LEVEL_COUNT)
	data.last_played_level = clampi(
			_read_int(source, "last_played_level", 1), 1, data.highest_unlocked_level)
	data.play_time_seconds = maxf(_read_float(source, "play_time_seconds", 0.0), 0.0)
	var times: Variant = source.get("best_times")
	if times is Dictionary:
		for key: Variant in times:
			var number := str(key).to_int()
			if number >= 1 and number <= LEVEL_COUNT:
				data.best_times[number] = maxf(_read_float(times, key, 0.0), 0.0)
	return data


static func _read_int(source: Dictionary, key: Variant, fallback: int) -> int:
	return int(_read_float(source, key, fallback))


static func _read_float(source: Dictionary, key: Variant, fallback: float) -> float:
	var value: Variant = source.get(key)
	return float(value) if value is float or value is int else fallback

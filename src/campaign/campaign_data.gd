class_name CampaignData
extends Resource
## Aufbau der Kampagne. Neue Level werden in campaign.tres eingetragen, nicht im Code.

## Jedes fünfte Level endet mit einem Hauptboss, alle anderen mit einem Miniboss.
const MAIN_BOSS_STEP := 5
## Levelnummer und Stärke der Gegner, dazwischen gleichmäßig ansteigend.
const THREAT: Array[Vector2] = [
	Vector2(1, 1), Vector2(4, 4), Vector2(11, 5), Vector2(14, 8), Vector2(21, 9), Vector2(24, 12),
	Vector2(31, 13), Vector2(34, 16), Vector2(41, 17), Vector2(44, 20), Vector2(50, 22),
]

@export var chapters: Array[ChapterData] = []


func get_level(number: int) -> LevelData:
	for chapter in chapters:
		for level in chapter.levels:
			if level.number == number:
				return level
	return null


func get_all_levels() -> Array[LevelData]:
	var result: Array[LevelData] = []
	for chapter in chapters:
		result.append_array(chapter.levels)
	return result


## So viele Kernsplitter liegen in diesen Leveln zusammen.
static func count_shards(levels: Array[LevelData]) -> int:
	var count := 0
	for level in levels:
		count += level.count_shards()
	return count


static func is_main_boss(level_number: int) -> bool:
	return level_number % MAIN_BOSS_STEP == 0


## Stärke der Gegner in einem Level.
static func get_threat(level_number: int) -> float:
	for k in range(1, THREAT.size()):
		if level_number <= THREAT[k].x:
			return remap(maxf(level_number, 1.0), THREAT[k - 1].x, THREAT[k].x, THREAT[k - 1].y, THREAT[k].y)
	return THREAT[-1].y


## Nächstes spielbares Level oder 0. Level, die noch nicht gebaut sind, entfallen.
func get_next_built(level_number: int) -> int:
	for chapter in chapters:
		for level in chapter.levels:
			if level.number > level_number and level.is_built():
				return level.number
	return 0


## Index des Kapitels, zu dem das Level gehört, oder -1.
func get_chapter_index(level_number: int) -> int:
	for index in chapters.size():
		for level in chapters[index].levels:
			if level.number == level_number:
				return index
	return -1

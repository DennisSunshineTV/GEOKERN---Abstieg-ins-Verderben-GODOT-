class_name CampaignData
extends Resource
## Aufbau der Kampagne. Neue Level werden in campaign.tres eingetragen, nicht im Code.

@export var chapters: Array[ChapterData] = []


func get_level(number: int) -> LevelData:
	for chapter in chapters:
		for level in chapter.levels:
			if level.number == number:
				return level
	return null


## Das letzte Level eines Kapitels endet mit einem Bosskampf.
func is_chapter_end(level_number: int) -> bool:
	return chapters.any(func(chapter: ChapterData) -> bool: return chapter.levels[-1].number == level_number)


## Index des Kapitels, zu dem das Level gehört, oder -1.
func get_chapter_index(level_number: int) -> int:
	for index in chapters.size():
		for level in chapters[index].levels:
			if level.number == level_number:
				return index
	return -1

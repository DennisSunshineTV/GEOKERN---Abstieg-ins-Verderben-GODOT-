extends TestCase


func test_campaign_has_five_chapters_with_consecutive_levels() -> void:
	var campaign := GameSession.CAMPAIGN
	check_equal(campaign.chapters.size(), 5, "Kapitel")
	var expected := 1
	for chapter in campaign.chapters:
		check_equal(chapter.levels.size(), 4, "Level in %s" % chapter.title)
		for level in chapter.levels:
			check_equal(level.number, expected, "Reihenfolge")
			expected += 1
	check_equal(expected - 1, SaveData.LEVEL_COUNT, "Levelanzahl passt zum Spielstand")
	check_equal(campaign.get_chapter_index(9), 2, "Level 9 liegt in Kapitel III")


func test_built_levels_exist() -> void:
	for chapter in GameSession.CAMPAIGN.chapters:
		for level in chapter.levels:
			if level.is_built():
				check(ResourceLoader.exists(level.scene_path), "Szene fehlt: %s" % level.scene_path)

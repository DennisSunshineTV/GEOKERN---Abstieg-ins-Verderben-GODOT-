extends TestCase


func test_campaign_has_five_chapters_with_consecutive_levels() -> void:
	var campaign := GameSession.CAMPAIGN
	check_equal(campaign.chapters.size(), 5, "Kapitel")
	var expected := 1
	for chapter in campaign.chapters:
		check_equal(chapter.levels.size(), 10, "Level in %s" % chapter.title)
		for level in chapter.levels:
			check_equal(level.number, expected, "Reihenfolge")
			expected += 1
	check_equal(expected - 1, SaveData.LEVEL_COUNT, "Levelanzahl passt zum Spielstand")
	check_equal(campaign.get_chapter_index(21), 2, "Level 21 liegt in Kapitel III")


func test_threat_rises_steadily() -> void:
	for number in range(2, SaveData.LEVEL_COUNT + 1):
		check(CampaignData.get_threat(number) > CampaignData.get_threat(number - 1), "Level %d ist nicht stärker als das davor" % number)
	check_close(CampaignData.get_threat(1), 1.0, "Anfang")


func test_next_level_skips_unbuilt_ones() -> void:
	var campaign := GameSession.CAMPAIGN
	var number := 1
	while campaign.get_next_built(number) > 0:
		var next := campaign.get_next_built(number)
		check(next > number and campaign.get_level(next).is_built(), "Nach Level %d kommt %d" % [number, next])
		number = next
	check(number > 40, "Die Kampagne führt bis ins letzte Kapitel")


func test_built_levels_exist() -> void:
	for chapter in GameSession.CAMPAIGN.chapters:
		for level in chapter.levels:
			if level.is_built():
				check(ResourceLoader.exists(level.scene_path), "Szene fehlt: %s" % level.scene_path)

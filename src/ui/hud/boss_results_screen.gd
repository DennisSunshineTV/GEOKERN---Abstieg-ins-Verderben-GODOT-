class_name BossResultsScreen
extends ResultsScreen
## Auswertung nach einem einzelnen Bosskampf: Zeit, Bestzeit und noch einmal.


func _fill(box: VBoxContainer) -> Control:
	var difficulty := GameSession.progress.difficulty
	_add(box, "BOSS BESIEGT", &"SectionLabel")
	_add(box, BossNames.get_title(_director.number), &"HeadingLabel")
	var grade := _add_row(box, "Schwierigkeitsgrad", GameSession.progress.get_difficulty_name())
	grade.add_theme_color_override(&"font_color", UiPalette.DIFFICULTY[difficulty])
	_add_row(box, "Zeit", BestTimes.format(_director.fight_time))
	_add_row(box, "Bestzeit", BestTimes.format(GameSession.boss_times.get_time(difficulty, _director.number)))
	if _director.is_record:
		_add(box, "Neue Bestzeit!", &"WarningLabel")
	_next.name = "Again"
	_next.text = "NOCH EINMAL"
	_next.pressed.connect(GameSession.restart_level)
	box.add_child(_next)
	_shop.name = "Bosses"
	_shop.text = "ZUR BOSSAUSWAHL"
	_shop.pressed.connect(GameSession.return_to_menu)
	box.add_child(_shop)
	return _next

class_name BossResultsScreen
extends ResultsScreen
## Auswertung nach einem einzelnen Bosskampf: Zeit, Bestzeit und noch einmal.


func _fill(box: VBoxContainer) -> Control:
	var difficulty := GameSession.progress.difficulty
	_add_header(box, "BOSS BESIEGT", BossNames.get_title(_director.number))
	_add_rows(box, [
		ResultRow.create(ResultRow.Mark.TIME, "Zeit", BestTimes.format(_director.fight_time)),
		_create_best(BestTimes.format(GameSession.boss_times.get_time(difficulty, _director.number))),
	])
	box = _add_entries(box)
	_next.name = "Again"
	_next.text = "NOCH EINMAL"
	_next.pressed.connect(GameSession.restart_level)
	box.add_child(_next)
	_shop.name = "Bosses"
	_shop.text = "ZUR BOSSAUSWAHL"
	_shop.pressed.connect(GameSession.return_to_menu)
	box.add_child(_shop)
	return _next

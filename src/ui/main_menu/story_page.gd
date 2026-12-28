class_name StoryPage
extends TextPage
## Die Geschichte zum Nachlesen: worum es geht, wer dabei ist, was in den Kapiteln geschieht
## und welche Waffen es gibt. „Worum geht es?“ wächst mit: Nach jedem geschafften Level kommt sein Teil aus
## [Journey] dazu. Kapitel, die man noch nicht erreicht hat, bleiben verschlossen.

const TITLES: PackedStringArray = ["Worum geht es?", "Personen", "Kapitel", "Waffen"]
const NEXT_PART := "Diese Geschichte wächst mit. Den nächsten Teil liest du hier, sobald du Level %d geschafft hast."
const LOCKED := "Diesen Teil der Geschichte erfährst du, sobald du das Kapitel erreichst."
const WEAPONS_NOTE := "Alle Werte gelten ohne Verbesserungen. In der Werkstatt kannst du deine Waffen stärker machen."
## Mehr Luft als zwischen zwei Absätzen im langen Text.
const LONG_GAP := 28.0


func _init() -> void:
	super("GESCHICHTE", TITLES)


func _fill() -> void:
	for part in Story.PROLOGUE:
		_add_part(_pages[0], part[0], part[1], UiPalette.AMBER, UiPalette.PAPER, LONG_GAP)
	_add_journey(_pages[0])
	for person in Story.PEOPLE:
		_add_part(_pages[1], person[0], person[1], Story.SPEAKERS[person[2]])
	for index in GameSession.CAMPAIGN.chapters.size():
		var chapter := GameSession.CAMPAIGN.chapters[index]
		var is_known := index == 0 or GameSession.is_level_unlocked(chapter.levels[0].number)
		_add_part(_pages[2], "%s   %s" % [chapter.numeral, chapter.title], Story.CHAPTERS[index] if is_known else LOCKED,
				UiPalette.AMBER if is_known else UiPalette.FAINT, UiPalette.PAPER if is_known else UiPalette.FAINT)
	var note := Label.new()
	note.theme_type_variation = &"HintLabel"
	note.text = WEAPONS_NOTE
	_pages[3].add_child(note)
	_pages[3].add_theme_constant_override(&"separation", 14)
	for index in PlayerCombat.WEAPONS.size():
		_pages[3].add_child(WeaponCard.new(PlayerCombat.WEAPONS[index], index + 1))


## Was in den geschafften Leveln geschah.
func _add_journey(page: Control) -> void:
	for chapter in GameSession.CAMPAIGN.chapters:
		for level in chapter.levels:
			if not _is_told(level.number):
				_add_part(page, "Wie es weitergeht", NEXT_PART % level.number, UiPalette.FAINT, UiPalette.MUTED, LONG_GAP)
				return
			_add_part(page, "Level %d   %s" % [level.number, level.title], Journey.PARTS[level.number], UiPalette.AMBER, UiPalette.PAPER, LONG_GAP)


static func _is_told(number: int) -> bool:
	return GameSession.is_admin() or GameSession.progress != null and GameSession.progress.is_level_completed(number)

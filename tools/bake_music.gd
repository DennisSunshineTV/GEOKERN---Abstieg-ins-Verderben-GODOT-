extends SceneTree
## Komponiert und erzeugt die Musik und die Umgebungsgeräusche.
##
## Level 2 bis 50, einzeln oder mehrere: -- 2 17 50
## Boss und Umgebung je Kapitel: -- chapter 1 2 3 4 5
## Hauptmenü und Sieg: -- menu
##
## godot --headless --path . --script res://tools/bake_music.gd -- 2 3 4
##
## Jedes Level hat level_XX_explore und level_XX_combat: gleich lang, gleiche Tonart. Beide
## laufen im Spiel gleichzeitig, im Kampf kommt die zweite Spur nahtlos dazu.

func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	if "menu" in arguments:
		var music := ChapterMusic.new()
		music.bake_menu()
		music.bake_victory()
	elif "chapter" in arguments:
		for argument in arguments.slice(1):
			ChapterMusic.new().bake_chapter(argument.to_int())
	else:
		for argument in arguments:
			LevelMusic.new().bake(argument.to_int())
	quit()

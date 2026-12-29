extends SceneTree
## Erzeugt alle Modelle aus tools/models. Nach Änderungen am Aussehen ausführen:
## godot --headless --path . --script res://tools/bake_models.gd
## Nur eine Gruppe: ... -- weapons


func _initialize() -> void:
	var groups := OS.get_cmdline_user_args()
	if groups.is_empty():
		groups = ["weapons", "enemies", "bosses", "props", "devices"]
	for group in groups:
		var path := "res://tools/models/%s_models.gd" % group.trim_suffix("s").replace("bosse", "boss").replace("enemie", "enemy")
		load(path).new().bake()
	quit()

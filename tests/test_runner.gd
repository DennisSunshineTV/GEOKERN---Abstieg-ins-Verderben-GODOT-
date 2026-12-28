extends Node
## Führt alle Tests aus und beendet sich mit Exitcode 0 (bestanden) oder 1.
##
## Aufruf: godot --headless --path . res://tests/test_runner.tscn
## Nur eine Gruppe: ... res://tests/test_runner.tscn -- unit
## Nur eine Datei: ... res://tests/test_runner.tscn -- levels/test_level_02.gd

const TEST_ROOT := "res://tests"
## Spielzeit ohne Zeitraffer. Mit --fixed-fps vergeht sie schneller als die echte Zeit.
const TIME_LIMIT := 300.0


func _ready() -> void:
	# Eigene Pfade, damit Tests nie echte Spielstände oder Einstellungen berühren.
	# Die Prozessnummer erlaubt mehrere Testläufe gleichzeitig.
	var test_data := "user://test_data/%d" % OS.get_process_id()
	SaveService.directory = test_data.path_join("saves")
	Settings.file_path = test_data.path_join("settings.cfg")
	DirAccess.make_dir_recursive_absolute(SaveService.directory)
	Input.ignore_joypad_on_unfocused_application = false
	# Ein hängender Test soll als Fehler enden und nicht endlos laufen.
	get_tree().create_timer(TIME_LIMIT, true, false, true).timeout.connect(func() -> void:
		printerr("Zeitlimit von %d Sekunden überschritten" % int(TIME_LIMIT))
		get_tree().quit(1))
	# Tests wechseln Szenen. Der Runner hängt daher direkt an der Wurzel.
	reparent.call_deferred(get_tree().root)
	_run.call_deferred()


func _run() -> void:
	get_tree().current_scene = null
	# Beim Start wurden Spielstand und Einstellungen des Spielers schon geladen.
	GameSession.progress = null
	GameSession.best_times = BestTimes.new()
	GameSession.boss_times = BestTimes.new()
	Settings.reset_to_defaults()
	var groups := OS.get_cmdline_user_args()
	if groups.is_empty():
		groups = ["unit", "integration", "player", "gameplay", "levels"]
	var total := 0
	var failed := 0
	for group in groups:
		var folder := TEST_ROOT.path_join(group)
		var files := DirAccess.get_files_at(folder)
		if group.ends_with(".gd"):
			files = [group.get_file()]
			folder = folder.get_base_dir()
		for file in files:
			if not file.ends_with(".gd"):
				continue
			var script: GDScript = load(folder.path_join(file))
			for method in script.get_script_method_list():
				var method_name: String = method.name
				if not method_name.begins_with("test_"):
					continue
				total += 1
				if not await _run_test(script, method_name, file):
					failed += 1
	print("\n%d Tests, %d fehlgeschlagen" % [total, failed])
	get_tree().quit(1 if failed > 0 or total == 0 else 0)


func _run_test(script: GDScript, method: String, file: String) -> bool:
	var test: TestCase = script.new()
	add_child(test)
	@warning_ignore("redundant_await")
	await test.before_each()
	await test.call(method)
	@warning_ignore("redundant_await")
	await test.after_each()
	var passed := test.failures.is_empty()
	print("%s  %s :: %s" % ["OK    " if passed else "FEHLER", file, method])
	for message in test.failures:
		print("        ", message)
	test.free()
	return passed

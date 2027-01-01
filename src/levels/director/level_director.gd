class_name LevelDirector
extends Node3D
## Regie eines Levels: stellt Gegner, Sammelstücke und Fallen auf, führt durch Kampfzonen
## und Bosskampf und kümmert sich um Niederlage, Fortschritt und Levelende.

signal level_finished

enum Stage { INTRO, EXPLORE, BOSS_INTRO, BOSS, VICTORY, FINALE }

## So viele Sekunden kann man nach dem Boss noch umherlaufen und Kerne einsammeln, bevor das
## Level endet. Solange läuft unten rechts eine Leiste ab.
const ROAM_TIME := 10.0
## Startfahrt: Dauer und Übergang zur Kamera der Figur.
const INTRO_TIME := 6.5
const INTRO_BACK := 0.5
## So weit voraus blickt die Kamera dabei, in Metern.
const INTRO_AHEAD := 12.0
## Abstand der Wegpunkte, denen die Startfahrt folgt, in Metern.
const INTRO_STEP := 2.5

const FALL_DAMAGE := 20.0
const GATE_WIDTH := 26.0
const MINI_BOSS_CORES := 40
const MAIN_BOSS_CORES := 90
## Ab so vielen Niederlagen hilft das Spiel nach.
const HELP_AFTER := 3
## Leuchtfarbe der Kraftfelder und Düsen je Kapitel.
const CHAPTER_COLORS: Array[Color] = [
	Color(1.0, 0.5, 0.14), Color(0.2, 0.8, 1.0), Color(1.0, 0.36, 0.08), Color(0.45, 0.55, 1.0), Color(1.0, 0.7, 0.2),
]
const VENT_COLORS: Array[Color] = [
	Color(0.62, 0.72, 0.8), Color(0.15, 0.8, 1.0), Color(1.0, 0.4, 0.08), Color(0.5, 0.45, 1.0), Color(1.0, 0.66, 0.2),
]
## Abweichende Düsen und Bodenfelder einzelner Level.
const TRAP_COLORS: Dictionary[int, Color] = {
	17: Color(1.0, 0.72, 0.2), 19: Color(0.6, 0.88, 1.0), 20: Color(1.0, 0.42, 0.08),
	26: Color(0.92, 0.88, 0.82), 27: Color(0.76, 0.60, 1.0), 30: Color(1.0, 0.62, 0.24),
	46: Color(0.62, 0.84, 1.0), 47: Color(0.60, 0.42, 1.0), 48: Color(1.0, 0.30, 0.20),
}
## Level, deren Laserschranken hin und her fahren.
const MOVING_LASERS: Array[int] = [8]
## Gegner nach Gefährlichkeit: Klasse, Punkte, erstes Level, am Boden.
static var _roster: Array[Array] = [
	[DroneEnemy, 1.0, 1, false], [CrawlerEnemy, 1.0, 1, true], [TrooperEnemy, 2.0, 2, true],
	[RollerEnemy, 1.0, 3, true], [TurretEnemy, 2.0, 4, true], [ChargerEnemy, 3.0, 8, true],
	[BulwarkEnemy, 3.0, 13, true], [StalkerEnemy, 2.0, 21, true],
]

var level: Level
var layout: LevelLayout
var hud: Hud
var pickups := Pickups.new()
var cinematic := Cinematic.new()
var stage := Stage.INTRO
var number := 1
## Stärke der Gegner, siehe [method CampaignData.get_threat].
var threat := 1.0
var chapter := 0
var encounters: Array[Encounter] = []
var active: Encounter
var boss: Boss
## Der Steuerstand mit dem letzten Countdown. Nur im letzten Level.
var finale: FinalRepair
## In diesem Durchgang gefundene Energiekerne.
var cores_found := 0
## Nur der Bosskampf aus dem Hauptmenü, ohne den Weg dorthin und ohne Belohnung.
var is_boss_only := false
## Dauer des laufenden Bosskampfs, ohne Vorstellung und Pausen.
var fight_time := 0.0
## True nach einem Bosskampf in neuer Bestzeit.
var is_record := false

var _story: Dictionary
var _beacons: Array[Beacon] = []
var _gate: Barrier
var _boss_type: GDScript
var _defeats := 0
## Weiteste Phase, die der Bosskampf bisher erreicht hat.
var _boss_phase := 0
var _random := RandomNumberGenerator.new()
var _way := PackedVector3Array()
var _progress := 0
var _has_seen_boss := false
var _lines_used := 0
var _is_resetting := false
var _is_warned := false
var _roam: SceneTreeTimer
## Angesparter Bruchteil des nächsten Heilpakets, siehe [method _drop_healing].
var _healing_change := 0.5
## Angesparter Bruchteil des Kernsammlers.
var _core_change := 0.0


func _init(p_level: Level, p_layout: LevelLayout) -> void:
	level = p_level
	layout = p_layout
	number = maxi(GameSession.current_level, 1)
	is_boss_only = GameSession.is_boss_fight
	threat = CampaignData.get_threat(number)
	chapter = maxi(GameSession.CAMPAIGN.get_chapter_index(number), 0)
	_story = Story.get_level(number)


func _ready() -> void:
	_random.seed = number * 131
	for step in int(level.path.get_length()):
		_way.append(level.path.sample(step))
	add_child(cinematic)
	add_child(pickups)
	add_child(ShadowBlobs.new())
	_place_pickups()
	_place_props()
	_place_encounters()
	_place_beacons()
	pickups.collected.connect(_on_collected)
	level.battle.enemy_defeated.connect(_on_enemy_defeated)
	level.player.health.died.connect(_on_player_died)
	hud = Hud.new(self)
	add_child(hud)
	if number == SaveData.LEVEL_COUNT and not is_boss_only:
		_place_finale()
	_skip_to_start()


# --- Ablauf -------------------------------------------------------------------

## Beginnt nach dem Laden. Beim Fortsetzen entfällt der Vorspann.
func begin() -> void:
	for encounter in encounters:
		encounter.find_rim()
	if is_boss_only:
		# Der Kampf beginnt mit dem nächsten Schritt von selbst.
		stage = Stage.EXPLORE
		Sound.play_ambience(chapter)
		return
	if level.start_index < 0 and DisplayServer.get_name() != "headless":
		await _play_intro()
	if stage == Stage.FINALE:
		Sound.play_music(&"boss", number)
		Sound.play_ambience(chapter)
		hud.radio(Story.FINALE.resumed)
		return
	stage = Stage.EXPLORE
	Sound.play_music(&"explore", number)
	Sound.play_ambience(chapter)
	hud.radio(_story.intro if level.start_index < 0 else [["KORA", "Alle Systeme wieder bereit. Weiter geht es."]])


func get_objective() -> String:
	match stage:
		Stage.BOSS, Stage.BOSS_INTRO:
			return "Besiege %s" % (boss.display_name if boss else "")
		Stage.FINALE:
			return finale.get_objective()
		Stage.VICTORY:
			return ""
	if active:
		return active.get_objective()
	if _is_gate_near() and _count_open() > 0:
		return "Das Tor ist gesperrt: noch %d Kampfzone%s offen" % [_count_open(), "" if _count_open() == 1 else "n"]
	for encounter in encounters:
		if encounter.state != Encounter.State.DONE:
			return encounter.step.get("way", _story.objective)
	return Missions.LAST_WAY.get(number, _story.objective)


## Verbleibende Sekunden zum Umherlaufen nach dem Boss, sonst -1.
func get_roam_left() -> float:
	return _roam.time_left if _roam and _roam.time_left > 0.0 else -1.0


func get_progress() -> float:
	return active.get_progress() if active else -1.0


## Restzeit der laufenden Aufgabe in Sekunden, sonst -1.
func get_seconds_left() -> int:
	return active.get_seconds_left() if active else -1


## Ort der Zielmarke. Vector3.INF = keine.
func get_marker() -> Vector3:
	if stage == Stage.FINALE:
		return finale.get_marker()
	if stage != Stage.EXPLORE:
		return Vector3.INF
	if active:
		return active.get_marker() if active.is_left or active.kind not in [Encounter.Kind.CLEAR, Encounter.Kind.REPEL] else Vector3.INF
	for encounter in encounters:
		if encounter.state != Encounter.State.DONE:
			return encounter.get_marker()
	return Vector3(layout.gate.x, layout.gate.y + 2.0, layout.gate.z)


## Ein Rücksetzpunkt gilt erst, wenn die Kampfzonen davor geschafft sind. Sonst käme die
## Figur nach einer Niederlage hinter der offenen Zone zurück.
func allows_checkpoint(at: Vector3) -> bool:
	var distance := 0
	for step in _way.size():
		if _way[step].distance_squared_to(at) < _way[distance].distance_squared_to(at):
			distance = step
	for encounter in encounters:
		if encounter.state != Encounter.State.DONE and encounter.spot.distance < distance:
			return false
	return true


func _physics_process(delta: float) -> void:
	if stage == Stage.BOSS:
		fight_time += delta
	if stage != Stage.EXPLORE or level.player.is_down or _is_resetting:
		return
	if is_boss_only:
		_start_boss()
		return
	var at := level.player.global_position
	_update_progress(at)
	if active == null:
		for encounter in encounters:
			if encounter.state == Encounter.State.WAITING and encounter.contains(at, 1.6) and level.player.is_grounded():
				encounter.start()
				return
		_gate.set_closed(_count_open() > 0)
		if _count_open() == 0:
			var offset := at - level.path.arena
			if Vector2(offset.x, offset.z).length() < level.path.arena_radius - 6.0 and absf(offset.y) < 4.0:
				_start_boss()


func _start_boss() -> void:
	stage = Stage.BOSS_INTRO
	fight_time = 0.0
	_gate.set_closed(true)
	_spawn_boss()
	level.battle.projectiles.clear_enemy_shots()
	Sound.play_music(&"boss", number)
	if DisplayServer.get_name() == "headless" or _has_seen_boss:
		await get_tree().create_timer(1.0, false).timeout
	else:
		_has_seen_boss = true
		await _play_boss_intro()
	if not is_instance_valid(boss) or stage != Stage.BOSS_INTRO:
		return
	stage = Stage.BOSS
	if _defeats >= HELP_AFTER:
		boss.skip_to_phase(_boss_phase)
	hud.show_boss(boss)
	boss.begin_fight()


## Modelle, die [Prewarm] beim Laden einmal zeigt.
func get_models() -> Array[PackedScene]:
	_boss_type = _load_boss_type()
	var models: Array[PackedScene] = [FieldGenerator.MODEL, preload("res://src/enemies/models/crawler.scn")]
	for step: Dictionary in Missions.LEVELS.get(number, []):
		if step.has("skin"):
			models.append(FieldGenerator.SKINS[step.skin].model)
		if step.has("item"):
			models.append(QuestItem.MODELS[step.item])
	return models


func _load_boss_type() -> GDScript:
	for file in ResourceLoader.list_directory("res://src/bosses/types"):
		if file.begins_with("boss_%02d_" % number) and file.get_extension() == "gd":
			return load("res://src/bosses/types/" + file)
	return null


func _spawn_boss() -> void:
	if _boss_type == null:
		_boss_type = _load_boss_type()
	boss = _boss_type.new()
	var entrance := Vector3(layout.gate.x, 0, layout.gate.z) - Vector3(level.path.arena.x, 0, level.path.arena.z)
	boss.arena = level.path.arena
	boss.arena_radius = level.path.arena_radius
	var place := level.path.arena - entrance.normalized() * 9.0
	var ground := level.battle.find_floor(place, 2.5, 3.0)
	if not is_nan(ground):
		place.y = ground
	boss.position = place
	boss.rotation.y = atan2(-entrance.x, -entrance.z)
	boss.territory = Vector4(boss.arena.x, boss.arena.y, boss.arena.z, INF)
	boss.defeated.connect(_on_boss_defeated)
	boss.phase_changed.connect(_on_boss_phase_changed)
	add_child(boss)


func _on_boss_phase_changed(phase: int) -> void:
	_boss_phase = maxi(_boss_phase, phase)
	hud.flash_boss()
	# Heilung für die nächste Phase, abseits des Bosses.
	var away := (level.player.global_position - boss.global_position) * Vector3(1, 0, 1)
	_drop_healing(level.player.global_position + away.normalized() * 2.0 + Vector3.UP * 1.5, 2)


func _on_boss_defeated(_enemy: Enemy) -> void:
	# Die Levelzeit endet mit dem Boss. Explosion, Einsammeln und Finale zählen nicht mit.
	GameSession.stop_clock()
	hud.hide_boss()
	if finale:
		_open_finale(boss.get_aim_position())
	else:
		_win(boss.get_aim_position(), 2.8)


## Belohnung, Jubel und Auswertung. [param pause] lässt die letzte Explosion ausklingen.
func _win(at: Vector3, pause: float) -> void:
	stage = Stage.VICTORY
	Sound.play_music(&"", number)
	level.player.health.heal(1000.0)
	# Beim Einsammeln soll keine Falle den Sieg verderben.
	level.player.is_protected = true
	if is_boss_only:
		is_record = GameSession.complete_boss_fight(fight_time)
	await get_tree().create_timer(pause, false).timeout
	Sound.play_music(&"victory", number)
	if not is_boss_only:
		_pay_boss(at)
		hud.radio([_story.win] if _story.win[0] is String else _story.win, true)
		await get_tree().create_timer(4.2, false).timeout
		# Zeit zum Umsehen und Einsammeln.
		_roam = get_tree().create_timer(ROAM_TIME, false)
		await _roam.timeout
	await _play_victory()
	if not is_boss_only:
		is_record = GameSession.complete_level()
	level_finished.emit()
	hud.show_results(self)


func _pay_boss(at: Vector3) -> void:
	if not _claim("boss"):
		return
	var cores := MAIN_BOSS_CORES if CampaignData.is_main_boss(number) else MINI_BOSS_CORES
	pickups.scatter(Pickups.Kind.CORE, at, cores / 2)
	_add_cores(cores - cores / 2)


# --- Finale -------------------------------------------------------------------

func _place_finale() -> void:
	finale = FinalRepair.new()
	finale.position = level.path.arena
	finale.rotation.y = level.path.arena_yaw
	finale.machine = level.machine
	finale.stand_reached.connect(_on_stand_reached)
	finale.countdown_started.connect(_on_countdown_started)
	finale.task_done.connect(func(index: int) -> void:
		if index < Story.FINALE.tasks.size():
			hud.radio([Story.FINALE.tasks[index]], true))
	finale.failed.connect(_on_finale_failed)
	finale.finished.connect(_on_finale_finished)
	add_child(finale)
	hud.show_countdown(finale)


## Nach dem Sieg über ASTRAVORN: Belohnung, dann ist der Weg zur Steuerung frei.
func _open_finale(at: Vector3) -> void:
	stage = Stage.FINALE
	Sound.play_music(&"", number)
	level.player.health.heal(1000.0)
	await get_tree().create_timer(2.8, false).timeout
	_pay_boss(at)
	hud.radio(_story.win, true)
	await get_tree().create_timer(1.6, false).timeout
	Sound.play_music(&"boss", number)
	finale.open()


## Eigener Speicherpunkt, damit ein Fehlschlag nicht den Bosskampf wiederholt.
func _on_stand_reached() -> void:
	level.player.health.heal(1000.0)
	if GameSession.progress and GameSession.current_level > 0:
		GameSession.progress.set_checkpoint(number, FinalRepair.SAVE_INDEX)
		GameSession.save()
	hud.toast("Steuerstand erreicht", _get_save_note())
	hud.radio(Story.FINALE.stand, true)


func _on_countdown_started() -> void:
	hud.radio(Story.FINALE.start, true)
	var left := get_tree().create_timer(FinalRepair.SECONDS - 20.0, false)
	await left.timeout
	if finale.state == FinalRepair.State.RUNNING and finale.time_left < 21.0:
		hud.radio(Story.FINALE.hurry, true)


## Die Zeit ist um: Lichtblitz, dann beginnt nur der Countdown von vorn.
func _on_finale_failed() -> void:
	if _is_resetting:
		return
	_is_resetting = true
	level.player.is_controllable = false
	Sound.play_ui(&"boss_down", 2.0)
	level.camera.add_shake(1.6)
	hud.show_meltdown()
	await get_tree().create_timer(3.0, false).timeout
	_reset()
	level.player.health.heal(1000.0)
	level.player.is_controllable = true
	hud.fade(Color.TRANSPARENT, 0.6)
	hud.radio(Story.FINALE.failed, true)
	_is_resetting = false


func _on_finale_finished() -> void:
	stage = Stage.VICTORY
	Sound.play_music(&"", number)
	level.player.health.heal(1000.0)
	GameSession.complete_level()
	level_finished.emit()
	var ending := Ending.new(self)
	add_child(ending)
	await ending.play()
	if GameSession.is_unsaved:
		await _offer_saving()
	GameSession.return_to_menu()


## Letzte Gelegenheit, eine nie gespeicherte Kampagne zu behalten.
func _offer_saving() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = UiPalette.INK
	layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	layer.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var menu := SaveMenu.new(SaveMenu.Mode.SAVE)
	center.add_child(menu)
	GameInput.gameplay_active = false
	menu.focus_first()
	await menu.closed


func _get_save_note() -> String:
	return "Noch nicht gespeichert (Pause > Spielstand speichern)" if GameSession.is_unsaved else "Fortschritt gespeichert"


# --- Zwischensequenzen --------------------------------------------------------

func _play_intro() -> void:
	var player := level.player
	cinematic.begin()
	hud.set_letterbox(true)
	hud.hide_vitals(true)
	if GameSession.CAMPAIGN.chapters[chapter].levels[0].number == number:
		await _play_chapter_card()
	hud.show_title("%s" % GameSession.CAMPAIGN.chapters[chapter].title, GameSession.CAMPAIGN.get_level(number).get_display_name())
	# Den Weg entlang zurück bis hinter die Figur. Der Blick geht dabei immer nach vorn ins
	# Level, damit man beim Losspielen schon richtig herum steht.
	level.camera.snap_to_target()
	var view := level.camera.global_transform
	var forward := Vector3.FORWARD.rotated(Vector3.UP, player.facing)
	var points := PackedVector3Array()
	var anchors := PackedVector3Array()
	var aims := PackedVector3Array()
	var start := 0
	for step in mini(40, _way.size()):
		if _way[step].distance_squared_to(player.global_position) < _way[start].distance_squared_to(player.global_position):
			start = step
	var far := mini(30, _way.size() - 1 - start)
	for k in range(int(far / INTRO_STEP), 0, -1):
		var step := k * INTRO_STEP
		var at := _get_way_point(start + step)
		# Was noch hinter oder neben der Figur liegt, gehört nicht zur Fahrt.
		if (at - player.global_position).dot(forward) < 3.0:
			continue
		points.append(at + Vector3.UP * lerpf(2.8, 4.2, step / far))
		anchors.append(at + Vector3.UP * 1.5)
		aims.append(_get_way_point(start + step + INTRO_AHEAD) + Vector3.UP * 1.6)
	# Über den Kopf der Figur hinweg, nicht durch sie hindurch.
	var head := player.global_position + Vector3.UP * 1.5
	var above := player.global_position + Vector3.UP * 2.9 + forward * 0.5
	var aim := head + forward * INTRO_AHEAD
	if not points.is_empty():
		# Beginnt der Weg erst ein Stück vor der Figur, bleibt die Fahrt trotzdem gleich schnell.
		var count := roundi(points[-1].distance_to(above) / INTRO_STEP)
		var from := points.size() - 1
		for k in range(1, count):
			var share := float(k) / count
			points.append(points[from].lerp(above, share))
			anchors.append(anchors[from].lerp(head, share))
			aims.append(aims[from].lerp(aim, share))
	points.append(above)
	anchors.append(head)
	aims.append(aim)
	points.append(view.origin)
	anchors.append(head)
	aims.append(view.origin - view.basis.z * INTRO_AHEAD)
	await cinematic.fly_back(points, anchors, aims, view, INTRO_TIME)
	await cinematic.blend_back(INTRO_BACK)
	_end_cinematic()


## Punkt auf dem Weg, [param step] in Metern.
func _get_way_point(step: float) -> Vector3:
	var index := clampi(int(step), 0, _way.size() - 1)
	return _way[index].lerp(_way[mini(index + 1, _way.size() - 1)], fmod(step, 1.0))


## Schwarzbild mit Kapitelname und Lage der Dinge.
func _play_chapter_card() -> void:
	var data := GameSession.CAMPAIGN.chapters[chapter]
	hud.show_card("KAPITEL %s" % data.numeral, data.title, Story.CHAPTERS[chapter])
	await cinematic.wait(9.0)
	hud.hide_card()


func _play_boss_intro() -> void:
	cinematic.begin()
	hud.set_letterbox(true)
	hud.hide_vitals(true)
	var entrance := (Vector3(layout.gate.x, 0, layout.gate.z) - Vector3(level.path.arena.x, 0, level.path.arena.z)).normalized()
	var side := entrance.cross(Vector3.UP)
	var focus := func(t: float) -> Vector3:
		return (boss.get_aim_position() if is_instance_valid(boss) else level.path.arena).lerp(level.path.arena + Vector3.UP * 5.0, 0.15 * (1.0 - t))
	hud.radio([_story.boss] if _story.boss[0] is String else _story.boss, true)
	var base := boss.global_position
	base.y = level.path.arena.y
	await cinematic.fly(PackedVector3Array([
		base + entrance * 17.0 + side * 9.0 + Vector3.UP * 1.4,
		base + entrance * 13.0 + side * 3.0 + Vector3.UP * 1.8,
		base + entrance * 11.0 - side * 4.0 + Vector3.UP * 2.6]), focus, 3.4)
	if is_instance_valid(boss):
		hud.show_boss_card(boss.display_name, boss.epithet)
		Sound.play(&"roar", boss.global_position, 4.0)
		boss.model.set_charge(2.5)
	await cinematic.wait(1.7)
	if is_instance_valid(boss):
		boss.model.set_charge(0.0)
	await cinematic.blend_back(0.7)
	_end_cinematic()


func _play_victory() -> void:
	var player := level.player
	cinematic.begin()
	hud.set_letterbox(true)
	hud.hide_vitals(true)
	player.action = Player.Action.VICTORY
	var center := player.global_position
	var points := PackedVector3Array()
	for k in 5:
		var angle := player.facing + 0.6 + k * 0.42
		points.append(center + Vector3(-sin(angle), 0, -cos(angle)) * 3.4 + Vector3.UP * (1.1 + k * 0.12))
	await cinematic.fly(points, func(_t: float) -> Vector3: return center + Vector3.UP * 1.25, 4.5)


func _end_cinematic() -> void:
	cinematic.end()
	hud.hide_card()
	hud.set_letterbox(false)
	hud.hide_vitals(false)


# --- Niederlage und Sturz -----------------------------------------------------

func _on_player_died() -> void:
	if _is_resetting or stage == Stage.VICTORY:
		return
	_is_resetting = true
	GameSession.count_death()
	hud.show_defeat()
	Sound.play_ui(&"defeat", -2.0)
	await get_tree().create_timer(2.6, false).timeout
	# Fiel der letzte Gegner noch nach der Figur, zählt der Sieg.
	if stage != Stage.VICTORY:
		_reset()
		# Bestzeiten sollen unter gleichen Bedingungen entstehen.
		if not is_boss_only:
			_adapt_suit()
	level.player.revive()
	hud.hide_defeat()
	_is_resetting = false


## Nach mehreren Niederlagen schützt der Anzug etwas besser, höchstens um 40 %. Bosskämpfe
## beginnen dann in der Phase, die schon erreicht war.
func _adapt_suit() -> void:
	_defeats += 1
	if _defeats < HELP_AFTER:
		return
	level.player.assist_scale = maxf(1.0 - (_defeats - HELP_AFTER + 1) * 0.1, 0.6)
	if _defeats == HELP_AFTER:
		hud.radio([["KORA", "Ich habe ihre Angriffsmuster ausgewertet. Dein Anzug fängt jetzt mehr ab."]])


func _reset() -> void:
	level.battle.projectiles.clear_enemy_shots()
	if active:
		active.reset()
		active = null
	if is_instance_valid(boss) and stage != Stage.VICTORY:
		for minion in boss._minions:
			if is_instance_valid(minion):
				minion.dismiss()
		boss.dismiss()
		boss = null
		hud.hide_boss()
	if stage == Stage.FINALE:
		if finale.state != FinalRepair.State.OPEN:
			finale.make_ready()
		level.respawn_player()
		return
	stage = Stage.EXPLORE
	if not is_boss_only:
		Sound.play_music(&"explore", number)
	level.respawn_player()


## Sturz in die Tiefe: kostet Leben, aber nie mehr als bis auf einen Rest.
func on_player_fell() -> void:
	var health := level.player.health
	if stage == Stage.VICTORY or level.player.is_down:
		return
	var damage := FALL_DAMAGE * level.player.fall_damage_scale
	if health.health > damage:
		# Der Sturz geht am Schild vorbei und verbraucht ihn nicht.
		var shield := health.shield
		health.shield = 0.0
		health.hurt(damage)
		health.shield = shield
	Sound.play_ui(&"hurt", -4.0)
	hud.flash_fade()


## In einer Kampfzone oder Arena geht es dort weiter und nicht am Rücksetzpunkt.
func get_respawn() -> Variant:
	var at := Vector3.INF
	if active and active.state == Encounter.State.ACTIVE:
		at = active.spot.spawns[0]
		for option in active.spot.spawns:
			if option.distance_to(active.global_position) < at.distance_to(active.global_position):
				at = option
	elif stage == Stage.FINALE and finale.state != FinalRepair.State.LOCKED:
		return finale.get_entry()
	elif is_boss_only or stage in [Stage.BOSS, Stage.FINALE, Stage.VICTORY]:
		var inward := level.path.arena - Vector3(layout.gate.x, level.path.arena.y, layout.gate.z)
		at = level.path.arena - inward.normalized() * level.path.arena_radius * 0.6
		if is_boss_only:
			return Transform3D(Basis(Vector3.UP, atan2(-inward.x, -inward.z)), at + Vector3.UP * 0.05)
	if at.is_equal_approx(Vector3.INF):
		return null
	return Transform3D(Basis(Vector3.UP, level.player.facing), at + Vector3.UP * 0.05)


# --- Aufstellen ---------------------------------------------------------------

func _place_pickups() -> void:
	for k in layout.health.size():
		# Je nach Schwierigkeitsgrad bleiben Plätze leer, gleichmäßig über den Weg verteilt.
		var share := level.battle.difficulty.healing
		if floori((k + 1) * share + 0.5) > floori(k * share + 0.5):
			pickups.add(Pickups.Kind.HEALTH, layout.health[k])
	if is_boss_only:
		return
	for k in layout.cores.size():
		if GameSession.progress == null or not GameSession.progress.has_shard(number, k):
			pickups.add(Pickups.Kind.CORE, layout.cores[k], k)
	for k in layout.data.size():
		if GameSession.progress == null or not GameSession.progress.has_data_core(number, k):
			pickups.add(Pickups.Kind.DATA, layout.data[k], k)


func _place_props() -> void:
	for k in layout.crates.size():
		var item := layout.crates[k]
		var crate := Crate.new()
		crate.loot_id = "crate_%d" % k
		crate.position = Vector3(item.x, item.y, item.z)
		crate.rotation.y = item.w
		crate.broken.connect(_on_crate_broken)
		add_child(crate)
	for k in layout.pads.size():
		var pad := JumpPad.new()
		pad.position = layout.pads[k]
		pad.target = layout.pad_targets[k]
		add_child(pad)
		add_child(HoverPlatform.create(layout.pad_targets[k], layout.pad_targets[k]))
	for k in layout.movers_from.size():
		add_child(HoverPlatform.create(layout.movers_from[k], layout.movers_to[k]))
	for k in layout.lasers_from.size():
		var pattern := LaserGate.Pattern.LOW
		if threat >= 5.0 and k % 2 == 1:
			pattern = LaserGate.Pattern.ALTERNATE
		elif threat >= 3.0 and k % 3 == 2:
			pattern = LaserGate.Pattern.HIGH
		var gate := LaserGate.create(layout.lasers_from[k], layout.lasers_to[k], pattern, k * 0.9)
		gate.off_time = lerpf(1.8, 1.2, threat / 20.0)
		if number in MOVING_LASERS:
			gate.travel = 2.6
		add_child(gate)
	var trap_color: Color = TRAP_COLORS.get(number, VENT_COLORS[chapter])
	for k in layout.vents.size():
		add_child(FireVent.create(layout.vents[k], trap_color, (k % 3) * 1.1))
	var path := level.path
	for k in path.plates.size():
		var size := path.plate_sizes[k]
		add_child(FloorTrap.create(_to_point(path.plates[k]), Vector2(size.x, size.y), size.z, path.plates[k].w, trap_color))
	for k in path.holo_gates.size():
		var size := path.holo_sizes[k]
		add_child(HoloGate.create(_to_point(path.holo_gates[k]), Vector2(size.x, size.y), size.z, path.holo_gates[k].w))
	for k in path.holograms.size():
		var look := path.hologram_kinds[k]
		add_child(Hologram.create(int(look.x) as Hologram.Kind, _to_point(path.holograms[k]), path.holograms[k].w, look.y))
	for zone in path.debris:
		add_child(DebrisFall.create(_to_point(zone), zone.w))
	if not is_boss_only:
		for k in layout.patrols.size():
			_place_patrol(k)
	_gate = Barrier.wall(GATE_WIDTH, CHAPTER_COLORS[chapter])
	_gate.position = Vector3(layout.gate.x, layout.gate.y, layout.gate.z)
	_gate.rotation.y = layout.gate.w
	add_child(_gate)


static func _to_point(item: Vector4) -> Vector3:
	return Vector3(item.x, item.y, item.z)


func _place_patrol(index: int) -> void:
	var spot := layout.patrols[index]
	var group := _pick_group(2.0 + threat * 0.08, false)
	for k in group.size():
		var enemy: Enemy = group[k].new()
		enemy.loot_id = "patrol_%d_%d" % [index, k]
		enemy.position = spot + Vector3(_random.randf_range(-1.2, 1.2), 0.2, _random.randf_range(-1.2, 1.2))
		enemy.territory = Vector4(spot.x, spot.y, spot.z, 6.5)
		add_child(enemy)


func _place_encounters() -> void:
	var color := CHAPTER_COLORS[chapter]
	for k in layout.encounters.size():
		var spot := layout.encounters[k]
		var encounter := Encounter.new()
		encounter.number = k
		var step := Missions.get_step(number, k)
		var kind: Encounter.Kind = step.kind if step else _choose_kind(k, spot)
		encounter.setup(spot, kind, _create_waves(k, spot, kind), color, step)
		encounter.started.connect(_on_encounter_started)
		encounter.finished.connect(_on_encounter_finished)
		encounter.mistaken.connect(_on_signal_mistaken)
		add_child(encounter)
		encounters.append(encounter)


## Die erste Kampfzone ist immer schlicht, danach wechseln die Aufgaben ab.
func _choose_kind(index: int, spot: EncounterSpot) -> Encounter.Kind:
	if index == 0:
		return Encounter.Kind.CLEAR
	var turn := (index + number) % 4
	if turn == 1 and spot.posts.size() >= 1:
		return Encounter.Kind.HACK
	if turn == 3 and spot.posts.size() >= 2:
		return Encounter.Kind.SABOTAGE
	if turn == 0 and number >= 3 and index >= 2:
		return Encounter.Kind.HOLD
	return Encounter.Kind.CLEAR


func _create_waves(index: int, spot: EncounterSpot, kind: Encounter.Kind) -> Array[Array]:
	var is_small := spot.radius < 5.5
	var is_airborne: bool = Missions.get_step(number, index).get("airborne", false)
	var budget := (3.4 + threat * 0.24 + index * 0.45) * (0.7 if is_small else 1.0)
	var count := 1 if number == 1 and index == 0 else (2 if threat < 9.0 or is_small else 3)
	if kind == Encounter.Kind.HACK:
		# Die erste kommt schon vor dem Hacken.
		count += 1
	var waves: Array[Array] = []
	for wave in count:
		var group := _pick_group(budget * (0.85 + wave * 0.25), is_small, is_airborne)
		# Jede neue Gegnerart stellt sich in der ersten Kampfzone ihres Levels vor.
		if index == 0 and wave == count - 1:
			for entry in _roster:
				if entry[2] == number and number > 1 and entry[0] not in group and not is_airborne:
					group[0] = entry[0]
		waves.append(group)
	return waves


## Stellt eine Gruppe zusammen, bis die Punkte verbraucht sind.
func _pick_group(budget: float, prefers_flying: bool, is_airborne := false) -> Array:
	var group: Array = []
	var heavy := 0
	while budget >= 1.0 and group.size() < 7:
		var options := _roster.filter(func(entry: Array) -> bool:
			return entry[2] <= number and entry[1] <= budget and (entry[1] < 3.0 or heavy < 2) \
					and not (is_airborne and entry[3]) \
					and (not prefers_flying or not entry[3] or entry[1] <= 2.0 and _random.randf() < 0.45))
		if options.is_empty():
			options = [_roster[0]]
		# Neuere Gegner kommen etwas häufiger.
		var entry: Array = options[mini(int(pow(_random.randf(), 0.8) * options.size()), options.size() - 1)]
		if entry[1] >= 3.0:
			heavy += 1
		group.append(entry[0])
		budget -= entry[1]
	return group


func _place_beacons() -> void:
	for spot in level.get_checkpoints():
		var beacon := Beacon.new()
		var place := spot.origin
		var ground := level.battle.find_floor(place, 1.0, 2.0)
		beacon.position = Vector3(place.x, place.y if is_nan(ground) else ground, place.z)
		add_child(beacon)
		_beacons.append(beacon)
	level.checkpoint_reached.connect(_on_checkpoint_reached)


## Beim Fortsetzen gilt alles vor dem Rücksetzpunkt als erledigt.
func _skip_to_start() -> void:
	if is_boss_only:
		for encounter in encounters:
			encounter.skip()
		level.respawn_player()
		return
	if level.start_index < 0:
		return
	var from := _nearest_step(level.get_checkpoints()[level.start_index].origin)
	for encounter in encounters:
		if encounter.spot.distance < from:
			encounter.skip()
	for k in level.start_index + 1:
		_beacons[k].activate(true)
	_progress = from
	if level.starts_finale:
		stage = Stage.FINALE
		finale.make_ready()
		level.respawn_player()


# --- Ereignisse ---------------------------------------------------------------

func _on_encounter_started(encounter: Encounter) -> void:
	active = encounter
	Sound.play_music(&"combat", number)
	var lines: Array = _story.fights
	if _lines_used < lines.size() and encounter.number >= _lines_used:
		hud.radio([lines[_lines_used]])
		_lines_used += 1


func _on_encounter_finished(encounter: Encounter) -> void:
	active = null
	Sound.play_music(&"explore", number)
	Sound.play_ui(&"zone_clear", -3.0)
	var reward := _get_reward() if _claim("zone_%d" % encounter.number) else 0
	hud.toast(encounter.step.get("done", "Bereich gesichert"), "+%d Energiekerne" % reward if reward > 0 else "")
	_add_cores(reward)
	_drop_healing(level.player.global_position + Vector3(0, 1.5, 0), 1)
	if encounter.number == encounters.size() - 1:
		_is_warned = true


## Ein echtes Signal abgeschaltet: Die Anlage schlägt Alarm.
func _on_signal_mistaken() -> void:
	Sound.play_ui(&"ui_denied", 2.0)
	hud.toast("Das war ein echtes Signal", "Die Anlage ruft Verstärkung")


## True, wenn diese Quelle in der Kampagne noch keine Energiekerne hergegeben hat. Sonst
## ließen sich mit jedem neuen Betreten des Levels beliebig viele sammeln.
func _claim(source: String) -> bool:
	return GameSession.progress == null or GameSession.progress.claim_loot(number, source)


func _get_reward() -> int:
	return 10 + roundi(threat)


func _on_enemy_defeated(enemy: Node3D) -> void:
	if enemy is Boss:
		return
	var fallen := enemy as Enemy
	if fallen.cores > 0 and not is_boss_only and fallen.loot_id and _claim(fallen.loot_id):
		pickups.scatter(Pickups.Kind.CORE, fallen.get_aim_position(), fallen.cores)
	var ratio := level.player.health.get_ratio()
	if randf() < (0.22 if ratio < 0.4 else 0.09) * level.player.healing_luck * level.battle.difficulty.healing:
		pickups.scatter(Pickups.Kind.HEALTH, fallen.get_aim_position(), 1)


## Feste Heilung nach Kämpfen. Auf höheren Schwierigkeitsgraden kommt nur ein Teil davon,
## der Rest wird bis zum nächsten Mal angespart.
func _drop_healing(at: Vector3, count: int) -> void:
	_healing_change += count * level.battle.difficulty.healing
	var packs := floori(_healing_change)
	_healing_change -= packs
	pickups.scatter(Pickups.Kind.HEALTH, at, packs)


func _on_crate_broken(crate: Crate) -> void:
	if not is_boss_only and _claim(crate.loot_id):
		pickups.scatter(Pickups.Kind.CORE, crate.get_aim_position(), 3 + level.player.crate_bonus)
	if randf() < 0.25 * level.battle.difficulty.healing:
		pickups.scatter(Pickups.Kind.HEALTH, crate.get_aim_position(), 1)


func _on_collected(kind: Pickups.Kind, index: int) -> void:
	match kind:
		Pickups.Kind.CORE:
			_add_cores(1)
			# Kerne aus Gegnern und Kisten haben keine Nummer.
			if index >= 0 and GameSession.progress:
				GameSession.progress.add_shard(number, index)
		Pickups.Kind.DATA:
			if GameSession.progress:
				GameSession.progress.add_data_core(number, index)
				GameSession.save()
			var entry: Array = _story.data[index]
			hud.show_data(entry[0], entry[1])


func _add_cores(count: int) -> void:
	# Bruchteile des Bonus sammeln sich, bis ein ganzer Kern daraus wird.
	_core_change += count * level.player.core_bonus
	var extra := floori(_core_change)
	_core_change -= extra
	count += extra
	cores_found += count
	if GameSession.progress:
		GameSession.progress.cores += count


func _on_checkpoint_reached(index: int) -> void:
	for k in index + 1:
		_beacons[k].activate(k < index)
	level.player.health.heal(1000.0)
	level.player.combat.refill()
	if GameSession.progress and GameSession.current_level > 0:
		GameSession.progress.set_checkpoint(number, index)
		GameSession.save()
	hud.toast("Checkpoint erreicht", _get_save_note())


func _update_progress(at: Vector3) -> void:
	for step in range(maxi(_progress - 4, 0), mini(_progress + 14, _way.size())):
		if _way[step].distance_to(at) < _way[_progress].distance_to(at):
			_progress = step


func _nearest_step(point: Vector3) -> int:
	var best := 0
	for step in _way.size():
		if _way[step].distance_to(point) < _way[best].distance_to(point):
			best = step
	return best


func _count_open() -> int:
	var count := 0
	for encounter in encounters:
		if encounter.state != Encounter.State.DONE:
			count += 1
	return count


func _is_gate_near() -> bool:
	return level.player.global_position.distance_to(_gate.global_position) < 14.0

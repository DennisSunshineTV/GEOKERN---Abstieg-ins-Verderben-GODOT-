class_name HudCorners
extends HudDrawing
## Feste Anzeigen in den Bildecken: Leben, Waffe, Fähigkeiten, Level, Kerne und Ziel.
##
## Schrift mit Umriss ist teuer. Deshalb zeichnet sich die Fläche nur neu, wenn sich ein
## Wert sichtbar geändert hat.

## Abstand der Anzeige oben rechts zur Bildschirmecke (Grundlinie der ersten Zeile).
const CORNER := Vector2(-22, 32)
## Abstand der Kerne oder der Uhr zu dem, was darüber steht.
const BELOW_PLACE := 40.0
## So weit läuft die Abdunklung oben rechts nach unten aus.
const PLACE_FADE := 110.0
## Höhe einer Zeile oben rechts, und wenn sie ganz oben steht.
const ROW := 32.0
const FIRST_ROW := 46.0
## Unterkante von Kapitel und Level. Dort trennt eine feine Linie die Zeilen darunter ab.
const LEVEL_BOTTOM := 76.0
## Linie unter den Kernsplittern: Größe und zusätzlicher Platz in der Höhe.
const SHARD_BAR := Vector2(132, 3)
const SHARD_BAR_SPACE := 9.0
## Schrift und Höhe der Plakette mit dem Schwierigkeitsgrad.
const GRADE_SIZE := 17
const GRADE_HEIGHT := 25.0
## Aufgabe oben links. Zu lange Texte brechen um, statt in den Kompass zu laufen.
const OBJECTIVE_SIZE := 22
const OBJECTIVE_LINE := 28.0
const OBJECTIVE_LEFT := MARGIN + 42.0
const COMPASS_GAP := 16.0
## Name der Waffe unter ihrem Symbol.
const NAME_SIZE := 18

var _trail := 1.0
var _core_pulse := 0.0
var _shown_cores := 0.0
var _objective := ""
## Von 1 auf 0, nachdem sich das Ziel geändert hat.
var _news := 0.0
var _time := 0.0
var _state: Array = []


func _ready() -> void:
	super()
	_shown_cores = _get_cores()
	var pulse := HudPulse.new()
	pulse.director = director
	add_child(pulse)
	# Auch im Pausenmenü sofort, dort läuft _process nicht.
	Settings.changed.connect(_refresh.unbind(1))
	GameSession.upgrade_bought.connect(_on_upgrade_bought)


func _process(delta: float) -> void:
	_time += delta
	var player := director.level.player
	_trail = maxf(player.health.get_ratio(), _trail - delta * 0.45)
	var cores := float(_get_cores())
	_core_pulse = maxf(_core_pulse - delta * 4.0, 0.0)
	if cores > _shown_cores:
		_core_pulse = 1.0
	_shown_cores = cores if cores < _shown_cores else move_toward(_shown_cores, cores, delta * maxf(30.0, (cores - _shown_cores) * 4.0))
	_news = maxf(_news - delta * 0.8, 0.0)
	var objective := director.get_objective()
	if objective != _objective:
		_objective = objective
		_news = 1.0
	_refresh()


## Der neue Kontostand steht sofort da, auch während das Spiel pausiert.
func _on_upgrade_bought() -> void:
	_shown_cores = _get_cores()
	_refresh()


func _refresh() -> void:
	var state := _get_state()
	if state != _state:
		_state = state
		visible = vitals > 0.0
		queue_redraw()


## Alles, was man sieht, auf die Genauigkeit der Anzeige gerundet.
func _get_state() -> Array:
	var player := director.level.player
	var health := player.health
	var combat := player.combat
	var is_low := health.get_ratio() <= 0.28
	return [size, vitals, has_boss(), GameInput.device, player.is_sneaking,
		ceili(health.health), health.max_health, roundi(_trail * 300.0), roundi(health.get_shield_ratio() * 300.0), roundi(_time * 30.0) if is_low else 0,
		combat.get_ammo(), combat.weapon, combat.get_owned().size(), roundi(combat.reload_progress * 130.0),
		roundi(combat.energy / combat.max_energy * 136.0), roundi(combat.shield_time * 20.0), roundi(combat.shield_wait * 5.0),
		roundi(_shown_cores), roundi(_core_pulse * 6.0), GameSession.progress.data_cores.get(director.number, 0) if GameSession.progress else 0,
		_count_shards(), _objective, roundi(_news * 40.0), roundi(director.get_progress() * 300.0), int(director.fight_time * 1000.0) if director.is_boss_only else 0,
		Settings.get_bool(Settings.SHOW_LEVEL), Settings.get_bool(Settings.SHOW_SHARDS),
		int(GameSession.level_time) if Settings.get_bool(Settings.SHOW_TIME) else -1,
		_get_best_time() if Settings.get_bool(Settings.SHOW_BEST_TIME) else -2.0]


func _draw() -> void:
	if vitals <= 0.0:
		return
	_draw_shade()
	_draw_vitals()
	_draw_weapon()
	_draw_abilities()
	var top := _draw_place() + BELOW_PLACE
	if director.is_boss_only:
		_draw_fight_time(top)
	else:
		_draw_cores(top)
	_draw_objective()


## Abdunklung hinter den Anzeigen in den Ecken, damit sie vor hellem Himmel lesbar sind.
func _draw_shade() -> void:
	var dark := _fade(Color(UiPalette.INK, 0.62))
	var clear := Color(UiPalette.INK, 0.0)
	draw_polygon(PackedVector2Array([Vector2(size.x, 0), Vector2(size.x - 380, 0), Vector2(size.x, 256)]), PackedColorArray([dark, clear, clear]))
	draw_polygon(PackedVector2Array([size, size - Vector2(780, 0), size - Vector2(0, 300)]), PackedColorArray([dark, clear, clear]))
	draw_polygon(PackedVector2Array([Vector2(0, size.y), Vector2(620, size.y), Vector2(0, size.y - 240)]), PackedColorArray([dark, clear, clear]))


func _draw_vitals() -> void:
	var health := director.level.player.health
	var at := Vector2(MARGIN, size.y - MARGIN)
	var width := 300.0 + (health.max_health - 100.0) * 1.1
	var ratio := health.get_ratio()
	var color := get_health_color(_time)
	_bar(at, Vector2(width, 7), 1.0, TRACK)
	_bar(at, Vector2(width, 7), _trail, Color(RED, 0.6))
	_bar(at, Vector2(width, 7), ratio, color)
	if health.max_shield > 0.0:
		_bar(at + Vector2(0, 12), Vector2(width, 4), 1.0, TRACK)
		_bar(at + Vector2(0, 12), Vector2(width, 4), health.get_shield_ratio(), STEEL)
	_text(at + Vector2(56, -12), str(ceili(health.health)), 42, color, _bold)
	if director.level.player.is_sneaking:
		_text(at + Vector2(150, -15), "SCHLEICHEN", 19, AMBER, _bold)


func _draw_weapon() -> void:
	var combat := director.level.player.combat
	if combat.weapon == null:
		return
	var right := size.x - MARGIN - 178.0
	var base := size.y - MARGIN
	draw_line(Vector2(right + 22, base - 104), Vector2(right + 22, base + 14), _fade(Color(TEXT, 0.28)), 1.5)
	WeaponIcons.draw(self, combat.weapon.id, Vector2(right - WeaponIcons.SIZE.x, base - 108), _fade(TEXT))
	_text_right(Vector2(right, base - 47), combat.weapon.display_name, NAME_SIZE, Color(TEXT, 0.85))
	var ammo := combat.get_ammo()
	var magazine := combat.get_magazine()
	var is_loading := combat.reload_progress >= 0.0
	var color := RED if ammo <= ceili(magazine * 0.25) else TEXT
	var total := str(magazine)
	var total_width := _font.get_string_size(total, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	_text(Vector2(right - total_width, base - 6), total, 24, MUTED)
	draw_line(Vector2(right - total_width - 13, base - 30), Vector2(right - total_width - 13, base - 4), _fade(Color(TEXT, 0.45)), 1.5)
	_text_right(Vector2(right - total_width - 26, base - 5), str(ammo), 44, Color(color, 0.4 if is_loading else 1.0), _bold)
	# Beim Nachladen läuft die Linie voll, sonst zeigt sie die getragenen Waffen.
	var line := Vector2(right - WeaponIcons.SIZE.x, base + 10)
	var owned := combat.get_owned()
	if is_loading:
		_bar(line, Vector2(WeaponIcons.SIZE.x, 4), 1.0, TRACK)
		_bar(line, Vector2(WeaponIcons.SIZE.x, 4), combat.reload_progress, AMBER)
	elif owned.size() > 1:
		var step := WeaponIcons.SIZE.x / owned.size()
		for k in owned.size():
			_bar(line + Vector2(step * k, 0), Vector2(step - 5.0, 4), 1.0, TEXT if owned[k] == combat.weapon else TRACK)


func _draw_abilities() -> void:
	var combat := director.level.player.combat
	var base := Vector2(size.x - MARGIN - 32.0, size.y - MARGIN)
	_draw_ability(base - Vector2(76, 0), combat.energy / combat.get_shockwave_cost(), InputActions.ABILITY_PRIMARY, false, 0.0)
	_draw_ability(base, 1.0 if combat.is_shield_ready() else 0.0, InputActions.ABILITY_SECONDARY, true, combat.shield_time / combat.shield_duration)
	_draw_shield_wait(base - Vector2(0, 70), combat)
	# Energie der Druckwelle
	_bar(base + Vector2(-104, 10), Vector2(56, 4), 1.0, TRACK)
	_bar(base + Vector2(-104, 10), Vector2(56, 4), combat.energy / combat.max_energy, STEEL)


## Der Schild füllt sich nicht von selbst: Restliche Sekunden, und ein Ring, sobald er leer
## ist und die Taste wieder hilft.
func _draw_shield_wait(center: Vector2, combat: PlayerCombat) -> void:
	if combat.is_shield_ready():
		if director.level.player.health.shield <= 0.0:
			draw_arc(center, 27.0, 0.0, TAU, 40, _fade(AMBER), 3.0, true)
	elif combat.shield_time <= 0.0:
		draw_arc(center, 27.0, 0.0, TAU, 40, _fade(TRACK), 3.0, true)
		draw_arc(center, 27.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - combat.shield_wait / combat.shield_cooldown), 40, _fade(TEXT), 3.0, true)
		draw_string(_bold, center + Vector2(-27, 8), str(ceili(combat.shield_wait)), HORIZONTAL_ALIGNMENT_CENTER, 54, 24, _fade(TEXT))


func _draw_ability(base: Vector2, charge: float, action: StringName, is_shield: bool, active: float) -> void:
	var center := base - Vector2(0, 70)
	var ready := charge >= 1.0
	var ink := _fade(TEXT if ready else Color(TEXT, 0.35))
	if active > 0.0:
		draw_arc(center, 27.0, -PI * 0.5, -PI * 0.5 + TAU * active, 40, _fade(STEEL), 3.0, true)
	if is_shield:
		# Sonst steht hier die Wartezeit, siehe [method _draw_shield_wait].
		if not ready and active <= 0.0:
			ink = Color.TRANSPARENT
		var outline := PackedVector2Array([Vector2(0, -18), Vector2(14, -12), Vector2(13, 5), Vector2(0, 18), Vector2(-13, 5), Vector2(-14, -12)])
		draw_colored_polygon(Transform2D(0.0, center) * outline, ink)
	else:
		draw_circle(center, 5.0, ink)
		for radius: float in [11.0, 18.0]:
			draw_arc(center, radius, -0.9, 0.9, 12, ink, 3.4, true)
			draw_arc(center, radius, PI - 0.9, PI + 0.9, 12, ink, 3.4, true)
	_key(base - Vector2(0, 21), GameInput.get_action_label(action), 1.0 if ready else 0.45)


## Ganz oben rechts: Kapitel und Schwierigkeitsgrad in seiner Farbe, darunter kleiner das
## Level, seine Kernsplitter und die Zeiten. Alles lässt sich in den Einstellungen ausblenden,
## der Rest rückt dann nach oben. Liefert die Unterkante.
func _draw_place() -> float:
	var campaign := GameSession.CAMPAIGN
	var index := campaign.get_chapter_index(director.number)
	var has_level := index >= 0 and Settings.get_bool(Settings.SHOW_LEVEL)
	var has_shards := index >= 0 and not director.is_boss_only and Settings.get_bool(Settings.SHOW_SHARDS)
	# Im einzelnen Bosskampf läuft eine eigene Uhr, siehe [method _draw_fight_time].
	var has_times := index >= 0 and not director.is_boss_only \
			and (Settings.get_bool(Settings.SHOW_TIME) or Settings.get_bool(Settings.SHOW_BEST_TIME))
	var bottom := LEVEL_BOTTOM if has_level else 0.0
	if has_shards:
		bottom += ROW if bottom > 0.0 else FIRST_ROW
	var shards_bottom := bottom
	if has_shards:
		bottom += SHARD_BAR_SPACE
	if has_times:
		bottom += ROW if bottom > 0.0 else FIRST_ROW
	if bottom <= 0.0:
		return 0.0
	var dark := _fade(Color(UiPalette.INK, 0.66))
	var clear := Color(dark, 0.0)
	_gradient(Rect2(size.x - 400.0, 0, 400.0, bottom), clear, dark, dark, clear)
	# Darunter läuft das Dunkle weich aus, statt an einer Kante zu enden.
	_gradient(Rect2(size.x - 400.0, bottom, 400.0, PLACE_FADE), clear, dark, clear, clear)
	if has_level:
		_draw_level(index)
		if has_shards or has_times:
			var line := _fade(Color(TEXT, 0.32))
			_gradient(Rect2(size.x + CORNER.x - 230.0, LEVEL_BOTTOM - 5.0, 230.0, 1.5), Color(line, 0.0), line, line, Color(line, 0.0))
	if has_shards:
		_draw_shards(Vector2(size.x + CORNER.x, shards_bottom - 13.0))
	if has_times:
		_draw_times(Vector2(size.x + CORNER.x, bottom - 16.0))
	return bottom


## Kernsplitter dieses Levels: Gefundene hell, die Gesamtzahl leiser, darunter der Anteil als Linie.
func _draw_shards(at: Vector2) -> void:
	var found := _count_shards()
	var count := director.layout.cores.size()
	var total := " von %d" % count
	_text_right(at, total, 19, MUTED)
	var left := at - Vector2(_get_width(total, 19), 0)
	_text_right(left, str(found), 21, TEXT, _bold)
	_shard(left + Vector2(-_get_width(str(found), 21, _bold) - 17, -7), 12.0)
	var bar := at + Vector2(-SHARD_BAR.x, 9)
	_bar(bar, SHARD_BAR, 1.0, TRACK)
	_bar(bar, SHARD_BAR, float(found) / maxi(count, 1), UiPalette.SHARD)


## Zeit in diesem Level und rechts daneben die Bestzeit auf dem laufenden Schwierigkeitsgrad.
func _draw_times(at: Vector2) -> void:
	if Settings.get_bool(Settings.SHOW_BEST_TIME):
		var best := "Bestzeit " + BestTimes.format_short(_get_best_time())
		_text_right(at, best, 20, MUTED)
		at.x -= _font.get_string_size(best, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 18.0
	if Settings.get_bool(Settings.SHOW_TIME):
		var time := BestTimes.format_short(GameSession.level_time)
		_text_right(at, time, 20, TEXT)
		var clock := at + Vector2(-_font.get_string_size(time, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x - 18, -7)
		draw_arc(clock, 8.0, 0.0, TAU, 24, _fade(TEXT), 2.0, true)
		draw_polyline([clock + Vector2(0, -5), clock, clock + Vector2(4, 0)], _fade(TEXT), 2.0, true)


func _draw_level(index: int) -> void:
	var campaign := GameSession.CAMPAIGN
	var levels := campaign.chapters[index].levels
	var chapter := "Kapitel %d" % (index + 1)
	var level := "Level %d von %d" % [levels.find(campaign.get_level(director.number)) + 1, levels.size()]
	var at := Vector2(size.x, 0) + CORNER
	var grade := GameSession.progress.get_difficulty_name() if GameSession.progress else ""
	var grade_width := 0.0
	if GameSession.progress:
		grade_width = _get_width(grade, GRADE_SIZE, _bold) + 18.0
		_draw_grade(Rect2(at.x - grade_width, at.y - 21.0, grade_width, GRADE_HEIGHT), grade,
				UiPalette.DIFFICULTY[GameSession.progress.difficulty])
		grade_width += 12.0
	_text_right(at - Vector2(grade_width, 0), chapter, 24, TEXT, _bold)
	_text_right(at + Vector2(0, 28), level, 19, Color(TEXT, 0.85))


## Schwierigkeitsgrad als Plakette in seiner Farbe.
func _draw_grade(box: Rect2, text: String, color: Color) -> void:
	draw_rect(box, _fade(Color(UiPalette.INK, 0.5)))
	draw_rect(box, _fade(Color(color, 0.16)))
	draw_rect(box, _fade(Color(color, 0.7)), false, 1.5)
	var base := box.get_center().y + GRADE_SIZE * DIGIT_HEIGHT * 0.5
	_text(Vector2(box.position.x + 9.0, base), text, GRADE_SIZE, color, _bold)


## Im einzelnen Bosskampf läuft dort, wo sonst die Kerne stehen, die Uhr.
func _draw_fight_time(top: float) -> void:
	var at := Vector2(size.x + CORNER.x, top)
	_text_right(at, BestTimes.format(director.fight_time), 30, TEXT, _bold)
	var best := GameSession.boss_times.get_time(GameSession.progress.difficulty, director.number)
	_text_right(at + Vector2(0, 28), "Bestzeit " + BestTimes.format(best), 19, MUTED)


func _draw_cores(top: float) -> void:
	var at := Vector2(size.x + CORNER.x, top)
	var text := str(roundi(_shown_cores))
	var grow := 30 + int(_core_pulse * 6.0)
	_text_right(at, text, grow, TEXT, _bold)
	var width := _bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, grow).x
	Gem.draw(self, at + Vector2(-width - 23, -11), 14.0 + _core_pulse * 2.0, _fade(AMBER))
	# Der erste gefundene Datenkern färbt immer die linke Raute, egal welcher es war.
	var found := GameSession.progress.count_data_cores(director.number) if GameSession.progress else 0
	for k in 3:
		var spot := at + Vector2(-9.0 - (2 - k) * 26.0, 30)
		if k < found:
			Gem.draw(self, spot, 10.0, _fade(DATA))
		else:
			_diamond_line(spot, 8.0, Color(DATA, 0.65), 1.8)


func _draw_objective() -> void:
	if _objective.is_empty() or has_boss():
		return
	var at := Vector2(MARGIN, MARGIN + 14.0)
	var end := get_objective_end(size.x)
	var lines := split_text(_objective, _bold, OBJECTIVE_SIZE, end - OBJECTIVE_LEFT)
	var dark := _fade(Color(UiPalette.INK, 0.66).lerp(Color(AMBER, 0.55), _news * _news * 0.6))
	var clear := Color(dark, 0.0)
	var place := GameSession.CAMPAIGN.get_level(director.number).get_display_name()
	var below := at.y + (lines.size() - 1) * OBJECTIVE_LINE
	var width := _bold.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	for line in lines:
		width = maxf(width, _bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, OBJECTIVE_SIZE).x)
	_gradient(Rect2(0, at.y - 31, minf(OBJECTIVE_LEFT + width + 120.0, end + COMPASS_GAP), below - at.y + 69), dark, clear, clear, dark)
	var icon := at + Vector2(13, -8)
	_diamond_line(icon, 14.0 + _news * 5.0, AMBER, 3.0)
	_diamond(icon, 5.0, AMBER)
	for k in lines.size():
		_text(Vector2(OBJECTIVE_LEFT, at.y + k * OBJECTIVE_LINE), lines[k], OBJECTIVE_SIZE, TEXT, _bold)
	_text(Vector2(OBJECTIVE_LEFT, below + 25), place, 17, TEXT, _bold)
	var progress := director.get_progress()
	if progress >= 0.0:
		_bar(Vector2(OBJECTIVE_LEFT, below + 42), Vector2(300, 5), 1.0, TRACK)
		_bar(Vector2(OBJECTIVE_LEFT, below + 42), Vector2(300, 5), progress, AMBER)
		var seconds := director.get_seconds_left()
		if seconds >= 0:
			_text(Vector2(OBJECTIVE_LEFT + 314, below + 50), "noch %d s" % seconds, 17, AMBER, _bold)


## Bis hierhin darf die Aufgabe reichen, rechts davon beginnt der Kompass.
static func get_objective_end(screen_width: float) -> float:
	return (screen_width - HudCompass.WIDTH) * 0.5 - COMPASS_GAP


## Teilt [param text] an Leerzeichen in Zeilen, die höchstens [param width] breit sind.
static func split_text(text: String, font: Font, font_size: int, width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		var longer := word if line.is_empty() else line + " " + word
		if not line.is_empty() and font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
			lines.append(line)
			longer = word
		line = longer
	lines.append(line)
	return lines


## Tastenkappe wie in den Menüs, mittig um [param center].
func _key(center: Vector2, text: String, strength: float) -> void:
	var width := maxf(_bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 14.0, 28.0)
	var box := Rect2(center - Vector2(width * 0.5, 13), Vector2(width, 26))
	if strength >= 1.0 and vitals >= 1.0:
		draw_style_box(_badge, box)
	else:
		draw_rect(box, _fade(Color(TEXT, strength)))
	draw_string(_bold, box.position + Vector2(0, 19), text, HORIZONTAL_ALIGNMENT_CENTER, width, 17, _fade(UiPalette.INK))


## Sekunden oder -1, wenn dieses Level auf diesem Schwierigkeitsgrad noch nie geschafft wurde.
func _get_best_time() -> float:
	return GameSession.best_times.get_time(GameSession.progress.difficulty, director.number) if GameSession.progress else -1.0


## Eingesammelte Kernsplitter dieses Levels.
func _count_shards() -> int:
	return GameSession.progress.count_shards(director.number) if GameSession.progress else 0


func _get_cores() -> int:
	return GameSession.progress.cores if GameSession.progress else director.cores_found

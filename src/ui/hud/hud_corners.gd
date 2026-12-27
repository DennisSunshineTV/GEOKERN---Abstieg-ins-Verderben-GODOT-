class_name HudCorners
extends HudDrawing
## Feste Anzeigen in den Bildecken: Leben, Waffe, Fähigkeiten, Level, Kerne und Ziel.
##
## Schrift mit Umriss ist teuer. Deshalb zeichnet sich die Fläche nur neu, wenn sich ein
## Wert sichtbar geändert hat.

## So lange steht der Name nach einem Waffenwechsel da.
const NAME_TIME := 2.6
## Abstand der Anzeige oben rechts zur Bildschirmecke (Grundlinie der ersten Zeile).
const CORNER := Vector2(-22, 32)
## Herzschlag neben den Lebenspunkten
const PULSE: PackedVector2Array = [Vector2(0, 0), Vector2(8, 0), Vector2(12, -9), Vector2(18, 11), Vector2(24, -17), Vector2(29, 6), Vector2(33, 0), Vector2(41, 0)]

var _trail := 1.0
var _core_pulse := 0.0
var _shown_cores := 0.0
var _shown_weapon: WeaponData
var _name_time := 0.0
var _objective := ""
## Von 1 auf 0, nachdem sich das Ziel geändert hat.
var _news := 0.0
var _time := 0.0
var _state: Array = []


func _ready() -> void:
	super()
	_shown_cores = _get_cores()


func _process(delta: float) -> void:
	_time += delta
	var player := director.level.player
	_trail = maxf(player.health.get_ratio(), _trail - delta * 0.45)
	var cores := float(_get_cores())
	_core_pulse = maxf(_core_pulse - delta * 4.0, 0.0)
	if cores > _shown_cores:
		_core_pulse = 1.0
	_shown_cores = cores if cores < _shown_cores else move_toward(_shown_cores, cores, delta * maxf(30.0, (cores - _shown_cores) * 4.0))
	_name_time = maxf(_name_time - delta, 0.0)
	if player.combat.weapon != _shown_weapon:
		_shown_weapon = player.combat.weapon
		_name_time = NAME_TIME
	_news = maxf(_news - delta * 0.8, 0.0)
	var objective := director.get_objective()
	if objective != _objective:
		_objective = objective
		_news = 1.0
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
	return [size, vitals, has_boss(), GameInput.device,
		ceili(health.health), health.max_health, roundi(_trail * 300.0), roundi(health.get_shield_ratio() * 300.0), roundi(_time * 30.0) if is_low else 0,
		combat.get_ammo(), combat.weapon, combat.get_owned().size(), roundi(combat.reload_progress * 130.0), roundi(minf(_name_time * 2.0, 1.0) * 20.0),
		roundi(combat.energy / combat.max_energy * 136.0), roundi(combat.shield_time * 20.0), roundi(combat.shield_wait * 5.0),
		roundi(_shown_cores), roundi(_core_pulse * 6.0), GameSession.progress.data_cores.get(director.number, 0) if GameSession.progress else 0,
		_get_shards(), _objective, roundi(_news * 40.0), roundi(director.get_progress() * 300.0), int(director.fight_time)]


func _draw() -> void:
	if vitals <= 0.0:
		return
	_draw_shade()
	_draw_vitals()
	_draw_weapon()
	_draw_abilities()
	_draw_place()
	if director.is_boss_only:
		_draw_fight_time()
	else:
		_draw_cores()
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
	var color := TEXT if ratio > 0.5 else (AMBER if ratio > 0.28 else RED)
	if ratio <= 0.28:
		color = color.lerp(Color.WHITE, 0.25 + 0.25 * sin(_time * 9.0))
	_bar(at, Vector2(width, 7), 1.0, TRACK)
	_bar(at, Vector2(width, 7), _trail, Color(RED, 0.6))
	_bar(at, Vector2(width, 7), ratio, color)
	if health.max_shield > 0.0:
		_bar(at + Vector2(0, 12), Vector2(width, 4), 1.0, TRACK)
		_bar(at + Vector2(0, 12), Vector2(width, 4), health.get_shield_ratio(), STEEL)
	draw_polyline(Transform2D(0.0, at + Vector2(2, -27)) * PULSE, _fade(color), 2.6, true)
	_text(at + Vector2(56, -12), str(ceili(health.health)), 42, color, _bold)


func _draw_weapon() -> void:
	var combat := director.level.player.combat
	if combat.weapon == null:
		return
	var right := size.x - MARGIN - 178.0
	var base := size.y - MARGIN
	draw_line(Vector2(right + 22, base - 92), Vector2(right + 22, base + 14), _fade(Color(TEXT, 0.28)), 1.5)
	WeaponIcons.draw(self, combat.weapon.id, Vector2(right - WeaponIcons.SIZE.x, base - 96), _fade(TEXT))
	if _name_time > 0.0:
		_text_right(Vector2(right, base - 114), combat.weapon.display_name, 22, Color(TEXT, minf(_name_time * 2.0, 1.0)), _bold)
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


## Ganz oben rechts: Kapitel und Schwierigkeitsgrad in seiner Farbe, darunter kleiner das Level.
func _draw_place() -> void:
	var campaign := GameSession.CAMPAIGN
	var index := campaign.get_chapter_index(director.number)
	if index < 0:
		return
	var levels := campaign.chapters[index].levels
	var chapter := "Kapitel %d" % (index + 1)
	var level := "Level %d von %d" % [levels.find(campaign.get_level(director.number)) + 1, levels.size()]
	var at := Vector2(size.x, 0) + CORNER
	var width := _bold.get_string_size(chapter, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var grade := GameSession.progress.get_difficulty_name() if GameSession.progress else ""
	var grade_width := _bold.get_string_size(grade, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 16.0 if grade else 0.0
	var dark := _fade(Color(UiPalette.INK, 0.66))
	var clear := Color(dark, 0.0)
	var left := at.x - width - grade_width - 180.0
	_gradient(Rect2(left, 0, size.x - left, at.y + 42), clear, dark, dark, clear)
	_text_right(at - Vector2(grade_width, 0), chapter, 24, TEXT, _bold)
	_text_right(at + Vector2(0, 28), level, 19, TEXT)
	if GameSession.progress:
		_text_right(at, grade, 20, UiPalette.DIFFICULTY[GameSession.progress.difficulty], _bold)


## Im einzelnen Bosskampf läuft dort, wo sonst die Kerne stehen, die Uhr.
func _draw_fight_time() -> void:
	var at := Vector2(size.x, 80) + CORNER
	var seconds := int(director.fight_time)
	_text_right(at, "%d:%02d" % [seconds / 60, seconds % 60], 30, TEXT, _bold)
	var best := GameSession.boss_times.get_time(GameSession.progress.difficulty, director.number)
	_text_right(at + Vector2(0, 28), "Bestzeit " + BestTimes.format(best), 19, MUTED)


func _draw_cores() -> void:
	var at := Vector2(size.x, 80) + CORNER
	var text := str(roundi(_shown_cores))
	var grow := 30 + int(_core_pulse * 6.0)
	_text_right(at, text, grow, TEXT, _bold)
	var width := _bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, grow).x
	_diamond(at + Vector2(-width - 22, -11), 13.0, AMBER)
	var found := GameSession.progress.data_cores.get(director.number, 0) as int if GameSession.progress else 0
	for k in 3:
		var spot := at + Vector2(-9.0 - (2 - k) * 26.0, 30)
		if found & (1 << k):
			_diamond(spot, 9.0, DATA)
		else:
			_diamond_line(spot, 8.0, Color(DATA, 0.65), 1.8)
	if not _get_shards().is_empty():
		_text_right(at + Vector2(0, 68), _get_shards(), 20, MUTED)


func _draw_objective() -> void:
	if _objective.is_empty() or has_boss():
		return
	var at := Vector2(MARGIN, MARGIN + 14.0)
	var width := _bold.get_string_size(_objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	var dark := _fade(Color(UiPalette.INK, 0.66).lerp(Color(AMBER, 0.55), _news * _news * 0.6))
	var clear := Color(dark, 0.0)
	var place := GameSession.CAMPAIGN.get_level(director.number).get_display_name()
	var place_width := _bold.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
	_gradient(Rect2(0, at.y - 33, MARGIN + maxf(width, place_width) + 160.0, 79), dark, clear, clear, dark)
	var icon := at + Vector2(13, -10)
	_diamond_line(icon, 14.0 + _news * 5.0, AMBER, 3.0)
	_diamond(icon, 5.0, AMBER)
	_text(at + Vector2(42, 0), _objective, 26, TEXT, _bold)
	_text(at + Vector2(42, 33), place, 23, TEXT, _bold)
	var progress := director.get_progress()
	if progress >= 0.0:
		_bar(at + Vector2(42, 50), Vector2(300, 5), 1.0, TRACK)
		_bar(at + Vector2(42, 50), Vector2(300, 5), progress, AMBER)


## Tastenkappe wie in den Menüs, mittig um [param center].
func _key(center: Vector2, text: String, strength: float) -> void:
	var width := maxf(_bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 14.0, 28.0)
	var box := Rect2(center - Vector2(width * 0.5, 13), Vector2(width, 26))
	if strength >= 1.0 and vitals >= 1.0:
		draw_style_box(_badge, box)
	else:
		draw_rect(box, _fade(Color(TEXT, strength)))
	draw_string(_bold, box.position + Vector2(0, 19), text, HORIZONTAL_ALIGNMENT_CENTER, width, 17, _fade(UiPalette.INK))


## Nur im Admin-Modus: eingesammelte und vorhandene Kernsplitter dieses Levels.
func _get_shards() -> String:
	if not GameSession.is_admin() or GameSession.progress == null:
		return ""
	return "Kernsplitter %d von %d" % [GameSession.progress.count_shards(director.number), director.layout.cores.size()]


func _get_cores() -> int:
	return GameSession.progress.cores if GameSession.progress else director.cores_found

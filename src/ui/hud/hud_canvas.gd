class_name HudCanvas
extends HudDrawing
## Bewegter Teil der Anzeige: Fadenkreuz, Treffer, Zielmarke, Gegner und Boss. Er wird in
## jedem Bild neu gezeichnet. Die festen Teile liegen in [HudCorners] und [HudCompass].

class Wound:
	var angle := 0.0
	var age := 0.0
	var strength := 0.5

## Leiste nach dem Boss.
const ROAM_BAR := Vector2(290, 10)
const BOSS_HEIGHT := 16.0
## Lücke zwischen den Phasen im Lebensbalken des Bosses.
const BOSS_GAP := 12.0
## Abstand der Lichtstreifen auf dem geschützten Balken.
const SHEEN_STEP := 64.0
## So lange steht nach einem Phasenwechsel die neue Phase unter dem Balken.
const PHASE_TIME := 2.2

## Blendet Leben, Waffe und Fadenkreuz weich aus.
var show_vitals := true

var _corners := HudCorners.new()
var _boss_trail := 1.0
var _boss_flash := 0.0
## 0 bis 1: Der Boss ist unverwundbar.
var _boss_shield := 0.0
var _phase_time := 0.0
var _hit_age := 1.0
var _hit_critical := false
var _hit_lethal := false
var _wounds: Array[Wound] = []
var _hurt := 0.0
var _spread := 10.0
var _is_on_target := false
var _tick := 0
var _time := 0.0


func _ready() -> void:
	super()
	_corners.director = director
	_corners.show_behind_parent = true
	add_child(_corners)
	# Auch im Pausenmenü sofort, dort läuft _process nicht.
	Settings.changed.connect(queue_redraw.unbind(1))
	var player := director.level.player
	player.combat.hit_landed.connect(func(critical: bool, lethal: bool) -> void:
		_hit_age = 0.0
		_hit_critical = critical
		_hit_lethal = lethal)
	player.hurt.connect(func(local: Vector3, strength: float) -> void:
		var wound := Wound.new()
		# Der Treffer kommt aus der Gegenrichtung.
		var from := -local.rotated(Vector3.UP, player.facing - director.level.camera.global_rotation.y)
		wound.angle = atan2(from.x, -from.z)
		wound.strength = strength
		_wounds.append(wound)
		_hurt = maxf(_hurt, strength))


func flash_boss() -> void:
	_boss_flash = 1.0
	_phase_time = PHASE_TIME


func _process(delta: float) -> void:
	_time += delta
	_tick += 1
	var player := director.level.player
	vitals = move_toward(vitals, 1.0 if show_vitals else 0.0, delta * 4.0)
	_corners.vitals = vitals
	_corners.boss = boss
	_hit_age += delta
	_hurt = maxf(_hurt - delta * 1.6, 0.0)
	_boss_flash = maxf(_boss_flash - delta * 1.5, 0.0)
	for wound in _wounds:
		wound.age += delta
	_wounds = _wounds.filter(func(wound: Wound) -> bool: return wound.age < 1.1)
	var moving := Vector2(player.velocity.x, player.velocity.z).length()
	_spread = lerpf(_spread, (7.0 if player.is_aiming else 15.0) + moving * 0.8 + (6.0 if player.combat._since_shot < 0.08 else 0.0), 1.0 - exp(-16.0 * delta))
	if has_boss():
		_boss_trail = maxf(boss.health.get_ratio(), _boss_trail - delta * 0.25)
		_boss_shield = move_toward(_boss_shield, 1.0 if boss.is_invulnerable else 0.0, delta * 5.0)
		_phase_time -= delta
	if _tick % 4 == 0 and vitals > 0.0:
		var camera := director.level.camera
		_is_on_target = player.combat.weapon != null and director.level.battle.find_target(camera.global_position,
				-camera.global_basis.z, 0.02, player.combat.weapon.reach + 4.0) != null
	queue_redraw()


func _draw() -> void:
	_draw_vignette()
	if vitals > 0.0:
		_draw_enemies()
		_draw_marker()
		_draw_crosshair()
		_draw_wounds()
		_draw_boss()
		_draw_roam()


# --- Teile --------------------------------------------------------------------

func _draw_crosshair() -> void:
	var player := director.level.player
	if player.is_down or not player.is_controllable:
		return
	var center := size * 0.5
	var color := RED if _is_on_target else TEXT
	draw_circle(center, 2.5, _fade(Color(0, 0, 0, 0.4)))
	draw_circle(center, 1.8, _fade(color))
	if player.combat.is_drawn():
		for k in 4:
			var way := Vector2.RIGHT.rotated(k * PI * 0.5)
			draw_line(center + way * (_spread - 1.0), center + way * (_spread + 10.0), _fade(Color(0, 0, 0, 0.35)), 4.0, true)
			draw_line(center + way * _spread, center + way * (_spread + 9.0), _fade(color), 2.2, true)
	if player.combat.reload_progress >= 0.0:
		draw_arc(center, 30.0, -PI * 0.5, -PI * 0.5 + TAU * player.combat.reload_progress, 32, _fade(AMBER), 3.5, true)
	if _hit_age < 0.28:
		var t := _hit_age / 0.28
		var tone := RED if _hit_lethal else (AMBER if _hit_critical else Color.WHITE)
		tone.a = 1.0 - t
		var inner := 9.0 + t * 5.0 + (3.0 if _hit_lethal else 0.0)
		for k in 4:
			var way := Vector2.RIGHT.rotated(PI * 0.25 + k * PI * 0.5)
			draw_line(center + way * inner, center + way * (inner + (13.0 if _hit_lethal else 9.0)), _fade(tone), 3.0, true)


func _draw_wounds() -> void:
	var center := size * 0.5
	for wound in _wounds:
		var alpha := (1.0 - wound.age / 1.1) * (0.4 + wound.strength * 0.5)
		var angle := wound.angle - PI * 0.5
		draw_arc(center, 150.0, angle - 0.32, angle + 0.32, 16, _fade(Color(RED, alpha)), 12.0, true)


func _draw_enemies() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for target in director.level.battle.targets:
		if target is Boss or not target is Enemy or target.health.get_ratio() >= 1.0 or target.health.is_dead:
			continue
		var enemy := target as Enemy
		var top := enemy.get_global_transform_interpolated().origin + Vector3.UP * (enemy.body_height + 0.45)
		var gap := top.distance_to(camera.global_position)
		if gap > 38.0 or camera.is_position_behind(top):
			continue
		var at := camera.unproject_position(top)
		var width := clampf(620.0 / gap, 34.0, 84.0)
		var box := Vector2(width, 5)
		_bar(at - box * 0.5, box, 1.0, Color(0, 0, 0, 0.55))
		_bar(at - box * 0.5, box, enemy.health.get_ratio(), AMBER if enemy.is_elite else RED)


## Raute am Ziel, am Bildrand als Pfeil.
func _draw_marker() -> void:
	var goal := director.get_marker()
	var camera := get_viewport().get_camera_3d()
	if goal.is_equal_approx(Vector3.INF) or camera == null:
		return
	var gap := goal.distance_to(director.level.player.global_position)
	if gap < 5.0:
		return
	# „Ziel hervorheben“ vergrößert die Marke.
	var grow := 1.35 if Input.is_action_pressed(InputActions.OBJECTIVES) or _needs_help() else 1.0
	var behind := camera.is_position_behind(goal)
	var at := camera.unproject_position(goal)
	if behind:
		at = size - at
		at.y = size.y - 170.0
	var area := Rect2(Vector2(90, 150), size - Vector2(180, 330))
	at = at.clamp(area.position, area.end)
	_draw_target(at, "%d m" % roundi(gap), grow)


func _needs_help() -> bool:
	return director._is_gate_near() and director._count_open() > 0


## Lebensbalken des Bosses: ein Abschnitt je Phase, darüber der Name. Ist der Boss
## unverwundbar, behält der Balken seine Farbe und bekommt einen Schildrahmen.
func _draw_boss() -> void:
	if not has_boss():
		return
	var width := minf(size.x * 0.46, 900.0)
	var at := Vector2((size.x - width) * 0.5, 80.0)
	# Dunkler Schein von oben, zu den Seiten auslaufend
	var dark := _fade(Color(UiPalette.INK, 0.75))
	var clear := Color(UiPalette.INK, 0.0)
	draw_primitive(PackedVector2Array([Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5 + width, 0), Vector2(size.x * 0.5, 170)]), PackedColorArray([dark, clear, clear]), PackedVector2Array())
	draw_primitive(PackedVector2Array([Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5 - width, 0), Vector2(size.x * 0.5, 170)]), PackedColorArray([dark, clear, clear]), PackedVector2Array())
	var ratio := boss.health.get_ratio()
	var frame := Color(TEXT, 0.34).lerp(STEEL, _boss_shield)
	var limits: Array[float] = [0.0]
	for k in range(Boss.PHASE_LIMITS.size() - 1, -1, -1):
		limits.append(Boss.PHASE_LIMITS[k])
	limits.append(1.0)
	for k in limits.size() - 1:
		var from := at.x + width * limits[k] + (BOSS_GAP * 0.5 if k > 0 else 0.0)
		var to := at.x + width * limits[k + 1] - (BOSS_GAP * 0.5 if k < limits.size() - 2 else 0.0)
		_slab(from - 3.0, to + 3.0, at.y - 3.0, BOSS_HEIGHT + 6.0, frame, Color(frame, frame.a * 0.55))
		_slab(from - 1.5, to + 1.5, at.y - 1.5, BOSS_HEIGHT + 3.0, UiPalette.INK, UiPalette.INK)
		_slab(from, to, at.y, BOSS_HEIGHT, Color(0.20, 0.07, 0.05), Color(0.11, 0.04, 0.035))
		# Gerade verlorenes Leben glimmt nach, dann folgt der Rest in Glutrot.
		_slab(from, minf(to, at.x + width * _boss_trail), at.y, BOSS_HEIGHT, Color(1.0, 0.86, 0.62), Color(0.95, 0.55, 0.25))
		var end := minf(to, at.x + width * ratio)
		var hot := _boss_flash * 0.8
		_slab(from, end, at.y, BOSS_HEIGHT, Color(1.0, 0.42, 0.24).lerp(Color.WHITE, hot), Color(0.66, 0.10, 0.06).lerp(Color.WHITE, hot))
		_slab(from, end, at.y, 3.0, Color(1.0, 0.80, 0.64, 0.75), Color(1.0, 0.62, 0.44, 0.35))
		if _boss_shield > 0.0:
			_draw_boss_sheen(from, end, at, width)
	# Helle Kante dort, wo das Leben gerade steht
	var tip := at.x + width * ratio
	if ratio > 0.004:
		_slab(tip - 3.0, tip, at.y - 1.0, BOSS_HEIGHT + 2.0, Color(1.0, 0.95, 0.85), Color(1.0, 0.72, 0.45))
	var middle := at.y + BOSS_HEIGHT * 0.5
	for side: float in [-1.0, 1.0]:
		var x := size.x * 0.5 + side * (width * 0.5 + 24.0)
		_diamond(Vector2(x, middle), 11.0, UiPalette.INK)
		_diamond_line(Vector2(x, middle), 10.0, AMBER.lerp(STEEL, _boss_shield), 2.0)
		_diamond(Vector2(x, middle), 4.5, AMBER.lerp(STEEL, _boss_shield))
	var title := boss.display_name.to_upper()
	var title_width := _display.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	_text(Vector2((size.x - title_width) * 0.5, at.y - 15), title, 34, TEXT, _display)
	var note := ""
	var note_color := STEEL
	if _phase_time > 0.0:
		note = "PHASE %d" % (boss.phase + 1)
		note_color = Color(AMBER, minf(_phase_time * 3.0, 1.0))
	elif _boss_shield > 0.0:
		note = "UNVERWUNDBAR"
		note_color = Color(STEEL, _boss_shield)
	if not note.is_empty():
		var note_width := _bold.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		_text(Vector2((size.x - note_width) * 0.5, at.y + BOSS_HEIGHT + 28.0), note, 20, note_color, _bold)


## Schräge Lichtstreifen laufen über das verbliebene Leben, solange der Boss geschützt ist.
func _draw_boss_sheen(from: float, to: float, at: Vector2, width: float) -> void:
	_slab(from, to, at.y, BOSS_HEIGHT, Color(STEEL, 0.28 * _boss_shield), Color(STEEL, 0.12 * _boss_shield))
	var x := at.x - SHEEN_STEP + fmod(_time * 70.0, SHEEN_STEP)
	while x < at.x + width:
		_slab(maxf(from, x), minf(to, x + 14.0), at.y, BOSS_HEIGHT, Color(STEEL, 0.6 * _boss_shield), Color(STEEL, 0.3 * _boss_shield))
		x += SHEEN_STEP


## Balkenstück mit schrägen Enden und Farbverlauf von oben nach unten.
func _slab(from: float, to: float, top: float, height: float, light: Color, shade: Color) -> void:
	if to - from < 0.5:
		return
	var lean := height * 0.45
	_quad([Vector2(from + lean, top), Vector2(to + lean, top), Vector2(to, top + height), Vector2(from, top + height)], light, shade)


func _quad(points: PackedVector2Array, light: Color, shade: Color) -> void:
	draw_primitive(points, PackedColorArray([_fade(light), _fade(light), _fade(shade), _fade(shade)]), PackedVector2Array())


## Unten rechts nach dem Boss: Die Leiste läuft von rechts nach links ab, dann endet das Level.
func _draw_roam() -> void:
	var left := director.get_roam_left()
	if left < 0.0:
		return
	var at := size - ROAM_BAR - Vector2(MARGIN, MARGIN + 134.0)
	var alpha := clampf((LevelDirector.ROAM_TIME - left) * 4.0, 0.0, 1.0)
	_text_right(at + Vector2(ROAM_BAR.x, -11.0), "Level endet in %d s" % ceili(left), 21, Color(TEXT, alpha), _bold)
	draw_rect(Rect2(at, ROAM_BAR).grow(3.0), _fade(Color(UiPalette.INK, 0.6 * alpha)))
	_bar(at, ROAM_BAR, 1.0, Color(TRACK, TRACK.a * alpha))
	_bar(at, ROAM_BAR, left / LevelDirector.ROAM_TIME, Color(AMBER, alpha))


func _draw_vignette() -> void:
	var player := director.level.player
	var low := clampf((0.32 - player.health.get_ratio()) / 0.32, 0.0, 1.0) * (0.75 + 0.25 * sin(_time * 5.0))
	var alpha := clampf(_hurt * 0.55 + low * 0.5, 0.0, 0.7)
	if alpha <= 0.01:
		return
	var color := Color(0.75, 0.05, 0.02, alpha)
	var clear := Color(0.75, 0.05, 0.02, 0.0)
	var band := size.y * 0.2
	_gradient(Rect2(0, 0, size.x, band), color, color, clear, clear)
	_gradient(Rect2(0, size.y - band, size.x, band), clear, clear, color, color)
	_gradient(Rect2(0, 0, band, size.y), color, clear, clear, color)
	_gradient(Rect2(size.x - band, 0, band, size.y), clear, color, color, clear)

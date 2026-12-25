class_name HudCanvas
extends Control
## Gezeichneter Teil der Anzeige: Leben, Waffe, Fadenkreuz, Treffer, Boss und Zielmarke.

const TEXT := Color(0.91, 0.93, 0.95)
const MUTED := Color(0.62, 0.68, 0.73)
const TEAL := Color(0.25, 0.84, 0.82)
const AMBER := Color(1.0, 0.66, 0.24)
const RED := Color(1.0, 0.28, 0.18)
const PANEL := Color(0.04, 0.055, 0.075, 0.62)
const MARGIN := 56.0
const SLANT := 0.35

class Wound:
	var angle := 0.0
	var age := 0.0
	var strength := 0.5

var director: LevelDirector
## Blendet Leben, Waffe und Fadenkreuz weich aus.
var vitals := 1.0
var show_vitals := true
var boss: Boss

var _font: Font
var _bold: FontVariation
var _trail := 1.0
var _boss_trail := 1.0
var _boss_flash := 0.0
var _hit_age := 1.0
var _hit_critical := false
var _hit_lethal := false
var _wounds: Array[Wound] = []
var _hurt := 0.0
var _core_pulse := 0.0
var _shown_cores := 0.0
var _spread := 10.0
var _is_on_target := false
var _tick := 0
var _time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_font = get_theme_default_font()
	_bold = FontVariation.new()
	_bold.base_font = _font
	_bold.variation_embolden = 0.8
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
	_shown_cores = _get_cores()


func flash_boss() -> void:
	_boss_flash = 1.0


func _process(delta: float) -> void:
	_time += delta
	_tick += 1
	var player := director.level.player
	vitals = move_toward(vitals, 1.0 if show_vitals else 0.0, delta * 4.0)
	_trail = maxf(player.health.get_ratio(), _trail - delta * 0.45)
	_hit_age += delta
	_hurt = maxf(_hurt - delta * 1.6, 0.0)
	_boss_flash = maxf(_boss_flash - delta * 1.5, 0.0)
	var cores := float(_get_cores())
	_core_pulse = maxf(_core_pulse - delta * 4.0, 0.0)
	if cores > _shown_cores:
		_core_pulse = 1.0
	_shown_cores = cores if cores < _shown_cores else move_toward(_shown_cores, cores, delta * maxf(30.0, (cores - _shown_cores) * 4.0))
	for wound in _wounds:
		wound.age += delta
	_wounds = _wounds.filter(func(wound: Wound) -> bool: return wound.age < 1.1)
	var moving := Vector2(player.velocity.x, player.velocity.z).length()
	_spread = lerpf(_spread, (7.0 if player.is_aiming else 15.0) + moving * 0.8 + (6.0 if player.combat._since_shot < 0.08 else 0.0), 1.0 - exp(-16.0 * delta))
	if boss and is_instance_valid(boss):
		_boss_trail = maxf(boss.health.get_ratio(), _boss_trail - delta * 0.25)
	if _tick % 4 == 0 and vitals > 0.0:
		var camera := director.level.camera
		_is_on_target = player.combat.weapon != null and director.level.battle.find_target(camera.global_position,
				-camera.global_basis.z, 0.02, player.combat.weapon.reach + 4.0) != null
	queue_redraw()


func _draw() -> void:
	_draw_vignette()
	if vitals > 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_shade()
		_draw_enemies()
		_draw_marker()
		_draw_vitals()
		_draw_weapon()
		_draw_abilities()
		_draw_cores()
		_draw_objective()
		_draw_crosshair()
		_draw_wounds()
		_draw_boss()


# --- Teile --------------------------------------------------------------------

## Abdunklung hinter den Anzeigen in den Ecken, damit sie vor hellem Himmel lesbar sind.
func _draw_shade() -> void:
	var dark := _fade(Color(0.01, 0.02, 0.03, 0.55))
	var clear := Color(0.01, 0.02, 0.03, 0.0)
	var box := Vector2(620, 150)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(box.x, 0), Vector2(0, box.y)]), PackedColorArray([dark, clear, clear]))
	draw_polygon(PackedVector2Array([Vector2(size.x, 0), Vector2(size.x - box.x * 0.7, 0), Vector2(size.x, box.y)]), PackedColorArray([dark, clear, clear]))
	draw_polygon(PackedVector2Array([size, size - Vector2(760, 0), size - Vector2(0, 230)]), PackedColorArray([dark, clear, clear]))
	draw_polygon(PackedVector2Array([Vector2(0, size.y), Vector2(620, size.y), Vector2(0, size.y - 180)]), PackedColorArray([dark, clear, clear]))


func _draw_vitals() -> void:
	var health := director.level.player.health
	var at := Vector2(MARGIN, size.y - MARGIN - 26.0)
	var width := 330.0 + (health.max_health - 100.0) * 1.1
	var ratio := health.get_ratio()
	var color := TEXT if ratio > 0.5 else (AMBER if ratio > 0.28 else RED)
	if ratio <= 0.28:
		color = color.lerp(Color.WHITE, 0.25 + 0.25 * sin(_time * 9.0))
	_bar(at, Vector2(width, 22), 1.0, PANEL)
	_bar(at, Vector2(width, 22), _trail, Color(1, 0.35, 0.2, 0.55))
	_bar(at, Vector2(width, 22), ratio, color)
	# Teilstriche alle 25 Punkte
	for k in range(1, int(health.max_health / 25.0)):
		var x := at.x + width * k * 25.0 / health.max_health
		draw_line(Vector2(x + 22 * SLANT, at.y), Vector2(x, at.y + 22), _fade(Color(0.04, 0.055, 0.075, 0.7)), 2.0)
	if health.max_shield > 0.0:
		var shield := Vector2(at.x + 14.0 * SLANT + 6.0, at.y - 15.0)
		_bar(shield, Vector2(width * 0.8, 9), 1.0, PANEL)
		_bar(shield, Vector2(width * 0.8, 9), health.get_shield_ratio(), TEAL)
	_text(at + Vector2(width + 18, 21), str(ceili(health.health)), 30, color, _bold)


func _draw_weapon() -> void:
	var combat := director.level.player.combat
	if combat.weapon == null:
		return
	var right := size.x - MARGIN
	var base := size.y - MARGIN
	var ammo := combat.get_ammo()
	var magazine := combat.get_magazine()
	var low := ammo <= ceili(magazine * 0.25)
	var ammo_color := RED if low else TEXT
	if combat.reload_progress >= 0.0:
		_bar(Vector2(right - 210, base - 20), Vector2(200, 9), 1.0, PANEL)
		_bar(Vector2(right - 210, base - 20), Vector2(200, 9), combat.reload_progress, AMBER)
		_text_right(Vector2(right, base - 34), "LÄDT NACH", 24, AMBER, _bold)
	else:
		_text_right(Vector2(right - 78, base), str(ammo), 64, ammo_color, _bold)
		_text_right(Vector2(right, base), "/ %d" % magazine, 26, MUTED)
	_text_right(Vector2(right, base - 72), combat.weapon.display_name, 24, combat.weapon.color.lerp(TEXT, 0.45), _bold)
	var owned := combat.get_owned()
	if owned.size() > 1:
		for k in owned.size():
			var is_current := owned[k] == combat.weapon
			_bar(Vector2(right - (owned.size() - k) * 34.0, base - 112), Vector2(26, 6), 1.0, owned[k].color if is_current else Color(1, 1, 1, 0.22))


func _draw_abilities() -> void:
	var combat := director.level.player.combat
	var base := Vector2(size.x - MARGIN - 300.0, size.y - MARGIN - 34.0)
	_draw_ability(base - Vector2(96, 0), combat.energy / combat.get_shockwave_cost(), InputActions.ABILITY_PRIMARY, false, 0.0)
	_draw_ability(base, combat.energy / combat.get_shield_cost(), InputActions.ABILITY_SECONDARY, true, combat.shield_time / combat.shield_duration)
	# Energie als Balken unter beiden
	_bar(Vector2(base.x - 134, base.y + 34), Vector2(172, 6), 1.0, PANEL)
	_bar(Vector2(base.x - 134, base.y + 34), Vector2(172, 6), combat.energy / combat.max_energy, TEAL)


func _draw_ability(center: Vector2, charge: float, action: StringName, is_shield: bool, active: float) -> void:
	var ready := charge >= 1.0
	draw_circle(center, 31.0, _fade(PANEL))
	draw_arc(center, 29.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(charge, 0.0, 1.0), 40, _fade(TEAL if ready else Color(TEAL, 0.45)), 4.0, true)
	if active > 0.0:
		draw_arc(center, 35.0, -PI * 0.5, -PI * 0.5 + TAU * active, 40, _fade(Color.WHITE), 3.0, true)
	var ink := _fade(TEXT if ready else Color(TEXT, 0.35))
	if is_shield:
		var outline := PackedVector2Array([Vector2(0, -15), Vector2(12, -10), Vector2(11, 4), Vector2(0, 15), Vector2(-11, 4), Vector2(-12, -10), Vector2(0, -15)])
		for k in outline.size():
			outline[k] += center
		draw_polyline(outline, ink, 3.0, true)
	else:
		draw_circle(center, 4.0, ink)
		for radius: float in [10.0, 16.0]:
			draw_arc(center, radius, -0.9, 0.9, 12, ink, 3.0, true)
			draw_arc(center, radius, PI - 0.9, PI + 0.9, 12, ink, 3.0, true)
	var label := GameInput.get_action_label(action)
	var width := _bold.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	_text(center + Vector2(-width * 0.5, -42), label, 18, MUTED, _bold)


func _draw_cores() -> void:
	var at := Vector2(size.x - MARGIN, MARGIN + 20.0)
	var text := str(roundi(_shown_cores))
	var grow := 30 + int(_core_pulse * 6.0)
	_text_right(at, text, grow, TEXT, _bold)
	var width := _bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, grow).x
	var c := at + Vector2(-width - 24, -11)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -15), c + Vector2(9, 0), c + Vector2(0, 15), c + Vector2(-9, 0)]), _fade(AMBER))
	var found := GameSession.progress.data_cores.get(director.number, 0) as int if GameSession.progress else 0
	for k in 3:
		var spot := at + Vector2(-14 - (2 - k) * 28.0, 34)
		var box := Rect2(spot - Vector2(8, 8), Vector2(16, 16))
		if found & (1 << k):
			draw_rect(box, _fade(Color(0.7, 0.42, 1.0)))
		draw_rect(box, _fade(Color(0.75, 0.6, 1.0, 0.8)), false, 2.0)


func _draw_objective() -> void:
	var text := director.get_objective()
	if text.is_empty() or (boss and is_instance_valid(boss)):
		return
	var at := Vector2(MARGIN, MARGIN + 20.0)
	draw_rect(Rect2(at + Vector2(0, -24), Vector2(5, 32)), _fade(TEAL))
	_text(at + Vector2(20, 0), text, 26, TEXT)
	var progress := director.get_progress()
	if progress >= 0.0:
		_bar(at + Vector2(20, 18), Vector2(360, 10), 1.0, PANEL)
		_bar(at + Vector2(20, 18), Vector2(360, 10), progress, AMBER)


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
		var box := Vector2(width, 6)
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
	var alpha := 0.85 if Input.is_action_pressed(InputActions.OBJECTIVES) or director.active or _needs_help() else 0.32
	var behind := camera.is_position_behind(goal)
	var at := camera.unproject_position(goal)
	if behind:
		at = size - at
		at.y = size.y - 170.0
	var area := Rect2(Vector2(90, 150), size - Vector2(180, 330))
	at = at.clamp(area.position, area.end)
	var ink := _fade(Color(AMBER, alpha))
	draw_polyline(PackedVector2Array([at + Vector2(0, -13), at + Vector2(10, 0), at + Vector2(0, 13), at + Vector2(-10, 0), at + Vector2(0, -13)]), ink, 3.0, true)
	var text := "%d m" % roundi(gap)
	var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_text(at + Vector2(-width * 0.5, 36), text, 20, Color(TEXT, alpha))


func _needs_help() -> bool:
	return director._is_gate_near() and director._count_open() > 0


func _draw_boss() -> void:
	if boss == null or not is_instance_valid(boss):
		return
	var width := minf(size.x * 0.46, 900.0)
	var at := Vector2((size.x - width) * 0.5, 84.0)
	var ratio := boss.health.get_ratio()
	_bar(at, Vector2(width, 18), 1.0, PANEL)
	_bar(at, Vector2(width, 18), _boss_trail, Color(1, 1, 1, 0.35))
	var color := Color(0.45, 0.5, 0.55) if boss.is_invulnerable else Color(1.0, 0.36, 0.14).lerp(Color.WHITE, _boss_flash * 0.8)
	_bar(at, Vector2(width, 18), ratio, color)
	for limit in Boss.PHASE_LIMITS:
		var x := at.x + width * limit
		draw_line(Vector2(x + 24 * SLANT, at.y - 5), Vector2(x - 3, at.y + 23), _fade(Color(0.04, 0.055, 0.075, 0.95)), 4.0)
	var name_width := _bold.get_string_size(boss.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	_text(Vector2((size.x - name_width) * 0.5, at.y - 14), boss.display_name, 32, TEXT, _bold)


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


# --- Werkzeug -----------------------------------------------------------------

func _gradient(box: Rect2, a: Color, b: Color, c: Color, d: Color) -> void:
	draw_polygon(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]),
			PackedColorArray([a, b, c, d]))


## Schräger Balken, gefüllt bis [param ratio].
func _bar(at: Vector2, box: Vector2, ratio: float, color: Color) -> void:
	var width := box.x * clampf(ratio, 0.0, 1.0)
	if width < 0.5:
		return
	var lean := box.y * SLANT
	# draw_primitive spart die Zerlegung in Dreiecke, die bei sehr schmalen Balken scheitert.
	var ink := _fade(color)
	draw_primitive(PackedVector2Array([at + Vector2(lean, 0), at + Vector2(lean + width, 0), at + Vector2(width, box.y), at + Vector2(0, box.y)]),
			PackedColorArray([ink, ink, ink, ink]), PackedVector2Array())


func _text(at: Vector2, text: String, font_size: int, color: Color, font: Font = null) -> void:
	var used := font if font else _font
	draw_string_outline(used, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, _fade(Color(0, 0, 0, 0.45 * color.a)))
	draw_string(used, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _fade(color))


func _text_right(at: Vector2, text: String, font_size: int, color: Color, font: Font = null) -> void:
	var used := font if font else _font
	_text(at - Vector2(used.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x, 0), text, font_size, color, font)


func _fade(color: Color) -> Color:
	color.a *= vitals
	return color


func _get_cores() -> int:
	return GameSession.progress.cores if GameSession.progress else director.cores_found

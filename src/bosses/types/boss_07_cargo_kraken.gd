extends FloatBoss
## Level 7: Lastenkrake. Der alte Lagerkran steht mit acht Armen auf den Pfeilern der Halle
## und hängt unerreichbar hoch. Sein Greifmagnet verfolgt die Figur. Wer ihn auf einen der
## leuchtenden Lastanker lockt, klemmt ihn dort fest: Das Seil reißt die Krake herunter und
## ihre Kanzel liegt offen. Dazu pendelnde und kreisende Container, ein zweiter Magnet am Ende.

const ANCHOR := preload("res://src/bosses/models/load_anchor.scn")
## Länge von Ober- und Unterarm, siehe boss_models_crust.gd.
const ARM := 17.0
const ARMS := 8
const HANG := 10.5
const YANKED := 3.6
## So weit entfernt sie sich höchstens von der Mitte der Halle.
const ROAM := 6.5
## Pfeiler der Arena, siehe tools/levels/level_07.gd.
const PILLAR_RADIUS := 27.0
const PILLAR_HEIGHT := 5.0
const ANCHORS := 6
const ANCHOR_RADIUS := 10.0
## So nah am Lastanker muss der Magnet aufschlagen.
const CATCH := 2.9
const ANCHOR_REST := 16.0
const MAGNET_RADIUS := 2.5
const CABIN_OPEN := 2.3
const CABIN_SHUT := 0.4

## Greifmagnet am Seil. [member tip] ist seine Unterseite.
class Hook:
	var index := 0
	var tip := Vector3.ZERO
	var goal := Vector3.ZERO
	var rate := 12.0
	var is_stowed := true
	## Folgt der Zielstelle am Boden, daran hängt die Warnfläche.
	var reticle := Node3D.new()

## Stahlplatte im Boden, an der ein Magnet hängen bleibt.
class LoadAnchor extends Node3D:
	var is_ready := true
	var rest := 0.0
	var model: MachineModel

	func _ready() -> void:
		model = MachineModel.new(ANCHOR)
		add_child(model)
		model.global_transform = global_transform
		_show()

	func _process(delta: float) -> void:
		model.update(delta)
		if not is_ready:
			rest -= delta
			if rest <= 0.0:
				is_ready = true
				_show()
				Sound.play(&"beep", global_position, -4.0)

	func use(seconds: float) -> void:
		is_ready = false
		rest = seconds
		_show()

	func _show() -> void:
		model.set_tint(Color(1.0, 0.62, 0.12, 1.0) if is_ready else Color(0.05, 0.045, 0.04, 1.0))
		model.set_charge(1.2 if is_ready else 0.0)

var _hooks: Array[Hook] = []
var _anchors: Array[LoadAnchor] = []
var _loads: Array[CraneLoad] = []
var _cabin: Array[HitZone] = []
var _arms: Array[Limb] = []
var _yaw := 0.0
var _caught: LoadAnchor
var _caught_by: Hook
## Magnete, die gerade unterwegs sind.
var _hunting := 0
var _misses := 0
var _has_hint := false
var _uses_carousel := true
var _is_rigged := false


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/cargo_kraken.scn")


func _setup() -> void:
	display_name = "LASTENKRAKE"
	epithet = "Acht Hände, keine Pause"
	speed = 5.0
	acceleration = 12.0
	turn_rate = 2.4
	body_radius = 2.6
	hover = HANG
	global_position = arena + Vector3.UP * HANG
	var director := get_parent() as LevelDirector
	if director:
		_yaw = director.level.path.arena_yaw
	_cabin.append(add_weak_point("Body", 1.7, Vector3(0, -0.6, -0.9), CABIN_SHUT))
	add_zone("Body", Vector3(4.6, 3.6, 5.0), Vector3(0, 2.4, 0.3), 0.3)
	for k in ARMS:
		_arms.append(Limb.new(model, "Leg%d" % k, ARM, ARM))
	for k in 2:
		var hook := Hook.new()
		hook.index = k
		hook.reticle.top_level = true
		add_child(hook.reticle)
		_hooks.append(hook)
	for k in ANCHORS:
		var anchor := LoadAnchor.new()
		anchor.top_level = true
		add_child(anchor)
		var spot := arena + _polar(ANCHOR_RADIUS, TAU * k / ANCHORS, _yaw)
		anchor.global_transform = Transform3D(Basis(Vector3.UP, _yaw), spot)
		anchor.model.global_transform = anchor.global_transform
		_anchors.append(anchor)
	for k in 3:
		var item := CraneLoad.new()
		item.is_swinging = false
		item.damage = 20.0
		item.visible = false
		add_child(item)
		_loads.append(item)
	_close_cabin()


## Oben hängend steckt sie viel weg, die Zeit am Lastanker ist knapp.
func _get_toughness() -> float:
	return 0.85


func _calm() -> void:
	super()
	_caught = null
	_caught_by = null
	_hunting = 0
	for hook in _hooks:
		_stow(hook)
	for item in _loads:
		item.visible = false
	_close_cabin()


func _fight() -> void:
	if phase == 1:
		await encircle(2)
	elif phase == 2:
		await strike_lanes(2)
		await encircle(2)
	await _hunt()
	await _rivets(2 + phase)
	if phase > 0:
		_uses_carousel = not _uses_carousel
		if phase > 1 and _uses_carousel:
			await _carousel()
		else:
			await _pendulum(3 + phase)
	await _hold_over(0.5)


# --- Greifmagnet ---------------------------------------------------------------

## Der Magnet stößt mehrmals zu, bis er danebengeht oder an einem Lastanker hängen bleibt.
func _hunt() -> void:
	if not _has_hint or _misses >= 4:
		_has_hint = true
		_misses = 0
		announce("LASTANKER", "Locke den Greifmagneten auf eine leuchtende Bodenplatte")
	for k in 3:
		_grab(_hooks[0], 0.0)
		if phase > 1:
			_grab(_hooks[1], 0.8)
		while _hunting > 0 and _caught == null:
			_glide(_get_player_side())
			turn_to(get_player_direction())
			await ticked
		if _caught:
			_misses = 0
			await _hang_on()
			return
		_misses += 1


## Verfolgt die Figur am Boden, rastet ein und schlägt zu. Läuft neben [method _hunt] her.
func _grab(hook: Hook, delay: float) -> void:
	_hunting += 1
	await wait(delay)
	if _caught:
		_hunting -= 1
		return
	var aim_time := 2.3 - phase * 0.25
	var lock_time := 0.62 - phase * 0.04
	var spot := _flat(hook.tip)
	hook.is_stowed = false
	hook.rate = 16.0
	hook.reticle.global_position = spot
	Battle.current.effects.mark(spot, MAGNET_RADIUS, aim_time + lock_time, glow, hook.reticle)
	Sound.play(&"hack_start", hook.tip, -4.0)
	var until := _time + aim_time
	while _time < until and _caught == null:
		# Der zweite Magnet schneidet den Weg ab.
		var goal := get_player_position() + get_player().velocity * (0.7 if hook.index else 0.1)
		spot = _flat(_in_arena(spot.move_toward(_flat(goal), 7.0 * get_physics_process_delta_time()), 3.0))
		hook.reticle.global_position = spot + Vector3.UP * 0.05
		hook.goal = spot + Vector3.UP * 4.6
		_scan(hook, spot)
		await ticked
	if _caught:
		_stow(hook)
		_hunting -= 1
		return
	# Ab hier steht das Ziel fest.
	Sound.play(&"charge", hook.tip, 2.0)
	hook.goal = spot + Vector3.UP * 5.4
	until = _time + lock_time
	while _time < until:
		_scan(hook, spot)
		await ticked
	hook.rate = 55.0
	hook.goal = spot + Vector3.UP * 0.1
	await wait(0.1)
	hook.tip = hook.goal
	Battle.current.hurt_sphere(Hit.Team.ENEMY, spot + Vector3.UP * 0.6, MAGNET_RADIUS, 22.0, 11.0)
	Battle.current.effects.debris(spot, Color(0.3, 0.28, 0.25), 1.5)
	Battle.current.effects.sparks(spot + Vector3.UP * 0.2, Vector3.UP, glow, 1.6)
	Battle.current.shake_at(spot, 0.45)
	Sound.play(&"slam", spot, 1.0)
	var anchor := _find_anchor(spot)
	if anchor and _caught == null:
		_caught = anchor
		_caught_by = hook
		hook.goal = anchor.global_position + Vector3.UP * 0.12
		_hunting -= 1
		return
	await wait(0.55)
	_stow(hook)
	await wait(0.35)
	_hunting -= 1


## Lichtfinger vom Magneten auf den Rand der Zielstelle.
func _scan(hook: Hook, spot: Vector3) -> void:
	for k in 3:
		var edge := spot + _polar(MAGNET_RADIUS * 0.96, _time * 2.4 + TAU * k / 3.0) + Vector3.UP * 0.06
		Battle.current.effects.beam(hook.tip + Vector3.UP * 0.1, edge, glow, 0.02, 0.03)


func _find_anchor(spot: Vector3) -> LoadAnchor:
	for anchor in _anchors:
		if anchor.is_ready and _flat(anchor.global_position).distance_to(_flat(spot)) < CATCH:
			return anchor
	return null


## Der Magnet sitzt fest: Das Seil reißt die Krake herunter, die Kanzel springt auf.
func _hang_on() -> void:
	var anchor := _caught
	anchor.use(INF)
	Sound.play(&"barrier_on", anchor.global_position, 4.0)
	Battle.current.effects.lightning(anchor.global_position + Vector3.UP * 0.3, _caught_by.tip + Vector3.UP * 1.5, glow, 0.06, 0.3)
	Battle.current.effects.wave(anchor.global_position + Vector3.UP * 0.1, 5.0, 0.5, glow)
	await wait(0.35)
	hover = YANKED
	acceleration = 34.0
	tilt = Vector3(0.2, 0, 0.12)
	var place := arena + _flat(anchor.global_position - arena).limit_length(ROAM) * Vector3(1, 0, 1)
	Sound.play(&"roar", global_position, 2.0)
	var until := _time + 0.9
	while _time < until:
		_glide(place, 2.0)
		await ticked
	Battle.current.shake_at(global_position, 0.7)
	Sound.play(&"slam", global_position, 3.0)
	Battle.current.effects.smoke(_flat(global_position) + Vector3.UP * 0.5, 3.4, Color(0.34, 0.31, 0.29, 0.6))
	set_open(_cabin, true, CABIN_OPEN)
	until = _time + 6.0 - phase * 0.4
	while _time < until:
		_glide(place)
		turn_to(get_player_direction(), 1.6)
		model.set_charge(1.1 + sin(_time * 9.0) * 0.5)
		# Sie zerrt am Seil.
		tilt = Vector3(0.2 + sin(_time * 7.0) * 0.05, 0, 0.12 + sin(_time * 5.3) * 0.06)
		if randf() < 0.09:
			Battle.current.effects.sparks(_at("Winch%d" % _caught_by.index), Vector3.UP, glow, 1.5)
		if randf() < 0.05:
			Battle.current.effects.sparks(anchor.global_position + Vector3.UP * 0.4, Vector3.UP, glow, 1.2)
		await ticked
	model.set_charge(0.0)
	_close_cabin()
	_tear_loose(anchor)
	tilt = Vector3.ZERO
	hover = HANG
	acceleration = _calm_acceleration
	await _hold_over(1.1)


func _tear_loose(anchor: LoadAnchor) -> void:
	anchor.use(ANCHOR_REST - phase * 2.0)
	Battle.current.effects.debris(anchor.global_position + Vector3.UP * 0.3, Color(0.4, 0.32, 0.16), 1.8)
	Battle.current.shake_at(anchor.global_position, 0.4)
	Sound.play(&"crate_break", anchor.global_position, 2.0)
	_stow(_caught_by)
	_caught = null
	_caught_by = null


# --- Weitere Angriffe ----------------------------------------------------------

## Nietensalven aus der Kanzel, mit Lücken zum Durchlaufen.
func _rivets(waves: int) -> void:
	for k in waves:
		fan(_at("Muzzle"), 6 + phase * 2 + k % 2, 1.15, 14.0, 9.0, 0.2)
		await _hold_over(0.6)


## Ein Container pendelt am Seil durch die Halle. Eine Linie am Boden zeigt die Bahn.
func _pendulum(swings: int) -> void:
	var item := _loads[0]
	var way := (get_player_direction() * Vector3(1, 0, 1)).normalized()
	var start := _time
	var half := 1.35
	var warn := 1.0
	item.visible = true
	Sound.play(&"charge", global_position, 1.0)
	Battle.current.effects.warp(global_position + Vector3.DOWN * 3.0, glow, 1.6)
	while _time < start + warn + swings * half:
		var delta := get_physics_process_delta_time()
		_glide(_get_player_side(), 0.55)
		turn_to(get_player_direction())
		way = way.slerp(_nearest_line(way, get_player_direction()), 1.0 - exp(-0.9 * delta)).normalized()
		var pivot := global_position + Vector3.DOWN * 0.4
		var length := pivot.y - arena.y - CraneLoad.SIZE.y * 0.5 - CraneLoad.CLEARANCE
		var t := maxf(_time - start - warn, 0.0)
		var ready := smoothstep(0.0, warn, _time - start)
		var angle := 1.08 * cos(PI * t / half) * ready
		# Beim Ausholen hängt die Last noch am kurzen Seil.
		var rope := length * lerpf(0.35, 1.0, ready)
		var center := pivot + (way * sin(angle) + Vector3.DOWN * cos(angle)) * rope
		center.y = maxf(center.y, arena.y + CraneLoad.SIZE.y * 0.5 + 0.3)
		var up := (pivot - center).normalized()
		var side := way.cross(Vector3.UP)
		item.hang(pivot, center, Basis(side, up, side.cross(up)))
		if item.test_hit(delta):
			Battle.current.shake_at(center, 0.4)
		var floor_at := _flat(pivot) + Vector3.UP * 0.07
		Battle.current.effects.beam(floor_at - way * length, floor_at + way * length, glow, 0.05, 0.03)
		if t > 0.0 and fmod(t + half * 0.5, half) < delta:
			Sound.play(&"swing", center, 4.0, 0.1)
		await ticked
	item.visible = false
	Battle.current.effects.warp(item.get_center(), glow, 1.6)


## Drei Container kreisen um die Krake. Der Kreis wird weiter und wieder enger.
func _carousel() -> void:
	var start := _time
	var warn := 1.5
	var length := 9.0
	Sound.play(&"charge", global_position, 2.0)
	for item in _loads:
		item.visible = true
	var turn := randf() * TAU
	var spin := 1.0 if randf() < 0.5 else -1.0
	while _time < start + warn + length:
		var delta := get_physics_process_delta_time()
		_glide(arena)
		facing += spin * 0.55 * delta
		var t := clampf((_time - start - warn) / length, 0.0, 1.0)
		var reach := lerpf(5.0, 17.0, sin(t * PI))
		var height := lerpf(7.0, CraneLoad.SIZE.y * 0.5 + CraneLoad.CLEARANCE, smoothstep(0.2, warn, _time - start))
		turn += spin * lerpf(0.75, 0.55, sin(t * PI)) * delta
		var middle := _flat(global_position)
		for k in _loads.size():
			var angle := turn + TAU * k / _loads.size()
			var out := _polar(1.0, angle)
			var center := middle + out * reach + Vector3.UP * height
			_loads[k].hang(global_position + out * 2.4 + Vector3.UP * 0.4, center, Basis(out, Vector3.UP, out.cross(Vector3.UP)))
			if t > 0.0:
				_loads[k].test_hit(delta)
			var ahead := middle + _polar(reach, angle + spin * 0.55) + Vector3.UP * 0.07
			Battle.current.effects.beam(middle + out * reach + Vector3.UP * 0.07, ahead, glow, 0.05, 0.03)
		if fmod(_time, 1.1) < delta:
			Sound.play(&"swing", _loads[0].get_center(), 0.0, 0.1)
		await ticked
	for item in _loads:
		Battle.current.effects.warp(item.get_center(), glow, 1.4)
		item.visible = false


# --- Haltung ------------------------------------------------------------------

func _close_cabin() -> void:
	set_open(_cabin, false, CABIN_SHUT)


## Schwebt weiter über der Halle und behält die Figur im Blick.
func _hold_over(seconds: float) -> void:
	var until := _time + seconds
	while _time < until:
		_glide(_get_player_side(), 0.6)
		turn_to(get_player_direction())
		await ticked


## Fährt an ihren Armen auf [param goal] zu, ohne die Höhe zu verlieren.
func _glide(goal: Vector3, factor := 1.0) -> void:
	var way := ((goal - global_position) * Vector3(1, 0, 1) * 1.4).limit_length(speed * factor)
	_wish = Vector3(way.x, _wish.y, way.z)


## Stelle über der Halle, die der Figur zugewandt ist, aber nicht genau über ihr.
func _get_player_side() -> Vector3:
	return arena + ((get_player_position() - arena) * Vector3(1, 0, 1) * 0.45).limit_length(ROAM)


## Die Richtung von [param line] oder ihr Gegenteil, je nachdem, was näher an [param way] liegt.
func _nearest_line(way: Vector3, line: Vector3) -> Vector3:
	return line if way.dot(line) >= 0.0 else -line


## Waagerechter Vektor mit Länge und Winkel, wie im Bauplan des Levels gemessen.
static func _polar(radius: float, angle: float, yaw := 0.0) -> Vector3:
	return Vector3(cos(angle) * radius, 0, sin(angle) * radius).rotated(Vector3.UP, yaw)


func _flat(point: Vector3) -> Vector3:
	return Vector3(point.x, arena.y, point.z)


func _stow(hook: Hook) -> void:
	hook.is_stowed = true
	hook.rate = 13.0


func _get_stow(hook: Hook) -> Vector3:
	return _at("Winch%d" % hook.index) + Vector3.DOWN * 3.2


func _physics_process(delta: float) -> void:
	super(delta)
	if _dying >= 0.0:
		return
	var out := (global_position - arena) * Vector3(1, 0, 1)
	if out.length() > ROAM + 1.0:
		global_position -= out.normalized() * (out.length() - ROAM - 1.0)


## Die Arme geben nach, die Krake stürzt in die Halle.
func _die() -> void:
	for item in _loads:
		item.visible = false
	for hook in _hooks:
		_stow(hook)
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(self, ^"global_position:y", arena.y + 2.2, 0.9)
	fall.tween_callback(func() -> void:
		Battle.current.shake_at(global_position, 0.9)
		Sound.play(&"slam", global_position, 4.0))
	super()


# --- Darstellung --------------------------------------------------------------

func _animate_parts(delta: float) -> void:
	var to_model := model.global_transform.affine_inverse()
	# Der Drehkranz steht fest zu den Pfeilern, Haus und Kanzel drehen sich darüber.
	var steady := Basis(Vector3.UP, _yaw - facing)
	model.part("Hub").basis = steady
	for k in ARMS:
		var angle := TAU * (k + 0.5) / ARMS
		var hip := steady * (_polar(3.3, angle) + Vector3.UP * 1.3)
		var foot := arena + _polar(PILLAR_RADIUS, angle, _yaw) + Vector3.UP * (PILLAR_HEIGHT + 0.8)
		var pole := to_model.basis * (Vector3.UP + _polar(0.25, angle, _yaw))
		_arms[k].solve(hip, to_model * foot, pole, to_model.basis * Basis(Vector3.UP, _yaw - angle))
	for hook in _hooks:
		if hook.is_stowed:
			hook.goal = _get_stow(hook)
			if not _is_rigged:
				hook.tip = hook.goal
		hook.tip = hook.tip.move_toward(hook.goal, hook.rate * delta)
		var magnet := model.part("Magnet%d" % hook.index)
		magnet.global_transform = Transform3D(Basis(Vector3.UP, _yaw), hook.tip)
		var top := hook.tip + Vector3.UP * 1.45
		var way := _at("Winch%d" % hook.index) - top
		var up := way.normalized()
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		model.part("Cable%d" % hook.index).global_transform = Transform3D(Basis(side, up * way.length(), side.cross(up)), top)
	_is_rigged = true

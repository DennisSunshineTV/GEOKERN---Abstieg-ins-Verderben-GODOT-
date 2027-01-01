class_name Boss
extends Enemy
## Basis aller Haupt- und Minibosse: drei Phasen, Schwachstellen und eine Bibliothek von
## Angriffen. Minibosse halten weniger aus.
##
## Treffer zählen nur auf [HitZone]n. Panzerteile dämpfen, Schwachstellen verstärken.
## Unterklassen beschreiben ihren Kampf in [method _fight] als Folge von Angriffen. Phase 2
## und Phase 3 bringen dort jeweils eigene Angriffe dazu, nicht nur mehr vom Gleichen.

signal phase_changed(phase: int)

const PHASE_LIMITS: Array[float] = [0.66, 0.33]
## Je Phase: Stärke von Schüssen, Einschlägen und Druckwellen, Tempo der Schüsse und die
## Atempause nach jeder Runde. Die erste Phase ist leicht, die letzte fordert.
const PHASE_POWER: Array[float] = [0.95, 0.95, 1.05]
const PHASE_SHOT_SPEED: Array[float] = [0.92, 1.0, 1.06]
const PHASE_REST: Array[float] = [0.7, 0.3, 0.0]
## Lebenspunkte im Vergleich: Miniboss, Hauptboss.
const MINI_HEALTH := 0.55
const MAIN_HEALTH := 1.15

var display_name := ""
## Ein Satz für die Einblendung zu Beginn.
var epithet := ""
var phase := 0
## Mitte der Arena auf Bodenhöhe und ihr Radius.
var arena := Vector3.ZERO
var arena_radius := 30.0
## Solange aktiv, prallt alles ab.
var is_invulnerable := false
var glow := Color(1.0, 0.55, 0.12)

## Bedienbare Geräte der Arena, die im Kampf helfen.
var switches: Array[BossSwitch] = []

var _is_fighting := false
var _aim_part: Node3D
var _tracking := 1.0
var _dying := -1.0
var _minions: Array[Enemy] = []
var _known_phase := 0
var _can_fly := false
var _calm_acceleration := 0.0
## Schwachstellen, die gerade offen stehen (siehe [method set_open]).
var _open_zones: Array[HitZone] = []


func _ready() -> void:
	super()
	collision_layer = 0
	# Bosse folgen dem Boden selbst, damit Stufen und Podeste sie nicht aufhalten.
	collision_mask = 0
	var threat := CampaignData.get_threat(GameSession.current_level)
	var size := MAIN_HEALTH if CampaignData.is_main_boss(GameSession.current_level) else MINI_HEALTH
	health.setup((3600.0 + threat * 420.0) * Battle.current.difficulty.boss_health * size * _get_toughness())
	model.set_tint(Color(0, 0, 0, 0))
	weight = 1000.0
	_can_fly = is_flying
	_calm_acceleration = acceleration


## Beginnt den Kampf erst in [param number], mit den Lebenspunkten dieser Phase.
## Vor [method begin_fight] aufrufen.
func skip_to_phase(number: int) -> void:
	phase = clampi(number, 0, PHASE_LIMITS.size())
	if phase > 0:
		health.hurt(health.health - health.max_health * PHASE_LIMITS[phase - 1])


## Startet den Kampf nach der Vorstellung.
func begin_fight() -> void:
	_is_fighting = true
	if speed > 0.0:
		territory = Vector4(arena.x, arena.y, arena.z, arena_radius)
	_run()


func get_aim_position() -> Vector3:
	if not _open_zones.is_empty():
		var best := _open_zones[0].global_position
		for zone in _open_zones:
			if zone.global_position.distance_to(get_player_position()) < best.distance_to(get_player_position()):
				best = zone.global_position
		return best
	return _aim_part.global_position if _aim_part else global_position + Vector3.UP * aim_height


func take_hit(hit: Hit) -> bool:
	if not _is_fighting or _dying >= 0.0 or hit.team != Hit.Team.PLAYER:
		return false
	if is_invulnerable:
		Sound.play(&"shield_hit", hit.position, -6.0, 0.15)
		return false
	if hit.is_blast and not hit.is_critical:
		hit.damage *= 0.8
	var before := health.get_ratio()
	health.hurt(hit.damage)
	model.flash(0.16 if hit.is_critical else 0.06)
	get_player().combat.report_hit(hit.is_critical, health.is_dead)
	if phase < PHASE_LIMITS.size() and before > PHASE_LIMITS[phase] and health.get_ratio() <= PHASE_LIMITS[phase]:
		phase += 1
		phase_changed.emit(phase)
	return true


## Gibt ein Teil frei zum Beschuss. [param multiplier] unter 1 = Panzer.
func add_zone(part: String, size: Vector3, center := Vector3.ZERO, multiplier := 0.55) -> HitZone:
	var zone := HitZone.box(self, size, multiplier)
	zone.position = center
	model.part(part).add_child(zone)
	return zone


func add_weak_point(part: String, radius: float, center := Vector3.ZERO, multiplier := 1.5) -> HitZone:
	var zone := HitZone.sphere(self, radius, multiplier, true)
	zone.position = center
	model.part(part).add_child(zone)
	if _aim_part == null:
		_aim_part = zone
	return zone


## Öffnet Schwachstellen oder verschließt sie wieder. [param factor] ist die Wirkung von
## Treffern danach. Zielhilfe und Kamera folgen der nächsten offenen Stelle.
func set_open(zones: Array[HitZone], is_open: bool, factor: float) -> void:
	for zone in zones:
		zone.multiplier = factor
		zone.is_weak_point = is_open
	_open_zones.clear()
	if is_open:
		_open_zones.assign(zones)


## Bricht den laufenden Angriff ab, indem sein Takt ersetzt wird. Danach beginnt
## [method _fight] von vorn.
func interrupt() -> void:
	_clock = Clock.new()
	is_invulnerable = false
	_calm()
	_run()


## Kurzer Hinweis in der Anzeige, zum Beispiel wenn ein Gerät bereitsteht.
func announce(title: String, text: String) -> void:
	var director := get_parent() as LevelDirector
	if director:
		director.hud.toast(title, text)


# --- Für Unterklassen ---------------------------------------------------------

func _get_toughness() -> float:
	return 1.0


## Schaden für eine Aufgabe unter Zeitdruck, als Anteil der Lebenspunkte. Der Zuschlag des
## Schwierigkeitsgrads bleibt außen vor, sonst wäre die Zeit auf Schwer zu knapp.
func _get_timed_damage(share: float) -> float:
	return health.max_health / Battle.current.difficulty.boss_health * share


## Eine Runde des Kampfs. Wird wiederholt, bis der Boss besiegt ist.
func _fight() -> void:
	await ticked


## Nimmt nach einem abgebrochenen Angriff die Grundhaltung ein.
func _calm() -> void:
	is_flying = _can_fly
	acceleration = _calm_acceleration
	model.visible = true
	model.set_charge(0.0)
	stop()


## Übergang in eine neue Phase, während der Boss unverwundbar ist.
func _enter_phase() -> void:
	await roar()


# --- Angriffe -----------------------------------------------------------------

## Kampfpause mit Blick zur Figur.
func track(seconds: float, rate := -1.0) -> void:
	var until := _time + seconds
	while _time < until:
		turn_to(get_player_direction(), rate)
		await ticked


## Läuft auf die Figur zu, bis sie in Reichweite ist oder die Zeit abläuft.
func approach(distance: float, limit := 3.0, factor := 1.0) -> void:
	var until := _time + limit
	while _time < until and get_player_distance() > distance:
		turn_to(get_player_direction())
		move(get_forward(), factor)
		await ticked
	stop()


## Umkreist die Figur.
func circle(seconds: float, distance := 14.0) -> void:
	var until := _time + seconds
	while _time < until:
		turn_to(get_player_direction())
		var gap := get_player_distance() - distance
		move((get_player_direction() * clampf(gap * 0.3, -1, 1) + get_player_direction().cross(Vector3.UP) * _strafe_side).normalized())
		await ticked
	stop()
	_strafe_side = -_strafe_side


## Salve gezielter Schüsse abwechselnd aus den Mündungen.
func volley(muzzles: Array[String], count: int, interval := 0.12, shot_speed := 22.0, damage := 9.0,
		spread := 0.04, size := 0.16) -> void:
	for k in count:
		shoot(_at(muzzles[k % muzzles.size()]), shot_speed, damage, spread, 0.5, size)
		_on_shot(muzzles[k % muzzles.size()])
		await _aim_for(interval)


## Fächer aus Geschossen mit Lücken zum Durchlaufen.
func fan(from: Vector3, count: int, arc: float, shot_speed := 15.0, damage := 10.0, size := 0.2) -> void:
	var toward := get_player_position() + Vector3.UP - from
	var flat := Vector3(toward.x, 0, toward.z)
	var slope := toward.y / maxf(flat.length(), 1.0)
	for k in count:
		var t := (k / maxf(count - 1, 1) - 0.5) if count > 1 else 0.0
		_fire(from, (flat.normalized().rotated(Vector3.UP, t * arc) + Vector3.UP * slope).normalized() * shot_speed, damage, size)
	Sound.play(&"enemy_burst", from, -3.0, 0.08)
	Battle.current.effects.flare(from, 1.2, glow, 0.14)


## Ring aus Geschossen in alle Richtungen auf Hüfthöhe.
func burst(from: Vector3, count: int, shot_speed := 11.0, damage := 10.0, turn := 0.0, size := 0.22) -> void:
	var fall := arena.y + 0.9 - from.y
	for k in count:
		var direction := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / count + turn)
		# Von oben kommende Ringe senken sich auf Körperhöhe ab.
		var spot := from + direction * 2.0
		var velocity := direction * shot_speed
		velocity.y = clampf(fall / maxf(get_player_distance() / shot_speed, 0.6), -shot_speed, 2.0)
		_fire(spot, velocity, damage, size)
	Sound.play(&"enemy_burst", from, -3.0, 0.08)
	Battle.current.effects.flare(from, 1.6, glow, 0.16)


## Drehende Arme aus Geschossen.
func spiral(muzzle: String, arms: int, seconds: float, interval := 0.11, shot_speed := 11.0,
		damage := 8.0, twist := 0.21) -> void:
	var until := _time + seconds
	var turn := randf() * TAU
	while _time < until:
		var from := _at(muzzle)
		for arm in arms:
			var direction := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * arm / arms)
			var velocity := direction * shot_speed
			velocity.y = (arena.y + 0.9 - from.y) * shot_speed / maxf(get_player_distance(), 5.0)
			_fire(from + direction * 0.6, velocity, damage, 0.2)
		turn += twist
		Sound.play(&"enemy_shot", from, -9.0, 0.1)
		await wait(interval)


## Druckwelle über den Boden.
func quake(at: Vector3, damage := 16.0, wave_speed := 13.0) -> void:
	at.y = arena.y
	GroundWave.spawn(at, wave_speed, arena_radius * 1.1, damage * PHASE_POWER[phase], glow)
	Battle.current.effects.debris(at + Vector3.UP * 0.3, Color(0.3, 0.29, 0.28), 1.6)
	Battle.current.effects.smoke(at + Vector3.UP * 0.5, 3.0, Color(0.3, 0.28, 0.27, 0.6))
	Battle.current.shake_at(at, 0.55)
	Sound.play(&"slam", at)


## Kündigt einen Einschlag an und löst ihn nach [param delay] Sekunden aus.
func strike(at: Vector3, radius: float, delay: float, damage := 20.0, fire := 0.0) -> void:
	at = _on_ground(at)
	Battle.current.effects.mark(at, radius, delay, glow)
	get_tree().create_timer(delay, false, true).timeout.connect(_land_strike.bind(at, radius, damage * PHASE_POWER[phase], fire))


## Einschläge rund um die Figur, einer davon immer genau auf ihr.
func bombard(waves: int, per_wave: int, radius := 2.4, delay := 1.1, interval := 0.55, damage := 18.0,
		fire := 0.0) -> void:
	for wave in waves:
		var center := get_player_position() + get_player().velocity * 0.4
		strike(_in_arena(center), radius, delay, damage, fire)
		for k in per_wave - 1:
			var spread := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 10.0)
			strike(_in_arena(center + spread), radius, delay + randf() * 0.3, damage, fire)
		await _aim_for(interval)


## Reihe von Einschlägen, die auf die Figur zuläuft.
func eruption(from: Vector3, steps := 9, radius := 1.9, damage := 18.0, fire := 0.0, turn := 0.0) -> void:
	var toward := get_player_position() - from
	toward.y = 0.0
	var direction := toward.normalized().rotated(Vector3.UP, turn)
	for k in steps:
		var spot := from + direction * (3.0 + k * radius * 1.55)
		if Vector2(spot.x - arena.x, spot.z - arena.z).length() < arena_radius:
			strike(spot, radius, 0.55, damage, fire)
		await wait(0.1)


## Umzingelt die Figur mit Einschlägen. Eine Lücke bleibt frei, sie zeigt zur Mitte der Arena
## oder dicht daran vorbei.
func encircle(rounds := 1, damage := 18.0, delay := 1.35, fire := 0.0) -> void:
	for k in rounds:
		var center := _in_arena(get_player_position())
		var inward := (arena - center) * Vector3(1, 0, 1)
		var way := inward.normalized() if inward.length() > 2.0 else get_player_direction()
		way = way.rotated(Vector3.UP, randf_range(-0.6, 0.6))
		strike(center, 2.2, delay, damage, fire)
		for slot in range(1, 7):
			var spot := center + way.rotated(Vector3.UP, TAU * slot / 7.0) * 4.6
			if Vector2(spot.x - arena.x, spot.z - arena.z).length() < arena_radius:
				strike(spot, 2.2, delay, damage, fire)
		await _aim_for(delay + 0.25)


## Bahnen aus Einschlägen quer durch die Arena. Dazwischen ist man sicher. Jede Welle
## läuft quer zur vorigen.
func strike_lanes(waves := 1, damage := 17.0, fire := 0.0) -> void:
	var along := get_player_direction()
	for wave in waves:
		var across := along.cross(Vector3.UP)
		var center := get_player_position()
		for step in range(-3, 4):
			for lane in range(-1, 2):
				var spot := center + along * step * 3.3 + across * lane * 7.0
				if Vector2(spot.x - arena.x, spot.z - arena.z).length() < arena_radius:
					strike(spot, 1.9, 1.15, damage, fire)
			await wait(0.06)
		await _aim_for(0.95)
		along = across


## Breite Wand aus Geschossen mit einer Lücke, durch die man hindurchläuft.
func shot_wall(waves := 2, shot_speed := 11.0, damage := 10.0, interval := 1.1) -> void:
	for wave in waves:
		var way := get_player_direction()
		var across := way.cross(Vector3.UP)
		var gap := randi_range(-3, 2)
		var from := global_position + way * (body_radius + 1.0)
		from.y = arena.y + 1.0
		for k in range(-8, 9):
			if k < gap or k > gap + 2:
				_fire(from + across * k * 1.25, way * shot_speed, damage, 0.24)
		Sound.play(&"enemy_burst", from, -2.0, 0.08)
		Battle.current.effects.flare(from, 1.8, glow, 0.16)
		await _aim_for(interval)


## Suchende Raketen. Sie drehen träge und lassen sich ausrollen oder abhängen.
func missiles(muzzles: Array[String], count: int, damage := 14.0) -> void:
	for k in count:
		var from := _at(muzzles[k % muzzles.size()])
		var up := (Vector3.UP * 1.4 + get_forward().rotated(Vector3.UP, randf_range(-0.9, 0.9))).normalized()
		var shot := _fire(from, up * 13.0, damage, 0.24)
		shot.homing = 2.1
		shot.life = 5.5
		shot.blast_radius = 1.7
		Sound.play(&"missile", from, -4.0, 0.1)
		Battle.current.effects.smoke(from, 0.7)
		await _aim_for(0.16)


## Schwebende Ladungen, die eine Weile stehen bleiben.
func minefield(count: int, seconds := 8.0, damage := 14.0) -> void:
	for k in count:
		var spot := _in_arena(get_player_position() + Vector3.RIGHT.rotated(Vector3.UP, TAU * k / count + randf() * 0.5) * randf_range(4.0, 13.0))
		spot.y = arena.y + 0.9
		var shot := _fire(spot, Vector3.UP * 0.02, damage, 0.42)
		shot.life = seconds
		shot.force = 6.0
		Battle.current.effects.warp(spot, glow, 0.8)
		await wait(0.05)


## Strahl, der die Arena überstreicht. Dünne Linie als Warnung, dann springen oder rollen.
func sweep_beam(muzzle: String, arc: float, seconds: float, damage := 20.0, warn := 0.9) -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	var start := atan2(-get_player_direction().x, -get_player_direction().z) - side * arc * 0.5
	Sound.play(&"charge", global_position)
	var until := _time + warn
	while _time < until:
		_draw_beam(muzzle, start, 0.02)
		model.set_charge((1.0 - (until - _time) / warn) * 3.0)
		await ticked
	var from_time := _time
	Sound.play(&"beam", _at(muzzle), 0.0)
	while _time < from_time + seconds:
		var t := (_time - from_time) / seconds
		_burn_along(_draw_beam(muzzle, start + side * arc * t, 0.22), _at(muzzle), damage)
		await ticked
	model.set_charge(0.0)


## Gebündelter Impuls: Eine dünne Linie zielt auf die Figur, hält kurz still und schlägt ein.
func impulse(muzzle: String, aim_time := 0.62, radius := 2.6, damage := 24.0, fire := 2.4) -> void:
	var goal := get_player_position()
	var line := glow.lerp(Color.WHITE, 0.5)
	var until := _time + aim_time
	while _time < until:
		if _time < until - 0.22:
			goal = _on_ground(get_player_position() + get_player().velocity * Vector3(1, 0, 1) * 0.15)
		turn_to(get_player_direction(), 8.0)
		Battle.current.effects.beam(_at(muzzle), goal, line, 0.02, 0.03)
		Battle.current.effects.flare(goal + Vector3.UP * 0.1, 0.5, line, 0.05)
		await ticked
	Sound.play(&"shockwave", _at(muzzle), 4.0)
	Battle.current.effects.flare(_at(muzzle), 4.0, line, 0.25)
	Battle.current.effects.beam(_at(muzzle), goal, glow, 0.42, 0.22)
	Battle.current.explode(Hit.Team.ENEMY, goal + Vector3.UP * 0.4, radius, damage, glow)
	if fire > 0.0:
		GroundFire.spawn(goal, radius * 0.75, fire, 6.0, glow)
	await wait(0.24)


## Sprung auf die Figur mit Druckwelle bei der Landung.
func leap_to_player(height := 7.0, seconds := 0.95, radius := 4.0, damage := 26.0) -> void:
	var from := global_position
	var goal := _in_arena(get_player_position(), body_radius + 1.0)
	model.set_charge(2.0)
	await wait(0.45)
	Battle.current.effects.mark(goal, radius, seconds, glow)
	Sound.play(&"leap", global_position)
	is_flying = true
	var start := _time
	while _time < start + seconds:
		var t := (_time - start) / seconds
		global_position = from.lerp(goal, t) + Vector3.UP * 4.0 * height * t * (1.0 - t)
		velocity = Vector3.ZERO
		if walker:
			walker.reset()
		await ticked
	is_flying = false
	global_position = goal
	model.set_charge(0.0)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, goal + Vector3.UP * 0.5, radius, damage, 10.0)
	quake(goal)


## Stürmt geradeaus durch die Arena.
func rush(rush_speed := 17.0, damage := 26.0, windup := 0.8, length := 34.0) -> void:
	stop()
	Sound.play(&"charge", global_position, 2.0)
	var until := _time + windup
	while _time < until:
		turn_to(get_player_direction(), 7.0)
		model.set_charge((1.0 - (until - _time) / windup) * 3.0)
		await ticked
	var direction := get_forward()
	var from := global_position
	var has_hit := false
	Sound.play(&"leap", global_position, 3.0)
	while global_position.distance_to(from) < length:
		var ahead := global_position + direction * (body_radius + 1.0)
		if Vector2(ahead.x - arena.x, ahead.z - arena.z).length() > arena_radius - 1.0:
			Battle.current.shake_at(global_position, 0.6)
			Sound.play(&"slam", global_position)
			break
		_wish = direction * rush_speed
		velocity.x = _wish.x
		velocity.z = _wish.z
		if not has_hit and get_player_distance() < body_radius + 1.2 and get_player_position().y < global_position.y + 2.5:
			has_hit = get_player().take_hit(Hit.create(Hit.Team.ENEMY, damage, get_player_position() + Vector3.UP, direction, 14.0))
		await ticked
	stop()
	model.set_charge(0.0)


## Trifft alles in einem Bogen vor dem Boss.
func swipe(reach: float, arc: float, damage := 24.0) -> void:
	Sound.play(&"swing", global_position, 0.0, 0.1)
	if get_player_distance() < reach and get_forward().angle_to(get_player_direction()) < arc * 0.5 \
			and get_player_position().y < global_position.y + 3.0:
		get_player().take_hit(Hit.create(Hit.Team.ENEMY, damage, get_player_position() + Vector3.UP, get_player_direction(), 12.0))


## Ruft Verstärkung. Höchstens [param limit] gleichzeitig.
func summon(kinds: Array[GDScript], limit := 4) -> void:
	for kind in kinds:
		if _count_minions() >= limit:
			return
		_add_minion(kind, _in_arena(arena + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * arena_radius * randf_range(0.35, 0.7), 4.0))
		await wait(0.25)


func _add_minion(kind: GDScript, spot: Vector3) -> void:
	var minion: Enemy = kind.new()
	minion.position = spot + Vector3.UP * 0.2
	minion.territory = Vector4(arena.x, arena.y, arena.z, arena_radius - 2.0)
	minion.cores = 0
	get_parent().add_child(minion)
	_minions.append(minion)


func _count_minions() -> int:
	_minions = _minions.filter(func(item: Variant) -> bool: return is_instance_valid(item) and not item._is_dead)
	return _minions.size()


## Brüllen mit Druckwelle: räumt Platz und kündigt eine neue Phase an.
func roar() -> void:
	Sound.play(&"roar", global_position, 4.0)
	Battle.current.camera.add_shake(0.8)
	Battle.current.effects.flare(get_aim_position(), 4.0, glow, 0.5)
	Battle.current.effects.wave(Vector3(global_position.x, arena.y + 0.1, global_position.z), 12.0, 0.6, glow)
	if get_player_distance() < 9.0:
		get_player().push(get_player_direction() * 14.0 + Vector3.UP * 4.0)
	var until := _time + 1.1
	while _time < until:
		model.set_charge(3.0)
		await ticked
	model.set_charge(0.0)


# --- Umsetzung ----------------------------------------------------------------

func _start() -> void:
	pass


func _run() -> void:
	if _known_phase != phase:
		_known_phase = phase
		is_invulnerable = true
		await _enter_phase()
		is_invulnerable = false
	while true:
		await _fight()
		await wait(PHASE_REST[phase])
		await ticked


func _get_shot_color() -> Color:
	return glow


func _at(marker: String) -> Vector3:
	return model.part(marker).global_position


func _on_shot(_muzzle: String) -> void:
	pass


## Dreht sich eine Weile mit [member _tracking] zur Figur.
func _aim_for(seconds: float) -> void:
	var until := _time + seconds
	while _time < until:
		if _tracking > 0.0:
			turn_to(get_player_direction(), turn_rate * _tracking)
		await ticked


func _fire(from: Vector3, shot_velocity: Vector3, damage: float, size: float) -> Projectiles.Shot:
	var shot := Battle.current.projectiles.fire(Hit.Team.ENEMY, from,
			shot_velocity * Battle.current.difficulty.enemy_speed * PHASE_SHOT_SPEED[phase],
			damage * PHASE_POWER[phase], size, glow)
	shot.life = 7.0
	shot.force = 3.0
	return shot


func _in_arena(point: Vector3, margin := 1.5) -> Vector3:
	var offset := Vector3(point.x - arena.x, 0, point.z - arena.z).limit_length(arena_radius - margin)
	return _on_ground(arena + offset)


## Setzt einen Punkt auf den Boden der Arena, auch auf Podeste.
func _on_ground(point: Vector3) -> Vector3:
	var ground := Battle.current.find_floor(Vector3(point.x, arena.y, point.z), 3.5, 3.0)
	point.y = arena.y if is_nan(ground) else ground
	return point


func _land_strike(at: Vector3, radius: float, damage: float, fire: float) -> void:
	if _dying >= 0.0 or Battle.current == null:
		return
	var battle := Battle.current
	battle.effects.beam(at + Vector3.UP * 26.0, at, glow, radius * 0.22, 0.25)
	battle.explode(Hit.Team.ENEMY, at + Vector3.UP * 0.4, radius, damage, glow)
	if fire > 0.0:
		GroundFire.spawn(at, radius * 0.9, fire, 7.0, glow)


func _draw_beam(muzzle: String, yaw: float, width: float) -> Vector3:
	var from := _at(muzzle)
	var direction := Vector3.FORWARD.rotated(Vector3.UP, yaw)
	# Der Strahl trifft in Entfernung der Figur auf Hüfthöhe.
	var drop := (arena.y + 0.55 - from.y) / maxf(get_player_distance(), 7.0)
	var end := from + (direction + Vector3.UP * drop).normalized() * arena_radius * 1.6
	if end.y < arena.y:
		end = from.lerp(end, (from.y - arena.y) / (from.y - end.y))
		if width > 0.1 and randf() < 0.4:
			Battle.current.effects.sparks(end, Vector3.UP, glow, 0.9)
	Battle.current.effects.beam(from, end, glow, width, 0.035)
	return end


func _burn_along(end: Vector3, from: Vector3, damage: float) -> void:
	var body := get_player_position() + Vector3.UP * 0.9
	var closest := Geometry3D.get_closest_point_to_segment(body, from, end)
	var offset := closest - body
	if Vector2(offset.x, offset.z).length() < 0.55 and absf(offset.y) < 0.95:
		get_player().take_hit(Hit.create(Hit.Team.ENEMY, damage, body, get_forward(), 5.0))


func _physics_process(delta: float) -> void:
	if _dying >= 0.0:
		_dying += delta
		return
	if _known_phase != phase:
		interrupt()
	super(delta)
	if not is_flying:
		velocity.y = 0.0
		var ground := Battle.current.find_floor(global_position, 3.0, 5.0)
		# Trifft der Strahl genau eine Naht im Boden, gilt die Höhe der Arena. Sonst sinkt ein
		# Boss, der fest an einer Stelle steht, langsam ein.
		global_position.y = lerpf(global_position.y, arena.y if is_nan(ground) else ground, 1.0 - exp(-14.0 * delta))
	if territory.w < INF:
		var out := Vector3(global_position.x - arena.x, 0, global_position.z - arena.z)
		var limit := arena_radius - body_radius * 0.5
		if out.length() > limit:
			global_position -= out.normalized() * (out.length() - limit)


## Kette von Explosionen, dann das Ende.
func _die() -> void:
	_dying = 0.0
	stop()
	is_invulnerable = true
	var battle := Battle.current
	battle.projectiles.clear_enemy_shots()
	for minion in _minions:
		if is_instance_valid(minion) and not minion._is_dead:
			minion.health.hurt(INF)
	battle.targets.erase(self)
	defeated.emit(self)
	var center := get_aim_position()
	for k in 13:
		var spot := center + Vector3(randf_range(-1, 1), randf_range(-0.7, 0.9), randf_range(-1, 1)) * body_radius * 1.5
		battle.effects.explosion(spot, randf_range(1.2, 2.6), glow)
		battle.camera.add_shake(0.22)
		Sound.play(&"blast", spot, 0.0, 0.15)
		model.flash(1.0)
		model.set_charge(k * 0.25)
		await get_tree().create_timer(0.2, false).timeout
	battle.effects.explosion(center, 8.0, glow)
	battle.effects.flare(center, 12.0, Color.WHITE, 0.6)
	battle.camera.add_shake(1.0)
	Sound.play(&"boss_down", center, 4.0)
	GameInput.rumble(0.8, 1.0, 0.7)
	for k in 5:
		battle.effects.debris(center + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), Color(0.3, 0.3, 0.32), 2.2)
	queue_free()

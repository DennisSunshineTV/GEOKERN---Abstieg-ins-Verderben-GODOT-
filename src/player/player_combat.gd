class_name PlayerCombat
extends Node
## Waffen, Energie und Spezialfähigkeiten der Figur. Die Darstellung liegt in [WeaponRig].

signal weapon_changed
signal ammo_changed
signal energy_changed
signal fired(weapon: WeaponData)
signal ability_used(id: StringName)
## Ein eigener Treffer, für die Trefferanzeige im Fadenkreuz.
signal hit_landed(critical: bool, lethal: bool)

## Mit dieser Waffe in der Hand beginnt Level 1, danach gilt die zuletzt benutzte.
const START_WEAPON: WeaponData = preload("res://src/combat/weapons/pulse_rifle.tres")
## In der Reihenfolge der Zahlentasten.
const WEAPONS: Array[WeaponData] = [
	START_WEAPON,
	preload("res://src/combat/weapons/shotgun.tres"),
	preload("res://src/combat/weapons/scattergun.tres"),
	preload("res://src/combat/weapons/lance.tres"),
	preload("res://src/combat/weapons/plasma_thrower.tres"),
	preload("res://src/combat/weapons/arc_caster.tres"),
]
## Energie je Druckwelle. Bei 5 Energie je Sekunde dauert das Aufladen damit 10 Sekunden.
const SHOCKWAVE_COST := 50.0
const SHOCKWAVE_RADIUS := 7.5
## Die Druckwelle läuft über den Boden. Was höher über den Füßen der Figur fliegt, trifft sie nicht.
const SHOCKWAVE_HEIGHT := 1.8
## So lange blickt die Figur nach einem Schuss aus der Hüfte noch zum Ziel.
const STANCE_TIME := 0.85
## So lange bleibt die Waffe nach dem Kampf in der Hand.
const READY_TIME := 3.5
const VIEW_MASK := 1 | 4

@export var player: Player

var weapon: WeaponData
var energy := 100.0
## Verbleibende Zeit des Energieschilds.
var shield_time := 0.0
## Verbleibende Wartezeit, bis sich der Schild wieder auffüllen lässt.
var shield_wait := 0.0
## Fortschritt beim Nachladen von 0 bis 1, sonst -1.
var reload_progress := -1.0
## Fortschritt beim Waffenwechsel von 0 bis 1, sonst -1.
var switch_progress := -1.0
var rig: WeaponRig
## Von Verbesserungen gesetzt (siehe [Upgrades]).
var weapon_scales: Dictionary[StringName, float] = {}
var shockwave_scale := 1.0
var energy_rate := 5.0
var reload_scale := 1.0
var max_energy := 100.0
var ability_cost_scale := 1.0
## Sekunden zwischen zwei Aufladungen des Schilds.
var shield_cooldown := 40.0
var shield_duration := 4.0
## Schaden, mit dem sich der Energieschild am Ende entlädt.
var shield_burst := 0.0
var fire_rate_scale := 1.0
var spread_scale := 1.0
var switch_scale := 1.0
## Liest die [HitZone] einer Schwachstelle.
var weak_point_scale := 1.0
## Jeder wievielte Schuss des Impulsgewehrs doppelt trifft. 0 = keiner.
var overload_interval := 0
var extra_pellets := 0
## Kürzere Pause nach jedem Schuss der Shotgun.
var pump_scale := 1.0
var blast_scale := 1.0
var arc_jumps := 3

var _owned: Array[WeaponData] = []
var _ammo: Dictionary[StringName, int] = {}
var _magazine_scale := 1.0
var _shots_fired := 0
var _cooldown := 0.0
var _since_shot := 100.0
var _reload_time := 0.0
var _switch_to: WeaponData
var _switch_time := 1.0
var _trigger_released := true


## [param start] ist die Kennung der Waffe in der Hand. Fehlt sie oder ist sie noch gesperrt,
## ist es [constant START_WEAPON].
func setup(level_number: int, start := &"") -> void:
	_owned.clear()
	weapon = START_WEAPON
	for data in WEAPONS:
		if data.unlock_level <= level_number:
			_owned.append(data)
			_ammo[data.id] = get_magazine(data)
			if data.id == start:
				weapon = data
	weapon_changed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not player.is_controllable or weapon == null:
		return
	if event.is_action_pressed(InputActions.WEAPON_NEXT):
		cycle(1)
	elif event.is_action_pressed(InputActions.WEAPON_PREVIOUS):
		cycle(-1)
	elif event.is_action_pressed(InputActions.ABILITY_PRIMARY):
		use_shockwave()
	elif event.is_action_pressed(InputActions.ABILITY_SECONDARY):
		use_shield()
	elif event.is_action_pressed(InputActions.RELOAD):
		# Auf dem Gamepad teilen sich Nachladen und Bedienen eine Taste.
		if not (event.is_action(InputActions.INTERACT) and Interactable.focused):
			start_reload()
	elif event is InputEventKey:
		for index in InputActions.WEAPON_SLOTS.size():
			if event.is_action_pressed(InputActions.WEAPON_SLOTS[index]):
				select_weapon(index)


func _physics_process(delta: float) -> void:
	if weapon == null:
		return
	_cooldown -= delta
	_since_shot += delta
	shield_wait = maxf(shield_wait - delta, 0.0)
	if shield_time > 0.0:
		shield_time = maxf(shield_time - delta, 0.0)
		if shield_time <= 0.0 and shield_burst > 0.0:
			burst(5.5, shield_burst)
	if energy < max_energy:
		add_energy(energy_rate * delta)
	_update_switch(delta)
	_update_reload(delta)
	var wants_fire := player.is_controllable and Input.is_action_pressed(InputActions.FIRE) \
			and player.state != Player.State.DODGE
	if not wants_fire:
		_trigger_released = true
	elif _can_fire():
		_try_fire()


## True, wenn die Figur zur Kamera blicken soll, obwohl sie nicht genau zielt.
func is_in_stance() -> bool:
	return _since_shot < STANCE_TIME or (player.is_controllable and _can_fire() and Input.is_action_pressed(InputActions.FIRE))


## True, solange die Waffe in der Hand liegt.
func is_drawn() -> bool:
	return weapon != null and (player.is_aiming or player.is_first_person
			or _since_shot < READY_TIME or reload_progress >= 0.0)


func get_ammo() -> int:
	return _ammo.get(weapon.id, 0)


func get_magazine(data := weapon) -> int:
	return roundi(data.magazine * _magazine_scale)


## 0 = gerade geschossen, 1 = bereit für den nächsten Schuss.
func get_cooldown_progress() -> float:
	return 1.0 - clampf(_cooldown / _get_fire_interval(), 0.0, 1.0)


## Volle Magazine wachsen mit, angebrochene behalten ihren Stand.
func set_magazine_scale(value: float) -> void:
	for data in _owned:
		if _ammo[data.id] == get_magazine(data):
			_ammo[data.id] = roundi(data.magazine * value)
	_magazine_scale = value
	ammo_changed.emit()


func set_max_energy(value: float) -> void:
	if energy >= max_energy:
		energy = value
	max_energy = value
	energy = minf(energy, max_energy)
	energy_changed.emit()


func get_shockwave_cost() -> float:
	return SHOCKWAVE_COST * ability_cost_scale


## Kürzt auch eine laufende Wartezeit, wenn die Verbesserung mittendrin gekauft wird.
func set_shield_cooldown(value: float) -> void:
	shield_cooldown = value
	shield_wait = minf(shield_wait, value)


func is_shield_ready() -> bool:
	return shield_wait <= 0.0 and shield_time <= 0.0


func get_owned() -> Array[WeaponData]:
	return _owned


func add_energy(amount: float) -> void:
	energy = clampf(energy + amount, 0.0, max_energy)
	energy_changed.emit()


func refill() -> void:
	for data in _owned:
		_ammo[data.id] = get_magazine(data)
	energy = max_energy
	shield_time = 0.0
	shield_wait = 0.0
	reload_progress = -1.0
	switch_progress = -1.0
	ammo_changed.emit()
	energy_changed.emit()


func cycle(step: int) -> void:
	if _owned.size() < 2:
		return
	var current := _owned.find(_switch_to if _switch_to else weapon)
	_switch_weapon(_owned[wrapi(current + step, 0, _owned.size())])


## Wählt die Waffe Nummer [param index] direkt. Die schon gewählte bleibt ohne Wartezeit bereit.
func select_weapon(index: int) -> void:
	if index < _owned.size() and _owned[index] != (_switch_to if _switch_to else weapon):
		_switch_weapon(_owned[index])


func _switch_weapon(target: WeaponData) -> void:
	_switch_to = target
	reload_progress = -1.0
	switch_progress = 0.0
	_switch_time = _switch_to.switch_time
	_since_shot = minf(_since_shot, STANCE_TIME)
	Sound.play_ui(&"weapon_switch", -6.0)


func start_reload() -> void:
	if reload_progress >= 0.0 or switch_progress >= 0.0 or get_ammo() >= get_magazine():
		return
	reload_progress = 0.0
	_reload_time = weapon.reload_time * reload_scale
	_since_shot = minf(_since_shot, STANCE_TIME)
	Sound.play_ui(&"reload", -4.0)


func use_shockwave() -> void:
	if energy < get_shockwave_cost() or player.state == Player.State.DODGE:
		return
	add_energy(-get_shockwave_cost())
	var center := player.global_position + Vector3.UP * 0.8
	var radius := SHOCKWAVE_RADIUS * (1.0 + (shockwave_scale - 1.0) * 0.5)
	var battle := Battle.current
	battle.effects.wave(player.global_position + Vector3.UP * 0.1, radius, 0.45, Color(0.2, 0.95, 0.9))
	battle.effects.flare(center, 1.5, Color(0.1, 0.5, 0.48), 0.25)
	battle.projectiles.clear_enemy_shots(center, radius + 1.0)
	battle.hurt_sphere(Hit.Team.PLAYER, center, radius, 70.0 * shockwave_scale, 13.0,
			player.global_position.y + SHOCKWAVE_HEIGHT)
	battle.camera.add_shake(0.45)
	GameInput.rumble(0.5, 0.9, 0.25)
	Sound.play_ui(&"shockwave")
	ability_used.emit(&"shockwave")


## Füllt den Schild des Anzugs auf und hält kurz alle Treffer ab.
func use_shield() -> void:
	if not is_shield_ready():
		return
	shield_wait = shield_cooldown
	shield_time = shield_duration
	player.health.refill_shield()
	GameInput.rumble(0.4, 0.2, 0.2)
	Sound.play_ui(&"shield_on")
	ability_used.emit(&"shield")


## Kleiner Schlag um die Figur, ohne Energie zu kosten.
func burst(radius: float, damage: float) -> void:
	var battle := Battle.current
	battle.effects.wave(player.global_position + Vector3.UP * 0.1, radius, 0.35, Color(0.2, 0.95, 0.9))
	battle.hurt_sphere(Hit.Team.PLAYER, player.global_position + Vector3.UP * 0.8, radius, damage, 9.0,
			player.global_position.y + SHOCKWAVE_HEIGHT)
	battle.camera.add_shake(0.25)
	Sound.play_ui(&"shockwave", -7.0)


## Zielpunkt unter dem Fadenkreuz. Mit dem Gamepad rastet er auf nahe Ziele ein.
func get_aim_point() -> Vector3:
	var camera := Battle.current.camera
	var forward := -camera.global_basis.z
	# Erst hinter der Figur messen, damit nichts zwischen Kamera und Figur zählt.
	var skip := maxf(forward.dot(player.global_position - camera.global_position), 0.0) + 0.5
	if player.is_first_person:
		skip = 0.0
	var from := camera.global_position + forward * skip
	if GameInput.device != GameInput.Device.KEYBOARD and Settings.get_bool(Settings.AIM_ASSIST):
		var cone := deg_to_rad(2.4 if player.is_aiming else 5.0)
		var target := Battle.current.find_target(camera.global_position, forward, cone, weapon.reach)
		if target:
			return target.get_aim_position()
	var ray := PhysicsRayQueryParameters3D.create(from, from + forward * 150.0, VIEW_MASK)
	ray.collide_with_areas = true
	var found := player.get_world_3d().direct_space_state.intersect_ray(ray)
	return found.position if not found.is_empty() else from + forward * 150.0


func report_hit(critical: bool, lethal: bool) -> void:
	hit_landed.emit(critical, lethal)


func _get_damage() -> float:
	var damage: float = weapon.damage * weapon_scales.get(weapon.id, 1.0)
	return damage * 2.0 if _is_overloaded() else damage


func _get_fire_interval() -> float:
	return weapon.fire_interval / fire_rate_scale * (pump_scale if weapon.id == &"shotgun" else 1.0)


func _is_overloaded() -> bool:
	return overload_interval > 0 and weapon.id == &"pulse_rifle" and _shots_fired % overload_interval == 0


func _can_fire() -> bool:
	return _cooldown <= 0.0 and reload_progress < 0.0 and switch_progress < 0.0


func _try_fire() -> void:
	if get_ammo() <= 0:
		start_reload()
		return
	if not weapon.is_automatic and not _trigger_released:
		return
	if not is_drawn():
		_since_shot = STANCE_TIME * 0.5
	# Der erste Schuss wartet, bis die Waffe oben ist.
	if rig and rig.get_raise() < 0.55:
		_since_shot = minf(_since_shot, STANCE_TIME * 0.5)
		return
	_trigger_released = false
	_fire()


func _fire() -> void:
	_cooldown = _get_fire_interval()
	_shots_fired += 1
	_since_shot = 0.0
	_ammo[weapon.id] -= 1
	ammo_changed.emit()
	var muzzle := rig.get_muzzle() if rig else player.global_position + Vector3.UP * 1.4
	var start := _get_shot_start(muzzle)
	var goal := get_aim_point()
	var direction := (goal - start).normalized()
	if direction.dot(-Battle.current.camera.global_basis.z) < 0.2:
		direction = -Battle.current.camera.global_basis.z
	match weapon.mode:
		WeaponData.Mode.PROJECTILE:
			_fire_projectiles(start, direction)
		WeaponData.Mode.RAIL:
			_fire_rail(start, _spread(direction))
		WeaponData.Mode.ARC:
			_fire_arc(start, direction)
	if weapon.is_fiery:
		Battle.current.effects.fire_burst(muzzle, direction, weapon.color)
	else:
		Battle.current.effects.muzzle(muzzle, direction, weapon.color, 0.22 + weapon.kick * 0.35)
	Battle.current.camera.add_shake(weapon.shake)
	Battle.current.camera.add_recoil(weapon.kick * (0.5 if player.is_aiming else 0.3))
	GameInput.rumble(weapon.rumble * 0.6, weapon.rumble, 0.05 + weapon.kick * 0.06)
	Sound.play_ui(weapon.sound, -5.0, 0.05)
	fired.emit(weapon)
	if get_ammo() <= 0:
		_cooldown = maxf(_cooldown, 0.25)


## In der Ich-Ansicht ragt die Mündung weit vor. Steht dort schon ein Gegner oder eine Wand,
## beginnt der Schuss am Auge, sonst ginge er dahinter los.
func _get_shot_start(muzzle: Vector3) -> Vector3:
	if not player.is_first_person:
		return muzzle
	var eye := Battle.current.camera.global_position
	var ray := PhysicsRayQueryParameters3D.create(eye, muzzle, VIEW_MASK)
	ray.collide_with_areas = true
	return muzzle if player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else eye


func _fire_projectiles(muzzle: Vector3, direction: Vector3) -> void:
	var strength := 1.7 if _is_overloaded() else 1.0
	# Die Schrotladung aus der Werkstatt gehört zum Streuer.
	for k in weapon.pellets + (extra_pellets if weapon.id == &"scattergun" else 0):
		var velocity := _spread(direction) * weapon.projectile_speed
		if weapon.projectile_gravity > 0.0:
			velocity.y += 1.2
		var shot := Battle.current.projectiles.fire(Hit.Team.PLAYER, muzzle, velocity,
				_get_damage(), weapon.projectile_size * strength, weapon.color)
		shot.force = weapon.force
		shot.gravity = weapon.projectile_gravity
		shot.blast_radius = weapon.blast_radius * blast_scale
		shot.weapon = weapon
		shot.life = weapon.reach / weapon.projectile_speed * (1.0 if weapon.blast_radius == 0.0 else 2.0)


## Trifft alles bis zur nächsten Wand.
func _fire_rail(muzzle: Vector3, direction: Vector3) -> void:
	var space := player.get_world_3d().direct_space_state
	var end := muzzle + direction * weapon.reach
	var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(muzzle, end, 1))
	if not wall.is_empty():
		end = wall.position
		Battle.current.effects.impact(end, wall.normal, weapon.color)
	var ray := PhysicsRayQueryParameters3D.create(muzzle, end, 4)
	ray.collide_with_areas = true
	var struck: Array[Object] = []
	for pass_index in 8:
		var found := space.intersect_ray(ray)
		if found.is_empty():
			break
		ray.exclude = ray.exclude + [found.rid]
		var body: Object = found.collider.target if found.collider is HitZone else found.collider
		if body in struck or not found.collider.has_method(&"take_hit"):
			continue
		struck.append(body)
		found.collider.take_hit(Hit.create(Hit.Team.PLAYER, _get_damage(),
				found.position, direction, weapon.force))
		Battle.current.effects.impact(found.position, -direction, weapon.color)
	Battle.current.effects.beam(muzzle, end, weapon.color, 0.07, 0.35)
	Battle.current.effects.beam(muzzle, end, Color.WHITE, 0.025, 0.2)


func _fire_arc(muzzle: Vector3, direction: Vector3) -> void:
	var battle := Battle.current
	var first := battle.find_target(muzzle, direction, deg_to_rad(9.0), weapon.reach)
	if first == null:
		var end := muzzle + direction * weapon.reach * 0.7
		var wall := player.get_world_3d().direct_space_state.intersect_ray(
				PhysicsRayQueryParameters3D.create(muzzle, end, 1))
		battle.effects.lightning(muzzle, wall.position if not wall.is_empty() else end, weapon.color, 0.025)
		return
	var from := muzzle
	var target := first
	var struck: Array[Node3D] = []
	for jump in arc_jumps:
		var at: Vector3 = target.get_aim_position()
		battle.effects.lightning(from, at, weapon.color, 0.035 / (jump + 1))
		battle.effects.flare(at, 0.5, weapon.color, 0.08)
		target.take_hit(Hit.create(Hit.Team.PLAYER, _get_damage() / (jump + 1), at,
				(at - from).normalized(), weapon.force))
		struck.append(target)
		var next: Node3D = null
		for candidate in battle.targets:
			if candidate not in struck and candidate.get_aim_position().distance_to(at) < 6.5:
				next = candidate
				break
		if next == null:
			return
		from = at
		target = next


func _spread(direction: Vector3) -> Vector3:
	var angle := deg_to_rad((weapon.aim_spread if player.is_aiming else weapon.hip_spread) * spread_scale)
	if angle <= 0.0:
		return direction
	var side := direction.cross(Vector3.UP).normalized()
	var turn := randf() * TAU
	var amount := sqrt(randf()) * angle
	return direction.rotated(side, cos(turn) * amount).rotated(Vector3.UP, sin(turn) * amount).normalized()


func _update_reload(delta: float) -> void:
	if reload_progress < 0.0:
		return
	reload_progress += delta / _reload_time
	if reload_progress >= 1.0:
		reload_progress = -1.0
		_ammo[weapon.id] = get_magazine()
		_since_shot = minf(_since_shot, STANCE_TIME)
		ammo_changed.emit()


func _update_switch(delta: float) -> void:
	if switch_progress < 0.0:
		return
	switch_progress += delta / (_switch_time * switch_scale)
	if _switch_to and switch_progress >= 0.5:
		weapon = _switch_to
		_switch_to = null
		weapon_changed.emit()
		ammo_changed.emit()
	if switch_progress >= 1.0:
		switch_progress = -1.0

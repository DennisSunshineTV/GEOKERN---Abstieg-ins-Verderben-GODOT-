extends TestCase
## Kampfregeln auf dem Testgelände: Treffer, Schild, Rolle, Niederlage und Hindernisse.

const SANDBOX := preload("res://src/levels/sandbox/sandbox.tscn")
const CRAWLER := preload("res://src/enemies/types/crawler.gd")
const STEEL_WARDEN := preload("res://src/bosses/types/boss_01_steel_warden.gd")

## Merkt sich jeden Treffer.
class Dummy extends StaticBody3D:
	var hits: Array[float] = []

	func take_hit(hit: Hit) -> bool:
		hits.append(hit.damage)
		return true

## Dazu für Waffen, die ihre Ziele selbst suchen.
class Target extends Dummy:
	var body_radius := 0.5

	func get_aim_position() -> Vector3:
		return global_position

var _level: Level
var _player: Player


func before_each() -> void:
	GameSession.current_level = 0
	_level = SANDBOX.instantiate()
	add_child(_level)
	_player = _level.player
	await _wait(20)


func after_each() -> void:
	_level.queue_free()
	await _wait(3)


func test_enemy_takes_damage_and_dies() -> void:
	var enemy: Enemy = CRAWLER.new()
	enemy.position = _player.global_position + Vector3(0, 0.1, -8)
	_level.add_child(enemy)
	# Beim Erscheinen sind Gegner kurz unverwundbar.
	await _wait(150)
	var fallen := [false]
	enemy.defeated.connect(func(_enemy: Enemy) -> void: fallen[0] = true)
	var full := enemy.health.health
	enemy.take_hit(_hit(Hit.Team.PLAYER, 5.0))
	check(enemy.health.health < full, "Treffer kostet Leben")
	enemy.take_hit(_hit(Hit.Team.ENEMY, 5000.0))
	check(not fallen[0], "Gegner treffen einander nicht")
	enemy.take_hit(_hit(Hit.Team.PLAYER, 5000.0))
	check(fallen[0], "Gegner fällt")


## In der Ich-Ansicht ragt die Mündung weit vor. Trotzdem trifft jede Waffe auch, was direkt
## vor der Nase steht.
func test_first_person_hits_near_and_far() -> void:
	Settings.set_value(Settings.CAMERA_VIEW, Settings.View.FIRST_PERSON)
	var combat := _player.combat
	combat.setup(50)
	var dummy := Target.new()
	dummy.collision_layer = Projectiles.ENEMIES
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(4, 4, 0.5)
	dummy.add_child(shape)
	_level.add_child(dummy)
	_level.battle.add_target(dummy)
	_level.camera._yaw = deg_to_rad(135.0)
	_level.camera._pitch = 0.0
	dummy.global_position = Vector3(0, -50, 0)
	await _wait(30)
	var ahead := -_level.camera.global_basis.z
	for index in PlayerCombat.WEAPONS.size():
		combat.select_weapon(index)
		await _wait(150)
		check_equal(combat.weapon, PlayerCombat.WEAPONS[index], "Waffe %d ist gewählt" % index)
		for gap: float in [0.85, 5.0]:
			dummy.global_position = _player.global_position + ahead * gap + Vector3.UP * 1.6
			dummy.look_at(dummy.global_position + ahead)
			dummy.hits.clear()
			await _wait(130)
			Input.action_press(InputActions.FIRE)
			await combat.fired
			Input.action_release(InputActions.FIRE)
			await _wait(40)
			check(not dummy.hits.is_empty(), "%s trifft in der Ich-Ansicht auf %.1f m" % [combat.weapon.display_name, gap])
	Settings.reset_to_defaults()


func test_shield_absorbs_before_health() -> void:
	_player.health.setup(100.0, 50.0)
	_player.take_hit(_hit(Hit.Team.ENEMY, 30.0))
	check_close(_player.health.health, 100.0, "Schild fängt den Treffer ab")
	check(_player.health.shield < 50.0, "Schild sinkt")


func test_shield_stays_down_until_refilled() -> void:
	_player.health.setup(100.0, 50.0)
	_player.health.hurt(50.0)
	await _wait(120 * 7)
	check_close(_player.health.shield, 0.0, "Der Schild lädt sich nicht von selbst auf")
	_player.combat.energy = 0.0
	var press := InputEventAction.new()
	press.action = InputActions.ABILITY_SECONDARY
	press.pressed = true
	Input.parse_input_event(press)
	await _wait(5)
	check_close(_player.health.shield, 50.0, "Die Taste füllt ihn auf, auch ohne Energie")


func test_shield_has_a_cooldown() -> void:
	for step: Array in [[0, 40.0], [1, 30.0], [2, 20.0], [3, 10.0]]:
		var progress := SaveData.new()
		progress.upgrades[&"recharge"] = step[0]
		Upgrades.apply(_player, progress)
		_player.revive()
		_player.combat.use_shield()
		check_close(_player.combat.shield_wait, step[1], "Wartezeit auf Stufe %d" % step[0])
	# Stufe 3: Nach 9 Sekunden noch gesperrt, nach 10 wieder bereit.
	_player.health.hurt(_player.health.shield)
	await _wait(120 * 9)
	_player.combat.use_shield()
	check_close(_player.health.shield, 0.0, "Vorher geht es nicht")
	await _wait(130)
	_player.combat.use_shield()
	check_close(_player.health.shield, 50.0, "Danach geht es wieder")
	Upgrades.apply(_player, SaveData.new())
	_player.combat.shield_wait = 35.0
	var progress := SaveData.new()
	progress.upgrades[&"recharge"] = 2
	Upgrades.apply(_player, progress)
	check_close(_player.combat.shield_wait, 20.0, "Ein Kauf kürzt die laufende Wartezeit")


func test_buying_upgrades_does_not_refill_the_shield() -> void:
	var progress := SaveData.new()
	Upgrades.apply(_player, progress)
	_player.health.hurt(_player.health.max_shield)
	progress.upgrades[&"shield"] = 1
	Upgrades.apply(_player, progress)
	check_close(_player.health.shield, 15.0, "Nur der Zugewinn kommt dazu")


func test_health_pack_heals_twenty() -> void:
	var pickups := Pickups.new()
	_level.add_child(pickups)
	_player.health.setup(100.0, 50.0)
	_player.health.hurt(100.0)
	pickups.add(Pickups.Kind.HEALTH, _player.global_position + Vector3.UP)
	await _wait(30)
	check_close(_player.health.health, 70.0, "Ein Heilpaket gibt 20 Lebenspunkte")
	check_close(_player.health.shield, 0.0, "Der Schild bleibt leer")


func test_dodge_avoids_damage() -> void:
	_player.health.setup(100.0, 0.0)
	Input.action_press(InputActions.MOVE_FORWARD)
	var press := InputEventAction.new()
	press.action = InputActions.DODGE
	press.pressed = true
	Input.parse_input_event(press)
	for k in 30:
		await get_tree().physics_frame
		if _player.state == Player.State.DODGE:
			break
	Input.action_release(InputActions.MOVE_FORWARD)
	check_equal(_player.state, Player.State.DODGE, "Figur rollt")
	await _wait(3)
	_player.take_hit(_hit(Hit.Team.ENEMY, 40.0))
	check_close(_player.health.health, 100.0, "Treffer geht ins Leere")


func test_player_can_be_defeated_and_revived() -> void:
	_player.health.setup(100.0, 0.0)
	var fallen := [0]
	_player.health.died.connect(func() -> void: fallen[0] += 1)
	_player.take_hit(_hit(Hit.Team.ENEMY, 400.0))
	check_equal(fallen[0], 1, "Niederlage gemeldet")
	check(_player.is_down, "Figur liegt")
	_player.revive()
	check(not _player.is_down and _player.health.get_ratio() >= 1.0, "Figur steht wieder mit vollem Leben")


func test_every_upgrade_changes_the_player() -> void:
	for id in Upgrades.ENTRIES:
		var progress := SaveData.new()
		Upgrades.apply(_player, progress)
		var before := _collect_values()
		progress.upgrades[id] = 1
		Upgrades.apply(_player, progress)
		check(_collect_values() != before, "%s wirkt" % Upgrades.ENTRIES[id].title)
	Upgrades.apply(_player, SaveData.new())


func test_emergency_core_saves_once() -> void:
	var progress := SaveData.new()
	progress.upgrades[&"last_stand"] = 1
	Upgrades.apply(_player, progress)
	_player.health.hurt(5000.0)
	check(not _player.is_down and _player.health.health > 0.0, "Der Notfallkern rettet")
	Upgrades.apply(_player, progress)
	_player.health.hurt(5000.0)
	check(_player.is_down, "Beim zweiten Mal nicht mehr")
	_player.revive()
	check_equal(_player.health.rescues, 1, "Im nächsten Leben ist er wieder bereit")


func test_bigger_magazine_and_battery_fill_up() -> void:
	var progress := SaveData.new()
	progress.upgrades[&"magazine"] = 2
	progress.upgrades[&"capacitor"] = 2
	Upgrades.apply(_player, progress)
	check_equal(_player.combat.get_ammo(), _player.combat.get_magazine(), "Volles Magazin wächst mit")
	check(_player.combat.get_magazine() > _player.combat.weapon.magazine, "Mehr Munition")
	check_close(_player.combat.energy, 130.0, "Mehr Energie")


## Sieben Schuss mit langer Pause dazwischen, danach muss nachgeladen werden.
func test_shotgun_fires_slowly_and_holds_seven() -> void:
	var combat := _player.combat
	combat.setup(1, &"shotgun")
	await _wait(60)
	check_equal(combat.weapon.id, &"shotgun", "Die Shotgun ist in der Hand")
	check_equal(combat.get_ammo(), 7, "Sieben Schuss")
	var shots: Array[int] = []
	combat.fired.connect(func(_weapon: WeaponData) -> void: shots.append(Engine.get_physics_frames()))
	Input.action_press(InputActions.FIRE)
	for k in 120 * 10:
		await get_tree().physics_frame
		if combat.reload_progress >= 0.0:
			break
	Input.action_release(InputActions.FIRE)
	check_equal(shots.size(), 7, "Nach sieben Schuss wird nachgeladen")
	for k in range(1, shots.size()):
		check(shots[k] - shots[k - 1] >= 118, "Pause vor Schuss %d: %d Takte" % [k + 1, shots[k] - shots[k - 1]])
	await _wait(120 * 2)
	check_equal(combat.get_ammo(), 7, "Nachladen füllt das Magazin")


## Eine einzelne Kugel, aus der Nähe sehr stark, weiter weg ohne jede Wirkung.
func test_shotgun_is_strong_at_close_range() -> void:
	var combat := _player.combat
	combat.setup(1, &"shotgun")
	var dummy := Dummy.new()
	dummy.collision_layer = Projectiles.ENEMIES
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(4, 4, 0.5)
	dummy.add_child(shape)
	# In diese Richtung ist auf dem Testgelände genug Platz.
	_level.camera._yaw = deg_to_rad(135.0)
	_level.camera._pitch = 0.0
	await _wait(60)
	var ahead := -Battle.current.camera.global_basis.z
	ahead = Vector3(ahead.x, 0, ahead.z).normalized()
	_level.add_child(dummy)
	dummy.global_position = _player.global_position + ahead * 2.5 + Vector3.UP * 1.2
	dummy.look_at(dummy.global_position + ahead)
	await _wait(60)
	var count := [0]
	combat.fired.connect(func(_weapon: WeaponData) -> void: count[0] = Battle.current.projectiles.get_count())
	Input.action_press(InputActions.FIRE)
	await combat.fired
	Input.action_release(InputActions.FIRE)
	check(not Battle.current.effects._flames.is_empty(), "Aus dem Lauf kommt Feuer")
	await _wait(30)
	check_equal(count[0], 1, "Nur eine Kugel je Schuss")
	check_equal(dummy.hits.size(), 1, "Ein Treffer")
	check(not dummy.hits.is_empty() and is_equal_approx(dummy.hits[0], combat.weapon.damage), "Voller Schaden aus der Nähe: %s" % [dummy.hits])
	# Etwas weiter weg kommt weniger an.
	dummy.hits.clear()
	dummy.global_position += ahead * 5.5
	await _wait(150)
	Input.action_press(InputActions.FIRE)
	await combat.fired
	Input.action_release(InputActions.FIRE)
	await _wait(60)
	check(not dummy.hits.is_empty() and is_equal_approx(dummy.hits[0], 66.0), "Auf rund 7 m nur noch 66: %s" % [dummy.hits])
	# Noch weiter: Das Impulsgewehr trifft dasselbe Ziel, die Shotgun nicht.
	dummy.hits.clear()
	dummy.global_position += ahead * 10.0
	for index: int in [1, 0]:
		combat.select_weapon(index)
		await _wait(150)
		Input.action_press(InputActions.FIRE)
		await combat.fired
		Input.action_release(InputActions.FIRE)
		await _wait(60)
		if index == 1:
			check(dummy.hits.is_empty(), "Auf 18 m macht die Shotgun keinen Schaden: %s" % [dummy.hits])
		else:
			check(not dummy.hits.is_empty(), "Das Impulsgewehr reicht so weit")
	var shot := Projectiles.Shot.new()
	shot.damage = 110.0
	shot.weapon = PlayerCombat.WEAPONS[0]
	check_close(shot.get_damage(Vector3(0, 0, 50)), 110.0, "Andere Waffen treffen überall gleich")
	shot.weapon = PlayerCombat.WEAPONS[1]
	for step: Array in [[1.0, 110.0], [4.0, 88.0], [7.0, 66.0], [10.0, 44.0], [13.0, 22.0], [15.1, 0.0], [35.0, 0.0]]:
		check_close(shot.get_damage(Vector3(0, 0, step[0])), step[1], "Schaden auf %d m" % step[0])


func test_shotgun_upgrades() -> void:
	var combat := _player.combat
	combat.setup(1, &"shotgun")
	await _wait(60)
	var progress := SaveData.new()
	Upgrades.apply(_player, progress)
	check_close(combat._get_damage(), 110.0, "Ohne Verbesserung")
	check_close(combat._get_fire_interval(), 1.0, "Eine Sekunde Pause")
	progress.upgrades[&"shotgun"] = 4
	progress.upgrades[&"shotgun_pump"] = 3
	Upgrades.apply(_player, progress)
	check_close(combat._get_damage(), 176.0, "Vier Stufen Schaden")
	check_close(combat._get_fire_interval(), 0.7, "Drei Stufen Schnellrepetierer")
	combat.select_weapon(0)
	await _wait(150)
	check_close(combat._get_damage(), 11.0, "Das Impulsgewehr bleibt davon unberührt")
	check_close(combat._get_fire_interval(), 0.115, "Auch seine Feuerrate")


func test_number_keys_pick_the_weapon() -> void:
	var combat := _player.combat
	check_equal(InputActions.WEAPON_SLOTS.size(), PlayerCombat.WEAPONS.size(), "Jede Waffe hat eine Zahl")
	combat.setup(1)
	check_equal(combat.weapon.id, &"pulse_rifle", "Es beginnt mit dem Impulsgewehr")
	for step: Array in [[KEY_2, &"shotgun"], [KEY_1, &"pulse_rifle"], [KEY_3, &"pulse_rifle"], [KEY_2, &"shotgun"], [KEY_1, &"pulse_rifle"]]:
		await _press_key(step[0])
		await _wait(130)
		check_equal(combat.weapon.id, step[1], "Taste %s" % OS.get_keycode_string(step[0]))
	await _press_key(KEY_1)
	check(combat.switch_progress < 0.0, "Die gewählte Waffe bleibt ohne Wartezeit bereit")
	combat.setup(50)
	for index in PlayerCombat.WEAPONS.size():
		await _press_key(KEY_1 + index)
		await _wait(130)
		check_equal(combat.weapon.id, PlayerCombat.WEAPONS[index].id, "Alle Waffen: Taste %d" % (index + 1))


## Auch wer schnell hin und her wechselt, wartet eine Sekunde.
func test_rifle_waits_a_second_after_switching() -> void:
	var combat := _player.combat
	combat.setup(1, &"pulse_rifle")
	var shots: Array[int] = []
	combat.fired.connect(func(_weapon: WeaponData) -> void: shots.append(Engine.get_physics_frames()))
	for is_hasty: bool in [false, true]:
		combat.cycle(1)
		await _wait(8 if is_hasty else 60)
		shots.clear()
		Input.action_press(InputActions.FIRE)
		combat.cycle(1)
		var start := Engine.get_physics_frames()
		for k in 120 * 3:
			await get_tree().physics_frame
			if not shots.is_empty():
				break
		Input.action_release(InputActions.FIRE)
		check_equal(combat.weapon.id, &"pulse_rifle", "Wieder das Impulsgewehr")
		var waited := shots[0] - start if not shots.is_empty() else -1
		check(waited >= 118 and waited <= 150, "Erster Schuss nach einer Sekunde: %d Takte" % waited)
		await _wait(60)


func test_boss_can_start_in_a_later_phase() -> void:
	var boss: Boss = STEEL_WARDEN.new()
	boss.arena = _player.global_position
	boss.position = _player.global_position + Vector3(0, 0, -12)
	_level.add_child(boss)
	var full := boss.health.health
	boss.skip_to_phase(0)
	check_close(boss.health.health, full, "Phase 0 ändert nichts")
	boss.skip_to_phase(2)
	check_equal(boss.phase, 2, "Phase übernommen")
	check_close(boss.health.get_ratio(), Boss.PHASE_LIMITS[1], "Lebenspunkte passen zur Phase")
	boss.begin_fight()
	await _wait(60)
	check(is_instance_valid(boss) and not boss.health.is_dead, "Kampf läuft")


func test_boss_does_not_sink_where_the_floor_ray_misses() -> void:
	var boss: Boss = STEEL_WARDEN.new()
	# Weit neben der Halle gibt es keinen Boden.
	boss.arena = _player.global_position + Vector3(0, 0, -900)
	boss.position = boss.arena
	_level.add_child(boss)
	await _wait(240)
	check(absf(boss.global_position.y - boss.arena.y) < 0.05, "Boss bleibt auf Höhe der Arena")


func test_holding_continues_after_a_hit() -> void:
	var item := Interactable.new()
	item.hold_time = 1.0
	item.position = _player.global_position + Vector3(0, 0, -1)
	_level.add_child(item)
	var uses := [0]
	item.used.connect(func() -> void: uses[0] += 1)
	Input.action_press(InputActions.INTERACT)
	await _wait(40)
	check(item.progress > 0.0, "Halten zählt")
	_player.take_hit(_hit(Hit.Team.ENEMY, 5.0))
	await _wait(400)
	Input.action_release(InputActions.INTERACT)
	check_equal(uses[0], 1, "Nach dem Treffer läuft es weiter und löst nur einmal aus")
	item.queue_free()


func test_generator_does_not_hide_itself_from_aiming() -> void:
	var generator := FieldGenerator.new()
	generator.position = _player.global_position + Vector3(0, 0, -4)
	_level.add_child(generator)
	await _wait(5)
	var eye := _player.global_position + Vector3.UP * 1.5
	for k in 12:
		generator.position = _player.global_position + Vector3(0, 0, -4).rotated(Vector3.UP, TAU * k / 12.0)
		if not _level.battle.is_blocked(eye, generator.get_aim_position(), generator.obstacle):
			break
	await _wait(3)
	var target := _level.battle.find_target(eye, eye.direction_to(generator.get_aim_position()), 0.1, 30.0)
	check_equal(target, generator, "Zielerfassung findet den Generator")


## Alle Zahlen, die Verbesserungen verändern können.
func _collect_values() -> Array:
	var result := []
	for node: Node in [_player, _player.combat, _player.health]:
		for property in node.get_script().get_script_property_list():
			if property.type in [TYPE_INT, TYPE_FLOAT, TYPE_DICTIONARY] and property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var value: Variant = node.get(property.name)
				result.append(value.duplicate() if value is Dictionary else value)
	return result


func _hit(team: Hit.Team, damage: float) -> Hit:
	return Hit.create(team, damage, _player.global_position + Vector3(0, 1, -2), Vector3.BACK)


func _press_key(key: int) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key as Key
		event.pressed = pressed
		Input.parse_input_event(event)
		await _wait(5)


func _wait(frames: int) -> void:
	for k in frames:
		await get_tree().physics_frame


func test_shockwave_spares_high_flyers() -> void:
	for height: float in [2.8, 0.6]:
		var drone := DroneEnemy.new()
		drone.position = _player.global_position + Vector3(0, height, -2.0)
		_level.add_child(drone)
		drone.health.setup(1000.0)
		drone._spawn = Enemy.SPAWN_TIME
		await _wait(2)
		_player.combat.energy = _player.combat.max_energy
		_player.combat.use_shockwave()
		check_equal(drone.health.health < 1000.0, height < 1.0, "Drohne in %.1f m Höhe" % height)
		drone.queue_free()
		await _wait(2)


## Bei hoher Bildrate wächst der Ring je Bild nur wenig. Er darf deshalb nicht verschwinden.
func test_ground_wave_survives_high_frame_rates() -> void:
	for fps: int in [30, 60, 144, 500]:
		for inward: bool in [false, true]:
			var at := _player.global_position + Vector3(0, 0, -60)
			var wave := GroundWave.spawn_inward(at, 9.5, 20.0, 1.0, Color.WHITE) if inward else GroundWave.spawn(at, 9.5, 20.0, 1.0, Color.WHITE)
			wave.set_process(false)
			var time := 0.0
			while not wave.is_queued_for_deletion() and time < 5.0:
				wave._process(1.0 / fps)
				time += 1.0 / fps
			check(time > 1.5 and time < 3.0, "Welle bei %d Bildern je Sekunde läuft %.2f s" % [fps, time])


## Treffer laden die Druckwelle mit keiner Waffe auf, auch voll ausgebaut nicht.
func test_hits_do_not_charge_the_shockwave() -> void:
	var progress := SaveData.new()
	for id in Upgrades.ENTRIES:
		progress.upgrades[id] = Upgrades.ENTRIES[id].max
	Upgrades.apply(_player, progress)
	var combat := _player.combat
	combat.energy_rate = 0.0
	combat.energy = 10.0
	var drone := DroneEnemy.new()
	drone.position = _player.global_position + Vector3(0, 1.0, -4.0)
	_level.add_child(drone)
	drone.health.setup(100000.0)
	drone._spawn = Enemy.SPAWN_TIME
	await _wait(2)
	for weapon in PlayerCombat.WEAPONS:
		combat.weapon = weapon
		var before := drone.health.health
		var start := _player.global_position + Vector3.UP * 1.4
		var direction := (drone.get_aim_position() - start).normalized()
		match weapon.mode:
			WeaponData.Mode.PROJECTILE:
				combat._fire_projectiles(start, direction)
			WeaponData.Mode.RAIL:
				combat._fire_rail(start, direction)
			WeaponData.Mode.ARC:
				combat._fire_arc(start, direction)
		await _wait(40)
		check(drone.health.health < before, "%s trifft" % weapon.id)
	drone.take_hit(Hit.create(Hit.Team.PLAYER, 1000000.0, drone.get_aim_position(), Vector3.FORWARD, 0.0))
	await _wait(5)
	check_close(combat.energy, 10.0, "Energie bleibt gleich")


## Ohne Verbesserungen und mit voll ausgebautem Reaktor und Sparschaltung.
func test_shockwave_recharge_time() -> void:
	var combat := _player.combat
	combat.use_shockwave()
	combat.use_shockwave()
	check(combat.energy < 1.0, "Volle Energie reicht genau für zwei: %.1f übrig" % combat.energy)
	var progress := SaveData.new()
	for seconds: float in [10.0, 4.0]:
		if seconds < 10.0:
			progress.upgrades[&"reactor"] = 3
			progress.upgrades[&"efficiency"] = 3
		Upgrades.apply(_player, progress)
		combat.energy = combat.get_shockwave_cost()
		combat.use_shockwave()
		var ticks := 0
		while combat.energy < combat.get_shockwave_cost() and ticks < 3000:
			await get_tree().physics_frame
			ticks += 1
		var time := ticks / float(Engine.physics_ticks_per_second)
		check(absf(time - seconds) < 0.05, "Wieder bereit nach %.2f statt %.1f s" % [time, seconds])

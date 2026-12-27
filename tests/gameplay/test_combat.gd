extends TestCase
## Kampfregeln auf dem Testgelände: Treffer, Schild, Rolle, Niederlage und Hindernisse.

const SANDBOX := preload("res://src/levels/sandbox/sandbox.tscn")
const CRAWLER := preload("res://src/enemies/types/crawler.gd")
const STEEL_WARDEN := preload("res://src/bosses/types/boss_01_steel_warden.gd")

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


func _wait(frames: int) -> void:
	for k in frames:
		await get_tree().physics_frame

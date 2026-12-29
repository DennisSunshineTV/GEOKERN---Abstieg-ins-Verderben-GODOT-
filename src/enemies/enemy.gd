class_name Enemy
extends CharacterBody3D
## Basis aller normalen Gegner: Erscheinen, Bewegung im Revier, Treffer und Zerstörung.
##
## Das Verhalten steht in [method _behave] als Ablauf mit [method wait]. Betäubung und
## Zerstörung halten ihn einfach an, weil dann [member ticked] ausbleibt.

signal defeated(enemy: Enemy)

## Taktgeber eines Ablaufs. Wird er ersetzt, endet der alte Ablauf ohne Rest.
class Clock extends RefCounted:
	signal ticked

const GRAVITY := 22.0
const SPAWN_TIME := 0.8
## Abstand der Kantenprüfungen. Bis zur nächsten legt ein Gegner rund 20 cm zurück.
const EDGE_TIME := 0.03
## Abstand, in dem Gegner einander ausweichen.
const SEPARATION := 1.6

var max_health := 60.0
var speed := 4.0
var acceleration := 16.0
var turn_rate := 7.0
var body_radius := 0.5
var body_height := 1.6
var aim_height := 0.9
var cores := 2
## Kennung für [method SaveData.claim_loot]. Ohne sie lässt der Gegner keine Kerne fallen.
var loot_id := ""
var is_flying := false
## Rückstoß wird hierdurch geteilt.
var weight := 1.0
var color := Color(1.0, 0.52, 0.1)

## Revier: Mitte und Radius. Boden außerhalb wird gemieden.
var territory := Vector4(0, 0, 0, INF)
var health := Health.new()
var model: MachineModel
var walker: Walker
var facing := 0.0
var is_elite := false
## Feuert in jedem Physikschritt, in dem der Gegner handeln darf.
var ticked: Signal:
	get: return _clock.ticked

var _clock := Clock.new()
var _time := 0.0
var _spawn := 0.0
var _stun := 0.0
var _wish := Vector3.ZERO
var _is_dead := false
var _has_attack_slot := false
var _sees_player := false
var _next_look := 0.0
var _strafe_side := 1.0
## Ausweichwinkel vor Kanten und wann er wieder geprüft wird. NAN = kein Weg frei.
var _detour := 0.0
var _next_edge := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.4
	floor_max_angle = 0.9
	var shape := CapsuleShape3D.new()
	shape.radius = body_radius
	shape.height = maxf(body_height, body_radius * 2.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = shape.height * 0.5
	add_child(collision)
	add_child(health)
	model = MachineModel.new(_get_model())
	add_child(model)
	facing = rotation.y
	rotation = Vector3.ZERO
	_setup()
	var battle := Battle.current
	max_health *= battle.difficulty.enemy_health * battle.enemy_health_scale
	if is_elite:
		max_health *= 1.8
		cores *= 2
	health.setup(max_health)
	health.died.connect(_die)
	battle.add_target(self)
	model.set_dissolve(1.0)
	model.set_tint(Color(battle.enemy_glow, 0.0 if battle.enemy_glow == Color.BLACK else 1.0))
	battle.effects.warp(get_aim_position(), Color(0.3, 0.9, 1.0), 0.8 + body_radius)
	Sound.play(&"warp", global_position, -6.0)
	model.follow(self)
	_strafe_side = 1.0 if randf() < 0.5 else -1.0


func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	_time += delta
	if _spawn < SPAWN_TIME:
		_spawn += delta
		if _spawn >= SPAWN_TIME:
			_start()
		return
	_stun -= delta
	if _stun <= 0.0:
		_look()
		var clock := _clock
		clock.ticked.emit()
		if _is_dead:
			return
	_move(delta)


func _process(delta: float) -> void:
	model.follow(self)
	model.global_basis = Basis(Vector3.UP, facing) * model.offset.basis
	model.update(delta)
	if _spawn < SPAWN_TIME:
		model.set_dissolve(1.0 - _spawn / SPAWN_TIME)
	else:
		model.set_dissolve(0.0)
	if walker:
		walker.update(delta, Transform3D(Basis(Vector3.UP, facing), model.global_position), Vector3(velocity.x, 0, velocity.z))
	_animate(delta)


func take_hit(hit: Hit) -> bool:
	if _is_dead or _spawn < SPAWN_TIME * 0.5:
		return false
	if hit.team != Hit.Team.PLAYER and hit.team != Hit.Team.HAZARD:
		return false
	if _blocks(hit):
		return false
	if hit.is_critical:
		hit.damage *= 1.0
	velocity += hit.direction * hit.force / weight
	model.flash(0.55 if hit.damage < 20.0 else 1.0)
	_on_hit(hit)
	health.hurt(hit.damage)
	if hit.team == Hit.Team.PLAYER:
		Battle.current.player.combat.report_hit(hit.is_critical, _is_dead)
	return true


func stun(seconds: float) -> void:
	_stun = maxf(_stun, seconds)
	_wish = Vector3.ZERO
	model.set_charge(0.0)
	release_attack()


## Entfernt den Gegner ohne Belohnung, wenn ein Kampf zurückgesetzt wird.
func dismiss() -> void:
	_is_dead = true
	queue_free()


func get_aim_position() -> Vector3:
	return global_position + Vector3.UP * aim_height


# --- Für Unterklassen ---------------------------------------------------------

func _get_model() -> PackedScene:
	return null


## Werte und Beine setzen.
func _setup() -> void:
	pass


## Ablauf des Verhaltens. Wird nach dem Erscheinen gestartet und darf nie enden.
func _behave() -> void:
	while true:
		await ticked


func _animate(_delta: float) -> void:
	pass


## True hält den Treffer auf, zum Beispiel durch einen Schild.
func _blocks(_hit: Hit) -> bool:
	return false


func _on_hit(hit: Hit) -> void:
	if hit.force > 9.0:
		stun(0.5)


func wait(seconds: float) -> void:
	var until := _time + seconds
	while _time < until:
		await ticked


func get_player() -> Player:
	return Battle.current.player


func get_player_position() -> Vector3:
	return get_player().global_position


func get_player_distance() -> float:
	var offset := get_player_position() - global_position
	return Vector2(offset.x, offset.z).length()


func get_player_direction() -> Vector3:
	var offset := get_player_position() - global_position
	offset.y = 0.0
	return offset.normalized() if offset.length() > 0.01 else get_forward()


func get_forward() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, facing)


func sees_player() -> bool:
	return _sees_player


## Höchstens wenige Gegner greifen gleichzeitig an. Das hält Kämpfe lesbar.
func request_attack() -> bool:
	if not _has_attack_slot:
		_has_attack_slot = Battle.current.take_attack_slot()
	return _has_attack_slot


func release_attack() -> void:
	if _has_attack_slot:
		_has_attack_slot = false
		Battle.current.free_attack_slot()


func move(direction: Vector3, factor := 1.0) -> void:
	_wish = direction * speed * factor


func stop() -> void:
	_wish = Vector3.ZERO


func turn_to(direction: Vector3, rate := -1.0) -> void:
	var yaw := atan2(-direction.x, -direction.z)
	facing = lerp_angle(facing, yaw, 1.0 - exp(-(turn_rate if rate < 0.0 else rate) * get_physics_process_delta_time()))


## Hält Abstand zwischen [param near] und [param far] und weicht seitlich aus.
func strafe(near: float, far: float) -> void:
	var toward := get_player_direction()
	var distance := get_player_distance()
	var side := toward.cross(Vector3.UP) * _strafe_side
	var direction := side * 0.7
	if distance > far or not _sees_player:
		direction = toward + side * 0.35
	elif distance < near:
		direction = -toward + side * 0.5
	if randf() < 0.004:
		_strafe_side = -_strafe_side
	move(direction.normalized())


## Lädt sichtbar auf, bevor ein Angriff folgt.
func charge_up(seconds: float, at: Node3D = null) -> void:
	var start := _time
	Sound.play(&"charge", global_position, -8.0)
	while _time < start + seconds:
		var t := (_time - start) / seconds
		model.set_charge(t * 3.0)
		if at and randf() < 0.12:
			Battle.current.effects.flare(at.global_position, 0.15 + t * 0.35, color, 0.1)
		await ticked
	model.set_charge(0.0)


## Schuss auf die Figur. [param lead] sagt, wie genau er vorhält.
func shoot(from: Vector3, shot_speed: float, damage: float, spread := 0.02, lead := 0.4,
		size := 0.11) -> Projectiles.Shot:
	var battle := Battle.current
	shot_speed *= battle.difficulty.enemy_speed
	var goal := get_player_position() + Vector3.UP * 1.0
	goal += Vector3(get_player().velocity.x, 0, get_player().velocity.z) * goal.distance_to(from) / shot_speed * lead
	var direction := (goal - from).normalized()
	direction = (direction + Vector3(randfn(0, spread), randfn(0, spread * 0.5), randfn(0, spread))).normalized()
	battle.effects.muzzle(from, direction, _get_shot_color(), 0.45)
	Sound.play(&"enemy_shot", from, -6.0, 0.1)
	return battle.projectiles.fire(Hit.Team.ENEMY, from, direction * shot_speed, damage, size, _get_shot_color())


# --- Umsetzung ----------------------------------------------------------------

func _start() -> void:
	_behave()


func _get_shot_color() -> Color:
	var glow := Battle.current.enemy_glow
	return color if glow == Color.BLACK else glow


func _look() -> void:
	if _time < _next_look:
		return
	_next_look = _time + 0.15 + randf() * 0.1
	_sees_player = not get_player().is_down and not Battle.current.is_blocked(
			get_aim_position(), get_player_position() + Vector3.UP * 1.2)


func _move(delta: float) -> void:
	var wish := _wish if _stun <= 0.0 else Vector3.ZERO
	for other in Battle.current.targets:
		if other != self and other is Enemy:
			var gap := global_position - other.global_position
			if gap.length() < SEPARATION and gap.length() > 0.01:
				wish += gap.normalized() * (SEPARATION - gap.length()) * 2.0
	wish = _keep_in_territory(wish)
	if not is_flying:
		wish = _avoid_edges(wish)
	var change := acceleration * delta * (1.0 if wish.length() > 0.1 else 1.6)
	velocity.x = move_toward(velocity.x, wish.x, change)
	velocity.z = move_toward(velocity.z, wish.z, change)
	if is_flying:
		velocity.y = move_toward(velocity.y, wish.y, change)
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if not is_flying and is_on_wall() and wish.length() > 0.3:
		_step_up(wish.normalized())
	get_player().separate(global_position, body_radius + 0.35)
	if global_position.y < territory.y - 12.0 and territory.w < INF:
		health.hurt(INF)


## Hebt den Gegner auf Stufen bis 0,6 m.
func _step_up(direction: Vector3) -> void:
	var ahead := global_position + Vector3(direction.x, 0, direction.z).normalized() * (body_radius + 0.25)
	var ground := Battle.current.find_floor(ahead, 0.7, 0.2)
	if not is_nan(ground) and ground > global_position.y + 0.04:
		global_position.y = ground + 0.02
		velocity.y = 0.0


func _keep_in_territory(wish: Vector3) -> Vector3:
	var out := Vector3(global_position.x - territory.x, 0.0, global_position.z - territory.z)
	var limit := territory.w - body_radius
	if out.length() > limit:
		var normal := out.normalized()
		wish -= normal * maxf(wish.dot(normal), 0.0)
		wish -= normal * minf(out.length() - limit, 1.0) * 3.0
	return wish


func _avoid_edges(wish: Vector3) -> Vector3:
	if wish.length() < 0.2 or not is_on_floor():
		return wish
	var direction := Vector3(wish.x, 0, wish.z).normalized()
	if _time >= _next_edge:
		_next_edge = _time + EDGE_TIME
		_detour = _find_detour(direction)
	return Vector3.ZERO if is_nan(_detour) else direction.rotated(Vector3.UP, _detour) * wish.length()


func _find_detour(direction: Vector3) -> float:
	for turn: float in [0.0, 0.9, -0.9, 1.7, -1.7]:
		var ahead := global_position + direction.rotated(Vector3.UP, turn) * (body_radius + 0.5 + speed * 0.06)
		if not is_nan(Battle.current.find_floor(ahead, 0.8, 1.2)):
			return turn
	return NAN


func _die() -> void:
	_is_dead = true
	release_attack()
	collision_layer = 0
	var battle := Battle.current
	battle.effects.explosion(get_aim_position(), 0.9 + body_radius, _get_shot_color())
	battle.shake_at(global_position, 0.16)
	Sound.play(&"destroyed", global_position)
	battle.enemy_defeated.emit(self)
	defeated.emit(self)
	queue_free()

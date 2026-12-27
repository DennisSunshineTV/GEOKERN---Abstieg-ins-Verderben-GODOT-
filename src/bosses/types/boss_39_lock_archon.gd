extends MechBoss
## Level 39: Sperrarchon. Vor ihm der Turmschild, um ihn drei Drohnen mit Schildplatten.
## Sind alle Drohnen zerstört, bricht sein Schutz zusammen und er geht in die Knie.
## Der Kern im Rücken ist auch sonst sein wunder Punkt.

const DRONES := 3
const ARMORED := 0.5
const EXPOSED := 1.9
## Lebenspunkte einer Drohne im Verhältnis zum Boss.
const DRONE_SHARE := 0.036

class TowerShield extends HitZone:
	func take_hit(hit: Hit) -> bool:
		Sound.play(&"shield_hit", hit.position, -7.0, 0.12)
		Battle.current.effects.sparks(hit.position, -hit.direction, Color(1.0, 0.4, 0.2), 0.6)
		return false

var _carriers: Array[ShieldCarrier] = []
var _open: Array[HitZone] = []
var _wall: TowerShield
## Zeit, bis neue Drohnen kommen dürfen.
var _next_deploy := 0.0
var _is_broken := false
## 1 = Schild deckt die Front, 0 = zur Seite genommen.
var _cover := 1.0
var _cover_goal := 1.0
var _lance_pitch := 0.9
var _lance_goal := 0.9


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/lock_archon.scn")


func _setup() -> void:
	display_name = "SPERRARCHON"
	epithet = "Kein Zutritt. Für niemanden"
	glow = Color(1.0, 0.24, 0.12)
	speed = 3.6
	turn_rate = 2.3
	body_radius = 1.7
	aim_height = 4.0
	hip_height = 3.0
	shoulder = Vector3(1.65, 2.1, 0.0)
	rest_pose = Vector3(2.0, 2.6, -1.3)
	build_rig(Vector2(1.55, 1.6), Vector2(1.35, 1.25), 0.72, 0.95, 0.32)
	_open.append(add_weak_point("Core", 0.62, Vector3.ZERO, 1.4))
	_open.append(add_weak_point("Torso", 0.8, Vector3(0, 1.4, -0.45), 0.6))
	add_zone("Torso", Vector3(2.5, 2.2, 1.4), Vector3(0, 1.4, 0), ARMORED)
	add_zone("Head", Vector3(0.7, 0.9, 0.8), Vector3(0, 0.2, 0), 0.8)
	_wall = TowerShield.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.5, 3.9, 0.35)
	_wall.setup(self, shape)
	model.part("Shield").add_child(_wall)
	for k in DRONES:
		var carrier := ShieldCarrier.create(self, k, health.max_health * DRONE_SHARE)
		carrier.broken.connect(_on_carrier_broken)
		Battle.current.add_child(carrier)
		_carriers.append(carrier)
	_guard()


func begin_fight() -> void:
	super()
	for carrier in _carriers:
		carrier._life = health.max_health * DRONE_SHARE / Battle.current.difficulty.y
	_deploy()


func _guard() -> void:
	_cover_goal = 1.0
	_lance_goal = 0.9
	set_open(_open, false, 0.6)
	_open[0].multiplier = 1.4
	_open[0].is_weak_point = true


func _calm() -> void:
	super()
	_guard()


func _enter_phase() -> void:
	await roar()
	_deploy()
	await _drone_strike()


func _fight() -> void:
	if _is_broken:
		await _kneel()
	if _count_carriers() == 0 and _time > _next_deploy:
		_deploy()
		await roar()
	await approach(9.0, 1.8)
	match randi() % 4:
		0:
			await _lance_charge(1 + mini(phase, 1))
		1:
			await _lance_beam()
		2:
			await _shield_slam()
		3:
			await _drone_strike()
	await track(0.35)
	if randf() < 0.5:
		await _shield_slam()
	else:
		await _lance_charge(1)
	if phase > 0:
		await _drone_strike()
		await summon([DroneEnemy, DroneEnemy], 1 + phase)
	if phase == 2:
		await bombard(3, 4, 2.2, 1.05, 0.5, 17.0)


# --- Drohnen --------------------------------------------------------------------

func _count_carriers() -> int:
	return _carriers.filter(func(item: ShieldCarrier) -> bool: return item.is_active).size()


func _deploy() -> void:
	for carrier in _carriers:
		if not carrier.is_active:
			carrier.deploy()


func _on_carrier_broken(_carrier: ShieldCarrier) -> void:
	if _count_carriers() > 0 or _dying >= 0.0 or is_invulnerable:
		return
	_is_broken = true
	_next_deploy = _time + 17.0
	interrupt()


## Die Schildplatten stoßen nacheinander auf die Figur zu.
func _drone_strike() -> void:
	arm_goal[1] = Vector3(2.2, hip_height + 3.6, -0.6)
	arm_rate = 8.0
	_lance_goal = 1.5
	await wait(0.35)
	for carrier in _carriers:
		if carrier.is_active and not carrier.is_dashing():
			carrier.dash(0.75)
			await _aim_for(0.55 - phase * 0.08)
	await _aim_for(0.6)
	_lance_goal = 0.9
	rest_arms()


## Ohne Drohnen fehlt ihm der Schutz: Er sinkt auf den Schild gestützt nieder.
func _kneel() -> void:
	_is_broken = false
	stop()
	crouch = 1.15
	lean = -0.28
	_cover_goal = 0.0
	_lance_goal = -0.5
	set_open(_open, true, EXPOSED)
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.shake_at(global_position, 0.5)
	Battle.current.effects.flare(get_aim_position(), 3.4, glow, 0.4)
	set_arms(Vector3(-2.3, 1.7, -0.6), Vector3(1.9, 1.3, -1.4), 6.0)
	var until := _time + 6.4 - phase * 0.6
	while _time < until:
		twist = sin(_time * 11.0) * 0.05
		if randf() < 0.12:
			Battle.current.effects.sparks(_at("Core"), Vector3.UP, glow, 0.9)
			Battle.current.effects.smoke(_at("Core"), 0.9)
		await ticked
	crouch = 0.0
	rest_arms()
	_guard()
	await wait(0.5)


# --- Angriffe -------------------------------------------------------------------

## Legt die Lanze an und stürmt.
func _lance_charge(count: int) -> void:
	for k in count:
		_cover_goal = 0.0
		_lance_goal = 0.0
		set_arms(Vector3(-2.3, 2.6, 0.2), Vector3(1.0, 2.5, -1.5), 9.0)
		lean = -0.16
		await rush(20.0 + phase * 2.0, 28.0, 0.75, 30.0)
		swipe(6.0, 0.9, 20.0)
		lean = 0.0
		await wait(0.5)
	rest_arms()
	_guard()


## Strahl aus der Lanzenspitze.
func _lance_beam() -> void:
	stop()
	_cover_goal = 0.35
	_lance_goal = -0.12
	set_arms(Vector3(-2.2, 2.6, -0.8), Vector3(1.2, 2.9, -1.7), 8.0)
	await sweep_beam("Muzzle", 2.2, 1.9 - phase * 0.15, 24.0)
	if phase > 0:
		await sweep_beam("Muzzle", 2.2, 1.6, 24.0, 0.5)
	rest_arms()
	_guard()


## Rammt den Turmschild in den Boden.
func _shield_slam() -> void:
	stop()
	set_arms(Vector3(-0.7, hip_height + 3.4, -1.4), Vector3(2.3, 2.6, -0.2), 8.0)
	lean = 0.18
	await charge_up(0.7)
	for k in 1 + phase:
		set_arms(Vector3(-0.6, 1.8, -2.4), Vector3(2.3, 2.4, -0.2), 24.0)
		lean = -0.3
		crouch = 0.5
		await wait(0.14)
		var at := global_position + get_forward() * 3.0
		Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP, 3.0, 24.0, 13.0)
		quake(at, 17.0, 13.0 + k * 2.0)
		await wait(0.3)
		if k < phase:
			set_arms(Vector3(-0.7, hip_height + 2.6, -1.4), Vector3(2.3, 2.6, -0.2), 12.0)
			crouch = 0.0
			lean = 0.1
			await wait(0.32)
	crouch = 0.0
	rest_arms()
	_guard()


# --- Bewegung -------------------------------------------------------------------

func _animate(delta: float) -> void:
	super(delta)
	_cover = lerpf(_cover, _cover_goal, 1.0 - exp(-7.0 * delta))
	_lance_pitch = lerpf(_lance_pitch, _lance_goal, 1.0 - exp(-8.0 * delta))
	var left := _arm_now[0]
	var right := _arm_now[1]
	# Gedeckt steht der Schild quer vor dem Rumpf, sonst hängt er seitlich am Arm.
	var front := Vector3(left.x * 0.35, left.y + 0.1, left.z - 0.75)
	var aside := Vector3(left.x - 0.35, left.y, left.z - 0.1)
	model.part("Shield").transform = Transform3D(Basis(Vector3.UP, lerpf(1.25, 0.08, _cover)), aside.lerp(front, _cover))
	model.part("Lance").transform = Transform3D(Basis(Vector3.RIGHT, _lance_pitch), right + Vector3(0, -0.45, -0.1))

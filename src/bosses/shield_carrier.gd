class_name ShieldCarrier
extends Node3D
## Verteidigungsdrohne, die eine Schildplatte vor ihren Herrn hält. Die Platte dämpft
## Treffer, von der Seite liegt die Drohne frei. Im Angriff stößt sie mit der Platte zu.

signal broken(carrier: ShieldCarrier)

const MODEL := preload("res://src/bosses/models/shield_drone.scn")
const RADIUS := 4.4
const HEIGHT := 2.5
## Anteil eines Treffers, der durch die Platte dringt.
const PLATE_SHARE := 0.22

class Plate extends HitZone:
	func take_hit(hit: Hit) -> bool:
		Sound.play(&"shield_hit", hit.position, -7.0, 0.15)
		Battle.current.effects.sparks(hit.position, -hit.direction, Color(1.0, 0.45, 0.2), 0.5)
		return super(hit)

var body_radius := 0.8
var slot := 0
var is_active := false

var _boss: Boss
var _model: MachineModel
var _health := Health.new()
var _life := 0.0
var _time := 0.0
var _shift := Vector3.ZERO
## Stoß: Startpunkt, Ziel und verstrichene Zeit. Unter 0 = Stellung halten.
var _from := Vector3.ZERO
var _goal := Vector3.ZERO
var _dash := -1.0
var _dash_wait := 0.0
var _has_hit := false


static func create(boss: Boss, p_slot: int, life: float) -> ShieldCarrier:
	var carrier := ShieldCarrier.new()
	carrier._boss = boss
	carrier.slot = p_slot
	carrier._life = life
	return carrier


func _ready() -> void:
	add_child(_health)
	_health.died.connect(_on_died)
	_model = MachineModel.new(MODEL)
	add_child(_model)
	var plate := Plate.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 2.8, 0.3)
	plate.setup(self, shape)
	plate.multiplier = PLATE_SHARE
	_model.part("Plate").add_child(plate)
	var body := HitZone.sphere(self, 0.62, 1.0, true)
	body.position.z = 0.15
	_model.part("Body").add_child(body)
	global_position = _boss.global_position + Vector3.UP * 9.0
	_boss.defeated.connect(func(_enemy: Enemy) -> void: _fall())
	_boss.tree_exited.connect(queue_free)
	_model.visible = false


## Kommt von oben herab und nimmt ihre Stellung ein.
func deploy() -> void:
	_health.setup(_life * Battle.current.difficulty.y)
	is_active = true
	_dash = -1.0
	_model.visible = true
	for zone: HitZone in _model.find_children("*", "HitZone", true, false):
		zone.set_active(true)
	global_position = _boss.global_position + Vector3.UP * 10.0
	Battle.current.add_target(self)
	Battle.current.effects.warp(global_position, _boss.glow, 1.6)


func get_aim_position() -> Vector3:
	return global_position


func take_hit(hit: Hit) -> bool:
	if hit.team != Hit.Team.PLAYER or not is_active:
		return false
	_model.flash(0.4)
	_health.hurt(hit.damage)
	Battle.current.player.combat.report_hit(hit.is_critical, _health.is_dead)
	return true


## Nimmt Anlauf und stößt durch die Figur hindurch.
func dash(delay: float) -> void:
	var player := Battle.current.player.global_position
	var line := (player - global_position) * Vector3(1, 0, 1)
	line = line.normalized() if line.length() > 0.5 else Vector3.FORWARD
	_from = global_position
	_goal = _boss._in_arena(player + line * 9.0)
	_from.y = _goal.y + 1.5
	_goal.y = _from.y
	_dash = 0.0
	_dash_wait = delay
	_has_hit = false
	var steps := ceili(_from.distance_to(_goal) / 2.6)
	for k in steps:
		Battle.current.effects.mark(_boss._on_ground(_from.lerp(_goal, (k + 0.5) / steps)), 1.3, delay, _boss.glow)
	Sound.play(&"charge", global_position, -2.0)


func is_dashing() -> bool:
	return _dash >= 0.0


func _physics_process(delta: float) -> void:
	_time += delta
	if not is_active:
		return
	var goal := _get_station()
	var out := (goal - _boss.global_position) * Vector3(1, 0, 1)
	var rate := 5.0
	if _dash >= 0.0:
		_dash += delta
		out = (_goal - _from) * Vector3(1, 0, 1)
		rate = 11.0
		if _dash < _dash_wait:
			goal = _from
		else:
			var t := (_dash - _dash_wait) * 24.0 / maxf(_from.distance_to(_goal), 1.0)
			goal = _from.lerp(_goal, minf(t, 1.0))
			rate = 40.0
			_ram(out.normalized())
			if t >= 1.0:
				_dash = -1.0
	global_position = global_position.lerp(goal, 1.0 - exp(-rate * delta))
	rotation.y = lerp_angle(rotation.y, atan2(-out.x, -out.z), 1.0 - exp(-8.0 * delta))


func _get_station() -> Vector3:
	var a := _boss.facing + TAU * slot / 3.0 + sin(_time * 0.7) * 0.35
	return _boss.global_position + Vector3.FORWARD.rotated(Vector3.UP, a) * RADIUS + Vector3.UP * (HEIGHT + sin(_time * 1.9 + slot * 2.0) * 0.25)


func _ram(line: Vector3) -> void:
	var player := Battle.current.player
	var gap := player.global_position + Vector3.UP - global_position
	if not _has_hit and Vector2(gap.x, gap.z).length() < 1.5 and absf(gap.y) < 1.9:
		_has_hit = player.take_hit(Hit.create(Hit.Team.ENEMY, 16.0, player.global_position + Vector3.UP, line, 13.0))


func _process(delta: float) -> void:
	_model.update(delta)
	_model.global_transform = get_global_transform_interpolated()
	_model.part("Plate").position.z = -1.0 - (0.5 if _dash >= 0.0 else 0.0)
	_model.set_charge(2.0 if _dash >= 0.0 else 0.0)


func _on_died() -> void:
	var at := global_position
	_fall()
	Battle.current.explode(Hit.Team.PLAYER, at, 2.4, 0.0, _boss.glow)
	Battle.current.effects.debris(at, Color(0.2, 0.2, 0.22), 1.4)
	broken.emit(self)


func _fall() -> void:
	if not is_active:
		return
	is_active = false
	_model.visible = false
	for zone: HitZone in _model.find_children("*", "HitZone", true, false):
		zone.set_active(false)
	if Battle.current:
		Battle.current.targets.erase(self)


func _exit_tree() -> void:
	if Battle.current:
		Battle.current.targets.erase(self)

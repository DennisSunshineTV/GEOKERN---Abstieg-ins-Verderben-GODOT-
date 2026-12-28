class_name Projectiles
extends Node3D
## Alle Geschosse eines Levels. Ein Draw Call und keine Knoten je Geschoss.
##
## Gegen die feste Welt wird jeder gerade Flug nur einmal beim Abschuss geprüft.
## Gegnerische Geschosse prüfen danach nur noch den Abstand zur Figur.

const CAPACITY := 320
const WORLD := 1
const ENEMIES := 4
## Länge des glühenden Fadens, der im Feuerstoß vorausfliegt, in Metern.
const STREAK := 1.1

class Shot:
	var team := Hit.Team.ENEMY
	var position := Vector3.ZERO
	var previous := Vector3.ZERO
	var velocity := Vector3.ZERO
	var gravity := 0.0
	## Drehrate in rad/s, mit der das Geschoss seinem Ziel folgt.
	var homing := 0.0
	var target: Node3D
	var damage := 10.0
	var force := 0.0
	var size := 0.1
	var blast_radius := 0.0
	var color := Color.WHITE
	var life := 4.0
	## Verbleibende Sekunden bis zum Aufprall auf die Welt. Nur für gerade Flüge.
	var free_time := INF
	## Ort des Abschusses. Mit [member weapon] sinkt der Schaden mit der Entfernung, siehe
	## [member WeaponData.range_steps].
	var origin := Vector3.ZERO
	var weapon: WeaponData

	func get_damage(at: Vector3) -> float:
		return damage * weapon.get_damage_share(origin.distance_to(at)) if weapon else damage

var _shots: Array[Shot] = []
var _pool: Array[Shot] = []
var _batch: InstanceBatch


func _ready() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 10
	mesh.rings = 5
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/combat/shaders/bolt.gdshader")
	_batch = InstanceBatch.new(mesh, material, CAPACITY)
	add_child(_batch)


## Schießt ein Geschoss ab. Weitere Werte am Ergebnis setzen, danach nichts mehr aufrufen.
func fire(team: Hit.Team, from: Vector3, velocity: Vector3, damage: float, size: float,
		color: Color) -> Shot:
	if _shots.size() >= CAPACITY:
		_pool.append(_shots.pop_front())
	var shot: Shot = _pool.pop_back() if not _pool.is_empty() else Shot.new()
	shot.team = team
	shot.position = from
	shot.previous = from
	shot.velocity = velocity
	shot.damage = damage
	shot.size = size
	shot.color = color
	shot.gravity = 0.0
	shot.homing = 0.0
	shot.target = null
	shot.force = 0.0
	shot.blast_radius = 0.0
	shot.life = 4.0
	shot.free_time = -1.0
	shot.origin = from
	shot.weapon = null
	_shots.append(shot)
	return shot


## Entfernt gegnerische Geschosse im Umkreis, zum Beispiel durch die Schockwelle.
func clear_enemy_shots(center := Vector3.ZERO, radius := INF) -> void:
	for shot in _shots:
		if shot.team != Hit.Team.PLAYER and shot.position.distance_to(center) < radius:
			shot.life = 0.0


func get_count() -> int:
	return _shots.size()


func _physics_process(delta: float) -> void:
	if _shots.is_empty():
		return
	var space := get_world_3d().direct_space_state
	var player := Battle.current.player
	var body := player.global_position + Vector3.UP * 0.95
	var kept := 0
	for index in _shots.size():
		var shot := _shots[index]
		if _advance(shot, delta, space, player, body):
			_shots[kept] = shot
			kept += 1
		else:
			_pool.append(shot)
	_shots.resize(kept)


func _process(_delta: float) -> void:
	_batch.begin()
	var fraction := Engine.get_physics_interpolation_fraction()
	for shot in _shots:
		var speed := shot.velocity.length()
		var direction := shot.velocity / maxf(speed, 0.001)
		var stretch := maxf(clampf(speed * 0.011, 1.0, 9.0) * shot.size, shot.size)
		if shot.weapon and shot.weapon.is_fiery:
			# Beim Abschuss noch kurz, sonst ragt er nach hinten aus dem Lauf.
			stretch = clampf(shot.origin.distance_to(shot.position) * 0.5, 0.05, STREAK)
		var side := direction.cross(Vector3.UP if absf(direction.y) < 0.95 else Vector3.RIGHT).normalized()
		var frame := Basis(side * shot.size, direction * stretch, side.cross(direction) * shot.size)
		_batch.add(Transform3D(frame, shot.previous.lerp(shot.position, fraction)), shot.color)
	_batch.finish()


## Bewegt ein Geschoss. Liefert false, sobald es verschwindet.
func _advance(shot: Shot, delta: float, space: PhysicsDirectSpaceState3D, player: Player,
		body: Vector3) -> bool:
	shot.life -= delta
	if shot.life <= 0.0:
		return false
	var is_curved := shot.homing > 0.0 or shot.gravity > 0.0
	if shot.homing > 0.0:
		_steer(shot, delta, body)
	shot.velocity.y -= shot.gravity * delta
	var step := shot.velocity * delta
	shot.previous = shot.position
	if shot.free_time < 0.0 and not is_curved:
		shot.free_time = _measure_free_time(shot, space)

	if shot.team == Hit.Team.PLAYER:
		var mask := ENEMIES | (WORLD if is_curved else 0)
		var ray := PhysicsRayQueryParameters3D.create(shot.position, shot.position + step, mask)
		ray.collide_with_areas = true
		ray.hit_from_inside = true
		var found := space.intersect_ray(ray)
		if not found.is_empty():
			_impact(shot, found.position, found.collider)
			return false
	else:
		if _touches_player(shot, step, body):
			if player.take_hit(Hit.create(shot.team, 0.0 if shot.blast_radius > 0.0 else shot.damage,
					shot.position, shot.velocity.normalized(), shot.force)):
				_impact(shot, shot.position, null)
				return false
		if is_curved:
			var ray := PhysicsRayQueryParameters3D.create(shot.position, shot.position + step, WORLD)
			var found := space.intersect_ray(ray)
			if not found.is_empty():
				_impact(shot, found.position, null)
				return false
	shot.position += step
	if shot.weapon and shot.weapon.is_fiery:
		Battle.current.effects.fire_trail(shot.position, shot.velocity.normalized(), shot.color,
				shot.origin.distance_to(shot.position), shot.weapon.reach)
	if not is_curved:
		shot.free_time -= delta
		if shot.free_time <= 0.0:
			_impact(shot, shot.position, null)
			return false
	return true


func _steer(shot: Shot, delta: float, body: Vector3) -> void:
	var goal := body
	if shot.team == Hit.Team.PLAYER:
		if not is_instance_valid(shot.target):
			return
		goal = shot.target.get_aim_position()
	var speed := shot.velocity.length()
	var wanted := (goal - shot.position).normalized()
	var current := shot.velocity / speed
	var angle := current.angle_to(wanted)
	if angle > 0.001:
		shot.velocity = current.slerp(wanted, minf(shot.homing * delta / angle, 1.0)) * speed


func _measure_free_time(shot: Shot, space: PhysicsDirectSpaceState3D) -> float:
	var reach := shot.velocity * shot.life
	var ray := PhysicsRayQueryParameters3D.create(shot.position, shot.position + reach, WORLD)
	var found := space.intersect_ray(ray)
	if found.is_empty():
		return INF
	return shot.position.distance_to(found.position) / shot.velocity.length()


## Die Figur gilt als aufrechte Kapsel.
func _touches_player(shot: Shot, step: Vector3, body: Vector3) -> bool:
	var closest := Geometry3D.get_closest_point_to_segment(body, shot.position, shot.position + step)
	var offset := closest - body
	offset.y = maxf(absf(offset.y) - 0.6, 0.0)
	var reach := 0.32 + shot.size
	return offset.length_squared() < reach * reach


func _impact(shot: Shot, at: Vector3, collider: Object) -> void:
	var direction := shot.velocity.normalized()
	if shot.blast_radius > 0.0:
		Battle.current.explode(shot.team, at, shot.blast_radius, shot.damage, shot.color)
		return
	var damage := shot.get_damage(at)
	# Außer Reichweite gibt es auch kein Trefferzeichen.
	if damage > 0.0 and collider and collider.has_method(&"take_hit"):
		collider.take_hit(Hit.create(shot.team, damage, at, direction, shot.force))
	Battle.current.effects.impact(at, -direction, shot.color)
	if damage > 0.0 and shot.weapon and shot.weapon.is_fiery:
		Battle.current.effects.fire_hit(at, -direction, shot.color)

class_name Battle
extends Node3D
## Treffpunkt aller Kampfsysteme eines Levels: Figur, Gegner, Geschosse und Effekte.

## Das laufende Level. Null in Menüs.
static var current: Battle

## Einfluss des Schwierigkeitsgrads: erlittener Schaden, Leben und Tempo der Gegner.
const DIFFICULTY: Dictionary[SaveData.Difficulty, Vector3] = {
	SaveData.Difficulty.EASY: Vector3(0.55, 0.75, 0.85),
	SaveData.Difficulty.NORMAL: Vector3(1.0, 1.0, 1.0),
	SaveData.Difficulty.HARD: Vector3(1.5, 1.25, 1.2),
}

signal enemy_defeated(enemy: Node3D)

var player: Player
var camera: PlayerCamera
var projectiles := Projectiles.new()
var effects := Effects.new()
## Alles, was die Figur bekämpfen kann. Jedes Ziel kennt [code]get_aim_position()[/code].
var targets: Array[Node3D] = []
## Kisten und Ähnliches: durch Explosionen zerstörbar, aber kein Ziel der Zielhilfe.
var breakables: Array[Node3D] = []
var difficulty := Vector3.ONE
## Steigt mit dem Level, damit Verbesserungen spürbar bleiben, aber nötig sind.
var enemy_health_scale := 1.0
## Leuchtfarbe der Gegner im Kapitel. Schwarz = Farbe des Modells.
var enemy_glow := Color.BLACK
var attack_slots := 3

var _used_slots := 0


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	add_child(projectiles)
	add_child(effects)
	var progress := GameSession.progress
	difficulty = DIFFICULTY[progress.difficulty if progress else SaveData.Difficulty.NORMAL]
	enemy_health_scale = 1.0 + 0.05 * (CampaignData.get_threat(GameSession.current_level) - 1.0)


func take_attack_slot() -> bool:
	if _used_slots >= attack_slots:
		return false
	_used_slots += 1
	return true


func free_attack_slot() -> void:
	_used_slots = maxi(_used_slots - 1, 0)


## Darf für dasselbe Ziel mehrmals kommen, etwa wenn eine Drohne zurückkehrt.
func add_target(target: Node3D) -> void:
	if target not in targets:
		targets.append(target)
	var leave := targets.erase.bind(target)
	if not target.tree_exiting.is_connected(leave):
		target.tree_exiting.connect(leave)


func add_breakable(target: Node3D) -> void:
	breakables.append(target)
	target.tree_exiting.connect(breakables.erase.bind(target))


## Explosion mit Schaden, der nach außen auf die Hälfte abnimmt.
func explode(team: Hit.Team, center: Vector3, radius: float, damage: float, color: Color) -> void:
	effects.explosion(center, radius, color)
	Sound.play(&"explosion" if radius > 2.5 else &"blast", center)
	shake_at(center, clampf(radius * 0.12, 0.1, 0.6))
	hurt_sphere(team, center, radius, damage, 7.0)


## Trifft alle Gegner des Teams im Umkreis. Wände schützen.
func hurt_sphere(team: Hit.Team, center: Vector3, radius: float, damage: float, force: float) -> void:
	if team != Hit.Team.PLAYER:
		var body := player.global_position + Vector3.UP * 0.9
		var gap := body.distance_to(center) - 0.4
		if gap < radius and not is_blocked(center, body):
			_hurt_at(player, team, body, center, gap / radius, damage, force)
	if team == Hit.Team.ENEMY:
		return
	for target: Node3D in targets + breakables:
		if not is_instance_valid(target):
			continue
		var aim: Vector3 = target.get_aim_position()
		var gap := aim.distance_to(center) - float(target.get(&"body_radius"))
		if gap < radius and not is_blocked(center, aim):
			_hurt_at(target, team, aim, center, maxf(gap, 0.0) / radius, damage, force)


## [param ignored] ist ein Körper, der selbst Ziel ist und deshalb nicht verdeckt.
func is_blocked(from: Vector3, to: Vector3, ignored: CollisionObject3D = null) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from + (to - from).normalized() * 0.1, to, 1)
	if ignored:
		ray.exclude = [ignored.get_rid()]
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## Bestes Ziel im Kegel um [param direction], sonst null. [param cone] in Radiant.
func find_target(from: Vector3, direction: Vector3, cone: float, reach: float) -> Node3D:
	var best: Node3D = null
	var best_score := 1.0
	for target in targets:
		var offset: Vector3 = target.get_aim_position() - from
		var length := offset.length()
		if length > reach or length < 0.5:
			continue
		# Große Ziele gelten schon als getroffen, wenn ihr Rand im Kegel liegt.
		var angle := maxf(direction.angle_to(offset) - atan(float(target.get(&"body_radius")) * 0.5 / length), 0.0)
		var score := angle / cone + length / reach * 0.3
		if angle < cone and score < best_score and not is_blocked(from, target.get_aim_position(), target.get(&"obstacle")):
			best = target
			best_score = score
	return best


## Kamerastoß, der mit der Entfernung zur Figur nachlässt.
func shake_at(center: Vector3, strength: float) -> void:
	var falloff := 1.0 - smoothstep(4.0, 32.0, center.distance_to(player.global_position))
	if falloff > 0.0:
		camera.add_shake(strength * falloff)
		GameInput.rumble(strength * falloff * 0.7, strength * falloff, 0.12 + strength * 0.2)


## Bodenhöhe unter [param point] oder NAN.
func find_floor(point: Vector3, above := 1.5, below := 6.0) -> float:
	var ray := PhysicsRayQueryParameters3D.create(
			point + Vector3.UP * above, point + Vector3.DOWN * below, 1)
	var found := get_world_3d().direct_space_state.intersect_ray(ray)
	return found.position.y if not found.is_empty() and found.normal.y > 0.6 else NAN


func _hurt_at(target: Node3D, team: Hit.Team, body: Vector3, center: Vector3, falloff: float,
		damage: float, force: float) -> void:
	var direction := (body - center).normalized()
	if direction.is_zero_approx():
		direction = Vector3.UP
	target.take_hit(Hit.create(team, damage * lerpf(1.0, 0.5, clampf(falloff, 0.0, 1.0)), body,
			direction, force, true))

class_name Walker
extends RefCounted
## Laufwerk für beliebig viele Beine. Füße stehen fest auf dem Boden und machen einen
## Schritt, sobald der Körper sich zu weit entfernt hat. Nichts rutscht.

signal stepped(position: Vector3)

class Leg:
	var limb: Limb
	## Hüfte relativ zum Rumpf.
	var hip: Vector3
	## Ruhelage des Fußes relativ zur Bodenmitte des Körpers.
	var home: Vector3
	var pole: Vector3
	var group: int
	var foot: Vector3
	var from: Vector3
	var to: Vector3
	## 0..1 während eines Schritts, sonst 1.
	var progress := 1.0

var legs: Array[Leg] = []
var step_length := 0.5
var step_height := 0.18
var step_time := 0.22
## Höhe des Knöchels über dem Boden.
var ankle := 0.08
## Wie stark der Rumpf bei jedem Schritt wippt und zur Seite geht.
var bob := 0.03
var sway := 0.03

var _offset := Vector3.ZERO
var _is_placed := false


func add_leg(limb: Limb, hip: Vector3, home: Vector3, pole: Vector3, group: int) -> void:
	var leg := Leg.new()
	leg.limb = limb
	leg.hip = hip
	leg.home = home
	leg.pole = pole
	leg.group = group
	legs.append(leg)


## Stellt alle Füße sofort in Ruhelage, etwa nach dem Erscheinen.
func reset() -> void:
	_is_placed = false


## [param root] steht auf dem Boden unter dem Körper und zeigt in Blickrichtung.
func update(delta: float, root: Transform3D, velocity: Vector3) -> void:
	if not _is_placed:
		_is_placed = true
		for leg in legs:
			leg.foot = _find_ground(root * leg.home, root.origin.y)
			leg.progress = 1.0
	# Schnelle Körper machen schnellere Schritte statt immer längerer.
	var speed := velocity.length()
	var time := step_time / clampf(speed * step_time / step_length, 1.0, 2.4)
	var moving_group := -1
	for leg in legs:
		if leg.progress < 1.0:
			moving_group = leg.group
	var lifted := 0.0
	var side := 0.0
	for leg in legs:
		var wanted := root * leg.home
		if leg.progress < 1.0:
			leg.progress = minf(leg.progress + delta / time, 1.0)
			var goal := wanted + velocity * time * (1.0 - leg.progress + 0.5)
			leg.to = Vector3(goal.x, leg.to.y, goal.z)
			var t := smoothstep(0.0, 1.0, leg.progress)
			leg.foot = leg.from.lerp(leg.to, t) + Vector3.UP * sin(PI * leg.progress) * step_height
			lifted += sin(PI * leg.progress)
			side += signf(leg.home.x) * sin(PI * leg.progress)
			if leg.progress >= 1.0:
				stepped.emit(leg.foot)
		else:
			var gap := Vector2(leg.foot.x - wanted.x, leg.foot.z - wanted.z).length()
			var limit := step_length * (0.55 if speed > 0.2 else 0.3)
			if (moving_group == -1 or moving_group == leg.group) and gap > limit:
				moving_group = leg.group
				leg.progress = 0.0
				leg.from = leg.foot
				leg.to = _find_ground(wanted + velocity * time, root.origin.y)
	var count := float(legs.size())
	var goal_offset := Vector3(-side / count * sway * 2.0, (lifted / count * 2.0 - 0.5) * bob, 0.0)
	_offset = _offset.lerp(goal_offset, 1.0 - exp(-14.0 * delta))


## Wippen des Rumpfs im Raum des Modells.
func get_body_offset() -> Vector3:
	return _offset


## Setzt die Beine an den Rumpf [param body] (im Raum des Modells [param model]).
func apply(model: Transform3D, body: Transform3D) -> void:
	var inverse := model.affine_inverse()
	for leg in legs:
		var target := inverse * leg.foot + Vector3.UP * ankle
		var tilt := 0.0
		if leg.progress < 1.0:
			tilt = -sin(PI * leg.progress) * 0.4
		leg.limb.solve(body * leg.hip, target, leg.pole, Basis(Vector3.RIGHT, tilt))


func _find_ground(point: Vector3, fallback: float) -> Vector3:
	var height := Battle.current.find_floor(Vector3(point.x, fallback, point.z), 1.0, 1.2) \
			if Battle.current else NAN
	return Vector3(point.x, fallback if is_nan(height) else height, point.z)

extends SpiderBoss
## Level 33: Festungstitan. Vier Wabenschilde drehen sich zur Figur. Von der Seite, mit
## Druckwellen oder nach einem Aufstampfen ist der Rumpf offen.

const SHIELDS := 4

class HexShield extends HitZone:
	var owner_model: MachineModel

	func take_hit(hit: Hit) -> bool:
		Sound.play(&"shield_hit", hit.position, -8.0, 0.15)
		Battle.current.effects.flare(hit.position, 0.6, Color(1.0, 0.66, 0.16), 0.12)
		return false

var _shield_yaw := 0.0
var _shields_down := 0.0
var _zones: Array[HitZone] = []


func _get_model() -> PackedScene:
	return preload("res://src/bosses/models/fortress_titan.scn")


func _setup() -> void:
	display_name = "FESTUNGSTITAN"
	epithet = "Die Mauer, die laufen lernte"
	glow = Color(1.0, 0.66, 0.16)
	speed = 2.8
	turn_rate = 1.4
	body_radius = 2.6
	aim_height = 3.6
	ride_height = 3.4
	build_legs(6, 2.1, 2.5, Vector2(1.9, 1.9), Vector2(4.4, 4.0), 0.35, 35, 145)
	walker.step_time = 0.42
	add_weak_point("Body", 0.7, Vector3(0, 0.55, -2.3), 1.6)
	add_weak_point("Body", 0.8, Vector3(0, -2.3, 0), 1.3)
	add_zone("Body", Vector3(4.4, 4.0, 4.4), Vector3(0, 0.8, 0), 0.6)
	for k in SHIELDS:
		var zone := HexShield.new()
		var shape := CylinderShape3D.new()
		shape.radius = 1.3
		shape.height = 0.4
		zone.setup(self, shape)
		zone.rotation.x = PI / 2.0
		model.part("Shield%d" % k).add_child(zone)
		_zones.append(zone)


func _get_toughness() -> float:
	return 0.85


func _fight() -> void:
	await approach(13.0, 2.0)
	await volley(["Shield0", "Shield1", "Shield2", "Shield3"], 16 + phase * 6, 0.1, 21.0, 8.0, 0.05)
	await track(0.6)
	_shields_down = 5.0
	match randi() % 3:
		0:
			await stomp(2 + phase, 20.0)
		1:
			await sweep_beam("Muzzle", 2.2, 1.9, 24.0)
		2:
			await spiral("Muzzle", 4 + phase, 3.0, 0.14, 10.5)
	await wait(1.4)
	await bombard(3 + phase, 5, 2.2, 1.1, 0.5, 18.0)
	if phase > 0:
		await summon([TurretEnemy, TurretEnemy, BulwarkEnemy], 2 + phase)
	if phase == 2:
		await missiles(["Shield0", "Shield1", "Shield2", "Shield3"], 10)
	await track(0.8)


func _animate_body(delta: float, body: Node3D) -> void:
	_shields_down = maxf(_shields_down - delta, 0.0)
	var open := smoothstep(0.0, 0.6, _shields_down)
	# Schilde folgen der Figur schneller als der Rumpf, aber nicht sofort.
	var to_player := atan2(-get_player_direction().x, -get_player_direction().z) - facing
	_shield_yaw = lerp_angle(_shield_yaw, to_player, 1.0 - exp(-1.6 * delta))
	for k in SHIELDS:
		var spread := (k - (SHIELDS - 1) * 0.5) * lerpf(0.52, 1.25, open)
		var node := model.part("Shield%d" % k)
		var spin := Basis(Vector3.UP, _shield_yaw + spread)
		var height := body.position.y + 0.4 + (0.9 if k % 2 == 0 else -0.5) * (1.0 - open) + open * 1.8 + sin(_time * 1.4 + k) * 0.1
		node.transform = Transform3D(spin * Basis(Vector3.RIGHT, open * 0.8), spin * Vector3(0, 0, -4.1 + open * 0.8) + Vector3.UP * height)
		_zones[k].set_active(open < 0.5)

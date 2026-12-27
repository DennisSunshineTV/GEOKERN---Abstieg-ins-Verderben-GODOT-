class_name SpiderBoss
extends Boss
## Maschine auf vier oder mehr Beinen. Der Rumpf hängt zwischen ihnen und kippt mit.

var ride_height := 2.6
var lean := 0.0
var crouch := 0.0
## Dreht nur den Rumpf, zum Beispiel beim Ausholen.
var twist := 0.0

var _lean_now := 0.0
var _crouch_now := 0.0
var _twist_now := 0.0


## Verteilt [param count] Beine rechts und links von vorn nach hinten.
func build_legs(count: int, upper: float, lower: float, hips: Vector2, stance: Vector2, ankle: float,
		from_angle := 45.0, to_angle := 135.0) -> void:
	walker = Walker.new()
	walker.step_length = ride_height * 0.7
	walker.step_time = 0.34
	walker.step_height = ride_height * 0.22
	walker.ankle = ankle
	walker.bob = 0.08
	walker.sway = 0.08
	walker.stepped.connect(_on_step)
	var rows := count / 2
	for k in count:
		var side := -1.0 if k % 2 == 0 else 1.0
		var row := k / 2
		var angle := deg_to_rad(lerpf(from_angle, to_angle, float(row) / maxi(rows - 1, 1)))
		var out := Vector3(side * sin(angle), 0, -cos(angle))
		walker.add_leg(Limb.new(model, "Leg%d" % k, upper, lower), Vector3(out.x * hips.x, 0, out.z * hips.y),
				Vector3(out.x * stance.x, 0, out.z * stance.y), Vector3(out.x * 0.55, 1.0, out.z * 0.55),
				(row + (k % 2)) % 2)


## Stampft auf: Rumpf hoch, dann hinunter mit Druckwelle.
func stomp(waves := 1, damage := 18.0) -> void:
	stop()
	crouch = -ride_height * 0.35
	await charge_up(0.7)
	crouch = ride_height * 0.35
	await wait(0.14)
	Battle.current.hurt_sphere(Hit.Team.ENEMY, global_position + Vector3.UP, body_radius + 1.6, damage, 12.0)
	for k in waves:
		quake(global_position, damage)
		await wait(0.55)
	crouch = 0.0
	await wait(0.3)


## Ein Vorderbein stößt auf die Stelle herab, an der die Figur steht.
func leg_strike(reach := 11.0, radius := 2.3, damage := 22.0, windup := 0.38) -> void:
	lean = 0.14
	await charge_up(windup)
	var offset := (get_player_position() - global_position) * Vector3(1, 0, 1)
	var at := _on_ground(global_position + offset.limit_length(reach))
	Battle.current.effects.mark(at, radius, 0.4, glow)
	lean = -0.2
	Sound.play(&"swing", global_position)
	# Das nächste Vorderbein macht einen Schritt genau dorthin.
	var leg := walker.legs[0] if get_forward().cross(offset).y > 0.0 else walker.legs[1]
	leg.from = leg.foot
	leg.to = at
	leg.progress = 0.0
	await wait(0.38)
	leg.foot = at
	Battle.current.hurt_sphere(Hit.Team.ENEMY, at + Vector3.UP * 0.5, radius, damage, 11.0)
	Battle.current.effects.debris(at, Color(0.3, 0.29, 0.28), 1.3)
	Battle.current.shake_at(at, 0.35)
	Sound.play(&"slam", at, -4.0)
	lean = 0.0
	await wait(0.18)


func _calm() -> void:
	super()
	crouch = 0.0
	lean = 0.0
	twist = 0.0


func _on_step(at: Vector3) -> void:
	Sound.play(&"step_heavy", at, -8.0, 0.12)
	Battle.current.shake_at(at, 0.05)


func _animate(delta: float) -> void:
	var soft := 1.0 - exp(-9.0 * delta)
	_lean_now = lerpf(_lean_now, lean, soft)
	_crouch_now = lerpf(_crouch_now, crouch, soft * 1.4)
	_twist_now = lerpf(_twist_now, twist, soft)
	var body := model.part("Body")
	body.position = Vector3(0, ride_height - _crouch_now + sin(_time * 1.8) * 0.05, 0) + walker.get_body_offset()
	body.rotation = Vector3(_lean_now, _twist_now, walker.get_body_offset().x * 0.3)
	_animate_body(delta, body)
	walker.apply(model.global_transform, body.transform)


func _animate_body(_delta: float, _body: Node3D) -> void:
	pass

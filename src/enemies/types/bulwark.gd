class_name BulwarkEnemy
extends TrooperEnemy
## Schildträger: rückt langsam hinter einem Energieschild vor. Nur Explosionen,
## Druckwellen und Treffer von der Seite oder von hinten richten Schaden an. Nach
## genug Treffern bricht der Schild für einige Sekunden zusammen.

const GUARD := 130.0
const PANE := preload("res://src/combat/shaders/energy_shield.gdshader")

var _pane: MeshInstance3D
var _pane_flash := 0.0
var _guard := 0.0
var _broken_until := 0.0


func _get_model() -> PackedScene:
	return preload("res://src/enemies/models/bulwark.scn")


func _setup() -> void:
	super()
	max_health = 115.0
	speed = 2.4
	turn_rate = 3.0
	cores = 5
	weight = 3.0
	_pane = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.25, 1.35)
	_pane.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = PANE
	_pane.material_override = material
	_pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pane.set_instance_shader_parameter(&"shield_color", Color(0.15, 0.55, 0.7))
	_pane.rotation.y = PI
	_pane.position = Vector3(0, 0.05, -0.05)
	model.part("Shield").add_child(_pane)
	_guard = GUARD


func _behave() -> void:
	var next_attack := _time + randf_range(1.0, 2.0)
	while true:
		turn_to(get_player_direction())
		if get_player_distance() > 3.0:
			move(get_player_direction())
		else:
			stop()
		if get_player_distance() < 2.8 and request_attack():
			await _bash()
			release_attack()
			next_attack = _time + 1.2
		elif _time > next_attack and sees_player() and request_attack():
			await _attack()
			release_attack()
			next_attack = _time + randf_range(2.2, 3.4)
		await ticked


## Stößt den Schild nach vorn.
func _bash() -> void:
	stop()
	await charge_up(0.45)
	velocity = get_forward() * 9.0
	Sound.play(&"leap", global_position, -4.0)
	var until := _time + 0.25
	while _time < until:
		if get_player_distance() < 1.9 and get_forward().dot(get_player_direction()) > 0.3:
			get_player().take_hit(Hit.create(Hit.Team.ENEMY, 16.0, get_aim_position(), get_forward(), 9.0))
		await ticked


func _blocks(hit: Hit) -> bool:
	if hit.is_blast or _stun > 0.0 or _time < _broken_until or hit.direction.dot(get_forward()) > -0.35:
		return false
	_pane_flash = 1.0
	_guard -= hit.damage
	if _guard <= 0.0:
		_guard = GUARD
		_broken_until = _time + 5.0
		stun(1.2)
		Battle.current.effects.warp(model.part("Shield").global_position, Color(0.3, 0.9, 1.0), 1.4)
		Sound.play(&"shield_break", global_position)
	Sound.play(&"shield_hit", global_position, -6.0, 0.15)
	return true


func _animate(delta: float) -> void:
	super(delta)
	_pane_flash = maxf(_pane_flash - delta * 5.0, 0.0)
	_pane.visible = _stun <= 0.0 and _time >= _broken_until and _spawn >= SPAWN_TIME
	_pane.set_instance_shader_parameter(&"shield_flash", _pane_flash)

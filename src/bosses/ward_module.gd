class_name WardModule
extends BossSwitch
## Schutzsystem der Abstiegskapsel. Es hält herabstürzende Trümmer ab. Fällt es aus,
## schlagen sie ein, bis die Figur es wieder stabilisiert.

enum State { INTACT, ATTACKED, FAILED }

const MODEL := preload("res://src/bosses/models/ward_module.scn")
const BLUE := Color(0.30, 0.66, 1.0)
const WARN := Color(1.0, 0.22, 0.08)
const AMBER := Color(1.0, 0.62, 0.15)

var state := State.INTACT

var _next_rock := 0.0


static func create(boss: Boss, at: Vector3, center: Vector3) -> WardModule:
	var module := WardModule.new()
	module.set_up(boss, MODEL, at, center, "Schutzsystem stabilisieren")
	module.body_radius = 1.15
	module.top = 2.7
	module.hold_time = 1.1
	module.reach = 3.0
	module.used.connect(module.mend)
	return module


func _ready() -> void:
	super()
	mend()


func mend() -> void:
	if state == State.FAILED:
		Sound.play(&"shield_on", global_position, 2.0)
		Battle.current.effects.wave(global_position + Vector3.UP * 0.1, 9.0, 0.5, BLUE)
	state = State.INTACT
	disarm(BLUE)


func attack() -> void:
	state = State.ATTACKED
	disarm(WARN)


func fail() -> void:
	state = State.FAILED
	_next_rock = 1.5
	arm(AMBER)
	Sound.play(&"shield_break", global_position, 4.0)
	Battle.current.effects.explosion(get_aim_position(), 2.6, WARN)


func get_aim_position() -> Vector3:
	return global_position + Vector3.UP * 1.4


func _physics_process(delta: float) -> void:
	if state != State.FAILED or _is_left or Battle.current == null:
		return
	_next_rock -= delta
	if _next_rock <= 0.0:
		_next_rock = 2.3
		var player := Battle.current.player
		_boss.strike(_boss._in_arena(player.global_position + player.velocity * 0.4), 2.2, 1.0, 14.0)
	if randf() < 0.06:
		Battle.current.effects.sparks(get_aim_position(), Vector3.UP, AMBER, 0.8)

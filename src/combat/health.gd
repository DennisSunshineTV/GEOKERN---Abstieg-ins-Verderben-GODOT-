class_name Health
extends Node
## Lebenspunkte mit optionalem Schild, der sich nach einer Pause wieder auflädt.

signal changed
## [param absorbed] ist der Anteil, den der Schild geschluckt hat.
signal damaged(amount: float, absorbed: float)
signal shield_broken
signal died

@export var max_health := 100.0
@export var max_shield := 0.0
@export var shield_delay := 4.0
@export var shield_rate := 25.0

var health := 0.0
var shield := 0.0
var is_dead := false

var _since_hit := 0.0


func _ready() -> void:
	refill()


func _physics_process(delta: float) -> void:
	_since_hit += delta
	if is_dead or shield >= max_shield or _since_hit < shield_delay:
		return
	shield = minf(shield + shield_rate * delta, max_shield)
	changed.emit()


func setup(p_health: float, p_shield := 0.0) -> void:
	max_health = p_health
	max_shield = p_shield
	refill()


func refill() -> void:
	is_dead = false
	health = max_health
	shield = max_shield
	_since_hit = 0.0
	changed.emit()


func heal(amount: float) -> void:
	if is_dead:
		return
	health = minf(health + amount, max_health)
	changed.emit()


func hurt(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return
	_since_hit = 0.0
	var absorbed := minf(amount, shield)
	shield -= absorbed
	health = maxf(health - (amount - absorbed), 0.0)
	changed.emit()
	damaged.emit(amount, absorbed)
	if absorbed > 0.0 and shield <= 0.0:
		shield_broken.emit()
	if health <= 0.0:
		is_dead = true
		died.emit()


func get_ratio() -> float:
	return health / max_health


func get_shield_ratio() -> float:
	return shield / max_shield if max_shield > 0.0 else 0.0

class_name Health
extends Node
## Lebenspunkte mit optionalem Schild. Er lädt sich nicht von selbst auf.

signal changed
## [param absorbed] ist der Anteil, den der Schild geschluckt hat.
signal damaged(amount: float, absorbed: float)
signal shield_broken
signal died
## Ein tödlicher Treffer wurde abgefangen.
signal rescued

@export var max_health := 100.0
@export var max_shield := 0.0
## Lebenspunkte je Sekunde, bis zur Hälfte und nur nach einer Pause ohne Treffer.
@export var regeneration := 0.0
@export var regeneration_delay := 4.0

var health := 0.0
var shield := 0.0
var is_dead := false
## So oft fängt der Notfallkern noch einen tödlichen Treffer ab.
var rescues := 0
var max_rescues := 0

var _since_hit := 0.0


func _ready() -> void:
	refill()


func _physics_process(delta: float) -> void:
	_since_hit += delta
	if is_dead or _since_hit < regeneration_delay:
		return
	if regeneration > 0.0 and health < max_health * 0.5:
		heal(minf(regeneration * delta, max_health * 0.5 - health))


func setup(p_health: float, p_shield := 0.0) -> void:
	max_health = p_health
	max_shield = p_shield
	refill()


func refill() -> void:
	is_dead = false
	health = max_health
	shield = max_shield
	rescues = max_rescues
	_since_hit = 0.0
	changed.emit()


func refill_shield() -> void:
	shield = max_shield
	changed.emit()


## Der Schild wächst nur um den Zugewinn, verbrauchter Schild bleibt verbraucht.
func set_max_shield(value: float) -> void:
	shield = clampf(shield + value - max_shield, 0.0, value)
	max_shield = value
	changed.emit()


## Ein neu gekaufter Notfallkern ist sofort bereit, ein verbrauchter bleibt es.
func set_max_rescues(count: int) -> void:
	rescues = maxi(rescues + count - max_rescues, 0)
	max_rescues = count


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
	if health <= 0.0 and rescues > 0:
		rescues -= 1
		health = max_health * 0.3
		rescued.emit()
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

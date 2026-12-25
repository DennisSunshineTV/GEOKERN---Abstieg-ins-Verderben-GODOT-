class_name Interactable
extends Node3D
## Etwas, das die Figur per Taste bedienen kann: Terminals, Schalter, Truhen.

signal used

## Das Objekt, das gerade in Reichweite ist. Die Anzeige und die Eingabe lesen es.
static var focused: Interactable
static var _all: Array[Interactable] = []

@export var prompt := "Benutzen"
@export var reach := 2.2
## So lange muss die Taste gehalten werden. 0 = ein Druck genügt.
@export var hold_time := 0.0
@export var is_enabled := true

## Fortschritt beim Halten von 0 bis 1.
var progress := 0.0


func _enter_tree() -> void:
	_all.append(self)


func _exit_tree() -> void:
	_all.erase(self)
	if focused == self:
		focused = null


## Wählt das nächste bedienbare Objekt in Reichweite.
static func update_focus(position: Vector3) -> void:
	var best: Interactable = null
	var best_distance := INF
	for item in _all:
		var distance := item.global_position.distance_to(position)
		if item.is_enabled and distance < minf(item.reach, best_distance):
			best = item
			best_distance = distance
	if focused and focused != best:
		focused.progress = 0.0
	focused = best


## Verarbeitet die gehaltene Taste. Liefert true, solange bedient wird.
func hold(delta: float) -> bool:
	if not is_enabled:
		return false
	progress = 1.0 if hold_time <= 0.0 else progress + delta / hold_time
	if progress < 1.0:
		return true
	progress = 0.0
	used.emit()
	return false

class_name ArmRig
extends RefCounted
## Zwei Arme für Bosse, die nicht auf Beinen stehen. Die Hände folgen Zielpunkten im
## Raum des Modells, Ellbogen und Schultern ergeben sich von selbst.

var limbs: Array[Limb] = []
var shoulder := Vector3.ZERO
var rest := Vector3.ZERO
var goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var now: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var rate: Array[float] = [5.0, 5.0]
## Wohin der rechte Ellbogen zeigt.
var pole := Vector3(0.9, 0.5, 0.6)


## [param first] ist die Nummer des linken Arms, für Bosse mit mehreren Armpaaren.
func _init(model: MachineModel, upper: float, lower: float, p_shoulder: Vector3, p_rest: Vector3, first := 0) -> void:
	shoulder = p_shoulder
	rest = p_rest
	for side in 2:
		limbs.append(Limb.new(model, "Arm%d" % (first + side), upper, lower))
		now[side] = mirror(rest, side)
	relax()


static func mirror(point: Vector3, side: int) -> Vector3:
	return Vector3(-point.x if side == 0 else point.x, point.y, point.z)


## Ziel für einen Arm. [param point] ist für den rechten Arm gedacht und wird gespiegelt.
func reach(side: int, point: Vector3, p_rate := 6.0) -> void:
	aim(side, mirror(point, side), p_rate)


func aim(side: int, point: Vector3, p_rate := 6.0) -> void:
	goal[side] = point
	rate[side] = p_rate


func relax(p_rate := 4.0) -> void:
	for side in 2:
		reach(side, rest, p_rate)


## [param frame] ist die Lage des Oberkörpers im Raum des Modells.
func update(delta: float, frame: Transform3D) -> void:
	for side in 2:
		now[side] = now[side].lerp(goal[side], 1.0 - exp(-rate[side] * delta))
		limbs[side].solve(frame * mirror(shoulder, side), now[side], mirror(pole, side))
		limbs[side].align_foot()

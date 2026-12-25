class_name Limb
extends RefCounted
## Gliedmaße aus zwei Teilen und einem Endstück. Beugt sich per IK zu einem Ziel.
## Alle Angaben im Raum des Modells.

var upper: Node3D
var lower: Node3D
var foot: Node3D
var upper_length: float
var lower_length: float


func _init(model: MachineModel, name: String, p_upper: float, p_lower: float) -> void:
	upper = model.part(name + "Upper")
	lower = model.part(name + "Lower")
	foot = model.part(name + "Foot")
	upper_length = p_upper
	lower_length = p_lower


## [param pole] sagt, wohin das Knie zeigt.
func solve(hip: Vector3, target: Vector3, pole: Vector3, foot_basis := Basis.IDENTITY) -> void:
	var a := upper_length
	var b := lower_length
	var offset := target - hip
	var length := clampf(offset.length(), absf(a - b) + 0.02, a + b - 0.01)
	var direction := offset.normalized()
	var hinge := pole.cross(direction)
	hinge = hinge.normalized() if hinge.length_squared() > 0.0001 else Vector3.RIGHT
	var lift := acos(clampf((a * a + length * length - b * b) / (2.0 * a * length), -1.0, 1.0))
	var bend := PI - acos(clampf((a * a + b * b - length * length) / (2.0 * a * b), -1.0, 1.0))
	var up := -direction.rotated(hinge, -lift)
	var upper_basis := Basis(-hinge, up, up.cross(hinge))
	var lower_basis := upper_basis.rotated(hinge, bend)
	var knee := hip - up * a
	upper.transform = Transform3D(upper_basis, hip)
	lower.transform = Transform3D(lower_basis, knee)
	foot.transform = Transform3D(foot_basis, knee - lower_basis.y * b)


## Lässt das Endstück der Unterarmrichtung folgen, für Hände.
func align_foot(twist := 0.0) -> void:
	foot.basis = lower.basis * Basis(Vector3.UP, twist)

class_name TavenPose
extends RefCounted
## Körperhaltung als wenige verständliche Werte. Winkel in Radiant.
##
## Positiver Armwinkel = nach vorn, positives [code]arm.z[/code] = seitlich abgespreizt.
## Fußpositionen meinen die Knöchel relativ zur Figur, die Beine folgen per IK.

var hips_offset := Vector3.ZERO
## Jeweils (Neigen, Gieren, Rollen). Negatives Neigen = nach vorn gebeugt.
var hips := Vector3.ZERO
var spine := Vector3.ZERO
var chest := Vector3.ZERO
var head := Vector3.ZERO
## (nach vorn, Drehung um die Längsachse, abgespreizt)
var arm_left := Vector3.ZERO
var arm_right := Vector3.ZERO
var elbow_left := 0.0
var elbow_right := 0.0
var foot_left := Vector3.ZERO
var foot_right := Vector3.ZERO
var foot_pitch_left := 0.0
var foot_pitch_right := 0.0


func copy_from(other: TavenPose) -> void:
	blend(other, 1.0)


func blend(other: TavenPose, weight: float) -> void:
	hips_offset = hips_offset.lerp(other.hips_offset, weight)
	hips = hips.lerp(other.hips, weight)
	spine = spine.lerp(other.spine, weight)
	chest = chest.lerp(other.chest, weight)
	head = head.lerp(other.head, weight)
	arm_left = arm_left.lerp(other.arm_left, weight)
	arm_right = arm_right.lerp(other.arm_right, weight)
	elbow_left = lerpf(elbow_left, other.elbow_left, weight)
	elbow_right = lerpf(elbow_right, other.elbow_right, weight)
	foot_left = foot_left.lerp(other.foot_left, weight)
	foot_right = foot_right.lerp(other.foot_right, weight)
	foot_pitch_left = lerpf(foot_pitch_left, other.foot_pitch_left, weight)
	foot_pitch_right = lerpf(foot_pitch_right, other.foot_pitch_right, weight)

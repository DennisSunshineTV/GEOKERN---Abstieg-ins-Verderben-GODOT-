class_name TavenRig
extends RefCounted
## Skelett von Taven Rhyl. Alle Ruhelagen sind reine Verschiebungen, daher zeigen
## die Achsen jedes Knochens in Ruhe wie die des Modells: -Z vorn, +X rechts.

enum Bone {
	ROOT, HIPS, SPINE, CHEST, NECK, HEAD,
	UPPER_ARM_L, FOREARM_L, HAND_L, UPPER_ARM_R, FOREARM_R, HAND_R,
	THIGH_L, SHIN_L, FOOT_L, THIGH_R, SHIN_R, FOOT_R,
	COAT_L, COAT_L_END, COAT_R, COAT_R_END, COAT_BACK, COAT_BACK_END,
	HELMET,
}

const THIGH_LENGTH := 0.44
const SHIN_LENGTH := 0.43
const UPPER_ARM_LENGTH := 0.2802
const FOREARM_LENGTH := 0.26
const HIP_HEIGHT := 1.0
const ANKLE_HEIGHT := 0.1

## Knochen -> [Elternknochen, Position im Modell].
const BONES: Dictionary[Bone, Array] = {
	Bone.ROOT: [-1, Vector3.ZERO],
	Bone.HIPS: [Bone.ROOT, Vector3(0, HIP_HEIGHT, 0)],
	Bone.SPINE: [Bone.HIPS, Vector3(0, 1.1, 0.01)],
	Bone.CHEST: [Bone.SPINE, Vector3(0, 1.28, 0.015)],
	Bone.NECK: [Bone.CHEST, Vector3(0, 1.53, 0.015)],
	Bone.HEAD: [Bone.NECK, Vector3(0, 1.62, 0)],
	Bone.UPPER_ARM_L: [Bone.CHEST, Vector3(-0.225, 1.47, 0.01)],
	Bone.FOREARM_L: [Bone.UPPER_ARM_L, Vector3(-0.235, 1.19, 0.01)],
	Bone.HAND_L: [Bone.FOREARM_L, Vector3(-0.235, 0.93, 0.01)],
	Bone.UPPER_ARM_R: [Bone.CHEST, Vector3(0.225, 1.47, 0.01)],
	Bone.FOREARM_R: [Bone.UPPER_ARM_R, Vector3(0.235, 1.19, 0.01)],
	Bone.HAND_R: [Bone.FOREARM_R, Vector3(0.235, 0.93, 0.01)],
	Bone.THIGH_L: [Bone.HIPS, Vector3(-0.1, 0.97, 0)],
	Bone.SHIN_L: [Bone.THIGH_L, Vector3(-0.1, 0.53, 0)],
	Bone.FOOT_L: [Bone.SHIN_L, Vector3(-0.1, 0.1, 0)],
	Bone.THIGH_R: [Bone.HIPS, Vector3(0.1, 0.97, 0)],
	Bone.SHIN_R: [Bone.THIGH_R, Vector3(0.1, 0.53, 0)],
	Bone.FOOT_R: [Bone.SHIN_R, Vector3(0.1, 0.1, 0)],
	Bone.COAT_L: [Bone.HIPS, Vector3(-0.17, 1.0, 0)],
	Bone.COAT_L_END: [Bone.COAT_L, Vector3(-0.2, 0.76, 0)],
	Bone.COAT_R: [Bone.HIPS, Vector3(0.17, 1.0, 0)],
	Bone.COAT_R_END: [Bone.COAT_R, Vector3(0.2, 0.76, 0)],
	Bone.COAT_BACK: [Bone.HIPS, Vector3(0, 1.0, 0.12)],
	Bone.COAT_BACK_END: [Bone.COAT_BACK, Vector3(0, 0.76, 0.16)],
	Bone.HELMET: [Bone.HIPS, Vector3(-0.235, 0.96, -0.05)],
}


static func build(skeleton: Skeleton3D) -> void:
	for bone in BONES:
		var parent: int = BONES[bone][0]
		var index := skeleton.add_bone(String(Bone.find_key(bone)).to_lower())
		assert(index == bone, "Knochen müssen in der Reihenfolge des Enums stehen")
		skeleton.set_bone_parent(index, parent)
		skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, get_offset(bone)))
	skeleton.reset_bone_poses()


## Ruhelage relativ zum Elternknochen.
static func get_offset(bone: Bone) -> Vector3:
	var parent: int = BONES[bone][0]
	var origin: Vector3 = BONES[bone][1]
	return origin if parent < 0 else origin - (BONES[parent][1] as Vector3)

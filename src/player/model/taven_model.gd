class_name TavenModel
extends Skeleton3D
## Zeigt Taven und setzt eine [TavenPose] auf das Skelett um. Beine per Zwei-Knochen-IK.

const MESH := preload("res://src/player/model/taven_mesh.res")
const MATERIAL := preload("res://src/player/model/taven_material.tres")
const HEAD := preload("res://src/player/model/taven_head.res")
const Bone := TavenRig.Bone

## Höhe des Punkts, um den sich die Figur beim Rollen überschlägt.
const TUMBLE_CENTER := 0.78
const TUMBLE_LOW := 0.42
## Außenpunkte des Körpers, die beim Rollen den Boden berühren können.
const CONTACT_POINTS: Array[Array] = [
	[Bone.HEAD, Vector3(0, 0.24, 0.02)], [Bone.HEAD, Vector3(0, 0.14, 0.11)],
	[Bone.CHEST, Vector3(0, 0.19, 0.2)], [Bone.CHEST, Vector3(0, -0.02, 0.21)],
	[Bone.HIPS, Vector3(0, 0.0, 0.16)], [Bone.HIPS, Vector3(0, -0.13, 0.1)],
	[Bone.UPPER_ARM_L, Vector3(-0.08, 0.05, 0.08)], [Bone.UPPER_ARM_R, Vector3(0.08, 0.05, 0.08)],
	[Bone.HAND_L, Vector3(0, -0.14, 0)], [Bone.HAND_R, Vector3(0, -0.14, 0)],
	[Bone.SHIN_L, Vector3(0, 0.02, -0.09)], [Bone.SHIN_R, Vector3(0, 0.02, -0.09)],
	[Bone.FOOT_L, Vector3(0, -0.1, -0.18)], [Bone.FOOT_R, Vector3(0, -0.1, -0.18)],
	[Bone.FOOT_L, Vector3(0, -0.1, 0.09)], [Bone.FOOT_R, Vector3(0, -0.1, 0.09)],
]


## Wie viel von der Figur zu sehen ist (siehe [method set_visibility]). Die Waffe richtet sich danach.
var visibility := 1.0

var _body: MeshInstance3D
var _modules: MeshInstance3D
var _head: MeshInstance3D
## Nur für die Ich-Ansicht: die Arme aus Körper und Modulen.
var _arms: Array[MeshInstance3D] = []
var _is_first_person := false


func _init() -> void:
	TavenRig.build(self)
	_body = _add_body(MESH)
	_body.material_override = MATERIAL
	# Kopf und Haar bringen eigene Materialien mit.
	_head = _add_body(HEAD)


## Zeigt die Schutzmodule des Anzugs. [param stage] 0 = keine, 1 bis 4 = Kapitel II bis V.
func set_modules(stage: int) -> void:
	if _modules:
		_modules.queue_free()
		_modules = null
	if stage > 0:
		_modules = _add_body(load("res://src/player/model/taven_modules_%d.res" % mini(stage, 4)))
		_modules.material_override = MATERIAL
	_clear_arms()
	_show_first_person()


## Wie lange der Kopf beim Entfernen fein bleibt. 1 = üblich, mehr für Nahaufnahmen.
func set_head_detail(amount: float) -> void:
	_head.lod_bias = amount


func _add_body(mesh: Mesh) -> MeshInstance3D:
	var body := MeshInstance3D.new()
	# Ebene für alles Bewegliche: Nur hier wirken die Lampen der Level (siehe LevelBaker).
	body.layers = 2
	body.mesh = mesh
	body.skin = create_skin_from_rest_transforms()
	add_child(body)
	body.skeleton = ^".."
	return body


## 1 = ganz sichtbar, 0 = ausgeblendet. Der Schatten bleibt immer erhalten.
func set_visibility(amount: float) -> void:
	visibility = amount
	MATERIAL.set_shader_parameter(&"visibility", amount)
	for index in HEAD.get_surface_count():
		(HEAD.surface_get_material(index) as ShaderMaterial).set_shader_parameter(&"visibility", amount)


## Ich-Ansicht: Vom Körper bleibt nur der Schatten, zu sehen sind allein die Arme.
func set_first_person(active: bool) -> void:
	if active != _is_first_person:
		_is_first_person = active
		_show_first_person()


## Blendet die Arme der Ich-Ansicht ein, solange sie etwas zu tun haben.
func show_arms(active: bool) -> void:
	for arm in _arms:
		arm.visible = active


func _show_first_person() -> void:
	for body: MeshInstance3D in [_body, _head, _modules]:
		if body:
			body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if _is_first_person \
					else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	show_arms(_is_first_person)
	# Einmal ausgeschnitten bleiben sie bereit, denn jede Zwischensequenz wechselt die Ansicht.
	if _is_first_person and _arms.is_empty():
		for body: MeshInstance3D in [_body, _modules]:
			var mesh := _cut_arms(body.mesh) if body else null
			if mesh:
				var arm := _add_body(mesh)
				arm.material_override = MATERIAL
				# Den Schatten wirft schon der ganze Körper.
				arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_arms.append(arm)


func _clear_arms() -> void:
	for arm in _arms:
		arm.queue_free()
	_arms.clear()


## Behält nur die Dreiecke, die ganz an den Armen hängen. Liefert null, wenn es keine gibt.
static func _cut_arms(mesh: ArrayMesh) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var slots := bones.size() / count
	var is_arm := PackedByteArray()
	is_arm.resize(count)
	for vertex in count:
		var share := 0.0
		for slot in range(vertex * slots, (vertex + 1) * slots):
			if bones[slot] >= Bone.UPPER_ARM_L and bones[slot] <= Bone.HAND_R:
				share += weights[slot]
		is_arm[vertex] = 1 if share > 0.5 else 0
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var kept := PackedInt32Array()
	for corner in range(0, indices.size(), 3):
		if is_arm[indices[corner]] and is_arm[indices[corner + 1]] and is_arm[indices[corner + 2]]:
			kept.append_array(indices.slice(corner, corner + 3))
	if kept.is_empty():
		return null
	arrays[Mesh.ARRAY_INDEX] = kept
	var arms := ArrayMesh.new()
	arms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return arms


## Hält die Brust an [param frame] fest (Raum des Skeletts), damit die Arme in der Ich-Ansicht
## ruhig an der Waffe liegen. [method release_chest] gibt sie wieder frei.
func hold_chest(frame: Transform3D) -> void:
	var local := get_bone_global_pose(Bone.SPINE).affine_inverse() * frame
	set_bone_pose_position(Bone.CHEST, local.origin)
	set_bone_pose_rotation(Bone.CHEST, local.basis.get_rotation_quaternion())


func release_chest() -> void:
	set_bone_pose_position(Bone.CHEST, TavenRig.get_offset(Bone.CHEST))


## Platziert die ganze Figur. [param tumble] ist der Überschlagwinkel,
## [param tuck] sagt, wie stark sie dafür zusammengerollt ist.
func set_root(yaw: float, height: float, tumble: float, tuck: float) -> void:
	var rotation_basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tumble)
	var center := Vector3.UP * TUMBLE_LOW - rotation_basis * (Vector3.UP * TUMBLE_CENTER)
	set_bone_pose_position(Bone.ROOT, center * tuck + Vector3.UP * height)
	set_bone_pose_rotation(Bone.ROOT, rotation_basis.get_rotation_quaternion())


## [param ground_normal] neigt die Füße passend zum Untergrund (im Raum der Figur).
func apply_pose(pose: TavenPose, ground_normal: Vector3) -> void:
	var hips := Transform3D(Basis.from_euler(pose.hips),
			TavenRig.get_offset(Bone.HIPS) + pose.hips_offset)
	set_bone_pose_position(Bone.HIPS, hips.origin)
	set_bone_pose_rotation(Bone.HIPS, hips.basis.get_rotation_quaternion())
	_rotate(Bone.SPINE, pose.spine)
	_rotate(Bone.CHEST, pose.chest)
	_rotate(Bone.NECK, pose.head * 0.4)
	_rotate(Bone.HEAD, pose.head * 0.6)
	_rotate(Bone.UPPER_ARM_L, Vector3(pose.arm_left.x, -pose.arm_left.y, -pose.arm_left.z))
	_rotate(Bone.UPPER_ARM_R, pose.arm_right)
	_rotate(Bone.FOREARM_L, Vector3(pose.elbow_left, 0, 0))
	_rotate(Bone.FOREARM_R, Vector3(pose.elbow_right, 0, 0))

	_rotate(Bone.HAND_L, Vector3.ZERO)
	_rotate(Bone.HAND_R, Vector3.ZERO)

	var ground := Basis(Quaternion(Vector3.UP, ground_normal))
	_solve_leg(hips, Bone.THIGH_L, pose.foot_left,
			ground * Basis(Vector3.RIGHT, pose.foot_pitch_left))
	_solve_leg(hips, Bone.THIGH_R, pose.foot_right,
			ground * Basis(Vector3.RIGHT, pose.foot_pitch_right))


## Legt die zusammengerollte Figur mit ihrem tiefsten Punkt auf den Boden.
## Nach [method apply_pose] aufrufen, [param weight] blendet die Korrektur ein.
func rest_on_ground(weight: float) -> void:
	var lowest := INF
	for contact in CONTACT_POINTS:
		lowest = minf(lowest, (get_bone_global_pose(contact[0]) * (contact[1] as Vector3)).y)
	var root := get_bone_pose_position(Bone.ROOT)
	set_bone_pose_position(Bone.ROOT, root + Vector3.UP * (0.01 - lowest) * weight)


## Mantelbahnen: positive Winkel schwingen nach hinten beziehungsweise außen.
func set_coat(left: float, right: float, back: float, bend: float, spread: float) -> void:
	_rotate(Bone.COAT_L, Vector3(-left, 0, -spread))
	_rotate(Bone.COAT_L_END, Vector3(-bend, 0, -spread * 0.4))
	_rotate(Bone.COAT_R, Vector3(-right, 0, spread))
	_rotate(Bone.COAT_R_END, Vector3(-bend, 0, spread * 0.4))
	_rotate(Bone.COAT_BACK, Vector3(-back, 0, 0))
	_rotate(Bone.COAT_BACK_END, Vector3(-bend, 0, 0))


func set_helmet(swing: float, side: float) -> void:
	_rotate(Bone.HELMET, Vector3(-swing, 0, -side))


## Vorwärtswinkel des Oberschenkels. Der Mantel weicht ihm aus.
func get_thigh_pitch(bone: Bone) -> float:
	var direction := -Basis(get_bone_pose_rotation(bone)).y
	return atan2(-direction.z, -direction.y)


func _rotate(bone: Bone, euler: Vector3) -> void:
	set_bone_pose_rotation(bone, Quaternion.from_euler(euler))


## Richtet Ober- und Unterschenkel so aus, dass der Knöchel [param ankle] erreicht.
func _solve_leg(hips: Transform3D, thigh: Bone, ankle: Vector3, foot_basis: Basis) -> void:
	const A := TavenRig.THIGH_LENGTH
	const B := TavenRig.SHIN_LENGTH
	var pivot := hips * TavenRig.get_offset(thigh)
	var offset := ankle - pivot
	var length := clampf(offset.length(), 0.2, A + B - 0.004)
	var direction := offset.normalized()
	# Das Knie zeigt nach vorn und folgt dabei der Drehung des Beckens.
	var hinge := direction.cross(-hips.basis.z)
	hinge = hinge.normalized() if hinge.length_squared() > 0.0001 else hips.basis.x
	var lift := acos(clampf((A * A + length * length - B * B) / (2.0 * A * length), -1.0, 1.0))
	var bend := PI - acos(clampf((A * A + B * B - length * length) / (2.0 * A * B), -1.0, 1.0))
	var up := -direction.rotated(hinge, lift)
	var thigh_basis := Basis(hinge, up, hinge.cross(up))
	var shin_basis := thigh_basis * Basis(Vector3.RIGHT, -bend)
	set_bone_pose_rotation(thigh, (hips.basis.inverse() * thigh_basis).get_rotation_quaternion())
	set_bone_pose_rotation(thigh + 1, Quaternion(Vector3.RIGHT, -bend))
	set_bone_pose_rotation(thigh + 2, (shin_basis.inverse() * foot_basis).get_rotation_quaternion())


## Führt eine Hand per Zwei-Knochen-IK zu [param hand] (Raum des Skeletts).
## [param pole] sagt, wohin der Ellbogen zeigt.
func solve_arm(upper: Bone, hand: Transform3D, pole: Vector3, weight: float) -> void:
	const A := TavenRig.UPPER_ARM_LENGTH
	const B := TavenRig.FOREARM_LENGTH
	var chest := get_bone_global_pose(Bone.CHEST)
	var shoulder := chest * TavenRig.get_offset(upper)
	var offset := hand.origin - shoulder
	var length := clampf(offset.length(), 0.12, A + B - 0.003)
	var direction := offset.normalized()
	var hinge := pole.cross(direction).normalized()
	var lift := acos(clampf((A * A + length * length - B * B) / (2.0 * A * length), -1.0, 1.0))
	var bend := PI - acos(clampf((A * A + B * B - length * length) / (2.0 * A * B), -1.0, 1.0))
	var up := -direction.rotated(hinge, -lift)
	var upper_basis := Basis(hinge, up, hinge.cross(up))
	var lower_basis := upper_basis * Basis(Vector3.RIGHT, bend)
	_blend_rotation(upper, chest.basis.inverse() * upper_basis, weight)
	_blend_rotation(upper + 1, Basis(Vector3.RIGHT, bend), weight)
	_blend_rotation(upper + 2, lower_basis.inverse() * hand.basis, weight)


func _blend_rotation(bone: int, target: Basis, weight: float) -> void:
	var goal := target.orthonormalized().get_rotation_quaternion()
	set_bone_pose_rotation(bone, get_bone_pose_rotation(bone).slerp(goal, weight))

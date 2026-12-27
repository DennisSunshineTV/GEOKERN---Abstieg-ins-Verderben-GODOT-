class_name BossModels
extends RefCounted
## Backt alle Endgegner. Die Formen stehen in den Teildateien.

const FOLDER := "res://src/bosses/models/"


func bake() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	BossModelsUpper.new().bake(FOLDER)
	BossModelsCrust.new().bake(FOLDER)
	BossModelsArchive.new().bake(FOLDER)
	BossModelsMantle.new().bake(FOLDER)
	BossModelsLower.new().bake(FOLDER)
	BossModelsAbyss.new().bake(FOLDER)
	BossModelsCore.new().bake(FOLDER)


## Oberkörper für zweibeinige Maschinen: Becken, Brustkorb, Rücken und Schultern.
## [param size] ist die Größe des Brustkorbs.
static func mech_torso(m: ModelBuilder, k: MachineKit, size: Vector3, hips: float, lift := 0.55) -> void:
	m.part("Body")
	m.box(Vector3(0, 0, 0), Vector3(hips * 1.5, size.y * 0.3, size.z * 0.7), k.frame, Vector3.ZERO, Vector2(1.1, 1.0), 0.08)
	m.box(Vector3(0, -size.y * 0.12, -size.z * 0.3), Vector3(hips * 0.7, size.y * 0.36, size.z * 0.2), k.shell, Vector3.ZERO, Vector2(1.3, 1), 0.06)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * hips * 0.85, size.y * 0.04, 0), Vector3(hips * 0.4, size.y * 0.3, size.z * 0.6), k.trim, Vector3(0, 0, side * 0.2), Vector2(0.8, 0.8), 0.06)
	m.part("Torso", Vector3(0, size.y * 0.2, 0), "Body")
	m.tube(Vector3(0, 0, 0), Vector3(0, lift, 0), size.x * 0.17, k.frame, size.x * 0.22, 14)
	for side: float in [-1.0, 1.0]:
		m.hose(PackedVector3Array([Vector3(side * size.x * 0.14, -0.1, size.z * 0.2), Vector3(side * size.x * 0.34, lift * 0.5, size.z * 0.26), Vector3(side * size.x * 0.26, lift + 0.3, size.z * 0.3)]), size.x * 0.035, k.frame)
	var middle := lift + size.y * 0.5
	m.box(Vector3(0, middle, 0), Vector3(size.x * 0.82, size.y, size.z), k.shell, Vector3.ZERO, Vector2(1.2, 1.05), size.x * 0.05)
	m.box(Vector3(0, middle + size.y * 0.06, size.z * 0.52), Vector3(size.x * 0.6, size.y * 0.8, size.z * 0.3), k.frame, Vector3.ZERO, Vector2(0.85, 0.8), 0.08)
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * size.x * 0.3, middle + size.y * 0.2, -size.z * 0.5), Vector3(size.x * 0.32, size.y * 0.42, size.z * 0.16), k.shell, Vector3(0.16, side * -0.2, side * -0.08), Vector2(1.1, 1), 0.06)
		m.box(Vector3(side * size.x * 0.28, middle - size.y * 0.24, -size.z * 0.5), Vector3(size.x * 0.2, size.y * 0.08, 0.06), k.glow, Vector3(0, 0, side * 0.3), Vector2.ONE, 0.02)
		m.tube(Vector3(side * size.x * 0.24, middle + size.y * 0.3, size.z * 0.6), Vector3(side * size.x * 0.28, middle + size.y * 0.75, size.z * 0.72), size.x * 0.06, k.frame, size.x * 0.05, 10)

class_name QuestItem
extends Node3D
## Gegenstand für einen Auftrag. Schwebt über seinem Platz, bis die Figur ihn berührt.

signal taken

const MODELS: Dictionary[StringName, PackedScene] = {
	&"energy_cell": preload("res://src/world/models/energy_cell.scn"),
	&"repair_module": preload("res://src/world/models/repair_module.scn"),
	&"signal_fragment": preload("res://src/world/models/signal_fragment.scn"),
	&"blueprint": preload("res://src/world/models/blueprint.scn"),
	&"access_card": preload("res://src/world/models/access_card.scn"),
	&"heat_module": preload("res://src/world/models/heat_module.scn"),
	&"pressure_module": preload("res://src/world/models/pressure_module.scn"),
	&"record": preload("res://src/world/models/record.scn"),
	&"authority_key": preload("res://src/world/models/authority_key.scn"),
}
const REACH := 1.5
const COLOR := Color(1.0, 0.62, 0.15)

var _model: MachineModel
var _time := 0.0


static func create(id: StringName) -> QuestItem:
	var item := QuestItem.new()
	item._model = MachineModel.new(MODELS[id])
	return item


func _ready() -> void:
	add_child(_model)
	var column := Beacon.create_column(0.7, 6.0)
	column.set_instance_shader_parameter(&"tint", COLOR)
	add_child(column)


func _process(delta: float) -> void:
	_time += delta
	_model.transform = Transform3D(Basis(Vector3.UP, _time * 1.3), Vector3.UP * (1.0 + sin(_time * 2.2) * 0.12))


func _physics_process(_delta: float) -> void:
	var player := Battle.current.player
	if player.is_down or (player.global_position - global_position).abs().y > 2.0:
		return
	var gap := player.global_position - global_position
	if Vector2(gap.x, gap.z).length() < REACH:
		Battle.current.effects.flare(global_position + Vector3.UP, 1.4, COLOR, 0.3)
		Sound.play_ui(&"pickup_data", -3.0)
		taken.emit()
		queue_free()

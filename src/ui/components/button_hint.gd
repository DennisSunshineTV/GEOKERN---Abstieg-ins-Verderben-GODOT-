class_name ButtonHint
extends HBoxContainer
## Tastenhinweis, der sich an Tastatur, Xbox, PlayStation und Nintendo anpasst.

@export var action: StringName
@export var text := ""

var _badge := Label.new()
var _caption := Label.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 10)
	_badge.theme_type_variation = &"KeyBadge"
	_caption.theme_type_variation = &"HintLabel"
	add_child(_badge)
	add_child(_caption)
	GameInput.device_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_badge.text = GameInput.get_action_label(action)
	_caption.text = text

@tool
class_name Card
extends Node2D

class BaseAction:
	static func from_dict(data: Dictionary) -> BaseAction:
		return BaseAction.new()

class SpecialAction:
	static func from_dict(data: Dictionary) -> SpecialAction:
		return SpecialAction.new()

var card_variants = JSON.parse_string(FileAccess.get_file_as_string("res://Data/card_variants.json"))

var cost: int = 0
var card_name: String = ""
var base_action1: BaseAction
var base_action2: BaseAction
var special_action: SpecialAction

@export var variant: String = card_variants.keys()[0]:
	set(value):
		variant = value
		var data = card_variants[value]
		cost = data.cost
		card_name = data.name
		base_action1 = BaseAction.from_dict(data.base1)
		base_action2 = BaseAction.from_dict(data.base2)
		special_action = SpecialAction.from_dict(data.special)
		if is_node_ready():
			update_card()

func _ready() -> void:
	update_card()

func _validate_property(property: Dictionary) -> void:
	if property.name != "variant":
		return
	var variants = JSON.parse_string(FileAccess.get_file_as_string("res://Data/card_variants.json"))
	property.hint = PROPERTY_HINT_ENUM
	property.hint_string = ",".join(variants.keys())

func update_card():
	$Cost.text = str(cost)
	$Name.text = card_name

#const REFERENCE_WINDOW_SIZE: Vector2 = Vector2(1920, 1080)

#func _ready() -> void:
	#var window_size = Vector2(DisplayServer.window_get_size())
	#scale = window_size / REFERENCE_WINDOW_SIZE

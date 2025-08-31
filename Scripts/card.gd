@tool
class_name Card
extends Node2D

enum Targets { Soldier }
class Effect:
	pass

class BaseAction:
	static func from_dict(data: Dictionary) -> BaseAction:
		var instance = BaseAction.new()
		return instance

class SpecialAction:
	var target: Targets
	var action: BaseAction
	static func from_dict(data: Dictionary) -> SpecialAction:
		var instance = SpecialAction.new()
		instance.target = Targets.get(data.target)
		instance.action = BaseAction.from_dict(data.action)
		return instance
	
	func get_card_color():
		match target:
			Targets.Soldier:
				return Color.from_ok_hsl(1.0, 0.7, 0.5)

var card_variants = JSON.parse_string(FileAccess.get_file_as_string("res://Data/card_variants.json"))

const CARD_WIDTH: int = 320
const CARD_HEIGHT: int = 440
const FOCUS_SCALE: float = 1.2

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
	$Sprites/Cost.text = str(cost)
	$Sprites/Name.text = card_name
	$Sprites/Background.modulate = special_action.get_card_color()

var last_z: int = 0
var last_scale: Vector2 = Vector2(1, 1)
func focus():
	global_position.y -= CARD_HEIGHT * scale.y * (FOCUS_SCALE - 1.0) / 2
	last_scale = $Sprites.scale
	$Sprites.apply_scale(Vector2(FOCUS_SCALE, FOCUS_SCALE))
	last_z = z_index
	z_index = 10
	$Sprites/Highlight.visible = true

func unfocus():
	$Sprites.scale = last_scale
	z_index = last_z
	global_position.y += CARD_HEIGHT * scale.y * (FOCUS_SCALE - 1.0) / 2
	$Sprites/Highlight.visible = false

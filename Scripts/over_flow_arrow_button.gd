class_name OverFlowArrowButton
extends Control

@export var back_position: Vector2i = Vector2i(0, 0):
	set(value):
		back_button.set_position(value)
		back_position = value
@export var advance_postion: Vector2i = Vector2i(100, 0):
	set(value):
		advance_button.set_position(value)
		advance_postion = value

enum Orientations {
	Horizontal,
	Vertical
}
@export var orientation: Orientations = Orientations.Horizontal

@onready var back_button: TextureButton = $Back
@onready var advance_button: TextureButton = $Advance

signal advance
signal back

func _ready():
	if orientation == Orientations.Vertical:
		back_button.rotation_degrees = 90
		advance_button.rotation_degrees = -90
	elif orientation == Orientations.Horizontal:
		back_button.rotation_degrees = 180
		advance_button.rotation_degrees = 0
	back_button.set_position(back_position)
	advance_button.set_position(advance_postion)

func disable_back():
	back_button.disabled = true

func enable_back():
	back_button.disabled = false

func disable_advance():
	advance_button.disabled = true

func enable_advance():
	advance_button.disabled = false

func _on_back_pressed() -> void:
	back.emit()

func _on_advance_pressed() -> void:
	advance.emit()

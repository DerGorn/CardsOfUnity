class_name Character
extends Node2D

const TARGET_SIZE = Vector2(48, 48)

func _ready() -> void:
	scale = TARGET_SIZE / $Sprite2D.texture.get_size()

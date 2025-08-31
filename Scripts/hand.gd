extends Node2D

@export_group("Card Area Padding", "card_area_padding")
@export var card_area_padding_left: int = 100:
	set(value):
		card_area_padding_left = value
		calc_max_visisble_cards()
@export var card_area_padding_right: int = 100:
	set(value):
		card_area_padding_right = value
		calc_max_visisble_cards()
@export var card_area_padding_top: int = 30
@export var card_area_padding_bottom: int = 30
@export_group("")

@export var card_scale: float = 1.0:
	set(value):
		card_scale = value
		card_width = card_scale * Card.CARD_WIDTH
		card_height = card_scale * Card.CARD_HEIGHT
var card_width: float = card_scale * Card.CARD_WIDTH:
	set(value):
		card_width = value
		calc_max_visisble_cards()
var card_height: float = card_scale * Card.CARD_HEIGHT

const CARD_GAP: int = 10

@export var card_count: int = 0
var cards: Array[Card] = []

var scroll_index: int = 0

const CARD_SCENE = preload("res://Scenes/card.tscn")
const REFERENCE_WINDOW_SIZE: Vector2 = Vector2(1920, 1080)
var max_visible_cards: int = 5
func calc_max_visisble_cards():
	max_visible_cards = floor((REFERENCE_WINDOW_SIZE.x - card_area_padding_left - card_area_padding_right + CARD_GAP) / (card_width + CARD_GAP))

@onready var scroll_buttons = $OverFlowArrowButton
const SCROLL_BUTTON_WIDTH: int = 100
const SCROLL_BUTTON_HEIGHT: int = 100

@onready var left_label: Label = $LeftCardsLabel
@onready var right_label: Label = $RightCardsLabel

func _ready() -> void:
	position = Vector2(0, REFERENCE_WINDOW_SIZE.y - (card_area_padding_bottom + card_area_padding_top + card_height))
	
	var left_scroll_button_position =  Vector2(card_area_padding_left - SCROLL_BUTTON_WIDTH, (card_area_padding_top + card_height ) / 2.0 - SCROLL_BUTTON_HEIGHT/2.0)
	var right_scroll_button_position = Vector2(REFERENCE_WINDOW_SIZE.x - card_area_padding_right, (card_area_padding_top + card_height) / 2.0 - SCROLL_BUTTON_HEIGHT/2.0)
	scroll_buttons.back_position = left_scroll_button_position
	scroll_buttons.advance_postion = right_scroll_button_position
	
	left_label.set_position(left_scroll_button_position + Vector2(0, SCROLL_BUTTON_HEIGHT))
	left_label.size.x = SCROLL_BUTTON_WIDTH
	right_label.set_position(right_scroll_button_position + Vector2(0, SCROLL_BUTTON_HEIGHT))
	right_label.size.x = SCROLL_BUTTON_WIDTH
	
	cards = []
	for i in range(card_count):
		var card = CARD_SCENE.instantiate()
		self.add_child(card)
		cards.append(card)
		card.visible = false
		card.position.y = card_height / 2.0 + card_area_padding_top
		card.scale = Vector2(card_scale, card_scale)

	rescale()
	position_cards()
	get_tree().root.size_changed.connect(rescale)
	
func rescale():
	var window_size = Vector2(DisplayServer.window_get_size())
	scale = window_size / REFERENCE_WINDOW_SIZE

func position_cards():
	var amount_visible_cards = min(card_count - scroll_index, max_visible_cards)
	right_label.text = "+" + str(card_count - scroll_index - amount_visible_cards)
	left_label.text = "+" + str(scroll_index)
	
	if card_count - scroll_index <= max_visible_cards:
		scroll_buttons.disable_advance()
		right_label.visible = false
	else:
		scroll_buttons.enable_advance()
		right_label.visible = true
	if scroll_index > 0:
		scroll_buttons.enable_back()
		left_label.visible = true
	else:
		scroll_buttons.disable_back()
		left_label.visible = false

	var card_area_center = (REFERENCE_WINDOW_SIZE.x - card_area_padding_left - card_area_padding_right) / 2
	var start_pos = card_area_center + card_area_padding_left - (card_width + CARD_GAP) * (amount_visible_cards - 1) / 2

	for card_index in range(scroll_index, amount_visible_cards + scroll_index):
		var card = cards[card_index]
		card.position.x = start_pos 
		card.visible = true
		start_pos += card_width + CARD_GAP

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if get_viewport_rect().has_point(event.position) && event.pressed == true:
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_on_over_flow_arrow_button_advance()
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_on_over_flow_arrow_button_back()

func _on_over_flow_arrow_button_advance() -> void:
	cards[scroll_index].visible = false
	scroll_index = min(card_count - max_visible_cards, scroll_index + 1)
	position_cards()

func _on_over_flow_arrow_button_back() -> void:
	cards[scroll_index].visible = false
	scroll_index = max(0, scroll_index - 1)
	position_cards()

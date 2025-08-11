extends Node2D

@export var card_count: int = 0
var cards: Array[Card] = []

var scroll_index: int = 0

const CARD_SCENE = preload("res://Scenes/card.tscn")
const CARD_AREA_PADDING_LEFT: int = 100
const CARD_AREA_PADDING_RIGHT: int = 100
const CARD_AREA_PADDING_TOP: int = 30
const CARD_WIDTH: int = 320
const CARD_HEIGHT: int = 440
const CARD_GAP: int = 10
const MAX_VISIBLE_CARDS: int = 5
const REFERENCE_WINDOW_SIZE: Vector2 = Vector2(1920, 1080)

@onready var scroll_buttons = $OverFlowArrowButton
const SCROLL_BUTTON_WIDTH: int = 100
const SCROLL_BUTTON_HEIGHT: int = 100

@onready var left_label: Label = $LeftCardsLabel
@onready var right_label: Label = $RightCardsLabel

func _ready() -> void:
	var left_scroll_button_position =  Vector2(CARD_AREA_PADDING_LEFT - SCROLL_BUTTON_WIDTH, (CARD_AREA_PADDING_TOP + CARD_HEIGHT - SCROLL_BUTTON_HEIGHT) / 2.0)
	var right_scroll_button_position = Vector2(REFERENCE_WINDOW_SIZE.x - CARD_AREA_PADDING_RIGHT, (CARD_AREA_PADDING_TOP + CARD_HEIGHT - SCROLL_BUTTON_HEIGHT) / 2.0)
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

	rescale()
	position_cards()
	get_tree().root.size_changed.connect(rescale)
	
func rescale():
	var window_size = Vector2(DisplayServer.window_get_size())
	scale = window_size / REFERENCE_WINDOW_SIZE

func position_cards():
	var amount_visible_cards = min(card_count - scroll_index, MAX_VISIBLE_CARDS)
	right_label.text = "+" + str(card_count - scroll_index - amount_visible_cards)
	left_label.text = "+" + str(scroll_index)
	
	if card_count - scroll_index <= MAX_VISIBLE_CARDS:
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

	var card_area_center = (REFERENCE_WINDOW_SIZE.x - CARD_AREA_PADDING_LEFT - CARD_AREA_PADDING_RIGHT) / 2
	var start_pos = card_area_center + CARD_AREA_PADDING_LEFT - (CARD_WIDTH + CARD_GAP) * (amount_visible_cards - 1) / 2

	for card_index in range(scroll_index, amount_visible_cards + scroll_index):
		var card = cards[card_index]
		card.position.y = CARD_HEIGHT / 2.0 + CARD_AREA_PADDING_TOP
		card.position.x = start_pos 
		card.visible = true
		start_pos += CARD_WIDTH + CARD_GAP

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if get_viewport_rect().has_point(event.position) && event.pressed == true:
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_on_over_flow_arrow_button_advance()
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_on_over_flow_arrow_button_back()

func _on_over_flow_arrow_button_advance() -> void:
	cards[scroll_index].visible = false
	scroll_index = min(card_count - MAX_VISIBLE_CARDS, scroll_index + 1)
	position_cards()

func _on_over_flow_arrow_button_back() -> void:
	cards[scroll_index].visible = false
	scroll_index = max(0, scroll_index - 1)
	position_cards()

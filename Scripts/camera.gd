class_name Camera
extends Node2D

@export var acceleration_gain: float = 150:
	set(value):
		acceleration_gain = value
		max_velocity = max_acceleration_time * acceleration_gain
@export var max_acceleration_time: float = 1.8:
	set(value):
		acceleration_gain = value
		max_velocity = max_acceleration_time * acceleration_gain

var max_velocity: float = max_acceleration_time * acceleration_gain

@export var decceleration_factor: float = 0.05

const EPSILLON: float = 1e-4
const MAX_ZOOM: float = 2.0
const MIN_ZOOM: float = 1.0/4.0
const ZOOM_FACTOR: float = 0.05


var velocity: Vector2 = Vector2(0, 0)
var acceleration: Vector2 = Vector2(0, 0)

@onready var viewport = get_viewport()

func _process(delta: float) -> void:
	acceleration = Vector2(0, 0)
	if Input.is_action_pressed("CameraDown"):
		acceleration.y += acceleration_gain
	if Input.is_action_pressed("CameraLeft"):
		acceleration.x -= acceleration_gain
	if Input.is_action_pressed("CameraRight"):
		acceleration.x += acceleration_gain
	if Input.is_action_pressed("CameraUp"):
		acceleration.y -= acceleration_gain

	if acceleration.x == 0.0 && velocity.x != 0.0:
		velocity.x *= decceleration_factor ** delta
	if acceleration.y == 0.0 && velocity.y != 0.0:
		velocity.y *= decceleration_factor ** delta
	
	velocity += acceleration * delta
	velocity = velocity.clampf(-max_velocity, max_velocity)
	
	if absf(velocity.x) < EPSILLON:
		velocity.x = 0.0
	if absf(velocity.y) < EPSILLON:
		velocity.y = 0.0
	
	viewport.canvas_transform = viewport.canvas_transform.translated(-velocity * delta)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var zoom_direction = 0
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_direction += 1
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_direction -= 1
		var current_scale = viewport.canvas_transform.get_scale()
		if (current_scale.x <= MIN_ZOOM or current_scale.y <= MIN_ZOOM) and zoom_direction == -1:
			return
		if (current_scale.x >= MAX_ZOOM or current_scale.y >= MAX_ZOOM) and zoom_direction == +1:
			return
		var zoom = Vector2(1, 1) + zoom_direction * Vector2(ZOOM_FACTOR, ZOOM_FACTOR)
		var mouse_position = event.global_position
		viewport.canvas_transform = viewport.canvas_transform.translated(-mouse_position).scaled(zoom).translated(mouse_position)

func screen_to_global(pos: Vector2):
	return viewport.canvas_transform.inverse() * pos

func global_to_screen(pos: Vector2):
	return viewport.canvas_transform * pos

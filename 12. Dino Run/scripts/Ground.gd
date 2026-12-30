# Ground.gd
# Handles infinite scrolling ground effect
extends Node2D

## Reference to ground sprites for scrolling
@onready var ground1: Sprite2D = $Ground1
@onready var ground2: Sprite2D = $Ground2

## Width of a single ground tile (calculated from texture * scale)
var tile_width: float = 1280.0

## Current scroll speed (updated by GameManager)
var scroll_speed: float = 400.0

## Whether scrolling is active
var is_scrolling: bool = true

func _ready() -> void:
	# Get the actual scaled texture width
	if ground1 and ground1.texture:
		# Account for the sprite's scale
		tile_width = ground1.texture.get_width() * ground1.scale.x
	
	# Position ground tiles side by side
	# Ground1 starts at center of screen, Ground2 immediately to the right
	_reset_positions()

func _reset_positions() -> void:
	if ground1:
		ground1.position.x = tile_width / 2.0
	if ground2:
		# Place Ground2 exactly at the end of Ground1 (no gap)
		ground2.position.x = ground1.position.x + tile_width

func _process(delta: float) -> void:
	if not is_scrolling:
		return
	
	# Move both ground tiles to the left
	var movement = scroll_speed * delta
	
	if ground1:
		ground1.position.x -= movement
	if ground2:
		ground2.position.x -= movement
	
	# Wrap around logic - check after both have moved
	if ground1 and ground1.position.x <= -tile_width / 2.0:
		# Move ground1 to the right of ground2
		ground1.position.x = ground2.position.x + tile_width
	
	if ground2 and ground2.position.x <= -tile_width / 2.0:
		# Move ground2 to the right of ground1
		ground2.position.x = ground1.position.x + tile_width

## Update scroll speed (called by GameManager)
func set_speed(new_speed: float) -> void:
	scroll_speed = new_speed

## Stop scrolling (called on game over)
func stop() -> void:
	is_scrolling = false

## Resume scrolling (called on restart)
func start() -> void:
	is_scrolling = true

## Reset ground positions (called on restart)
func reset() -> void:
	_reset_positions()
	is_scrolling = true

extends CharacterBody2D
class_name Basket

## Base movement speed in pixels per second
@export var base_speed: float = 400.0

## Current movement speed (can be modified by power-ups)
var current_speed: float = 400.0

## Reference to the sprite node
@onready var sprite: Sprite2D = $Sprite2D

## Reference to the collision shape
@onready var collision: CollisionShape2D = $CollisionShape2D

## Reference to the shield indicator (optional visual)
@onready var shield_indicator: Sprite2D = $ShieldIndicator

## Reference to the powerup manager (set by game controller)
var powerup_manager: PowerupManager

## Signal emitted when item is collected
signal item_collected(item_type: Item.ItemType)

func _ready() -> void:
	# Position basket at bottom center of screen
	var viewport_size = get_viewport_rect().size
	position = Vector2(viewport_size.x / 2, viewport_size.y - 100)
	
	# Hide shield indicator initially
	if shield_indicator:
		shield_indicator.visible = false

func _physics_process(_delta: float) -> void:
	# Get mouse position
	var mouse_pos = get_viewport().get_mouse_position()
	
	# Move basket towards mouse X position
	var target_x = mouse_pos.x
	
	# Smooth movement with speed (optional: can make it instant by setting position.x directly)
	var direction = sign(target_x - position.x)
	var distance = abs(target_x - position.x)
	
	# Apply speed boost if active
	if powerup_manager and powerup_manager.is_speed_boost_active():
		current_speed = base_speed * 2.0
	else:
		current_speed = base_speed
	
	# Move towards mouse position (smoothly if far away, or snap if very close)
	if distance > 5.0:
		velocity.x = direction * current_speed
	else:
		velocity.x = 0.0
		position.x = target_x
	
	velocity.y = 0.0
	
	# Move the basket
	move_and_slide()
	
	# Clamp basket position to screen bounds
	var viewport_size = get_viewport_rect().size
	var sprite_width = 64  # Adjust based on your sprite size
	position.x = clamp(position.x, sprite_width / 2, viewport_size.x - sprite_width / 2)
	
	# Update shield indicator visibility
	if shield_indicator and powerup_manager:
		shield_indicator.visible = powerup_manager.active_shield

func collect_item(item_type: Item.ItemType) -> void:
	"""Called when an item collides with the basket"""
	# Emit signal to game controller
	item_collected.emit(item_type)
	
	# Play collection feedback (sound/animation could be added here)
	_play_collection_feedback(item_type)

func _play_collection_feedback(_item_type: Item.ItemType) -> void:
	"""Visual/audio feedback for collecting items"""
	# Simple sprite bounce animation (maintaining 0.35 base scale)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(0.42, 0.42), 0.1)
	tween.tween_property(sprite, "scale", Vector2(0.35, 0.35), 0.1)

func set_powerup_manager(manager: PowerupManager) -> void:
	"""Set reference to the powerup manager"""
	powerup_manager = manager

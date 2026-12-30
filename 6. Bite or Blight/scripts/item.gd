extends Area2D
class_name Item

## Item types enumeration with more variety
enum ItemType {
	# Healthy foods
	HEALTHY_APPLE,
	HEALTHY_BROCCOLI,
	HEALTHY_ORANGE,
	HEALTHY_CARROT,
	# Junk foods
	JUNK_BURGER,
	JUNK_FRIES,
	JUNK_SODA,
	JUNK_PIZZA,
	# Power-ups
	POWERUP_APPLE,     ## Shield power-up
	POWERUP_BANANA,    ## Speed boost power-up
	POWERUP_CARROT,    ## Slowdown power-up
	# Special rare items
	SPECIAL_GOLDEN     ## Instant +50% life
}

## The type of this item
@export var item_type: ItemType = ItemType.HEALTHY_APPLE

## Falling speed (pixels per second)
var fall_speed: float = 200.0

## Reference to the sprite node
@onready var sprite: Sprite2D = $Sprite2D

## Shadow reference
@onready var shadow: Sprite2D = $Shadow

## Point values for each item type
const POINT_VALUES = {
	ItemType.HEALTHY_APPLE: 10,
	ItemType.HEALTHY_BROCCOLI: 15,
	ItemType.HEALTHY_ORANGE: 10,
	ItemType.HEALTHY_CARROT: 12,
	ItemType.JUNK_BURGER: 0,
	ItemType.JUNK_FRIES: 0,
	ItemType.JUNK_SODA: 0,
	ItemType.JUNK_PIZZA: 0,
	ItemType.POWERUP_APPLE: 25,
	ItemType.POWERUP_BANANA: 25,
	ItemType.POWERUP_CARROT: 25,
	ItemType.SPECIAL_GOLDEN: 100
}

func _ready() -> void:
	# Connect area entered signal for collision detection
	body_entered.connect(_on_body_entered)
	
	# Set sprite based on item type
	_setup_sprite()

func _process(delta: float) -> void:
	# Move item downward
	position.y += fall_speed * delta
	
	# Update shadow position (shadow stays at bottom of screen)
	if shadow:
		shadow.global_position.y = get_viewport_rect().size.y - 50
		shadow.global_position.x = global_position.x
		# Shadow gets more visible as item gets closer
		var distance_ratio = position.y / get_viewport_rect().size.y
		shadow.modulate.a = clamp(distance_ratio, 0.1, 0.5)
	
	# Delete item when it goes off-screen (below viewport)
	if position.y > get_viewport_rect().size.y + 100:
		queue_free()

func _setup_sprite() -> void:
	"""Setup the sprite appearance based on item type"""
	# Load unique textures for each item type
	match item_type:
		# Healthy foods - green items
		ItemType.HEALTHY_APPLE:
			sprite.texture = load("res://assets/healthy/apple.png")
		ItemType.HEALTHY_BROCCOLI:
			sprite.texture = load("res://assets/healthy/broccoli.png")
		ItemType.HEALTHY_ORANGE:
			sprite.texture = load("res://assets/healthy/orange.png")
		ItemType.HEALTHY_CARROT:
			sprite.texture = load("res://assets/healthy/carrot.png")
		
		# Junk foods - red/unhealthy items
		ItemType.JUNK_BURGER:
			sprite.texture = load("res://assets/junk/burger.png")
		ItemType.JUNK_FRIES:
			sprite.texture = load("res://assets/junk/fries.png")
		ItemType.JUNK_SODA:
			sprite.texture = load("res://assets/junk/soda.png")
		ItemType.JUNK_PIZZA:
			sprite.texture = load("res://assets/junk/pizza.png")
		
		# Power-ups
		ItemType.POWERUP_APPLE:
			sprite.texture = load("res://assets/powerups/apple_shield.png")
		ItemType.POWERUP_BANANA:
			sprite.texture = load("res://assets/powerups/banana_speed.png")
		ItemType.POWERUP_CARROT:
			sprite.texture = load("res://assets/powerups/carrot_slow.png")
		
		# Special golden item - very shiny with pulsing effect!
		ItemType.SPECIAL_GOLDEN:
			sprite.texture = load("res://assets/healthy/golden_apple.png")
			# Add pulsing effect
			var tween = create_tween().set_loops()
			tween.tween_property(sprite, "scale", Vector2(0.36, 0.36), 0.3)
			tween.tween_property(sprite, "scale", Vector2(0.3, 0.3), 0.3)
			return  # Exit early since tween handles scale
	
	# Apply custom scales for specific item types
	match item_type:
		# Junk foods - bigger to make them more threatening
		ItemType.JUNK_BURGER, ItemType.JUNK_FRIES, ItemType.JUNK_SODA, ItemType.JUNK_PIZZA:
			sprite.scale = Vector2(0.35, 0.35)
		# Carrot power-up - smaller
		ItemType.POWERUP_CARROT:
			sprite.scale = Vector2(0.25, 0.25)
		# All other items - standard size
		_:
			sprite.scale = Vector2(0.3, 0.3)

func _on_body_entered(body: Node2D) -> void:
	"""Handle collision with basket"""
	if body.has_method("collect_item"):
		body.collect_item(item_type)
		queue_free()

## Call this to adjust fall speed (used by slowdown power-up)
func set_fall_speed(new_speed: float) -> void:
	fall_speed = new_speed

## Check if this is a healthy item
func is_healthy() -> bool:
	return item_type in [ItemType.HEALTHY_APPLE, ItemType.HEALTHY_BROCCOLI, 
						 ItemType.HEALTHY_ORANGE, ItemType.HEALTHY_CARROT,
						 ItemType.SPECIAL_GOLDEN]

## Check if this is a junk item
func is_junk() -> bool:
	return item_type in [ItemType.JUNK_BURGER, ItemType.JUNK_FRIES, 
						 ItemType.JUNK_SODA, ItemType.JUNK_PIZZA]

## Check if this is a power-up
func is_powerup() -> bool:
	return item_type in [ItemType.POWERUP_APPLE, ItemType.POWERUP_BANANA, 
						 ItemType.POWERUP_CARROT]

## Get point value for this item
func get_points() -> int:
	return POINT_VALUES.get(item_type, 0)

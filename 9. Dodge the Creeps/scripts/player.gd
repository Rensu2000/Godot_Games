# ==============================================================================
# PLAYER CONTROLLER
# ==============================================================================
# Handles player movement, collision with creeps, and shield pickup.
# Uses CharacterBody2D for smooth physics-based movement.
# ==============================================================================
extends CharacterBody2D

## Emitted when the player is hit (without shield) - signals game over
signal hit
## Emitted when the shield absorbs a hit
signal shield_consumed

# ------------------------------------------------------------------------------
# TUNING VALUES
# ------------------------------------------------------------------------------
## Player movement speed in pixels per second
@export var speed: float = 300.0

# ------------------------------------------------------------------------------
# STATE
# ------------------------------------------------------------------------------
## Whether the player currently has an active shield
var has_shield: bool = false

# Screen boundaries (set in _ready)
var screen_size: Vector2

# Node reference for shield visual
@onready var shield_visual: Sprite2D = $ShieldVisual
@onready var sprite: Sprite2D = $Sprite2D

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Get screen size for clamping player position
	screen_size = get_viewport_rect().size
	
	# Connect to GameManager signals
	GameManager.shield_changed.connect(_on_shield_changed)
	
	# Sync shield state with GameManager
	has_shield = GameManager.has_shield
	shield_visual.visible = has_shield

func _physics_process(_delta: float) -> void:
	# Get input direction
	var input_direction := Vector2.ZERO
	
	if Input.is_action_pressed("move_up"):
		input_direction.y -= 1
	if Input.is_action_pressed("move_down"):
		input_direction.y += 1
	if Input.is_action_pressed("move_left"):
		input_direction.x -= 1
	if Input.is_action_pressed("move_right"):
		input_direction.x += 1
	
	# Normalize diagonal movement so it's not faster
	if input_direction.length() > 0:
		input_direction = input_direction.normalized()
		
		# Rotate player to face movement direction
		var target_rotation := input_direction.angle()
		sprite.rotation = lerp_angle(sprite.rotation, target_rotation, 0.15)
	
	# Apply velocity (frame-independent using built-in CharacterBody2D)
	velocity = input_direction * speed
	
	# Move the character
	move_and_slide()
	
	# Clamp position to screen bounds
	position.x = clamp(position.x, 0, screen_size.x)
	position.y = clamp(position.y, 0, screen_size.y)

# ==============================================================================
# COLLISION HANDLING
# ==============================================================================

## Called when a creep collides with the player
func on_creep_collision() -> void:
	if has_shield:
		# Shield absorbs the hit
		GameManager.consume_shield()
		shield_consumed.emit()
	else:
		# Take damage (reduces lives)
		GameManager.take_damage()
		flash_damage()
		hit.emit()

## Visual damage flash effect
func flash_damage() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1, 0.3, 0.3, 1), 0.1)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	tween.tween_property(sprite, "modulate", Color(1, 0.3, 0.3, 1), 0.1)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)

# ==============================================================================
# SIGNAL CALLBACKS
# ==============================================================================

## Called when GameManager shield state changes
func _on_shield_changed(shield_active: bool) -> void:
	has_shield = shield_active
	shield_visual.visible = shield_active

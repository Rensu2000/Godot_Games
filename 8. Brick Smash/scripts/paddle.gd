extends CharacterBody2D

const SPEED: float = 600.0
const PADDLE_WIDTH: float = 120.0

var screen_width: float
var fixed_y: float

func _ready() -> void:
	screen_width = get_viewport_rect().size.x
	fixed_y = position.y  # Store initial Y position

func _physics_process(_delta: float) -> void:
	# Get mouse position
	var mouse_x = get_viewport().get_mouse_position().x
	
	# Clamp mouse position to screen bounds
	var half_width = PADDLE_WIDTH / 2.0
	mouse_x = clamp(mouse_x, half_width, screen_width - half_width)
	
	# Calculate velocity to move toward mouse
	var target_position = Vector2(mouse_x, fixed_y)
	var direction_to_mouse = (target_position.x - position.x)
	
	velocity.x = direction_to_mouse * 10  # Adjust for responsiveness
	velocity.y = 0  # No vertical movement
	
	move_and_slide()
	
	# Lock Y position and ensure X is within bounds
	position.y = fixed_y
	position.x = clamp(position.x, half_width, screen_width - half_width)



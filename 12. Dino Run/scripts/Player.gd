# Player.gd
# Controls the dinosaur player character with jump and duck mechanics
extends CharacterBody2D

## Emitted when the player collides with an obstacle
signal hit

# Movement constants
const GRAVITY: float = 2400.0
const JUMP_VELOCITY: float = -800.0

# Node references
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var original_collision_size: Vector2 = Vector2(60, 80)
@onready var duck_collision_size: Vector2 = Vector2(60, 40)

# State tracking
var is_ducking: bool = false
var can_input: bool = true

func _ready() -> void:
	# Store original collision size
	if collision_shape.shape is RectangleShape2D:
		original_collision_size = collision_shape.shape.size
		duck_collision_size = Vector2(original_collision_size.x, original_collision_size.y * 0.5)
	
	# Start run animation
	if animated_sprite:
		animated_sprite.play("run")

func _physics_process(delta: float) -> void:
	if not can_input:
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0
	
	# Handle jump input
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		# Cancel duck when jumping
		if is_ducking:
			_stop_ducking()
		# Play jump animation
		if animated_sprite:
			animated_sprite.play("jump")
	
	# Handle duck input (only when on ground)
	if Input.is_action_pressed("duck") and is_on_floor():
		if not is_ducking:
			_start_ducking()
	elif is_ducking:
		_stop_ducking()
	
	# Switch back to run animation when landing
	if is_on_floor() and not is_ducking:
		if animated_sprite and animated_sprite.animation != "run":
			animated_sprite.play("run")
	
	move_and_slide()

## Start ducking - reduce hitbox and play duck animation
func _start_ducking() -> void:
	is_ducking = true
	if animated_sprite:
		animated_sprite.play("duck")
	if collision_shape.shape is RectangleShape2D:
		var shape = collision_shape.shape as RectangleShape2D
		shape.size = duck_collision_size
		collision_shape.position.y = original_collision_size.y * 0.25

## Stop ducking - restore normal hitbox and play run animation
func _stop_ducking() -> void:
	is_ducking = false
	if animated_sprite:
		animated_sprite.play("run")
	if collision_shape.shape is RectangleShape2D:
		var shape = collision_shape.shape as RectangleShape2D
		shape.size = original_collision_size
		collision_shape.position.y = 0

## Called when player gets hit by an obstacle
func die() -> void:
	can_input = false
	velocity = Vector2.ZERO
	# Stop animation
	if animated_sprite:
		animated_sprite.stop()
	hit.emit()

## Reset player state for new game
func reset() -> void:
	can_input = true
	velocity = Vector2.ZERO
	is_ducking = false
	
	# Reset collision shape
	if collision_shape.shape is RectangleShape2D:
		var shape = collision_shape.shape as RectangleShape2D
		shape.size = original_collision_size
		collision_shape.position.y = 0
	
	# Restart run animation
	if animated_sprite:
		animated_sprite.play("run")

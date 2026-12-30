# Obstacle.gd
# Controls obstacle behavior (movement and cleanup)
extends Area2D

## Speed at which the obstacle moves (set by spawner)
var speed: float = 400.0

## Type of obstacle for visual variety
enum ObstacleType { CACTUS, ROCK }
var obstacle_type: ObstacleType = ObstacleType.CACTUS

func _ready() -> void:
	# Connect the body_entered signal for collision detection
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	# Move obstacle to the left
	position.x -= speed * delta
	
	# Remove obstacle when it goes off screen
	if position.x < -200:
		queue_free()

## Set the obstacle type and update visuals
func set_obstacle_type(type: ObstacleType) -> void:
	obstacle_type = type
	# Sprite will be set based on type in the scene or spawner

## Handle collision with player
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()

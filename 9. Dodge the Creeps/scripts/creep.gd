# ==============================================================================
# CREEP (ENEMY)
# ==============================================================================
# A simple enemy that moves in a straight line and damages the player on contact.
# Spawned from screen edges, moves across screen, and is freed when off-screen.
# ==============================================================================
extends Area2D

## Emitted when this creep touches the player
signal hit_player

# ------------------------------------------------------------------------------
# MOVEMENT
# ------------------------------------------------------------------------------
## Direction the creep moves in (set by spawner)
var direction: Vector2 = Vector2.RIGHT
## Speed in pixels per second (set by spawner based on difficulty)
var speed: float = 100.0

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Connect to body_entered for player collision detection
	body_entered.connect(_on_body_entered)
	
	# Connect to VisibleOnScreenNotifier2D for cleanup
	var notifier := $VisibleOnScreenNotifier2D
	if notifier:
		notifier.screen_exited.connect(_on_screen_exited)
	
	# Randomize creep appearance
	var sprite := $AnimatedSprite2D
	if sprite:
		var creep_types := ["red", "purple", "green"]
		sprite.animation = creep_types[randi() % creep_types.size()]
	
	# Fade in animation
	modulate = Color(1, 1, 1, 0)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)

func _process(delta: float) -> void:
	# Move in the set direction (frame-independent)
	position += direction * speed * delta

# ==============================================================================
# INITIALIZATION
# ==============================================================================

## Sets up the creep's movement parameters
## @param dir: Normalized direction vector
## @param spd: Speed in pixels per second
func setup(dir: Vector2, spd: float) -> void:
	direction = dir.normalized()
	speed = spd
	
	# Rotate sprite to face movement direction
	rotation = direction.angle()

# ==============================================================================
# COLLISION HANDLING
# ==============================================================================

## Called when a physics body enters the creep's area
func _on_body_entered(body: Node2D) -> void:
	# Check if it's the player
	if body.is_in_group("player") or body.name == "Player":
		hit_player.emit()
		# Notify the player of the collision
		if body.has_method("on_creep_collision"):
			body.on_creep_collision()
		# Don't queue_free here - let the player handle if shield protects

## Called when creep exits the visible screen area
func _on_screen_exited() -> void:
	# Clean up to prevent memory leaks
	queue_free()

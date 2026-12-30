extends CharacterBody2D

@export var run_speed: float = 150.0  # Auto-run speed

var is_stopped: bool = false  # Flag to stop player at doors

func _ready():
	pass

func _physics_process(_delta):
	if is_stopped:
		velocity.x = 0
	else:
		# Auto-run forward (to the right)
		velocity.x = run_speed
	
	# Move the player
	move_and_slide()

# Call this to stop the player (when at a door)
func stop_running():
	is_stopped = true

# Call this to resume running (after door opens)
func resume_running():
	is_stopped = false

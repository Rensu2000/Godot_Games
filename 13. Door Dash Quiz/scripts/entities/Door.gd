extends Area2D

signal player_reached_door

var player_ref = null
var is_open: bool = false

func _ready():
	# Connect signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func set_player_reference(player):
	player_ref = player

func _on_body_entered(body):
	if body == player_ref and not is_open:
		emit_signal("player_reached_door")

func _on_body_exited(_body):
	pass  # No action needed when player exits

# Open the door (called when answer is correct)
func open_door():
	is_open = true
	# Hide the door or play animation
	visible = false
	# Disable collision
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

# Reset door state
func reset_door():
	is_open = false
	visible = true
	monitoring = true
	monitorable = true

# ==============================================================================
# SHIELD ITEM (POWER-UP)
# ==============================================================================
# A collectible item that grants the player a one-hit shield.
# Spawns randomly on the play field and waits to be picked up.
# ==============================================================================
extends Area2D

## Emitted when the player picks up this shield
signal picked_up

# Particle effect scene
var sparkle_effect_scene := preload("res://scenes/sparkle_effect.tscn")

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Connect to body_entered for pickup detection
	body_entered.connect(_on_body_entered)

# ==============================================================================
# PICKUP HANDLING
# ==============================================================================

## Called when a physics body enters the shield's area
func _on_body_entered(body: Node2D) -> void:
	# Check if it's the player
	if body.is_in_group("player") or body.name == "Player":
		# Activate shield in GameManager
		GameManager.activate_shield()
		
		# Spawn sparkle effect
		var sparkle := sparkle_effect_scene.instantiate()
		get_parent().add_child(sparkle)
		sparkle.global_position = global_position
		sparkle.emitting = true
		
		picked_up.emit()
		
		# Remove this pickup from the scene
		queue_free()

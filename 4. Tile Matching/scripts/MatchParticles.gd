extends Node2D

# MatchParticles - Particle effect for successful matches

@onready var particles: CPUParticles2D = $CPUParticles2D

func _ready():
	# Auto-cleanup after animation
	await get_tree().create_timer(2.0).timeout
	queue_free()

func emit_at_position(pos: Vector2):
	global_position = pos
	particles.emitting = true

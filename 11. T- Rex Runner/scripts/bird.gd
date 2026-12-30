# bird.gd - Flying bird obstacle with sine wave movement
extends Area2D

signal hit_player

var is_active: bool = false
var speed: float = 0.0
var base_y: float = 0.0
var time_offset: float = 0.0
var elapsed_time: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	deactivate()

func _physics_process(delta: float) -> void:
	if not is_active:
		return
	
	elapsed_time += delta
	
	# Move left
	global_position.x -= speed * delta
	
	# Sine wave vertical movement
	var wave = sin((elapsed_time + time_offset) * Settings.BIRD_WAVE_SPEED) * Settings.BIRD_WAVE_AMPLITUDE
	global_position.y = base_y + wave
	
	# Check if off screen
	if global_position.x < -Settings.DESPAWN_DISTANCE:
		deactivate()

func activate(pos: Vector2, run_speed: float, height_offset: float = 0.0) -> void:
	"""Activate bird at given position with vertical sine wave."""
	global_position = pos
	base_y = pos.y + height_offset
	speed = run_speed
	time_offset = randf() * TAU  # Random phase offset
	elapsed_time = 0.0
	is_active = true
	visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	
	# Play flap animation
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("flap")

func deactivate() -> void:
	"""Return bird to pool."""
	is_active = false
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	global_position = Vector2(-1000, -1000)

func _on_body_entered(body: Node2D) -> void:
	if not is_active:
		return
	
	if body.is_in_group("player"):
		hit_player.emit()

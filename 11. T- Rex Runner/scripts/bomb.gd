# bomb.gd - Ground bomb obstacle
extends Area2D

signal hit_player

var is_active: bool = false
var speed: float = 0.0
var is_exploding: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	deactivate()

func _physics_process(delta: float) -> void:
	if not is_active or is_exploding:
		return
	
	# Move left (world scrolls past player)
	global_position.x -= speed * delta
	
	# Check if off screen (behind camera)
	if global_position.x < -Settings.DESPAWN_DISTANCE:
		deactivate()

func activate(pos: Vector2, run_speed: float) -> void:
	"""Activate bomb at given position with current run speed."""
	global_position = pos
	speed = run_speed
	is_active = true
	is_exploding = false
	visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	
	# Reset visual state
	if has_node("Sprite2D"):
		$Sprite2D.modulate = Color.WHITE
		$Sprite2D.scale = Vector2(0.20, 0.20)
	
	# Hide explosion particles initially
	if has_node("ExplosionParticles"):
		$ExplosionParticles.emitting = false

func deactivate() -> void:
	"""Return bomb to pool."""
	is_active = false
	is_exploding = false
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	global_position = Vector2(-1000, -1000)

func _on_body_entered(body: Node2D) -> void:
	if not is_active or is_exploding:
		return
	
	if body.is_in_group("player"):
		explode()

func explode() -> void:
	"""Play explosion effect when hitting the player."""
	is_exploding = true
	
	# Disable collision immediately
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Start explosion particles if available
	if has_node("ExplosionParticles"):
		$ExplosionParticles.emitting = true
	
	# Explosion animation: flash and scale up
	if has_node("Sprite2D"):
		var tween = create_tween()
		tween.set_parallel(true)
		
		# Flash red/orange
		tween.tween_property($Sprite2D, "modulate", Color(1.5, 0.8, 0.2), 0.05)
		# Scale up rapidly
		tween.tween_property($Sprite2D, "scale", Vector2(0.4, 0.4), 0.1)
		
		tween.set_parallel(false)
		# Flash white
		tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.05)
		# Fade out and expand
		tween.tween_property($Sprite2D, "modulate:a", 0.0, 0.15)
		tween.parallel().tween_property($Sprite2D, "scale", Vector2(0.6, 0.6), 0.15)
		
		tween.tween_callback(_finish_explosion)
	else:
		# No sprite, just finish immediately
		_finish_explosion()

func _finish_explosion() -> void:
	"""Called after explosion animation completes."""
	hit_player.emit()
	deactivate()

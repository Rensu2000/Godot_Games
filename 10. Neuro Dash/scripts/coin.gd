extends Area2D
## Collectible coin script
## Handles collection and pooling

signal collected

# Reference to the pool for returning
var _pool: Node = null

# Track if coin is active
var _is_active: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	# Start spin animation if available
	if has_node("AnimationPlayer"):
		$AnimationPlayer.play("spin")


func _process(_delta: float) -> void:
	if not _is_active:
		return
	
	# Check if off-screen to the left (player has passed)
	var player = get_tree().get_first_node_in_group("player")
	if player and global_position.x < player.global_position.x - Settings.DESPAWN_OFFSET:
		deactivate()


func _on_body_entered(body: Node2D) -> void:
	if not _is_active:
		return
	
	if body.is_in_group("player"):
		collected.emit()
		if body.has_method("collect_coin"):
			body.collect_coin()
		
		# Play collect effect
		_play_collect_effect()
		deactivate()


func _play_collect_effect() -> void:
	# Play sound if available
	if has_node("CollectSound"):
		# Create a temporary audio player since we're deactivating
		var sound = $CollectSound.duplicate()
		get_tree().current_scene.add_child(sound)
		sound.play()
		sound.finished.connect(sound.queue_free)
	
	# Trigger particles if available
	if has_node("CollectParticles"):
		var particles = $CollectParticles.duplicate()
		particles.global_position = global_position
		get_tree().current_scene.add_child(particles)
		particles.emitting = true
		# Auto-cleanup after emission
		get_tree().create_timer(1.0).timeout.connect(particles.queue_free)


## Activate the coin at a position
func activate(pos: Vector2, pool: Node = null) -> void:
	_pool = pool
	global_position = pos
	_is_active = true
	visible = true
	monitoring = true
	monitorable = true


## Deactivate and return to pool
func deactivate() -> void:
	_is_active = false
	visible = false
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	global_position = Vector2(-1000, -1000)
	
	if _pool and _pool.has_method("release_object"):
		_pool.release_object(self, "coin")

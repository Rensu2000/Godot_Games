extends StaticBody2D
## Block obstacle that player can stand on top of
## Kills player if they hit the side

signal hit_player

# Reference to the pool for returning
var _pool: Node = null
var _obstacle_type: String = "block"

# Track if obstacle is active
var _is_active: bool = false

@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	if hitbox:
		hitbox.body_entered.connect(_on_hitbox_body_entered)
	else:
		push_error("Block: Hitbox not found!")


func _process(_delta: float) -> void:
	if not _is_active:
		return
	
	# Check if off-screen to the left (player has passed)
	var player = get_tree().get_first_node_in_group("player")
	if player and global_position.x < player.global_position.x - Settings.DESPAWN_OFFSET:
		deactivate()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if not _is_active:
		return
	
	if body.is_in_group("player"):
		# Get player position
		var player_bottom_y = body.global_position.y  # Player's feet
		var block_top_y = global_position.y - 48  # Top of block surface
		
		# Calculate vertical distance from player feet to block top
		var distance_from_top = player_bottom_y - block_top_y
		
		# Player is safe ONLY if they're on top of the block (within 20 pixels of top surface)
		# Otherwise, they're hitting from the side or below
		if distance_from_top > 20:
			hit_player.emit()
			if body.has_method("die"):
				body.die()


## Activate the obstacle at a position
func activate(pos: Vector2, pool: Node = null, type: String = "block") -> void:
	_pool = pool
	_obstacle_type = type
	global_position = pos
	_is_active = true
	visible = true
	
	# Enable collisions
	$CollisionShape2D.disabled = false
	
	# Forcefully enable hitbox monitoring and set mask to detect all layers
	hitbox.collision_mask = 0b11111111111111111111111111111111  # All 32 layers
	hitbox.monitoring = true
	hitbox.monitorable = true


## Deactivate and return to pool
func deactivate() -> void:
	_is_active = false
	visible = false
	
	# Disable collisions
	$CollisionShape2D.disabled = true
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)
	
	global_position = Vector2(-1000, -1000)
	
	if _pool and _pool.has_method("release_object"):
		_pool.release_object(self, _obstacle_type)

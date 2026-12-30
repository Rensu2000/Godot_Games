extends Area2D
## Base obstacle script for spikes and blocks
## Handles collision detection and pooling

signal hit_player

# Reference to the pool for returning
var _pool: Node = null
var _obstacle_type: String = ""

# Track if obstacle is active
var _is_active: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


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
		hit_player.emit()
		if body.has_method("die"):
			body.die()


## Activate the obstacle at a position
func activate(pos: Vector2, pool: Node = null, type: String = "") -> void:
	_pool = pool
	_obstacle_type = type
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
		_pool.release_object(self, _obstacle_type)

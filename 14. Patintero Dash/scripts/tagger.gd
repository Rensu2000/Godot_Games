extends CharacterBody2D

# Movement settings
const GRID_SIZE = 64
const GRID_OFFSET = Vector2(288, 100)  # Court position offset
var speed = 60.0  # Pixels per second
var base_speed = 60.0

# Tagger type
enum TaggerType { NORMAL, FAST, SMART }
var tagger_type = TaggerType.NORMAL

# Patrol settings
enum Direction { HORIZONTAL, VERTICAL }
var patrol_direction = Direction.HORIZONTAL
var move_direction = 1  # 1 for right/down, -1 for left/up

# Grid boundaries
var min_bound = 0
var max_bound = 8

# Grid position tracking
var grid_pos = Vector2.ZERO

# Smart tagger settings
var player_ref: Node2D = null
var smart_chase_timer: float = 0.0
var smart_chase_cooldown: float = 3.0

# Visual animation
var bob_offset: float = 0.0
@onready var sprite = $Sprite2D

func _ready():
	# Add to tagger group for physics collision detection
	add_to_group("tagger")
	
	grid_pos = world_to_grid(position)
	
	# Find player reference for smart taggers
	var game_scene = get_tree().get_root().get_node_or_null("GameScene")
	if game_scene:
		player_ref = game_scene.get_node_or_null("Player")

func _process(delta):
	move_along_patrol(delta)
	grid_pos = world_to_grid(position)
	
	# Visual bob animation
	animate_bob(delta)
	
	# Smart tagger logic
	if tagger_type == TaggerType.SMART:
		update_smart_behavior(delta)

func animate_bob(delta):
	# Subtle bobbing animation
	bob_offset += delta * 5.0
	if sprite:
		sprite.position.y = sin(bob_offset) * 2.0

func update_smart_behavior(delta):
	# Periodically adjust direction toward player
	smart_chase_timer += delta
	if smart_chase_timer >= smart_chase_cooldown and player_ref:
		smart_chase_timer = 0.0
		
		var player_grid = player_ref.grid_pos
		if patrol_direction == Direction.HORIZONTAL:
			# Move toward player's column
			if player_grid.x > grid_pos.x:
				move_direction = 1
			elif player_grid.x < grid_pos.x:
				move_direction = -1
		else:
			# Move toward player's row
			if player_grid.y > grid_pos.y:
				move_direction = 1
			elif player_grid.y < grid_pos.y:
				move_direction = -1

func move_along_patrol(delta):
	var movement = Vector2.ZERO
	
	if patrol_direction == Direction.HORIZONTAL:
		movement.x = move_direction * speed * delta
		
		# Check boundaries (horizontal)
		var new_x = position.x + movement.x
		var min_x = GRID_OFFSET.x + min_bound * GRID_SIZE + GRID_SIZE / 2.0
		var max_x = GRID_OFFSET.x + max_bound * GRID_SIZE + GRID_SIZE / 2.0
		if new_x <= min_x:
			position.x = min_x
			move_direction = 1
		elif new_x >= max_x:
			position.x = max_x
			move_direction = -1
		else:
			position.x = new_x
	
	else:  # VERTICAL
		movement.y = move_direction * speed * delta
		
		# Check boundaries (vertical)
		var new_y = position.y + movement.y
		var min_y = GRID_OFFSET.y + min_bound * GRID_SIZE + GRID_SIZE / 2.0
		var max_y = GRID_OFFSET.y + max_bound * GRID_SIZE + GRID_SIZE / 2.0
		if new_y <= min_y:
			position.y = min_y
			move_direction = 1
		elif new_y >= max_y:
			position.y = max_y
			move_direction = -1
		else:
			position.y = new_y

func setup(start_grid_pos: Vector2, direction: Direction, start_speed: float, bounds_min: int, bounds_max: int):
	"""Initialize tagger with position, direction, and speed"""
	grid_pos = start_grid_pos
	position = grid_to_world(start_grid_pos)
	patrol_direction = direction
	base_speed = start_speed
	speed = start_speed
	min_bound = bounds_min
	max_bound = bounds_max
	
	# Randomize starting direction
	move_direction = 1 if randf() > 0.5 else -1

func set_tagger_type(type_name: String):
	"""Set the tagger type and apply modifiers"""
	match type_name:
		"fast":
			tagger_type = TaggerType.FAST
			speed = base_speed * 1.5  # 50% faster
			# Tint the sprite red
			if sprite:
				sprite.modulate = Color(1.0, 0.6, 0.6, 1.0)
		"smart":
			tagger_type = TaggerType.SMART
			speed = base_speed * 0.9  # Slightly slower but smarter
			# Tint the sprite purple
			if sprite:
				sprite.modulate = Color(0.8, 0.6, 1.0, 1.0)
		_:
			tagger_type = TaggerType.NORMAL
			speed = base_speed

func get_grid_position() -> Vector2:
	return grid_pos

func grid_to_world(grid_position: Vector2) -> Vector2:
	return Vector2(
		GRID_OFFSET.x + grid_position.x * GRID_SIZE + GRID_SIZE / 2.0,
		GRID_OFFSET.y + grid_position.y * GRID_SIZE + GRID_SIZE / 2.0
	)

func world_to_grid(world_position: Vector2) -> Vector2:
	return Vector2(
		floor((world_position.x - GRID_OFFSET.x) / GRID_SIZE),
		floor((world_position.y - GRID_OFFSET.y) / GRID_SIZE)
	)

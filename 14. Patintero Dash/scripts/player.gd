extends CharacterBody2D

# Grid movement settings
const GRID_SIZE = 64
const MOVE_DURATION = 0.2

# Grid boundaries (9x7 grid)
const GRID_WIDTH = 9
const GRID_HEIGHT = 7

# Grid offset (court position in world)
const GRID_OFFSET = Vector2(288, 100)

# Current grid position
var grid_pos = Vector2(4, 6)  # Start at bottom center

# Movement state
var is_moving = false
var tween: Tween

# Invincibility after being tagged
var is_invincible = false
var invincibility_duration = 1.5

# Signals
signal player_tagged
signal reached_goal

# Sprite reference
@onready var sprite = $Sprite2D

func _ready():
	position = grid_to_world(grid_pos)

func _process(_delta):
	if not is_moving:
		handle_input()
	
	# Invincibility flash effect
	if is_invincible:
		var flash = sin(Time.get_ticks_msec() * 0.02) * 0.5 + 0.5
		if sprite:
			sprite.modulate.a = flash

func handle_input():
	var input_dir = Vector2.ZERO
	
	if Input.is_action_just_pressed("ui_up"):
		input_dir = Vector2(0, -1)
	elif Input.is_action_just_pressed("ui_down"):
		input_dir = Vector2(0, 1)
	elif Input.is_action_just_pressed("ui_left"):
		input_dir = Vector2(-1, 0)
	elif Input.is_action_just_pressed("ui_right"):
		input_dir = Vector2(1, 0)
	
	if input_dir != Vector2.ZERO:
		try_move(input_dir)

func try_move(direction: Vector2):
	var new_grid_pos = grid_pos + direction
	
	# Check boundaries
	if new_grid_pos.x < 0 or new_grid_pos.x >= GRID_WIDTH:
		return
	if new_grid_pos.y < 0 or new_grid_pos.y >= GRID_HEIGHT:
		return
	
	# Update grid position and move with tween
	grid_pos = new_grid_pos
	move_to_grid_position(grid_pos)
	
	# Check if player reached the goal (top row)
	if grid_pos.y == 0:
		play_victory_effect()
		reached_goal.emit()

func move_to_grid_position(target_grid_pos: Vector2):
	is_moving = true
	var target_pos = grid_to_world(target_grid_pos)
	
	# Kill existing tween if any
	if tween:
		tween.kill()
	
	# Create new tween with bounce effect
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", target_pos, MOVE_DURATION)
	tween.finished.connect(_on_move_finished)
	
	# Bounce animation on sprite
	play_move_bounce()

func play_move_bounce():
	if sprite:
		var bounce_tween = create_tween()
		bounce_tween.set_parallel(true)
		bounce_tween.tween_property(sprite, "scale", Vector2(0.35, 0.25), 0.1)
		bounce_tween.chain().tween_property(sprite, "scale", Vector2(0.3, 0.3), 0.15)

func play_victory_effect():
	if sprite:
		var victory_tween = create_tween()
		victory_tween.tween_property(sprite, "scale", Vector2(0.4, 0.4), 0.15)
		victory_tween.tween_property(sprite, "scale", Vector2(0.3, 0.3), 0.15)
		victory_tween.tween_property(sprite, "scale", Vector2(0.35, 0.35), 0.1)
		victory_tween.tween_property(sprite, "scale", Vector2(0.3, 0.3), 0.1)

func _on_move_finished():
	is_moving = false
	
	# Check for physics-based collisions with taggers
	check_tagger_collision()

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

func reset_position():
	grid_pos = Vector2(4, 6)
	position = grid_to_world(grid_pos)
	is_moving = false
	
	# Start invincibility after reset
	start_invincibility()

func start_invincibility():
	is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
	if sprite:
		sprite.modulate.a = 1.0

func check_tagger_collision():
	# Skip collision check if invincible
	if is_invincible:
		return
	
	# Use physics engine to check for overlapping bodies
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("tagger"):
			player_tagged.emit()
			return
	
	# Also check for overlaps using shape query (for when both are moving)
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()
	
	# Use a simple circle shape for overlap detection (avoids concave polygon warning)
	var shape = CircleShape2D.new()
	shape.radius = 25.0  # Approximate player radius
	query.shape = shape
	query.transform = global_transform
	query.collision_mask = 2  # Check layer 2 (taggers)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	var results = space_state.intersect_shape(query, 1)
	if results.size() > 0:
		var hit = results[0]
		if hit.collider and hit.collider.is_in_group("tagger"):
			AudioManager.play_sfx("tagged")
			player_tagged.emit()
			return

func check_collision_with_taggers(_taggers_container):
	# This function is now deprecated but kept for compatibility
	# Collision detection now happens via physics engine
	check_tagger_collision()

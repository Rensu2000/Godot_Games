extends CharacterBody2D

const INITIAL_SPEED: float = 400.0
const MAX_SPEED: float = 1000.0
const SPEED_INCREMENT: float = 20.0  # Speed increase per paddle hit
const MAX_BOUNCES: int = 4  # Max collisions per frame

var current_speed: float = INITIAL_SPEED
var direction: Vector2 = Vector2(0.7071, -0.7071)  # Default up-right
var is_launched: bool = false
var paddle_ref: Node2D = null

func _ready() -> void:
	is_launched = false
	current_speed = INITIAL_SPEED

func _physics_process(delta: float) -> void:
	if not is_launched:
		# Follow paddle
		if paddle_ref:
			global_position = paddle_ref.global_position + Vector2(0, -30)
		
		# Launch on left mouse click
		if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			launch()
		return
	
	# Move ball with multiple collision handling
	var remaining_motion = direction * current_speed * delta
	
	for i in range(MAX_BOUNCES):
		var collision = move_and_collide(remaining_motion)
		
		if not collision:
			break
		
		var collider = collision.get_collider()
		var normal = collision.get_normal()
		
		# Check if hit brick
		if collider.is_in_group("bricks"):
			collider.hit()
			direction = direction.bounce(normal)
		# Check if hit paddle - adjust angle based on hit position
		elif collider.is_in_group("paddle"):
			var paddle_center = collider.global_position.x
			var hit_offset = (global_position.x - paddle_center) / 60.0
			hit_offset = clamp(hit_offset, -0.8, 0.8)
			
			# Calculate natural bounce angle (60 to 120 degrees)
			var natural_angle_deg = lerp(60.0, 120.0, (hit_offset + 1.0) / 2.0)
			
			# Smart Bounce: Nudge angle towards nearest reachable brick
			var correction_strength = 0.4  # 40% influence
			
			var bricks = get_tree().get_nodes_in_group("bricks")
			
			# Re-doing with vector math for reliability
			var natural_dir = Vector2(cos(deg_to_rad(natural_angle_deg)), -sin(deg_to_rad(natural_angle_deg)))
			var best_dir = natural_dir
			var max_dot = cos(deg_to_rad(30)) # Look for bricks within ~30 degrees cone
			
			for brick in bricks:
				var to_brick = (brick.global_position - global_position).normalized()
				if to_brick.y < 0: # Above ball
					var dot = natural_dir.dot(to_brick)
					if dot > max_dot:
						max_dot = dot
						best_dir = to_brick
			
			# Blend natural direction with best target direction
			direction = natural_dir.lerp(best_dir, correction_strength).normalized()
			
			# Increase speed on paddle hit
			current_speed = min(current_speed + SPEED_INCREMENT, MAX_SPEED)
		else:
			# Wall bounce
			direction = direction.bounce(normal)
		
		# Ensure direction is normalized
		direction = direction.normalized()
		
		# Enforce minimum 45-degree angle (prevent shallow bounces)
		var angle_from_horizontal = abs(atan2(direction.y, direction.x))
		var min_angle = PI / 4.0  # 45 degrees
		
		if angle_from_horizontal < min_angle:
			# Adjust to minimum angle while preserving horizontal direction
			var sign_x = sign(direction.x) if direction.x != 0 else 1
			# For paddle bounces, always go upward; for other bounces preserve direction
			var should_go_up = direction.y < 0  # Already moving up?
			var sign_y = -1 if should_go_up else 1
			direction = Vector2(sign_x * cos(min_angle), sign_y * sin(min_angle)).normalized()


		# Calculate remaining motion after bounce
		remaining_motion = direction * current_speed * delta * (1.0 - collision.get_travel().length() / remaining_motion.length()) if remaining_motion.length() > 0 else Vector2.ZERO
		
		# Small position adjustment to prevent getting stuck
		global_position += normal * 0.5
	
	# Safety: ensure ball is always moving
	if direction.length() < 0.5:
		direction = Vector2(0.7071, -0.7071)
	
	# Check if ball fell below screen
	if global_position.y > get_viewport_rect().size.y + 50 and is_launched:
		is_launched = false  # Stop checking
		velocity = Vector2.ZERO
		GameManager.on_ball_lost()

func launch() -> void:
	is_launched = true
	current_speed = INITIAL_SPEED  # Reset speed on launch
	direction = Vector2(0.7071, -0.7071)  # Up-right diagonal
	
	# Notify parent to hide launch hint
	var parent = get_parent()
	if parent and parent.has_node("CanvasLayer/UI"):
		parent.get_node("CanvasLayer/UI").hide_hint()

func attach_to_paddle(paddle: Node2D) -> void:
	paddle_ref = paddle
	is_launched = false

func reset() -> void:
	is_launched = false
	direction = Vector2.ZERO

extends Node2D

@onready var ui = $CanvasLayer/UI
@onready var paddle = $Paddle
@onready var ball = $Ball
@onready var brick_container = $BrickContainer
@onready var effects_container = $EffectsContainer

const BRICK_SCENE = preload("res://scenes/brick.tscn")
const FLOATING_TEXT_SCENE = preload("res://scenes/floating_text.tscn")
const BRICK_PARTICLES_SCENE = preload("res://scenes/brick_particles.tscn")

# Preload brick sprites
const BRICK_RED = preload("res://assets/sprites/brick_red.png")
const BRICK_BLUE = preload("res://assets/sprites/brick_blue.png")
const BRICK_GREEN = preload("res://assets/sprites/brick_green.png")
const BRICK_YELLOW = preload("res://assets/sprites/brick_yellow.png")
const BRICK_PURPLE = preload("res://assets/sprites/brick_purple.png")

# Brick grid settings
const BRICK_ROWS: int = 3
const BRICK_COLS: int = 10
const BRICK_WIDTH: float = 100.0
const BRICK_HEIGHT: float = 30.0
const BRICK_SPACING: float = 5.0
const GRID_START_X: float = 90.0
const GRID_START_Y: float = 80.0

# Brick sprites for each row
var brick_textures: Array[Texture2D] = [
	BRICK_RED,
	BRICK_YELLOW,
	BRICK_GREEN,
	BRICK_BLUE,
	BRICK_PURPLE
]

# Screen shake
var shake_amount: float = 0.0
var shake_decay: float = 8.0
var original_position: Vector2

func _ready() -> void:
	original_position = position
	GameManager.reset_game()
	spawn_bricks()
	
	# Attach ball to paddle
	ball.attach_to_paddle(paddle)
	
	# Connect signals
	GameManager.game_won.connect(_on_game_won)
	GameManager.ball_lost.connect(_on_ball_lost)
	GameManager.game_over.connect(_on_game_over)
	GameManager.brick_destroyed.connect(_on_brick_destroyed)

func _process(delta: float) -> void:
	# Screen shake
	if shake_amount > 0:
		position = original_position + Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		shake_amount = max(0, shake_amount - shake_decay * delta)
	else:
		position = original_position

func spawn_bricks() -> void:
	var brick_count = 0
	
	for row in range(BRICK_ROWS):
		for col in range(BRICK_COLS):
			var brick = BRICK_SCENE.instantiate()
			
			var x = GRID_START_X + col * (BRICK_WIDTH + BRICK_SPACING)
			var y = GRID_START_Y + row * (BRICK_HEIGHT + BRICK_SPACING)
			
			brick.position = Vector2(x, y)
			brick.brick_texture = brick_textures[row % brick_textures.size()]
			
			# Set texture on Sprite2D
			var sprite = brick.get_node("Sprite2D")
			if sprite:
				sprite.texture = brick_textures[row % brick_textures.size()]
				
				# Make green bricks bigger
				if brick_textures[row % brick_textures.size()] == BRICK_GREEN:
					sprite.scale = Vector2(0.27, 0.25)
			
			brick_container.add_child(brick)
			brick_count += 1
	
	GameManager.set_brick_count(brick_count)

func _on_brick_destroyed(brick_position: Vector2, points: int) -> void:
	# Screen shake
	shake_amount = 3.0
	
	# Spawn floating text
	var floating_text = FLOATING_TEXT_SCENE.instantiate()
	floating_text.position = brick_position
	var multiplier_text = ""
	if GameManager.combo_multiplier > 1.0:
		multiplier_text = " (" + str(GameManager.combo_multiplier) + "x)"
	floating_text.setup("+" + str(points) + multiplier_text, Color(1, 0.9, 0.3))
	effects_container.add_child(floating_text)
	
	# Spawn particles
	var particles = BRICK_PARTICLES_SCENE.instantiate()
	particles.position = brick_position
	particles.emitting = true
	effects_container.add_child(particles)
	
	# Clean up particles after they're done
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(particles):
		particles.queue_free()

func screen_shake(amount: float = 5.0) -> void:
	shake_amount = amount

func _on_game_won() -> void:
	GameManager.save_high_score()
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scenes/win_screen.tscn")

func _on_ball_lost() -> void:
	# Respawn ball on paddle
	await get_tree().create_timer(0.5).timeout
	ball.reset()
	ball.attach_to_paddle(paddle)
	ui.show_hint(true)

func _on_game_over() -> void:
	GameManager.save_high_score()
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scenes/lose_screen.tscn")

# GameManager.gd
# Main game controller - handles spawning, scoring, difficulty, and game state
extends Node2D

# Scene references
@export var obstacle_scene: PackedScene
@export var cactus_texture: Texture2D
@export var rock_texture: Texture2D

# Node references
@onready var player: CharacterBody2D = $Player
@onready var ground: Node2D = $Ground
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_timer: Timer = $ScoreTimer
@onready var parallax_bg: ParallaxBackground = $ParallaxBackground

# UI references
@onready var score_label: Label = $UI/ScoreLabel
@onready var title_label: Label = $UI/TitleLabel
@onready var start_prompt: Label = $UI/StartPrompt
@onready var game_over_ui: Control = $UI/GameOverUI
@onready var final_score_label: Label = $UI/GameOverUI/VBoxContainer/FinalScoreLabel
@onready var high_score_label: Label = $UI/GameOverUI/VBoxContainer/HighScoreLabel
@onready var restart_prompt: Label = $UI/GameOverUI/VBoxContainer/RestartPrompt

# Game constants
const INITIAL_SPEED: float = 400.0
const MAX_SPEED: float = 1000.0
const SPEED_INCREMENT: float = 10.0
const INITIAL_SPAWN_TIME: float = 2.0
const MIN_SPAWN_TIME: float = 0.8
const SPAWN_TIME_DECREMENT: float = 0.05
const HIGH_SCORE_FILE: String = "user://highscore.save"

# Game state
var score: int = 0
var high_score: int = 0
var current_speed: float = INITIAL_SPEED
var current_spawn_time: float = INITIAL_SPAWN_TIME
var is_game_over: bool = false
var is_game_started: bool = false

func _ready() -> void:
	# Load high score from file
	_load_high_score()
	
	# Connect signals
	if player:
		player.hit.connect(_on_player_hit)
	
	# Setup timers
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	score_timer.timeout.connect(_on_score_timer_timeout)
	
	# Initial UI state
	_update_score_display()
	game_over_ui.visible = false
	title_label.visible = true
	
	# Wait for first input to start
	set_process(true)

func _process(delta: float) -> void:
	# Start game on first jump
	if not is_game_started and Input.is_action_just_pressed("jump"):
		_start_game()
	
	# Handle restart
	if is_game_over and Input.is_action_just_pressed("restart"):
		_restart_game()
	
	# Update parallax scroll (if game is running)
	if is_game_started and not is_game_over and parallax_bg:
		for layer in parallax_bg.get_children():
			if layer is ParallaxLayer:
				layer.motion_offset.x -= current_speed * delta * 0.5

## Start the game
func _start_game() -> void:
	is_game_started = true
	is_game_over = false
	title_label.visible = false
	start_prompt.visible = false
	
	# Start timers
	spawn_timer.wait_time = current_spawn_time
	spawn_timer.start()
	score_timer.start()
	
	# Start ground scrolling
	if ground:
		ground.start()

## Handle player death
func _on_player_hit() -> void:
	is_game_over = true
	
	# Stop timers
	spawn_timer.stop()
	score_timer.stop()
	
	# Stop ground scrolling
	if ground:
		ground.stop()
	
	# Stop all obstacles
	for obstacle in get_tree().get_nodes_in_group("obstacles"):
		if obstacle.has_method("set_physics_process"):
			obstacle.set_physics_process(false)
	
	# Update high score
	if score > high_score:
		high_score = score
		_save_high_score()
	
	# Show game over UI
	_show_game_over()

## Spawn a new obstacle
func _on_spawn_timer_timeout() -> void:
	if is_game_over or not is_game_started:
		return
	
	if obstacle_scene:
		var obstacle = obstacle_scene.instantiate()
		
		# Random obstacle type
		var is_cactus = randf() > 0.4  # 60% cactus, 40% rock
		
		# Set texture based on type
		var sprite = obstacle.get_node_or_null("Sprite2D")
		if sprite:
			if is_cactus and cactus_texture:
				sprite.texture = cactus_texture
			elif rock_texture:
				sprite.texture = rock_texture
		
		# Position obstacle at spawn point (right side of screen)
		obstacle.position = Vector2(1400, 540)  # Adjust Y based on ground level
		obstacle.speed = current_speed
		obstacle.add_to_group("obstacles")
		
		add_child(obstacle)
	
	# Increase difficulty
	_increase_difficulty()
	
	# Restart timer with potentially new wait time
	spawn_timer.wait_time = current_spawn_time
	spawn_timer.start()

## Increase score over time
func _on_score_timer_timeout() -> void:
	if not is_game_over and is_game_started:
		score += 1
		_update_score_display()

## Increase game difficulty
func _increase_difficulty() -> void:
	# Increase speed
	if current_speed < MAX_SPEED:
		current_speed += SPEED_INCREMENT
		if ground:
			ground.set_speed(current_speed)
	
	# Decrease spawn time (more frequent obstacles)
	if current_spawn_time > MIN_SPAWN_TIME:
		current_spawn_time -= SPAWN_TIME_DECREMENT
		current_spawn_time = max(current_spawn_time, MIN_SPAWN_TIME)

## Update the score display
func _update_score_display() -> void:
	if score_label:
		score_label.text = "Score: %d" % score

## Show game over UI
func _show_game_over() -> void:
	game_over_ui.visible = true
	if final_score_label:
		final_score_label.text = "Score: %d" % score
	if high_score_label:
		high_score_label.text = "High Score: %d" % high_score
	if restart_prompt:
		restart_prompt.text = "Press R to Restart"

## Restart the game
func _restart_game() -> void:
	# Reset game state
	score = 0
	current_speed = INITIAL_SPEED
	current_spawn_time = INITIAL_SPAWN_TIME
	is_game_over = false
	is_game_started = false
	
	# Clear obstacles
	for obstacle in get_tree().get_nodes_in_group("obstacles"):
		obstacle.queue_free()
	
	# Reset player
	if player:
		player.reset()
	
	# Reset ground
	if ground:
		ground.set_speed(current_speed)
	
	# Reset UI
	_update_score_display()
	game_over_ui.visible = false
	title_label.visible = true
	start_prompt.visible = true
	
	# Reset parallax position
	if parallax_bg:
		for layer in parallax_bg.get_children():
			if layer is ParallaxLayer:
				layer.motion_offset = Vector2.ZERO

## Load high score from file
func _load_high_score() -> void:
	if FileAccess.file_exists(HIGH_SCORE_FILE):
		var file = FileAccess.open(HIGH_SCORE_FILE, FileAccess.READ)
		if file:
			high_score = file.get_32()
			file.close()

## Save high score to file
func _save_high_score() -> void:
	var file = FileAccess.open(HIGH_SCORE_FILE, FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.close()

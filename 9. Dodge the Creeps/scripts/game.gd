# ==============================================================================
# GAME SCENE CONTROLLER
# ==============================================================================
# Main gameplay controller. Handles spawning, difficulty scaling, score timing,
# and game over detection.
# ==============================================================================
extends Node2D

# Scene references for spawning
@export var creep_scene: PackedScene
@export var shield_scene: PackedScene

# Particle effect scenes
var explosion_effect_scene := preload("res://scenes/explosion_effect.tscn")

# Node references
@onready var player: CharacterBody2D = $Player
@onready var creep_spawner: Node2D = $CreepSpawner
@onready var item_spawner: Node2D = $ItemSpawner
@onready var hud: CanvasLayer = $HUD
@onready var creep_spawn_timer: Timer = $CreepSpawnTimer
@onready var item_spawn_timer: Timer = $ItemSpawnTimer
@onready var score_timer: Timer = $ScoreTimer
@onready var difficulty_timer: Timer = $DifficultyTimer
@onready var camera: Camera2D = $Camera2D
@onready var pause_menu: CanvasLayer = $PauseMenu

# Screen dimensions for spawn calculations
var screen_size: Vector2

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	screen_size = get_viewport_rect().size
	
	# Load scene references if not set
	if not creep_scene:
		creep_scene = preload("res://scenes/creep.tscn")
	if not shield_scene:
		shield_scene = preload("res://scenes/shield_item.tscn")
	
	# Connect player signals
	player.hit.connect(_on_player_hit)
	player.shield_consumed.connect(_on_shield_consumed)
	
	# Connect timer signals
	creep_spawn_timer.timeout.connect(_on_creep_spawn_timer_timeout)
	item_spawn_timer.timeout.connect(_on_item_spawn_timer_timeout)
	score_timer.timeout.connect(_on_score_timer_timeout)
	difficulty_timer.timeout.connect(_on_difficulty_timer_timeout)
	
	# Start the game
	_start_game()

## Initializes and starts the game
func _start_game() -> void:
	# Reset game state in GameManager
	GameManager.start_game()
	
	# Position player in center
	player.position = screen_size / 2
	
	# Configure timers with initial values
	creep_spawn_timer.wait_time = GameManager.current_spawn_interval
	item_spawn_timer.wait_time = GameManager.SHIELD_SPAWN_INTERVAL
	score_timer.wait_time = 1.0  # Score ticks every second
	difficulty_timer.wait_time = GameManager.DIFFICULTY_INTERVAL
	
	# Start all timers
	creep_spawn_timer.start()
	item_spawn_timer.start()
	score_timer.start()
	difficulty_timer.start()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # Escape key
		toggle_pause()

func toggle_pause() -> void:
	if not GameManager.is_game_running:
		return
	
	get_tree().paused = not get_tree().paused
	
	if get_tree().paused:
		pause_menu.show()
	else:
		pause_menu.hide()

# ==============================================================================
# SPAWNING METHODS
# ==============================================================================

## Spawns a creep at the edge of the screen
func spawn_creep() -> void:
	var creep := creep_scene.instantiate()
	
	# Choose random spawn position on screen edge
	var spawn_pos: Vector2
	var direction: Vector2
	
	# Pick a random edge (0=top, 1=bottom, 2=left, 3=right)
	var edge := randi() % 4
	
	match edge:
		0:  # Top
			spawn_pos = Vector2(randf_range(0, screen_size.x), -20)
			direction = Vector2(randf_range(-0.5, 0.5), 1).normalized()
		1:  # Bottom
			spawn_pos = Vector2(randf_range(0, screen_size.x), screen_size.y + 20)
			direction = Vector2(randf_range(-0.5, 0.5), -1).normalized()
		2:  # Left
			spawn_pos = Vector2(-20, randf_range(0, screen_size.y))
			direction = Vector2(1, randf_range(-0.5, 0.5)).normalized()
		3:  # Right
			spawn_pos = Vector2(screen_size.x + 20, randf_range(0, screen_size.y))
			direction = Vector2(-1, randf_range(-0.5, 0.5)).normalized()
	
	creep.position = spawn_pos
	creep.setup(direction, GameManager.current_creep_speed)
	
	# Add creep to the spawner node
	creep_spawner.add_child(creep)

## Spawns a shield item at a random position
func spawn_shield() -> void:
	# Don't spawn if player already has shield
	if GameManager.has_shield:
		return
	
	var shield := shield_scene.instantiate()
	
	# Random position with padding from edges
	var padding := 50.0
	shield.position = Vector2(
		randf_range(padding, screen_size.x - padding),
		randf_range(padding, screen_size.y - padding)
	)
	
	# Add shield to the spawner node
	item_spawner.add_child(shield)

# ==============================================================================
# TIMER CALLBACKS
# ==============================================================================

func _on_creep_spawn_timer_timeout() -> void:
	# Spawn multiple creeps at higher difficulties
	var creeps_to_spawn := 1 + (GameManager.current_difficulty_level / 2)
	for i in range(creeps_to_spawn):
		spawn_creep()
	# Update timer to current spawn interval (may have changed due to difficulty)
	creep_spawn_timer.wait_time = GameManager.current_spawn_interval

func _on_item_spawn_timer_timeout() -> void:
	spawn_shield()

func _on_score_timer_timeout() -> void:
	# Score increases faster at higher difficulty
	var score_increment := 1 + (GameManager.current_difficulty_level / 3)
	GameManager.add_score(score_increment)

func _on_difficulty_timer_timeout() -> void:
	# Increase difficulty
	GameManager.increase_difficulty()

# ==============================================================================
# PLAYER EVENT CALLBACKS
# ==============================================================================

func _on_player_hit() -> void:
	# Spawn explosion effect at player position
	var explosion := explosion_effect_scene.instantiate()
	add_child(explosion)
	explosion.global_position = player.global_position
	explosion.emitting = true
	
	# Camera shake
	shake_camera()
	
	# Check if player has any lives left (GameManager handles this now)
	if GameManager.current_lives <= 0:
		_game_over()

func _on_shield_consumed() -> void:
	# Shield absorbed a hit - could add visual/audio feedback here
	pass

# ==============================================================================
# GAME FLOW METHODS
# ==============================================================================

## Camera shake effect
func shake_camera() -> void:
	var shake_amount := 10.0
	var shake_duration := 0.3
	
	var tween := create_tween()
	for i in range(8):
		var offset := Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		tween.tween_property(camera, "offset", offset, shake_duration / 8.0)
	tween.tween_property(camera, "offset", Vector2.ZERO, shake_duration / 8.0)

## Ends the game and shows game over screen
func _game_over() -> void:
	# Stop all timers
	creep_spawn_timer.stop()
	item_spawn_timer.stop()
	score_timer.stop()
	difficulty_timer.stop()
	
	# End game in GameManager (saves high score)
	GameManager.end_game()
	
	# Show game over screen
	var game_over_scene := preload("res://scenes/game_over.tscn")
	var game_over := game_over_scene.instantiate()
	add_child(game_over)
	
	# Disable player
	player.set_physics_process(false)

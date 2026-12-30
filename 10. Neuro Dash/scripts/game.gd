extends Node2D
## Main game controller
## Manages game state, scoring, difficulty scaling, and scene transitions

signal score_updated(score: int)
signal coins_updated(coins: int)
signal speed_updated(speed: float)
signal game_over

# Game state
var score: int = 0
var coins_collected: int = 0
var distance_traveled: float = 0.0
var elapsed_time: float = 0.0
var current_speed: float = Settings.RUN_SPEED_START

var _is_game_running: bool = false
var _is_paused: bool = false

# Node references
@onready var player: CharacterBody2D = $Player
@onready var spawner: Node2D = $ObstacleSpawner
@onready var pool: Node = $ObstaclePool
@onready var camera: Camera2D = $Camera2D
@onready var floor_body: StaticBody2D = $Floor
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var game_over_screen: CanvasLayer = $GameOver
@onready var difficulty_timer: Timer = $DifficultyTimer


func _ready() -> void:
	# Connect player signals
	player.died.connect(_on_player_died)
	player.coin_collected.connect(_on_coin_collected)
	
	# Connect difficulty timer
	difficulty_timer.timeout.connect(_on_difficulty_timer_timeout)
	
	# Hide overlays
	pause_menu.visible = false
	game_over_screen.visible = false
	
	# Start the game
	_start_game()


func _process(delta: float) -> void:
	if not _is_game_running or _is_paused:
		return
	
	# Track time and distance
	elapsed_time += delta
	distance_traveled = player.global_position.x - Settings.PLAYER_START_X
	
	# Increase speed over time
	current_speed = player.run_speed
	player.increase_speed(Settings.SPEED_INCREASE_PER_SECOND * delta)
	
	# Update score based on distance
	_update_score()
	
	# Camera follows player
	camera.global_position.x = player.global_position.x + 300
	
	# Floor follows player (so player never runs off the edge)
	floor_body.global_position.x = player.global_position.x
	
	# Check for pause input
	if Input.is_action_just_pressed("ui_pause"):
		_toggle_pause()


func _start_game() -> void:
	# Reset state
	score = 0
	coins_collected = 0
	distance_traveled = 0.0
	elapsed_time = 0.0
	current_speed = Settings.RUN_SPEED_START
	
	# Reset player
	player.reset_player()
	
	# Reset and start spawner
	spawner.reset_spawner()
	spawner.start_spawning()
	
	# Release all pooled objects
	pool.release_all()
	
	# Start difficulty timer
	difficulty_timer.wait_time = Settings.DIFFICULTY_INTERVAL
	difficulty_timer.start()
	
	# Reset camera position
	camera.global_position = Vector2(Settings.PLAYER_START_X + 300, 360)
	
	_is_game_running = true
	_is_paused = false
	
	# Update HUD
	score_updated.emit(score)
	coins_updated.emit(coins_collected)
	speed_updated.emit(current_speed)


func _update_score() -> void:
	var distance_score = int(distance_traveled * Settings.DISTANCE_MULTIPLIER)
	var coin_score = coins_collected * Settings.COIN_VALUE
	var new_score = distance_score + coin_score
	
	if new_score != score:
		score = new_score
		score_updated.emit(score)


func _on_coin_collected() -> void:
	coins_collected += 1
	coins_updated.emit(coins_collected)
	_update_score()


func _on_player_died() -> void:
	_is_game_running = false
	
	# Stop spawning
	spawner.stop_spawning()
	difficulty_timer.stop()
	
	# Save high score
	SaveManager.save_highscore(score)
	
	# Show game over screen
	game_over_screen.show_game_over(score, SaveManager.load_highscore())
	game_over.emit()


func _on_difficulty_timer_timeout() -> void:
	spawner.increase_difficulty()
	speed_updated.emit(current_speed)


func _toggle_pause() -> void:
	_is_paused = not _is_paused
	pause_menu.visible = _is_paused
	get_tree().paused = _is_paused


## Called by pause menu to resume
func resume_game() -> void:
	_is_paused = false
	pause_menu.visible = false
	get_tree().paused = false


## Called by pause menu or game over to restart
func restart_game() -> void:
	get_tree().paused = false
	pause_menu.visible = false
	game_over_screen.visible = false
	_start_game()


## Called to return to main menu
func go_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

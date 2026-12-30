# ==============================================================================
# GAME MANAGER (Autoload Singleton)
# ==============================================================================
# Global game state manager. Registered as autoload "GameManager".
# Manages score, high score, shield state, and scene transitions.
# ==============================================================================
extends Node

## Emitted when the game starts
signal game_started
## Emitted when game ends (player dies)
signal game_over
## Emitted when score changes - passes new score value
signal score_updated(new_score: int)
## Emitted when shield state changes - passes whether shield is active
signal shield_changed(has_shield: bool)
## Emitted when lives change - passes remaining lives
signal life_changed(remaining_lives: int)
## Emitted when difficulty level changes
signal difficulty_changed(level: int)

# ------------------------------------------------------------------------------
# GAME STATE VARIABLES
# ------------------------------------------------------------------------------
## Current score in the active game session
var current_score: int = 0
## Highest score ever achieved (loaded from save file)
var high_score: int = 0
## Whether the player currently has a shield
var has_shield: bool = false
## Whether the game is currently running
var is_game_running: bool = false
## Current number of lives remaining
var current_lives: int = 3
## Maximum lives
const MAX_LIVES: int = 3
## Current difficulty level (increases over time)
var current_difficulty_level: int = 1

# ------------------------------------------------------------------------------
# TUNING VALUES - Adjust these to balance the game
# ------------------------------------------------------------------------------
## Base speed for creeps (pixels per second)
const BASE_CREEP_SPEED: float = 100.0
## Speed increase per difficulty tick
const CREEP_SPEED_INCREMENT: float = 10.0
## Initial spawn interval (seconds)
const BASE_SPAWN_INTERVAL: float = 1.5
## Minimum spawn interval (seconds) - difficulty cap
const MIN_SPAWN_INTERVAL: float = 0.3
## Spawn interval decrease per difficulty tick
const SPAWN_INTERVAL_DECAY: float = 0.05
## Time between shield power-up spawns (seconds)
const SHIELD_SPAWN_INTERVAL: float = 10.0
## Time between difficulty increases (seconds)
const DIFFICULTY_INTERVAL: float = 10.0

# Current difficulty-adjusted values
var current_creep_speed: float = BASE_CREEP_SPEED
var current_spawn_interval: float = BASE_SPAWN_INTERVAL

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Load high score from save file on startup
	high_score = SaveManager.load_highscore()

# ==============================================================================
# GAME FLOW METHODS
# ==============================================================================

## Resets all game state and starts a new game
func start_game() -> void:
	current_score = 0
	has_shield = false
	is_game_running = true
	current_lives = MAX_LIVES
	current_creep_speed = BASE_CREEP_SPEED
	current_spawn_interval = BASE_SPAWN_INTERVAL
	current_difficulty_level = 1
	game_started.emit()
	score_updated.emit(current_score)
	shield_changed.emit(has_shield)
	life_changed.emit(current_lives)
	difficulty_changed.emit(current_difficulty_level)

## Ends the current game, saves high score if beaten
func end_game() -> void:
	is_game_running = false
	
	# Check for new high score
	if current_score > high_score:
		high_score = current_score
		SaveManager.save_highscore(high_score)
	
	game_over.emit()

## Adds points to the current score
func add_score(points: int) -> void:
	current_score += points
	score_updated.emit(current_score)

## Activates the shield for the player
func activate_shield() -> void:
	has_shield = true
	shield_changed.emit(true)

## Consumes the shield (after absorbing a hit)
func consume_shield() -> void:
	has_shield = false
	shield_changed.emit(false)

## Reduces player life by 1 and checks for game over
func take_damage() -> void:
	if not is_game_running:
		return
	
	current_lives -= 1
	life_changed.emit(current_lives)
	
	# Only game over when all lives are gone
	if current_lives <= 0:
		end_game()

## Increases difficulty (called by DifficultyTimer)
func increase_difficulty() -> void:
	# Increase difficulty level
	current_difficulty_level += 1
	difficulty_changed.emit(current_difficulty_level)
	
	# Increase creep speed
	current_creep_speed += CREEP_SPEED_INCREMENT
	
	# Decrease spawn interval (spawn faster)
	current_spawn_interval = max(
		current_spawn_interval - SPAWN_INTERVAL_DECAY,
		MIN_SPAWN_INTERVAL
	)

# ==============================================================================
# SCENE TRANSITION HELPERS
# ==============================================================================

## Transitions to the main menu scene
func go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

## Transitions to the game scene
func go_to_game() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

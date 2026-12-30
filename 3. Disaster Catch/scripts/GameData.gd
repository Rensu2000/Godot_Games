extends Node

## Global game data and settings

# Game Modes
enum GameMode { CLASSIC, ENDLESS }

var current_game_mode: GameMode = GameMode.CLASSIC
var target_start_level: int = 1
var last_game_score: int = 0  # Store score from last game session

func set_mode_classic():
	current_game_mode = GameMode.CLASSIC
	target_start_level = 1
	print("Game Mode set to CLASSIC")

func set_mode_endless():
	current_game_mode = GameMode.ENDLESS
	target_start_level = 5
	print("Game Mode set to ENDLESS")

extends Node

## Global game manager for persistent data and settings
## Autoload this as "GameManager" in Project Settings

## Score tracking
var current_score: int = 0
var high_score: int = 0
var combo_count: int = 0
var max_combo: int = 0

## Game stats for end screen
var items_caught: int = 0
var healthy_caught: int = 0
var junk_caught: int = 0
var powerups_collected: int = 0
var time_survived: float = 0.0

## Difficulty settings
enum Difficulty { EASY, MEDIUM, HARD }
var current_difficulty: Difficulty = Difficulty.MEDIUM

## Difficulty parameters
var difficulty_settings = {
	Difficulty.EASY: {
		"spawn_interval": 2.0,
		"min_spawn_interval": 0.8,
		"fall_speed": 150.0,
		"basket_speed": 500.0,
		"basket_width": 120.0,
		"life_gain": 12,
		"life_loss": 8
	},
	Difficulty.MEDIUM: {
		"spawn_interval": 1.5,
		"min_spawn_interval": 0.5,
		"fall_speed": 200.0,
		"basket_speed": 400.0,
		"basket_width": 100.0,
		"life_gain": 10,
		"life_loss": 10
	},
	Difficulty.HARD: {
		"spawn_interval": 1.0,
		"min_spawn_interval": 0.3,
		"fall_speed": 280.0,
		"basket_speed": 350.0,
		"basket_width": 80.0,
		"life_gain": 8,
		"life_loss": 15
	}
}

## Save file path
const SAVE_PATH = "user://highscore.save"

func _ready() -> void:
	load_high_score()

func get_difficulty_setting(key: String):
	return difficulty_settings[current_difficulty][key]

func add_score(points: int) -> void:
	current_score += int(points * (1 + combo_count / 5.0))  # Combo multiplier

func increment_combo() -> void:
	combo_count += 1
	if combo_count > max_combo:
		max_combo = combo_count

func reset_combo() -> void:
	combo_count = 0

func reset_stats() -> void:
	current_score = 0
	combo_count = 0
	max_combo = 0
	items_caught = 0
	healthy_caught = 0
	junk_caught = 0
	powerups_collected = 0
	time_survived = 0.0

func save_high_score() -> void:
	if current_score > high_score:
		high_score = current_score
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if file:
			file.store_var(high_score)
			file.close()

func load_high_score() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			high_score = file.get_var()
			file.close()

func get_star_rating() -> int:
	"""Calculate 1-3 star rating based on performance"""
	var stars = 1
	if current_score >= 500:
		stars = 2
	if current_score >= 1000 and max_combo >= 5:
		stars = 3
	return stars

func get_difficulty_name() -> String:
	match current_difficulty:
		Difficulty.EASY:
			return "Easy"
		Difficulty.MEDIUM:
			return "Medium"
		Difficulty.HARD:
			return "Hard"
	return "Medium"

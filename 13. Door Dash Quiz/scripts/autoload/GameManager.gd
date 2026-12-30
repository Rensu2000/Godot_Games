extends Node

# GameManager - Global game state and settings autoload

# Difficulty settings
enum Difficulty { EASY, MEDIUM, HARD }
var current_difficulty: Difficulty = Difficulty.MEDIUM

# Difficulty configurations
var difficulty_settings = {
	Difficulty.EASY: {
		"starting_time": 90,
		"time_bonus": 15,
		"player_speed": 120.0,
		"name": "Easy"
	},
	Difficulty.MEDIUM: {
		"starting_time": 60,
		"time_bonus": 10,
		"player_speed": 150.0,
		"name": "Medium"
	},
	Difficulty.HARD: {
		"starting_time": 45,
		"time_bonus": 5,
		"player_speed": 200.0,
		"name": "Hard"
	}
}

# High score
var high_score: int = 0

func _ready():
	load_high_score()

func get_setting(key: String):
	return difficulty_settings[current_difficulty][key]

func set_difficulty(diff: Difficulty):
	current_difficulty = diff

func load_high_score():
	var file = FileAccess.open("user://high_score.txt", FileAccess.READ)
	if file:
		high_score = int(file.get_as_text())
		file.close()

func save_high_score(new_score: int):
	if new_score > high_score:
		high_score = new_score
		var file = FileAccess.open("user://high_score.txt", FileAccess.WRITE)
		if file:
			file.store_string(str(high_score))
			file.close()

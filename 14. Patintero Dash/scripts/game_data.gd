extends Node

# GameData - Autoload singleton for persistent game data
# Handles settings, high scores, and save/load functionality

# Settings
var difficulty: String = "Normal"  # Easy, Normal, Hard
var sfx_volume: float = 1.0
var music_volume: float = 1.0
var has_seen_tutorial: bool = false

# High Scores (per game mode)
var high_scores = {
	"classic": 0,
	"time_attack": 0,
	"endless": 0,
	"challenge": 0
}

# Current Game State
var current_mode: String = "classic"
var current_score: int = 0
var combo_multiplier: int = 1
var levels_completed_no_hit: int = 0

# Difficulty Settings
const DIFFICULTY_SETTINGS = {
	"Easy": {
		"lives": 5,
		"speed_multiplier": 0.7,
		"tagger_modifier": -1
	},
	"Normal": {
		"lives": 3,
		"speed_multiplier": 1.0,
		"tagger_modifier": 0
	},
	"Hard": {
		"lives": 1,
		"speed_multiplier": 1.3,
		"tagger_modifier": 1
	}
}

# Save file path
const SAVE_PATH = "user://patintero_save.json"

func _ready():
	load_data()

# Get difficulty settings
func get_lives() -> int:
	return DIFFICULTY_SETTINGS[difficulty]["lives"]

func get_speed_multiplier() -> float:
	return DIFFICULTY_SETTINGS[difficulty]["speed_multiplier"]

func get_tagger_modifier() -> int:
	return DIFFICULTY_SETTINGS[difficulty]["tagger_modifier"]

# Score Functions
func reset_score():
	current_score = 0
	combo_multiplier = 1
	levels_completed_no_hit = 0

func add_level_score(time_taken: float, lives_remaining: int, was_hit: bool):
	var points = 100  # Base completion points
	
	# Time bonus
	if time_taken < 10.0:
		points += 50
	elif time_taken < 20.0:
		points += 25
	
	# Lives bonus
	points += lives_remaining * 20
	
	# No-hit bonus
	if not was_hit:
		points += 50
		levels_completed_no_hit += 1
		combo_multiplier = min(combo_multiplier + 1, 5)
	else:
		combo_multiplier = 1
	
	# Apply combo multiplier
	points = points * combo_multiplier
	
	current_score += points
	return points

func check_high_score() -> bool:
	if current_score > high_scores[current_mode]:
		high_scores[current_mode] = current_score
		save_data()
		return true
	return false

func get_high_score(mode: String = "") -> int:
	if mode == "":
		mode = current_mode
	return high_scores.get(mode, 0)

# Save/Load Functions
func save_data():
	var save_dict = {
		"difficulty": difficulty,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
		"has_seen_tutorial": has_seen_tutorial,
		"high_scores": high_scores
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict))
		file.close()

func load_data():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.get_data()
			difficulty = data.get("difficulty", "Normal")
			sfx_volume = data.get("sfx_volume", 1.0)
			music_volume = data.get("music_volume", 1.0)
			has_seen_tutorial = data.get("has_seen_tutorial", false)
			high_scores = data.get("high_scores", high_scores)

# Tutorial
func mark_tutorial_seen():
	has_seen_tutorial = true
	save_data()

func should_show_tutorial() -> bool:
	return not has_seen_tutorial

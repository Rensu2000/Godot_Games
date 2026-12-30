extends Node

# Save game autoload singleton for managing player progress

const SAVE_FILE_PATH = "user://savegame.json"

var current_level: int = 0
var high_score: int = 0
var total_score: int = 0
var levels_completed: int = 0
var total_playtime: float = 0.0

func _ready():
	load_game()

func save_game():
	var save_data = {
		"current_level": current_level,
		"high_score": high_score,
		"total_score": total_score,
		"levels_completed": levels_completed,
		"total_playtime": total_playtime
	}
	
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(save_data, "\t")
		file.store_string(json_string)
		file.close()
		print("Game saved successfully!")
	else:
		print("Error saving game!")

func load_game():
	if not FileAccess.file_exists(SAVE_FILE_PATH):
		print("No save file found, starting fresh!")
		return
	
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.data
			current_level = save_data.get("current_level", 0)
			high_score = save_data.get("high_score", 0)
			total_score = save_data.get("total_score", 0)
			levels_completed = save_data.get("levels_completed", 0)
			total_playtime = save_data.get("total_playtime", 0.0)
			print("Game loaded successfully!")
		else:
			print("Error parsing save file!")
	else:
		print("Error loading save file!")

func reset_progress():
	current_level = 0
	high_score = 0
	total_score = 0
	levels_completed = 0
	total_playtime = 0.0
	save_game()

func update_level_progress(level: int, score: int):
	current_level = level + 1
	total_score += score
	levels_completed += 1
	
	if score > high_score:
		high_score = score
	
	save_game()

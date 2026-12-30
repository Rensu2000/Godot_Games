extends Node

# SaveSystem - Autoload singleton for persistent data storage
# Handles high score and level progression saving

const SAVE_PATH = "user://savegame.json"

var high_score: int = 0
var highest_level: int = 1

func _ready():
	load_game()

func save_game():
	var save_data = {
		"high_score": high_score,
		"highest_level": highest_level
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("Game saved successfully")
	else:
		push_error("Failed to save game")

func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		print("No save file found, using defaults")
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var data = json.get_data()
			high_score = data.get("high_score", 0)
			highest_level = data.get("highest_level", 1)
			print("Game loaded successfully - High Score: ", high_score)
		else:
			push_error("Failed to parse save file")
	else:
		push_error("Failed to open save file")

func update_high_score(new_score: int):
	if new_score > high_score:
		high_score = new_score
		save_game()
		return true
	return false

func update_highest_level(level: int):
	if level > highest_level:
		highest_level = level
		save_game()

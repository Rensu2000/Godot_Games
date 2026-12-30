extends Node

## Singleton for saving and loading game progress

const SAVE_PATH = "user://disaster_catch_save.dat"

var high_score: int = 0
var highest_level: int = 1

func _ready():
	load_data()

## Save game data
func save_data():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.store_32(highest_level)
		file.close()
		print("Game saved - High score: ", high_score, ", Highest level: ", highest_level)

## Load game data
func load_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			high_score = file.get_32()
			highest_level = file.get_32()
			file.close()
			print("Game loaded - High score: ", high_score, ", Highest level: ", highest_level)
	else:
		high_score = 0
		highest_level = 1

## Save the high score
func save_high_score(score: int) -> void:
	if score > high_score:
		high_score = score
		save_data()

## Save the highest level reached
func save_highest_level(level: int) -> void:
	if level > highest_level:
		highest_level = level
		save_data()

## Get the current high score
func get_high_score() -> int:
	return high_score

## Get the highest level reached
func get_highest_level() -> int:
	return highest_level

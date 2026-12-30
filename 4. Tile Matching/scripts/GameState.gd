extends Node

# GameState - Track current game state across scenes

var current_level: int = 1
var current_score: int = 0
var final_score: int = 0

func reset_game():
	current_level = 1
	current_score = 0
	final_score = 0

func advance_level():
	current_level += 1

func set_final_score(score: int):
	final_score = score
	SaveSystem.update_high_score(score)

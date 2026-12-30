extends Control

## Game Over screen controller

@onready var final_score_label = $Panel/VBoxContainer/FinalScoreLabel
@onready var high_score_label = $Panel/VBoxContainer/HighScoreLabel
@onready var level_label = $Panel/VBoxContainer/LevelLabel
@onready var play_again_button = $Panel/VBoxContainer/PlayAgainButton

func _ready():
	# Display scores and level
	final_score_label.text = "Final Score: " + str(GameData.last_game_score)
	high_score_label.text = "High Score: " + str(SaveSystem.get_high_score())
	level_label.text = "Highest Level: " + str(SaveSystem.get_highest_level())
	
	# Connect button
	play_again_button.pressed.connect(_on_play_again_pressed)

func _on_play_again_pressed():
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

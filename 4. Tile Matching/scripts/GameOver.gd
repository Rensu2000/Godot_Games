extends Control

# GameOver screen script

@onready var final_score_label: Label = $CenterContainer/VBoxContainer/FinalScoreLabel
@onready var high_score_label: Label = $CenterContainer/VBoxContainer/HighScoreLabel
@onready var retry_button: Button = $CenterContainer/VBoxContainer/RetryButton
@onready var menu_button: Button = $CenterContainer/VBoxContainer/MenuButton
@onready var game_over_label: Label = $CenterContainer/VBoxContainer/GameOverLabel

func _ready():
	# Display the final score from GameState
	final_score_label.text = "Final Score: %d" % GameState.final_score
	high_score_label.text = "High Score: %d" % SaveSystem.high_score
	
	# Show "NEW HIGH SCORE!" if applicable
	if GameState.final_score >= SaveSystem.high_score:
		game_over_label.text = "NEW HIGH SCORE!"
	
	# Connect buttons
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func _on_retry_pressed():
	# Retry from level 1
	GameState.reset_game()
	get_tree().change_scene_to_file("res://scenes/GameScene.tscn")

func _on_menu_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

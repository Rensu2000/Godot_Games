extends Control

# MainMenu script

@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var how_to_play_button: Button = $CenterContainer/VBoxContainer/HowToPlayButton
@onready var high_score_label: Label = $CenterContainer/VBoxContainer/HighScoreLabel
@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel

func _ready():
	# Update high score display
	high_score_label.text = "High Score: %d" % SaveSystem.high_score
	
	# Connect buttons
	play_button.pressed.connect(_on_play_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_pressed)

func _on_play_pressed():
	AudioManager.play_button_click()
	# Reset game state for new game
	GameState.reset_game()
	get_tree().change_scene_to_file("res://scenes/GameScene.tscn")

func _on_how_to_play_pressed():
	AudioManager.play_button_click()
	get_tree().change_scene_to_file("res://scenes/HowToPlay.tscn")

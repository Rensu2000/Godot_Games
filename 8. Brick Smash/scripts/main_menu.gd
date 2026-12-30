extends Control

@onready var high_score_label = $VBoxContainer/HighScoreLabel

func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	
	# Load and display high score
	GameManager.load_high_score()
	high_score_label.text = "High Score: " + str(GameManager.high_score)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

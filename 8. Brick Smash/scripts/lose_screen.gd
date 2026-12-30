extends Control

@onready var score_label = $VBoxContainer/ScoreLabel
@onready var high_score_label = $VBoxContainer/HighScoreLabel

func _ready() -> void:
	score_label.text = "Final Score: " + str(GameManager.current_score)
	high_score_label.text = "High Score: " + str(GameManager.high_score)

func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

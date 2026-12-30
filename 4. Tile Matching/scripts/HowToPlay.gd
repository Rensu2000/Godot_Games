extends Control

# HowToPlay screen

@onready var back_button: Button = $CenterContainer/Panel/VBoxContainer/BackButton

func _ready():
	# Connect button
	back_button.pressed.connect(_on_back_pressed)
	AudioManager.play_button_click()

func _on_back_pressed():
	AudioManager.play_button_click()
	# Go back to main menu
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

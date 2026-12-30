extends Control

## Main Menu Controller

@onready var classic_button = $VBoxContainer/ClassicButton
@onready var endless_button = $VBoxContainer/EndlessButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	classic_button.pressed.connect(_on_classic_pressed)
	endless_button.pressed.connect(_on_endless_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_classic_pressed():
	GameData.set_mode_classic()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_endless_pressed():
	GameData.set_mode_endless()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_quit_pressed():
	get_tree().quit()

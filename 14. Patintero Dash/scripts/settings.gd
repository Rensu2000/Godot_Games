extends Control

@onready var difficulty_option = $Panel/VBoxContainer/DifficultyOption
@onready var sfx_slider = $Panel/VBoxContainer/SFXContainer/SFXSlider
@onready var music_slider = $Panel/VBoxContainer/MusicContainer/MusicSlider

func _ready():
	# Load current settings
	_load_settings()

func _load_settings():
	# Set difficulty dropdown
	var difficulty_index = 1  # Default to Normal
	match GameData.difficulty:
		"Easy": difficulty_index = 0
		"Normal": difficulty_index = 1
		"Hard": difficulty_index = 2
	difficulty_option.selected = difficulty_index
	
	# Set volume sliders
	sfx_slider.value = GameData.sfx_volume * 100
	music_slider.value = GameData.music_volume * 100

func _on_difficulty_option_item_selected(index):
	match index:
		0: GameData.difficulty = "Easy"
		1: GameData.difficulty = "Normal"
		2: GameData.difficulty = "Hard"
	GameData.save_data()

func _on_sfx_slider_value_changed(value):
	GameData.sfx_volume = value / 100.0
	AudioManager.update_volumes()
	GameData.save_data()

func _on_music_slider_value_changed(value):
	GameData.music_volume = value / 100.0
	AudioManager.update_volumes()
	GameData.save_data()

func _on_back_button_pressed():
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

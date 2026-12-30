extends Control

func _ready():
	pass

func _on_start_button_pressed():
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/mode_select.tscn")

func _on_settings_button_pressed():
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_how_to_play_button_pressed():
	AudioManager.play_sfx("click")
	var tutorial = load("res://scenes/tutorial.tscn").instantiate()
	tutorial.is_menu_view = true
	add_child(tutorial)

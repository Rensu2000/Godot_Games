extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _on_playbutton_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	get_tree().change_scene_to_file("res://scenes/ui/menus/mainmenu_2.tscn")


func _on_exitbutton_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	get_tree().quit()


func _on_resetbutton_pressed() -> void:
	SoundManager.play_click()
	await SoundManager.click.finished
	GameData.reset_progress()
	# Reload the current scene to reflect the reset
	get_tree().reload_current_scene()

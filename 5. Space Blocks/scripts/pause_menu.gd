extends Control

func _ready():
	visible = false

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state

func _on_resume_pressed():
	toggle_pause()

func _on_restart_pressed():
	toggle_pause()
	get_tree().reload_current_scene()

func _on_quit_pressed():
	toggle_pause()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

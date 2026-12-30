extends CanvasLayer
## Pause Menu - Shows when game is paused

var current_scene_path: String = ""

func _ready() -> void:
	visible = false
	if get_tree() and get_tree().current_scene:
		current_scene_path = get_tree().current_scene.scene_file_path

func show_pause() -> void:
	visible = true
	if get_tree():
		get_tree().paused = true

func hide_pause() -> void:
	visible = false
	if get_tree():
		get_tree().paused = false

func _on_resume_pressed() -> void:
	hide_pause()

func _on_restart_pressed() -> void:
	if get_tree():
		get_tree().paused = false
		get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	if get_tree():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/ui/menus/mainmenu_2.tscn")

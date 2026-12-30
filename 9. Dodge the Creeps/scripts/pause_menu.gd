# ==============================================================================
# PAUSE MENU
# ==============================================================================
# Displays when the player pauses the game. Allows resume, restart, or quit.
# ==============================================================================
extends CanvasLayer

func _ready() -> void:
	hide()

func _on_resume_pressed() -> void:
	hide()
	get_tree().paused = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameManager.go_to_game()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	GameManager.go_to_main_menu()

extends CanvasLayer
## Pause menu controller

@onready var resume_button: Button = $Control/Panel/VBoxContainer/ResumeButton
@onready var restart_button: Button = $Control/Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $Control/Panel/VBoxContainer/MainMenuButton


func _ready() -> void:
	# Set process mode so we can receive input while paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect buttons
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)


func _on_resume_pressed() -> void:
	var game = get_parent()
	if game.has_method("resume_game"):
		game.resume_game()


func _on_restart_pressed() -> void:
	var game = get_parent()
	if game.has_method("restart_game"):
		game.restart_game()


func _on_main_menu_pressed() -> void:
	var game = get_parent()
	if game.has_method("go_to_main_menu"):
		game.go_to_main_menu()


func _on_visibility_changed() -> void:
	if visible and resume_button:
		resume_button.grab_focus()

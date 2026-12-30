extends CanvasLayer

## Pause menu controller

signal resumed


@onready var resume_button: Button = $Panel/VBoxContainer/ResumeButton
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $Panel/VBoxContainer/MainMenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	resume_button.pressed.connect(_on_resume)
	restart_button.pressed.connect(_on_restart)
	main_menu_button.pressed.connect(_on_main_menu)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause() -> void:
	if visible:
		_on_resume()
	else:
		show_pause()

func show_pause() -> void:
	visible = true
	get_tree().paused = true

func _on_resume() -> void:
	visible = false
	get_tree().paused = false
	resumed.emit()

func _on_restart() -> void:
	visible = false
	get_tree().paused = false
	GameManager.reset_stats()
	get_tree().reload_current_scene()

func _on_main_menu() -> void:
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

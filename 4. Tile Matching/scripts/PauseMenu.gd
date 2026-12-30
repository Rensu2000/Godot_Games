extends CanvasLayer

# PauseMenu - Pause overlay with Resume and Main Menu buttons

@onready var resume_button: Button = $CenterContainer/MenuPanel/VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $CenterContainer/MenuPanel/VBoxContainer/MainMenuButton

signal resume_pressed
signal main_menu_pressed

func _ready():
	# Connect button signals
	resume_button.pressed.connect(_on_resume_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	# Hide by default
	hide()

func _on_resume_pressed():
	AudioManager.play_button_click()
	resume_pressed.emit()

func _on_main_menu_pressed():
	AudioManager.play_button_click()
	main_menu_pressed.emit()

func show_menu():
	show()
	# Grab focus for keyboard navigation
	resume_button.grab_focus()

func hide_menu():
	hide()

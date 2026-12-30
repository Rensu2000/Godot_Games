extends CanvasLayer

signal resume_pressed
signal restart_pressed
signal main_menu_pressed

func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_menu():
	show()
	get_tree().paused = true

func hide_menu():
	hide()
	if get_tree():
		get_tree().paused = false

func _on_resume_button_pressed():
	AudioManager.play_sfx("click")
	resume_pressed.emit()
	hide_menu()

func _on_restart_button_pressed():
	AudioManager.play_sfx("click")
	restart_pressed.emit()
	hide_menu()

func _on_main_menu_button_pressed():
	AudioManager.play_sfx("click")
	main_menu_pressed.emit()
	hide_menu()

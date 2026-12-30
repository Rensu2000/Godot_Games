extends CanvasLayer
## Game over screen controller

@onready var final_score_label: Label = $Control/Panel/VBoxContainer/FinalScoreLabel
@onready var best_score_label: Label = $Control/Panel/VBoxContainer/BestScoreLabel
@onready var retry_button: Button = $Control/Panel/VBoxContainer/RetryButton
@onready var main_menu_button: Button = $Control/Panel/VBoxContainer/MainMenuButton


func _ready() -> void:
	# Set process mode so we work when game stops
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect buttons
	retry_button.pressed.connect(_on_retry_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	# Initially hidden
	visible = false


## Show the game over screen with scores
func show_game_over(final_score: int, best_score: int) -> void:
	final_score_label.text = "Score: %d" % final_score
	
	if final_score >= best_score:
		best_score_label.text = "NEW BEST: %d" % final_score
		best_score_label.add_theme_color_override("font_color", Color.GOLD)
	else:
		best_score_label.text = "Best: %d" % best_score
		best_score_label.remove_theme_color_override("font_color")
	
	visible = true
	retry_button.grab_focus()


func _on_retry_pressed() -> void:
	var game = get_parent()
	if game.has_method("restart_game"):
		game.restart_game()


func _on_main_menu_pressed() -> void:
	var game = get_parent()
	if game.has_method("go_to_main_menu"):
		game.go_to_main_menu()

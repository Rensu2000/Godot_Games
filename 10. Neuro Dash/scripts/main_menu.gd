extends Control
## Main menu controller

@onready var best_score_label: Label = $VBoxContainer/BestScoreLabel
@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var quit_button: Button = $VBoxContainer/QuitButton


func _ready() -> void:
	# Display high score
	var best = SaveManager.load_highscore()
	best_score_label.text = "Best Score: %d" % best
	
	# Connect buttons
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# Focus play button for keyboard navigation
	play_button.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()

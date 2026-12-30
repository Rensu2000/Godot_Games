extends CanvasLayer

## Main menu controller

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var how_to_play_button: Button = $VBoxContainer/HowToPlayButton
@onready var difficulty_button: Button = $VBoxContainer/DifficultyButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var instructions_panel: Panel = $InstructionsPanel
@onready var close_instructions_button: Button = $InstructionsPanel/VBoxContainer/CloseButton
@onready var high_score_label: Label = $HighScoreLabel

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_pressed)
	difficulty_button.pressed.connect(_on_difficulty_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	close_instructions_button.pressed.connect(_on_close_instructions_pressed)
	
	instructions_panel.visible = false
	_update_difficulty_button()
	_update_high_score()

func _update_difficulty_button() -> void:
	difficulty_button.text = "Difficulty: " + GameManager.get_difficulty_name()

func _update_high_score() -> void:
	if GameManager.high_score > 0:
		high_score_label.text = "High Score: %d" % GameManager.high_score
		high_score_label.visible = true
	else:
		high_score_label.visible = false

func _on_play_pressed() -> void:
	GameManager.reset_stats()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_how_to_play_pressed() -> void:
	instructions_panel.visible = true

func _on_close_instructions_pressed() -> void:
	instructions_panel.visible = false

func _on_difficulty_pressed() -> void:
	# Cycle through difficulties
	match GameManager.current_difficulty:
		GameManager.Difficulty.EASY:
			GameManager.current_difficulty = GameManager.Difficulty.MEDIUM
		GameManager.Difficulty.MEDIUM:
			GameManager.current_difficulty = GameManager.Difficulty.HARD
		GameManager.Difficulty.HARD:
			GameManager.current_difficulty = GameManager.Difficulty.EASY
	_update_difficulty_button()

func _on_quit_pressed() -> void:
	get_tree().quit()

extends Control

# NextLevel screen script

@onready var complete_label: Label = $CenterContainer/VBoxContainer/CompleteLabel
@onready var score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var next_info_label: Label = $CenterContainer/VBoxContainer/NextInfoLabel
@onready var continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton

var completed_level: int = 1

func _ready():
	# Show level completion info
	var just_completed = GameState.current_level - 1
	score_label.text = "Score: %d" % GameState.current_score
	
	if just_completed >= 3:
		complete_label.text = "ALL LEVELS COMPLETE!"
		next_info_label.text = "Congratulations! You've mastered all difficulties!"
		continue_button.text = "MAIN MENU"
	else:
		complete_label.text = "LEVEL %d COMPLETE!" % just_completed
		var level_names = ["", "Easy", "Medium", "Hard"]
		var next_level_name = level_names[GameState.current_level] if GameState.current_level <= 3 else ""
		next_info_label.text = "Next: %s Mode" % next_level_name
	
	# Connect button
	continue_button.pressed.connect(_on_continue_pressed)

func _on_continue_pressed():
	# If all levels complete, go to main menu
	if GameState.current_level > 3:
		GameState.reset_game()
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
	else:
		# Go to next level
		get_tree().change_scene_to_file("res://scenes/GameScene.tscn")

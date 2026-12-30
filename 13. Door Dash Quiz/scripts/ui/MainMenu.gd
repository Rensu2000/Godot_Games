extends Control

@onready var high_score_label = $CenterContainer/VBoxContainer/HighScoreLabel
@onready var easy_btn = $CenterContainer/VBoxContainer/DifficultyButtons/EasyButton
@onready var medium_btn = $CenterContainer/VBoxContainer/DifficultyButtons/MediumButton
@onready var hard_btn = $CenterContainer/VBoxContainer/DifficultyButtons/HardButton
@onready var play_btn = $CenterContainer/VBoxContainer/PlayButton
@onready var quit_btn = $CenterContainer/VBoxContainer/QuitButton

var selected_style: StyleBoxFlat
var normal_style: StyleBoxFlat

func _ready():
	# Update high score display
	high_score_label.text = "🏆 High Score: " + str(GameManager.high_score)
	
	# Create styles for buttons
	selected_style = StyleBoxFlat.new()
	selected_style.bg_color = Color(0.2, 0.7, 0.3, 1)
	selected_style.set_border_width_all(3)
	selected_style.border_color = Color(0.3, 0.9, 0.4, 1)
	selected_style.set_corner_radius_all(8)
	
	normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.25, 0.25, 0.35, 1)
	normal_style.set_border_width_all(2)
	normal_style.border_color = Color(0.4, 0.4, 0.5, 1)
	normal_style.set_corner_radius_all(8)
	
	# Connect buttons
	easy_btn.pressed.connect(func(): select_difficulty(GameManager.Difficulty.EASY))
	medium_btn.pressed.connect(func(): select_difficulty(GameManager.Difficulty.MEDIUM))
	hard_btn.pressed.connect(func(): select_difficulty(GameManager.Difficulty.HARD))
	play_btn.pressed.connect(_on_play_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	
	# Set initial selection
	update_difficulty_buttons()

func select_difficulty(diff):
	GameManager.set_difficulty(diff)
	update_difficulty_buttons()

func update_difficulty_buttons():
	easy_btn.add_theme_stylebox_override("normal", normal_style)
	medium_btn.add_theme_stylebox_override("normal", normal_style)
	hard_btn.add_theme_stylebox_override("normal", normal_style)
	
	match GameManager.current_difficulty:
		GameManager.Difficulty.EASY:
			easy_btn.add_theme_stylebox_override("normal", selected_style)
		GameManager.Difficulty.MEDIUM:
			medium_btn.add_theme_stylebox_override("normal", selected_style)
		GameManager.Difficulty.HARD:
			hard_btn.add_theme_stylebox_override("normal", selected_style)

func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/main/MainScene.tscn")

func _on_quit_pressed():
	get_tree().quit()

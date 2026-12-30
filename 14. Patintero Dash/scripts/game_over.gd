extends CanvasLayer

signal retry_pressed
signal main_menu_pressed

@onready var message_label = $Panel/VBoxContainer/MessageLabel
@onready var score_label = $Panel/VBoxContainer/ScoreLabel
@onready var highscore_label = $Panel/VBoxContainer/HighScoreLabel
@onready var retry_button = $Panel/VBoxContainer/RetryButton
@onready var menu_button = $Panel/VBoxContainer/MenuButton

func _ready():
	hide()
	retry_button.pressed.connect(_on_retry_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

func show_screen():
	# Show final score
	score_label.text = "Final Score: " + str(GameData.current_score)
	
	# Check for new high score
	var high_score = GameData.get_high_score()
	if GameData.current_score >= high_score and GameData.current_score > 0:
		highscore_label.text = "🎉 NEW HIGH SCORE! 🎉"
		highscore_label.modulate = Color(1, 1, 0.3, 1)
	else:
		highscore_label.text = "High Score: " + str(high_score)
		highscore_label.modulate = Color(1, 1, 1, 1)
	
	show()

func _on_retry_button_pressed():
	AudioManager.play_sfx("click")
	retry_pressed.emit()
	hide()

func _on_menu_button_pressed():
	AudioManager.play_sfx("click")
	main_menu_pressed.emit()
	hide()

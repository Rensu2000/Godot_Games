# ==============================================================================
# GAME OVER SCREEN
# ==============================================================================
# Displayed when the player loses. Shows final score and provides
# options to retry or return to main menu.
# ==============================================================================
extends CanvasLayer

# Node references
@onready var final_score_label: Label = $Control/VBoxContainer/FinalScoreLabel
@onready var high_score_label: Label = $Control/VBoxContainer/HighScoreLabel
@onready var retry_button: Button = $Control/VBoxContainer/RetryButton
@onready var menu_button: Button = $Control/VBoxContainer/MenuButton

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Connect button signals
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	# Display final scores
	final_score_label.text = "Final Score: " + str(GameManager.current_score)
	high_score_label.text = "High Score: " + str(GameManager.high_score)
	
	# Check for new high score
	if GameManager.current_score >= GameManager.high_score:
		high_score_label.text = "NEW HIGH SCORE: " + str(GameManager.high_score)

# ==============================================================================
# BUTTON CALLBACKS
# ==============================================================================

## Retry button - restart the game
func _on_retry_pressed() -> void:
	GameManager.go_to_game()

## Menu button - return to main menu
func _on_menu_pressed() -> void:
	GameManager.go_to_main_menu()

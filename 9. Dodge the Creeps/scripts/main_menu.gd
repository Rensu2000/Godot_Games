# ==============================================================================
# MAIN MENU
# ==============================================================================
# Entry point of the game. Displays title, high score, and play button.
# ==============================================================================
extends Control

# Node references
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var play_button: Button = $VBoxContainer/PlayButton

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Connect button signal
	play_button.pressed.connect(_on_play_pressed)
	
	# Display high score
	var high_score := SaveManager.load_highscore()
	high_score_label.text = "High Score: " + str(high_score)

# ==============================================================================
# BUTTON CALLBACKS
# ==============================================================================

## Play button - start the game
func _on_play_pressed() -> void:
	GameManager.go_to_game()

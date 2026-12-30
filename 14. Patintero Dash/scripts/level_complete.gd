extends CanvasLayer

signal next_level_pressed

@onready var message_label = $Panel/VBoxContainer/MessageLabel
@onready var score_label = $Panel/VBoxContainer/ScoreLabel
@onready var next_button = $Panel/VBoxContainer/NextButton

func _ready():
	hide()
	next_button.pressed.connect(_on_next_button_pressed)

func show_screen(level: int):
	message_label.text = "Level " + str(level) + " Cleared!"
	
	# Show current score and combo
	var score_text = "Score: " + str(GameData.current_score)
	if GameData.combo_multiplier > 1:
		score_text += "  (x" + str(GameData.combo_multiplier) + " Combo!)"
	score_label.text = score_text
	
	show()

func _on_next_button_pressed():
	AudioManager.play_sfx("click")
	next_level_pressed.emit()
	hide()

extends Node

# Demo scene - simplified game with no fail state for practicing controls

var player_position = Vector2(288, 416)
var goal_y = 100  # Approximate Y for green zone

@onready var player = $Player
@onready var back_button = $UI/BackButton
@onready var instruction_label = $UI/InstructionLabel

func _ready():
	back_button.pressed.connect(_on_back_pressed)
	instruction_label.text = "Practice moving with ARROW KEYS or WASD!\nTry to reach the top of the screen."
	player.position = player_position

func _process(_delta):
	# Check if player reached the goal
	if player.position.y < goal_y:
		instruction_label.text = "Great job! You made it!\nTry again or go back."
		player.position = player_position

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

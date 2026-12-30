extends CanvasLayer

signal tutorial_completed

var current_step = 0
var is_menu_view = false
var tutorial_steps = [
	{
		"title": "Welcome to Patintero Dash!",
		"text": "Cross the court without getting tagged by the patrollers!\nReach the top row (the green zone) to win each level.",
		"image": "res://assets/sprites/title_logo.png"
	},
	{
		"title": "Controls",
		"text": "Use ARROW KEYS or WASD to move\nYou move one square at a time",
		"image": "res://assets/sprites/player.png"
	},
	{
		"title": "Watch Out!",
		"text": "Red patrollers move back and forth\nDon't let them touch you!",
		"image": "res://assets/sprites/tagger.png"
	},
	{
		"title": "Tagger Types",
		"text": "Normal (Orange): Standard patrol\nFast (Red tint): 50% faster!\nSmart (Purple): Moves toward you!",
		"image": "res://assets/sprites/tagger.png"
	},
	{
		"title": "Tips",
		"text": "• Wait for the right moment to move\n• After getting tagged, you have brief invincibility\n• Press ESC to pause the game",
		"image": "res://assets/sprites/court_background.png"
	},
	{
		"title": "Ready?",
		"text": "Complete levels to earn points!\nGood luck and have fun!",
		"image": "res://assets/sprites/player.png"
	}
]

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var step_image = $Panel/VBoxContainer/StepImage
@onready var text_label = $Panel/VBoxContainer/TextLabel
@onready var dots_container = $Panel/VBoxContainer/DotsContainer
@onready var back_button = $Panel/VBoxContainer/ButtonContainer/BackButton
@onready var skip_button = $Panel/VBoxContainer/ButtonContainer/SkipButton
@onready var try_it_button = $Panel/VBoxContainer/ButtonContainer/TryItButton
@onready var next_button = $Panel/VBoxContainer/ButtonContainer/NextButton

func _ready():
	show_step(0)

func _input(event):
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		_on_next_button_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_on_back_button_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		complete_tutorial()
		get_viewport().set_input_as_handled()

func show_step(step: int):
	current_step = step
	var step_data = tutorial_steps[step]
	title_label.text = step_data["title"]
	text_label.text = step_data["text"]
	if step_data.has("image"):
		step_image.texture = load(step_data["image"])
		step_image.visible = true
	else:
		step_image.visible = false
	update_dots(step)
	
	if step == tutorial_steps.size() - 1:
		next_button.text = "Close" if is_menu_view else "Start Game!"
	else:
		next_button.text = "Next"
	
	if is_menu_view:
		skip_button.text = "Close"
	
	# Hide back button on first step
	back_button.visible = step > 0

func _on_next_button_pressed():
	AudioManager.play_sfx("click")
	if current_step < tutorial_steps.size() - 1:
		show_step(current_step + 1)
	else:
		complete_tutorial()

func _on_skip_button_pressed():
	AudioManager.play_sfx("click")
	complete_tutorial()

func _on_back_button_pressed():
	AudioManager.play_sfx("click")
	if current_step > 0:
		show_step(current_step - 1)

func _on_try_it_button_pressed():
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/demo_scene.tscn")

func complete_tutorial():
	if not is_menu_view:
		GameData.mark_tutorial_seen()
		tutorial_completed.emit()
	queue_free()

func update_dots(step: int):
	var active_color = Color(1, 0.9, 0.4, 1)
	var inactive_color = Color(0.5, 0.5, 0.5, 1)
	for i in range(dots_container.get_child_count()):
		var dot = dots_container.get_child(i)
		dot.color = active_color if i == step else inactive_color

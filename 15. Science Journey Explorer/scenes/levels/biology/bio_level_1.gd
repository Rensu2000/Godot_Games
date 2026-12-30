extends Node2D
## Biology Level 1 - Quiz about cells, plants, and animals

# Quiz questions with format: [question, [answers], correct_index]
var questions = [
	{
		"question": "What is the powerhouse of the cell?",
		"answers": ["Nucleus", "Mitochondria", "Cell Wall", "Ribosome"],
		"correct": 1,
		"fact": "The mitochondria generates most of the cell's energy in the form of ATP!"
	},
	{
		"question": "What do plants use to make their own food?",
		"answers": ["Water only", "Sunlight only", "Photosynthesis", "Soil nutrients"],
		"correct": 2,
		"fact": "Photosynthesis uses sunlight, water, and carbon dioxide to create glucose and oxygen!"
	},
	{
		"question": "What is the largest organ in the human body?",
		"answers": ["Heart", "Brain", "Liver", "Skin"],
		"correct": 3,
		"fact": "The skin covers about 22 square feet and weighs around 8 pounds!"
	},
	{
		"question": "Which part of the plant absorbs water from the soil?",
		"answers": ["Leaves", "Stem", "Roots", "Flowers"],
		"correct": 2,
		"fact": "Root hairs increase the surface area for water absorption!"
	},
	{
		"question": "What type of animal lays eggs and has feathers?",
		"answers": ["Mammals", "Reptiles", "Birds", "Fish"],
		"correct": 2,
		"fact": "Birds are the only animals that have feathers - all 10,000+ species!"
	}
]

var current_question: int = 0
var correct_answers: int = 0
var total_questions: int = 5

@onready var question_label: Label = $CanvasLayer/QuestionPanel/QuestionLabel
@onready var answer_buttons: Array = [
	$CanvasLayer/AnswersGrid/Answer1,
	$CanvasLayer/AnswersGrid/Answer2,
	$CanvasLayer/AnswersGrid/Answer3,
	$CanvasLayer/AnswersGrid/Answer4
]
@onready var progress_label: Label = $CanvasLayer/ProgressLabel
@onready var feedback_label: Label = $CanvasLayer/FeedbackLabel
@onready var hud = $LevelHUD
@onready var pause_menu = $PauseMenu
@onready var level_complete = $LevelComplete

func _ready() -> void:
	randomize()
	questions.shuffle()
	hud.set_return_scene("res://scenes/ui/selectors/biologyselector.tscn")
	hud.pause_pressed.connect(_on_pause_pressed)
	_show_question()

func _show_question() -> void:
	if current_question >= total_questions:
		_end_quiz()
		return
	
	var q = questions[current_question]
	question_label.text = q["question"]
	
	for i in range(4):
		answer_buttons[i].text = q["answers"][i]
		answer_buttons[i].disabled = false
	
	progress_label.text = "Question " + str(current_question + 1) + " of " + str(total_questions)
	hud.update_progress(current_question + 1, total_questions)
	feedback_label.text = ""

func _on_answer_pressed(index: int) -> void:
	var q = questions[current_question]
	
	# Disable all buttons
	for btn in answer_buttons:
		btn.disabled = true
	
	if index == q["correct"]:
		correct_answers += 1
		SoundManager.play_correct()
		feedback_label.add_theme_color_override("font_color", Color(0.2, 0.9, 0.3))
		feedback_label.text = "Correct! " + q["fact"]
	else:
		SoundManager.play_wrong()
		feedback_label.add_theme_color_override("font_color", Color(0.9, 0.3, 0.2))
		feedback_label.text = "Wrong! The answer was: " + q["answers"][q["correct"]]
	
	# Wait and show next question
	await get_tree().create_timer(2.5).timeout
	current_question += 1
	_show_question()

func _end_quiz() -> void:
	var passed = correct_answers >= 3
	var stars = 1 if correct_answers >= 3 else 0
	if correct_answers >= 4: stars = 2
	if correct_answers >= 5: stars = 3
	
	if passed:
		var fact = "Biology is the study of life and living organisms!"
		var next_scene = "res://scenes/levels/biology/bio_level_2.tscn"
		level_complete.set_stars(stars)
		level_complete.show_complete("bio_1", next_scene, "res://scenes/ui/selectors/biologyselector.tscn", fact)
	else:
		# Show retry option
		feedback_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.2))
		feedback_label.text = "You got " + str(correct_answers) + "/5. You need at least 3 correct answers. Try again!"
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()

func _on_pause_pressed() -> void:
	pause_menu.show_pause()

# Button connections
func _on_answer_1_pressed() -> void:
	_on_answer_pressed(0)

func _on_answer_2_pressed() -> void:
	_on_answer_pressed(1)

func _on_answer_3_pressed() -> void:
	_on_answer_pressed(2)

func _on_answer_4_pressed() -> void:
	_on_answer_pressed(3)

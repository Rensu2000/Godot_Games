extends Node2D
## Astronomy Level 1 - Quiz about planets, stars, and space

var questions = [
	{
		"question": "Which planet is known as the Red Planet?",
		"answers": ["Venus", "Jupiter", "Mars", "Saturn"],
		"correct": 2,
		"fact": "Mars appears red because of iron oxide (rust) on its surface!"
	},
	{
		"question": "What is the closest star to Earth?",
		"answers": ["Polaris", "The Sun", "Sirius", "Alpha Centauri"],
		"correct": 1,
		"fact": "The Sun is about 93 million miles from Earth - that's really far!"
	},
	{
		"question": "How many planets are in our Solar System?",
		"answers": ["7", "8", "9", "10"],
		"correct": 1,
		"fact": "The 8 planets are: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, and Neptune!"
	},
	{
		"question": "What is the largest planet in our Solar System?",
		"answers": ["Saturn", "Neptune", "Jupiter", "Uranus"],
		"correct": 2,
		"fact": "Jupiter is so big that 1,300 Earths could fit inside it!"
	},
	{
		"question": "What causes the Moon to shine?",
		"answers": ["It makes its own light", "Sunlight reflects off it", "Stars light it up", "It's made of glowing rocks"],
		"correct": 1,
		"fact": "The Moon doesn't make its own light - it reflects sunlight like a giant mirror!"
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
	hud.set_return_scene("res://scenes/ui/selectors/astronomyselector.tscn")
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
	
	await get_tree().create_timer(2.5).timeout
	current_question += 1
	_show_question()

func _end_quiz() -> void:
	var passed = correct_answers >= 3
	var stars = 1 if correct_answers >= 3 else 0
	if correct_answers >= 4: stars = 2
	if correct_answers >= 5: stars = 3
	
	if passed:
		var fact = "Space is incredibly vast - light from the Sun takes 8 minutes to reach Earth!"
		var next_scene = "res://scenes/levels/astronomy/astro_level_2.tscn"
		level_complete.set_stars(stars)
		level_complete.show_complete("astro_1", next_scene, "res://scenes/ui/selectors/astronomyselector.tscn", fact)
	else:
		feedback_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.2))
		feedback_label.text = "You got " + str(correct_answers) + "/5. You need at least 3 correct answers. Try again!"
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()

func _on_pause_pressed() -> void:
	pause_menu.show_pause()

func _on_answer_1_pressed() -> void:
	_on_answer_pressed(0)

func _on_answer_2_pressed() -> void:
	_on_answer_pressed(1)

func _on_answer_3_pressed() -> void:
	_on_answer_pressed(2)

func _on_answer_4_pressed() -> void:
	_on_answer_pressed(3)

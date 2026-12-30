extends Control
## Quiz - Main gameplay screen with timer and questions

@onready var question_counter: Label = $TopBar/QuestionCounter
@onready var score_label: Label = $TopBar/ScoreLabel
@onready var timer_bar: ProgressBar = $TimerContainer/TimerBar
@onready var timer_label: Label = $TimerContainer/TimerLabel
@onready var question_label: Label = $QuestionPanel/QuestionLabel
@onready var answers_container: GridContainer = $AnswersContainer
@onready var feedback_label: Label = $FeedbackLabel

var answer_buttons: Array[Button] = []
var questions: Array = []
var current_question_index: int = 0
var current_question: Dictionary = {}

# Timer
const QUESTION_TIME: float = 15.0
var time_remaining: float = QUESTION_TIME
var timer_active: bool = false

# Score
var score: int = 0
var correct_count: int = 0

# State
var can_answer: bool = true

func _ready() -> void:
	# Get answer buttons
	for i in range(4):
		var button = answers_container.get_child(i) as Button
		answer_buttons.append(button)
		button.pivot_offset = button.size / 2
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_answer_pressed.bind(i))
		GameManager.setup_button_hover(button)
	
	# Load questions for selected category
	questions = QuestionData.get_shuffled_questions(GameManager.selected_category, 10)
	GameManager.total_questions = questions.size()
	
	# Start quiz
	_load_question()
	_animate_entrance()

func _process(delta: float) -> void:
	if timer_active:
		time_remaining -= delta
		timer_bar.value = time_remaining
		timer_label.text = "⏱ " + str(int(ceil(time_remaining)))
		
		# Color warning when low
		if time_remaining <= 5.0:
			timer_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
			# Pulse effect
			var pulse = abs(sin(time_remaining * 4)) * 0.3 + 0.7
			timer_bar.modulate = Color(1, pulse, pulse)
		else:
			timer_label.add_theme_color_override("font_color", Color(1, 0.6, 0.6))
			timer_bar.modulate = Color.WHITE
		
		if time_remaining <= 0:
			_time_up()

func _load_question() -> void:
	if current_question_index >= questions.size():
		_finish_quiz()
		return
	
	current_question = questions[current_question_index]
	can_answer = true
	
	# Update UI
	question_counter.text = "Question " + str(current_question_index + 1) + "/" + str(questions.size())
	score_label.text = "Score: " + str(score)
	question_label.text = current_question["question"]
	
	# Set answer choices
	var choices = current_question["choices"]
	for i in range(answer_buttons.size()):
		if i < choices.size():
			answer_buttons[i].text = choices[i]
			answer_buttons[i].visible = true
			answer_buttons[i].disabled = false
			# Reset button colors
			answer_buttons[i].remove_theme_stylebox_override("normal")
			answer_buttons[i].add_theme_color_override("font_color", Color.WHITE)
		else:
			answer_buttons[i].visible = false
	
	# Reset timer
	time_remaining = QUESTION_TIME
	timer_bar.max_value = QUESTION_TIME
	timer_bar.value = QUESTION_TIME
	timer_active = true
	feedback_label.visible = false

func _on_answer_pressed(index: int) -> void:
	if not can_answer:
		return
	
	can_answer = false
	timer_active = false
	
	var correct_index = current_question["answer_index"]
	var is_correct = (index == correct_index)
	
	if is_correct:
		_show_correct_feedback(index)
		score += 10 + int(time_remaining)  # Bonus for fast answers
		correct_count += 1
		GameManager.play_correct()
	else:
		_show_wrong_feedback(index, correct_index)
		GameManager.play_wrong()
	
	# Move to next question after delay
	await get_tree().create_timer(1.5).timeout
	current_question_index += 1
	_animate_question_transition()

func _show_correct_feedback(index: int) -> void:
	# Highlight correct answer
	var correct_style = StyleBoxFlat.new()
	correct_style.bg_color = Color(0.2, 0.7, 0.3, 0.9)
	correct_style.set_corner_radius_all(8)
	answer_buttons[index].add_theme_stylebox_override("normal", correct_style)
	
	# Show feedback
	feedback_label.text = "✓ Correct!"
	feedback_label.add_theme_color_override("font_color", Color(0.3, 1, 0.4))
	feedback_label.visible = true
	_animate_feedback()

func _show_wrong_feedback(selected_index: int, correct_index: int) -> void:
	# Highlight wrong answer
	var wrong_style = StyleBoxFlat.new()
	wrong_style.bg_color = Color(0.8, 0.2, 0.2, 0.9)
	wrong_style.set_corner_radius_all(8)
	answer_buttons[selected_index].add_theme_stylebox_override("normal", wrong_style)
	
	# Highlight correct answer
	var correct_style = StyleBoxFlat.new()
	correct_style.bg_color = Color(0.2, 0.7, 0.3, 0.9)
	correct_style.set_corner_radius_all(8)
	answer_buttons[correct_index].add_theme_stylebox_override("normal", correct_style)
	
	# Show feedback
	feedback_label.text = "✗ Wrong!"
	feedback_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	feedback_label.visible = true
	_animate_feedback()

func _time_up() -> void:
	if not can_answer:
		return
	
	can_answer = false
	timer_active = false
	
	var correct_index = current_question["answer_index"]
	
	# Highlight correct answer
	var correct_style = StyleBoxFlat.new()
	correct_style.bg_color = Color(0.2, 0.7, 0.3, 0.9)
	correct_style.set_corner_radius_all(8)
	answer_buttons[correct_index].add_theme_stylebox_override("normal", correct_style)
	
	# Show feedback
	feedback_label.text = "⏱ Time's Up!"
	feedback_label.add_theme_color_override("font_color", Color(1, 0.6, 0.2))
	feedback_label.visible = true
	_animate_feedback()
	
	GameManager.play_wrong()
	
	# Move to next question
	await get_tree().create_timer(1.5).timeout
	current_question_index += 1
	_animate_question_transition()

func _animate_feedback() -> void:
	feedback_label.scale = Vector2(0.5, 0.5)
	feedback_label.modulate.a = 0
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(feedback_label, "scale", Vector2(1, 1), 0.3)
	tween.parallel().tween_property(feedback_label, "modulate:a", 1.0, 0.2)

func _animate_entrance() -> void:
	# Fade in all elements
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.4)

func _animate_question_transition() -> void:
	# Slide out current question
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(question_label, "position:x", question_label.position.x - 100, 0.2)
	tween.parallel().tween_property(question_label, "modulate:a", 0.0, 0.2)
	
	for button in answer_buttons:
		tween.parallel().tween_property(button, "modulate:a", 0.0, 0.2)
	
	await tween.finished
	
	# Load next
	_load_question()
	
	# Slide in new question
	question_label.position.x = question_label.position.x + 200
	
	tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(question_label, "position:x", question_label.position.x - 100, 0.3)
	tween.parallel().tween_property(question_label, "modulate:a", 1.0, 0.3)
	
	for i in range(answer_buttons.size()):
		answer_buttons[i].modulate.a = 0
		tween.tween_property(answer_buttons[i], "modulate:a", 1.0, 0.15).set_delay(i * 0.05)

func _finish_quiz() -> void:
	timer_active = false
	
	# Store results in GameManager
	GameManager.current_score = score
	GameManager.correct_answers = correct_count
	
	# Go to results
	GameManager.change_scene("res://scenes/result_page.tscn")

extends Control
## Result Page - Shows quiz results and statistics

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var final_score: Label = $VBoxContainer/ScorePanel/ScoreVBox/FinalScore
@onready var correct_count: Label = $VBoxContainer/ScorePanel/ScoreVBox/CorrectCount
@onready var percentage_label: Label = $VBoxContainer/ScorePanel/ScoreVBox/Percentage
@onready var grade_label: Label = $VBoxContainer/ScorePanel/ScoreVBox/GradeLabel
@onready var retry_button: Button = $VBoxContainer/RetryButton
@onready var category_button: Button = $VBoxContainer/CategoryButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	_setup_buttons()
	_display_results()
	_animate_entrance()

func _setup_buttons() -> void:
	retry_button.pivot_offset = retry_button.size / 2
	category_button.pivot_offset = category_button.size / 2
	menu_button.pivot_offset = menu_button.size / 2
	
	GameManager.setup_button_hover(retry_button)
	GameManager.setup_button_hover(category_button)
	GameManager.setup_button_hover(menu_button)
	
	retry_button.pressed.connect(_on_retry_pressed)
	category_button.pressed.connect(_on_category_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func _display_results() -> void:
	var score = GameManager.current_score
	var correct = GameManager.correct_answers
	var total = GameManager.total_questions
	var percent = 0 if total == 0 else int((float(correct) / float(total)) * 100)
	
	# Update labels
	final_score.text = "Score: " + str(score)
	correct_count.text = "✓ Correct: " + str(correct) + "/" + str(total)
	percentage_label.text = "Accuracy: " + str(percent) + "%"
	
	# Determine grade
	var grade = _get_grade(percent)
	grade_label.text = grade["text"]
	grade_label.add_theme_color_override("font_color", grade["color"])
	
	# Update title based on performance
	if percent >= 90:
		title_label.text = "🏆 Outstanding!"
	elif percent >= 70:
		title_label.text = "🎉 Great Job!"
	elif percent >= 50:
		title_label.text = "👍 Good Effort!"
	else:
		title_label.text = "📚 Keep Practicing!"

func _get_grade(percent: int) -> Dictionary:
	if percent >= 90:
		return {"text": "⭐⭐⭐ Perfect!", "color": Color(1, 0.85, 0.2)}
	elif percent >= 80:
		return {"text": "⭐⭐ Excellent!", "color": Color(0.4, 1, 0.5)}
	elif percent >= 70:
		return {"text": "⭐ Good!", "color": Color(0.5, 0.9, 1)}
	elif percent >= 50:
		return {"text": "Keep Going!", "color": Color(0.8, 0.8, 0.8)}
	else:
		return {"text": "Try Again!", "color": Color(1, 0.6, 0.5)}

func _animate_entrance() -> void:
	# Initial state
	title_label.modulate.a = 0
	title_label.position.y -= 20
	
	var score_panel = $VBoxContainer/ScorePanel
	score_panel.modulate.a = 0
	score_panel.scale = Vector2(0.8, 0.8)
	score_panel.pivot_offset = score_panel.size / 2
	
	retry_button.modulate.a = 0
	category_button.modulate.a = 0
	menu_button.modulate.a = 0
	
	# Animate
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	
	# Title
	tween.tween_property(title_label, "modulate:a", 1.0, 0.4)
	tween.parallel().tween_property(title_label, "position:y", title_label.position.y + 20, 0.4)
	
	# Score panel
	tween.tween_property(score_panel, "modulate:a", 1.0, 0.4)
	tween.parallel().tween_property(score_panel, "scale", Vector2(1, 1), 0.4)
	
	# Buttons
	tween.tween_property(retry_button, "modulate:a", 1.0, 0.25).set_delay(0.1)
	tween.tween_property(category_button, "modulate:a", 1.0, 0.25)
	tween.tween_property(menu_button, "modulate:a", 1.0, 0.25)
	
	# Animate score counting up
	_animate_score_counter()

func _animate_score_counter() -> void:
	var target_score = GameManager.current_score
	var display_score = 0
	
	final_score.text = "Score: 0"
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_method(_update_score_display, 0, target_score, 1.0).set_delay(0.8)

func _update_score_display(value: int) -> void:
	final_score.text = "Score: " + str(value)

func _on_retry_pressed() -> void:
	GameManager.reset_game()
	GameManager.change_scene("res://scenes/quiz.tscn")

func _on_category_pressed() -> void:
	GameManager.change_scene("res://scenes/category_select.tscn")

func _on_menu_pressed() -> void:
	GameManager.change_scene("res://scenes/main_menu.tscn")

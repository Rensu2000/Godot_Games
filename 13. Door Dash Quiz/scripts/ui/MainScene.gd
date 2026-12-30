extends Node2D

# Game settings (from GameManager)
var STARTING_TIME: int
var TIME_BONUS: int
var PLAYER_SPEED: float
const DOOR_SPAWN_DISTANCE: float = 500.0
const MAX_LIVES: int = 3

# Game state
var time_left: int
var score: int = 0
var lives: int = MAX_LIVES
var streak: int = 0
var best_streak: int = 0
var is_game_over: bool = false
var is_paused: bool = false
var current_question: Dictionary = {}

# Node references
@onready var player = $Player
@onready var door = $Door
@onready var camera = $Camera2D
@onready var background = $Background
@onready var timer_label = $UI/HUD/TimerLabel
@onready var score_label = $UI/HUD/ScoreLabel
@onready var lives_container = $UI/HUD/LivesContainer
@onready var streak_label = $UI/HUD/StreakLabel
@onready var timer_bar = $UI/HUD/TimerBar
@onready var question_panel = $UI/QuestionPanel
@onready var question_label = $UI/QuestionPanel/QuestionLabel
@onready var answer_a = $UI/QuestionPanel/AnswerA
@onready var answer_b = $UI/QuestionPanel/AnswerB
@onready var answer_c = $UI/QuestionPanel/AnswerC
@onready var feedback_label = $UI/FeedbackLabel
@onready var game_over_screen = $UI/GameOverScreen
@onready var final_score_label = $UI/GameOverScreen/FinalScoreLabel
@onready var high_score_label = $UI/GameOverScreen/HighScoreLabel
@onready var best_streak_label = $UI/GameOverScreen/BestStreakLabel
@onready var pause_menu = $UI/PauseMenu
@onready var particles = $Particles

# Question bank
var question_bank: Node

# Timer
var countdown_timer: Timer

# Floating text scene
var floating_text_scene = preload("res://scenes/main/FloatingText.tscn")

func _ready():
	# Get difficulty settings
	STARTING_TIME = GameManager.get_setting("starting_time")
	TIME_BONUS = GameManager.get_setting("time_bonus")
	PLAYER_SPEED = GameManager.get_setting("player_speed")
	time_left = STARTING_TIME
	
	# Set player speed
	player.run_speed = PLAYER_SPEED
	
	# Initialize question bank
	question_bank = preload("res://scripts/autoload/QuestionBank.gd").new()
	add_child(question_bank)
	
	# Setup countdown timer
	countdown_timer = Timer.new()
	countdown_timer.wait_time = 1.0
	countdown_timer.timeout.connect(_on_countdown_timeout)
	add_child(countdown_timer)
	countdown_timer.start()
	
	# Setup door
	door.set_player_reference(player)
	door.player_reached_door.connect(_on_player_reached_door)
	
	# Connect answer buttons
	answer_a.pressed.connect(func(): _on_answer_selected(0))
	answer_b.pressed.connect(func(): _on_answer_selected(1))
	answer_c.pressed.connect(func(): _on_answer_selected(2))
	
	# Connect restart and menu buttons
	$UI/GameOverScreen/RestartButton.pressed.connect(_on_restart_pressed)
	$UI/GameOverScreen/MenuButton.pressed.connect(_on_menu_pressed)
	$UI/PauseMenu/ResumeButton.pressed.connect(_on_resume_pressed)
	$UI/PauseMenu/QuitButton.pressed.connect(_on_menu_pressed)
	
	# Hide UI elements initially
	question_panel.visible = false
	feedback_label.visible = false
	game_over_screen.visible = false
	pause_menu.visible = false
	
	# Setup lives display
	update_lives_display()
	
	# Update UI
	update_ui()

func _process(_delta):
	if is_game_over or is_paused:
		return
	
	# Camera follows player
	camera.position.x = player.position.x
	
	# Background follows camera
	background.position.x = camera.position.x

func _input(event):
	if event.is_action_pressed("pause") and not is_game_over:
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	pause_menu.visible = is_paused
	get_tree().paused = is_paused

func _on_resume_pressed():
	toggle_pause()

func _on_countdown_timeout():
	if is_game_over or is_paused:
		return
	
	time_left -= 1
	update_ui()
	
	if time_left <= 0:
		game_over()

func _on_player_reached_door():
	if is_game_over:
		return
	
	# Stop the player
	player.stop_running()
	
	# Show question
	show_question()

func show_question():
	current_question = question_bank.get_random_question()
	
	question_label.text = current_question["question"]
	answer_a.text = "A: " + current_question["options"][0]
	answer_b.text = "B: " + current_question["options"][1]
	answer_c.text = "C: " + current_question["options"][2]
	
	question_panel.visible = true
	feedback_label.visible = false

func _on_answer_selected(answer_index: int):
	if current_question.is_empty():
		return
	
	if answer_index == current_question["correct"]:
		on_correct_answer()
	else:
		on_wrong_answer()

func on_correct_answer():
	score += 1
	streak += 1
	if streak > best_streak:
		best_streak = streak
	
	# Combo bonus
	var bonus_time = TIME_BONUS
	if streak >= 5:
		bonus_time += 5  # Extra bonus for 5+ streak
	elif streak >= 3:
		bonus_time += 2  # Small bonus for 3+ streak
	
	time_left += bonus_time
	
	# Show feedback
	var streak_text = ""
	if streak >= 3:
		streak_text = " 🔥x" + str(streak)
	feedback_label.text = "✓ Correct! +" + str(bonus_time) + "s" + streak_text
	feedback_label.add_theme_color_override("font_color", Color.GREEN)
	feedback_label.visible = true
	
	# Spawn floating score
	spawn_floating_text("+1", Color(1, 1, 0.2))
	if streak >= 3:
		spawn_floating_text("🔥 STREAK x" + str(streak), Color(1, 0.5, 0.1), Vector2(0, 40))
	
	# Play particles
	play_correct_particles()
	
	# Hide question panel
	question_panel.visible = false
	
	# Animate door opening
	animate_door_open()
	
	# Resume player movement
	player.resume_running()
	
	# Spawn new door ahead
	spawn_next_door()
	
	# Update UI
	update_ui()
	
	# Hide feedback after delay
	await get_tree().create_timer(1.0).timeout
	feedback_label.visible = false

func on_wrong_answer():
	streak = 0  # Reset streak
	lives -= 1
	update_lives_display()
	
	# Screen shake
	screen_shake()
	
	# Show feedback
	feedback_label.text = "✗ Wrong! Lives: " + str(lives)
	feedback_label.add_theme_color_override("font_color", Color.RED)
	feedback_label.visible = true
	
	# Spawn floating text
	spawn_floating_text("-1 ❤️", Color.RED)
	
	# Update streak display
	update_ui()
	
	if lives <= 0:
		await get_tree().create_timer(0.5).timeout
		game_over()
	else:
		# Hide feedback after delay
		await get_tree().create_timer(0.8).timeout
		feedback_label.visible = false

func animate_door_open():
	# Fade out and scale animation
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(door, "modulate:a", 0.0, 0.3)
	tween.tween_property(door, "scale", Vector2(1.2, 1.2), 0.3)
	tween.chain().tween_callback(door.open_door)

func screen_shake():
	var original_offset = camera.offset
	var shake_amount = 10.0
	var shake_duration = 0.3
	
	var tween = create_tween()
	for i in range(6):
		var offset = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		tween.tween_property(camera, "offset", original_offset + offset, shake_duration / 6)
	tween.tween_property(camera, "offset", original_offset, 0.05)

func play_correct_particles():
	if particles:
		particles.position = player.position + Vector2(100, -50)
		particles.emitting = true

func spawn_floating_text(text: String, color: Color, offset: Vector2 = Vector2.ZERO):
	var floating = floating_text_scene.instantiate()
	floating.position = player.position + Vector2(50, -100) + offset
	add_child(floating)
	floating.setup(text, color)

func spawn_next_door():
	var door_scene = preload("res://scenes/entities/Door.tscn")
	var new_door = door_scene.instantiate()
	
	new_door.position.x = player.position.x + DOOR_SPAWN_DISTANCE
	new_door.position.y = 442
	
	new_door.set_player_reference(player)
	new_door.player_reached_door.connect(_on_player_reached_door)
	
	add_child(new_door)
	door = new_door

func update_ui():
	timer_label.text = "⏱ " + str(time_left)
	score_label.text = "🏆 " + str(score)
	
	# Update streak display
	if streak >= 3:
		streak_label.text = "🔥 Streak: " + str(streak)
		streak_label.visible = true
	else:
		streak_label.visible = false
	
	# Update timer bar
	var max_time = STARTING_TIME + 30  # Account for bonus time
	timer_bar.value = (float(time_left) / max_time) * 100
	
	# Color timer when low
	if time_left <= 10:
		timer_label.add_theme_color_override("font_color", Color.RED)
		timer_bar.modulate = Color.RED
	else:
		timer_label.remove_theme_color_override("font_color")
		timer_bar.modulate = Color.WHITE

func update_lives_display():
	for i in range(lives_container.get_child_count()):
		var heart = lives_container.get_child(i)
		heart.visible = i < lives

func game_over():
	is_game_over = true
	countdown_timer.stop()
	player.stop_running()
	question_panel.visible = false
	
	# Save high score
	GameManager.save_high_score(score)
	
	# Show game over screen
	final_score_label.text = "Final Score: " + str(score)
	high_score_label.text = "High Score: " + str(GameManager.high_score)
	best_streak_label.text = "Best Streak: " + str(best_streak)
	game_over_screen.visible = true

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")

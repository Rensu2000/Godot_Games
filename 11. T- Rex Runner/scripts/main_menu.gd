# main_menu.gd - Main menu controller
extends Control

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var best_score_label: Label = $VBoxContainer/BestScoreLabel
@onready var start_button: Button = $VBoxContainer/StartButton
@onready var quit_button: Button = $VBoxContainer/QuitButton

func _ready() -> void:
	# Connect buttons
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# Update best score display
	var best = SaveManager.get_high_score()
	if best > 0:
		best_score_label.text = "Best Score: %d" % best
	else:
		best_score_label.text = "No high score yet!"
	
	# Fade in animation
	modulate.a = 0
	var fade_tween = create_tween()
	fade_tween.tween_property(self, "modulate:a", 1.0, 0.5)
	
	# Animate title
	_animate_title()

func _animate_title() -> void:
	"""Subtle bounce animation for title."""
	if title_label:
		# Wait for fade in to complete
		await get_tree().create_timer(0.5).timeout
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(title_label, "position:y", title_label.position.y - 10, 1.0).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(title_label, "position:y", title_label.position.y, 1.0).set_ease(Tween.EASE_IN_OUT)

func _on_start_pressed() -> void:
	"""Start the game."""
	TransitionManager.fade_to_scene("res://scenes/game.tscn")

func _on_quit_pressed() -> void:
	"""Quit the application."""
	get_tree().quit()

func _input(event: InputEvent) -> void:
	# Quick start with jump button
	if event.is_action_pressed("ui_jump"):
		_on_start_pressed()

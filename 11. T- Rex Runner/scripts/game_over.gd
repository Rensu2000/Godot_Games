# game_over.gd - Game over screen controller
extends CanvasLayer

@onready var title_label: Label = $Control/CenterContainer/VBoxContainer/TitleLabel
@onready var score_label: Label = $Control/CenterContainer/VBoxContainer/ScoreLabel
@onready var coins_label: Label = $Control/CenterContainer/VBoxContainer/CoinsLabel
@onready var new_record_label: Label = $Control/CenterContainer/VBoxContainer/NewRecordLabel
@onready var stats_label: Label = $Control/CenterContainer/VBoxContainer/StatsLabel
@onready var comparison_label: Label = $Control/CenterContainer/VBoxContainer/ComparisonLabel
@onready var obstacle_label: Label = $Control/CenterContainer/VBoxContainer/ObstacleLabel
@onready var retry_button: Button = $Control/CenterContainer/VBoxContainer/RetryButton
@onready var menu_button: Button = $Control/CenterContainer/VBoxContainer/MenuButton

var displayed_score: int = 0
var target_score: int = 0

func _ready() -> void:
	# Connect buttons
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	# Process while game over
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Hide optional labels by default
	if new_record_label:
		new_record_label.hide()
	if comparison_label:
		comparison_label.hide()

func _process(delta: float) -> void:
	# Count up score animation
	if displayed_score < target_score:
		var diff = target_score - displayed_score
		var change = max(1, int(diff * 5 * delta))
		displayed_score = min(displayed_score + change, target_score)
		if score_label:
			score_label.text = "Score: %d" % displayed_score

func show_game_over(final_score: int, coins_collected: int, is_new_record: bool, 
					obstacles_dodged: int, distance: float, obstacle_type: String) -> void:
	"""Display the game over screen with stats."""
	# Start score count-up animation
	displayed_score = 0
	target_score = final_score
	
	if coins_label:
		coins_label.text = "Coins: %d" % coins_collected
	
	# Show session statistics
	if stats_label:
		var _time_survived = distance * 10.0 / Settings.RUN_SPEED_START  # Rough estimate
		stats_label.text = "Distance: %.0fm | Obstacles Dodged: %d" % [distance, obstacles_dodged]
	
	# Show what killed the player
	if obstacle_label:
		var killed_by = "Unknown"
		if obstacle_type == "bomb":
			killed_by = "💣 Bomb"
		elif obstacle_type == "bird":
			killed_by = "🦅 Bird"
		obstacle_label.text = "Defeated by: %s" % killed_by
	
	# Show new record or comparison
	if is_new_record:
		if new_record_label:
			new_record_label.show()
			_animate_new_record()
		if comparison_label:
			comparison_label.hide()
	else:
		if new_record_label:
			new_record_label.hide()
		
		# Show comparison to previous run
		var prev_score = SaveManager.get_previous_run_score()
		if comparison_label and prev_score > 0:
			var diff = final_score - prev_score
			if diff > 0:
				comparison_label.text = "↑ +%d points from last run!" % diff
				comparison_label.modulate = Color(0.3, 1, 0.3)
			elif diff < 0:
				comparison_label.text = "↓ %d points from last run" % abs(diff)
				comparison_label.modulate = Color(1, 0.5, 0.5)
			else:
				comparison_label.text = "Same score as last run"
				comparison_label.modulate = Color(0.9, 0.9, 0.9)
			comparison_label.show()
	
	# Animate entrance
	var control = $Control
	control.modulate.a = 0
	var tween = create_tween()
	tween.tween_property(control, "modulate:a", 1.0, 0.5)

func _animate_new_record() -> void:
	"""Flash animation for new record text."""
	if new_record_label:
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(new_record_label, "modulate", Color.GOLD, 0.5)
		tween.tween_property(new_record_label, "modulate", Color.WHITE, 0.5)

func _on_retry_pressed() -> void:
	"""Restart the game."""
	TransitionManager.fade_to_scene("res://scenes/game.tscn")

func _on_menu_pressed() -> void:
	"""Return to main menu."""
	TransitionManager.fade_to_scene("res://scenes/main_menu.tscn")

func _input(event: InputEvent) -> void:
	if not visible:
		return
	
	# Quick restart with jump or restart button
	if event.is_action_pressed("ui_jump") or event.is_action_pressed("ui_restart"):
		_on_retry_pressed()

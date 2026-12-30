extends CanvasLayer
class_name UI

## Reference to UI elements
@onready var life_bar: ProgressBar = $MarginContainer/VBoxContainer/LifeBar
@onready var emoji_label: Label = $MarginContainer/VBoxContainer/HBoxContainer/EmojiLabel
@onready var life_percent_label: Label = $MarginContainer/VBoxContainer/HBoxContainer/LifePercentLabel

## Score display
@onready var score_label: Label = $ScoreContainer/ScoreLabel
@onready var combo_label: Label = $ScoreContainer/ComboLabel

## Power-up timer labels
@onready var shield_timer_label: Label = $MarginContainer/VBoxContainer/PowerUpTimers/ShieldTimer
@onready var speed_timer_label: Label = $MarginContainer/VBoxContainer/PowerUpTimers/SpeedTimer
@onready var slowdown_timer_label: Label = $MarginContainer/VBoxContainer/PowerUpTimers/SlowdownTimer

## Win/Lose overlay
@onready var game_over_panel: Panel = $GameOverPanel
@onready var game_over_label: Label = $GameOverPanel/VBoxContainer/ResultLabel
@onready var stats_label: Label = $GameOverPanel/VBoxContainer/StatsLabel
@onready var stars_label: Label = $GameOverPanel/VBoxContainer/StarsLabel
@onready var restart_button: Button = $GameOverPanel/VBoxContainer/ButtonContainer/RestartButton
@onready var menu_button: Button = $GameOverPanel/VBoxContainer/ButtonContainer/MenuButton

## Flash overlay
@onready var flash_overlay: ColorRect = $FlashOverlay

## Life bar colors for gradient
const LIFE_COLOR_FULL = Color(0.2, 0.9, 0.2)  # Green
const LIFE_COLOR_MID = Color(1.0, 0.9, 0.1)   # Yellow
const LIFE_COLOR_LOW = Color(0.9, 0.2, 0.2)   # Red

## Current life value (0-100)
var current_life: float = 50.0

## Reference to powerup manager
var powerup_manager: PowerupManager

## Emoji states
const EMOJI_HAPPY = "😊"
const EMOJI_NEUTRAL = "😐"
const EMOJI_SAD = "😢"

## Life bar pulsing
var pulse_active: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Setup initial UI state
	update_life_display(current_life)
	
	# Hide game over panel initially
	if game_over_panel:
		game_over_panel.visible = false
	
	# Hide flash overlay
	if flash_overlay:
		flash_overlay.visible = false
		flash_overlay.modulate.a = 0.0
	
	# Connect restart button
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	if menu_button:
		menu_button.pressed.connect(_on_menu_pressed)

func _process(_delta: float) -> void:
	# Update power-up timers
	if powerup_manager:
		_update_powerup_timers()
	
	# Pulse life bar when critical
	if pulse_active and life_bar:
		var pulse = (sin(Time.get_ticks_msec() / 200.0) + 1) / 2  # 0 to 1
		life_bar.modulate = LIFE_COLOR_LOW.lerp(Color.WHITE, pulse * 0.3)

func update_life_display(life: float) -> void:
	"""Update the life bar and emoji based on current life value"""
	current_life = clamp(life, 0.0, 100.0)
	
	# Update progress bar value
	if life_bar:
		life_bar.value = current_life
		
		# Color gradient based on life
		if current_life >= 67.0:
			life_bar.modulate = LIFE_COLOR_FULL
			pulse_active = false
		elif current_life >= 34.0:
			life_bar.modulate = LIFE_COLOR_MID
			pulse_active = false
		else:
			life_bar.modulate = LIFE_COLOR_LOW
			pulse_active = true  # Enable pulsing when critical
	
	# Update percentage label
	if life_percent_label:
		life_percent_label.text = "%d%%" % int(current_life)
	
	# Update emoji based on life percentage
	if emoji_label:
		if current_life >= 67.0:
			emoji_label.text = EMOJI_HAPPY
			emoji_label.modulate = Color.GREEN
		elif current_life >= 34.0:
			emoji_label.text = EMOJI_NEUTRAL
			emoji_label.modulate = Color.YELLOW
		else:
			emoji_label.text = EMOJI_SAD
			emoji_label.modulate = Color.RED
	
	# Check for win/lose conditions
	if current_life >= 100.0:
		show_game_over(true)
	elif current_life <= 0.0:
		show_game_over(false)

func update_score_display(score: int, combo: int) -> void:
	"""Update score and combo display"""
	if score_label:
		score_label.text = "Score: %d" % score
	if combo_label:
		if combo >= 2:
			combo_label.text = "%dx Combo!" % combo
			combo_label.visible = true
			# Animate combo label
			var tween = create_tween()
			tween.tween_property(combo_label, "scale", Vector2(1.3, 1.3), 0.1)
			tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.1)
		else:
			combo_label.visible = false

func flash_screen(color: Color) -> void:
	"""Flash the screen with a color overlay"""
	if flash_overlay:
		flash_overlay.color = color
		flash_overlay.visible = true
		flash_overlay.modulate.a = 1.0
		
		var tween = create_tween()
		tween.tween_property(flash_overlay, "modulate:a", 0.0, 0.3)
		tween.tween_callback(func(): flash_overlay.visible = false)

func _update_powerup_timers() -> void:
	"""Update the display of active power-up timers"""
	if shield_timer_label:
		var shield_time = powerup_manager.get_shield_time_remaining()
		if shield_time > 0:
			shield_timer_label.text = "🛡️ Shield: %.1fs" % shield_time
			shield_timer_label.visible = true
		else:
			shield_timer_label.visible = false
	
	if speed_timer_label:
		var speed_time = powerup_manager.get_speed_time_remaining()
		if speed_time > 0:
			speed_timer_label.text = "⚡ Speed: %.1fs" % speed_time
			speed_timer_label.visible = true
		else:
			speed_timer_label.visible = false
	
	if slowdown_timer_label:
		var slowdown_time = powerup_manager.get_slowdown_time_remaining()
		if slowdown_time > 0:
			slowdown_timer_label.text = "🐢 Slowdown: %.1fs" % slowdown_time
			slowdown_timer_label.visible = true
		else:
			slowdown_timer_label.visible = false

func show_game_over(won: bool) -> void:
	"""Display the game over screen with stats"""
	GameManager.save_high_score()
	
	if game_over_panel and game_over_label:
		game_over_panel.visible = true
		
		if won:
			game_over_label.text = "🎉 YOU WIN! 🎉"
			game_over_label.modulate = Color.GREEN
		else:
			game_over_label.text = "💀 GAME OVER 💀"
			game_over_label.modulate = Color.RED
		
		# Show stats
		if stats_label:
			stats_label.text = """Score: %d
High Score: %d
Items Caught: %d
Max Combo: %dx
Time: %.1fs""" % [
				GameManager.current_score,
				GameManager.high_score,
				GameManager.items_caught,
				GameManager.max_combo,
				GameManager.time_survived
			]
		
		# Show stars
		if stars_label:
			var stars = GameManager.get_star_rating()
			var star_text = ""
			for i in range(3):
				if i < stars:
					star_text += "⭐"
				else:
					star_text += "☆"
			stars_label.text = star_text
		
		# Pause the game
		get_tree().paused = true

func _on_restart_pressed() -> void:
	"""Restart the game"""
	print("Restart button pressed!")
	get_tree().paused = false
	GameManager.reset_stats()
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	"""Return to main menu"""
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func set_powerup_manager(manager: PowerupManager) -> void:
	"""Set reference to the powerup manager"""
	powerup_manager = manager

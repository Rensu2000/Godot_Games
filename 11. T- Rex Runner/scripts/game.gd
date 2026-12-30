# game.gd - Main game controller
extends Node2D

# Game state
var score: int = 0
var coins: int = 0
var run_speed: float = Settings.RUN_SPEED_START
var elapsed_time: float = 0.0
var is_game_over: bool = false
var is_paused: bool = false
var distance_traveled: float = 0.0

# Combo system
var combo_count: int = 0
var combo_reset_timer: float = 0.0
var obstacles_dodged: int = 0

# Tutorial
var tutorial_active: bool = false
var tutorial_jump_done: bool = false
var tutorial_duck_done: bool = false

# Tracking
var active_obstacles: Array = []
var last_obstacle_killed_type: String = ""

# References
@onready var player: CharacterBody2D = $PlayerTRex
@onready var obstacle_spawner: Node2D = $ObstacleSpawner
@onready var pool: Node = $Pool
@onready var hud: CanvasLayer = $HUD
@onready var difficulty_timer: Timer = $DifficultyTimer
@onready var parallax_bg: ParallaxBackground = $ParallaxBackground
@onready var ground: Node2D = $Ground
@onready var pause_menu: Control = $PauseMenu
@onready var game_over_screen: CanvasLayer = $GameOverScreen
@onready var camera: Camera2D = $Camera2D
@onready var coin_particles: GPUParticles2D = $CoinParticles
@onready var speed_lines: GPUParticles2D = $SpeedLines
@onready var tutorial_label: Label = $TutorialLabel

# Screen shake
var shake_timer: float = 0.0
var shake_intensity: float = 0.0

func _ready() -> void:
	# Connect signals
	player.player_died.connect(_on_player_died)
	player.coin_collected.connect(_on_coin_collected)
	difficulty_timer.timeout.connect(_on_difficulty_timer_timeout)
	obstacle_spawner.obstacle_spawned.connect(_on_obstacle_spawned)
	
	# Connect tutorial manager
	if TutorialManager:
		TutorialManager.tutorial_completed.connect(_on_tutorial_completed)
	
	# Connect difficulty manager
	if DifficultyManager:
		DifficultyManager.milestone_reached.connect(_on_milestone_reached)
	
	# Setup spawner
	obstacle_spawner.pool = pool
	obstacle_spawner.player = player
	
	# Hide menus
	if pause_menu:
		pause_menu.hide()
	if game_over_screen:
		game_over_screen.hide()
	
	# Check tutorial
	if TutorialManager and TutorialManager.should_show_tutorial():
		tutorial_active = true
		TutorialManager.start_tutorial()
		_show_tutorial_hint(TutorialManager.get_step_hint(TutorialManager.TutorialStep.JUMP))
	else:
		if tutorial_label:
			tutorial_label.hide()
	
	# Start game
	start_game()

func _process(delta: float) -> void:
	if is_game_over:
		return
	
	# Handle pause input
	if Input.is_action_just_pressed("ui_pause"):
		toggle_pause()
	
	if is_paused:
		return
	
	# Update elapsed time
	elapsed_time += delta
	distance_traveled = elapsed_time * (run_speed / 10.0)  # Convert to meters
	
	# Increase speed over time
	run_speed = min(
		Settings.RUN_SPEED_MAX,
		Settings.RUN_SPEED_START + (elapsed_time * Settings.SPEED_INCREASE_PER_SECOND)
	)
	
	# Update spawner speed
	obstacle_spawner.set_run_speed(run_speed)
	
	# Update score from distance
	score = int(elapsed_time * Settings.DISTANCE_SCORE_RATE) + (coins * Settings.COIN_VALUE)
	
	# Add combo bonus
	if combo_count > 1:
		score += (combo_count - 1) * Settings.COMBO_MULTIPLIER
	
	# Update HUD
	hud.update_score(score)
	hud.update_speed(run_speed)
	hud.update_distance(distance_traveled)
	
	# Update combo timer
	if combo_reset_timer > 0:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0:
			_reset_combo()
	
	# Check for near misses
	_check_near_misses()
	
	# Update difficulty manager
	if DifficultyManager:
		DifficultyManager.update_difficulty(elapsed_time)
		DifficultyManager.check_milestone(score)
	
	# Update parallax
	_update_parallax(delta)
	
	# Update screen shake
	_update_shake(delta)
	
	# Update speed lines
	if speed_lines:
		speed_lines.emitting = run_speed >= Settings.SPEED_LINES_THRESHOLD
	
	# Tutorial checks
	if tutorial_active:
		_update_tutorial()

func _update_parallax(delta: float) -> void:
	"""Scroll parallax background based on run speed."""
	if parallax_bg:
		parallax_bg.scroll_offset.x -= run_speed * delta * 0.5

func _update_shake(delta: float) -> void:
	"""Apply screen shake effect."""
	if shake_timer > 0:
		shake_timer -= delta
		if camera:
			camera.offset = Vector2(
				randf_range(-shake_intensity, shake_intensity),
				randf_range(-shake_intensity, shake_intensity)
			)
	else:
		if camera:
			camera.offset = Vector2.ZERO

func _check_near_misses() -> void:
	"""Check if player is close to obstacles without hitting them."""
	if not player:
		return
	
	var player_pos = player.global_position
	for obs in active_obstacles:
		if not is_instance_valid(obs):
			continue
		
		var obs_pos = obs.global_position
		var distance = abs(player_pos.x - obs_pos.x)
		
		# If obstacle just passed player
		if distance < Settings.NEAR_MISS_DISTANCE and obs_pos.x < player_pos.x:
			if obs.has_meta("near_miss_triggered"):
				continue
			
			obs.set_meta("near_miss_triggered", true)
			hud.show_near_miss()
			
			# Award combo
			_increment_combo()
			obstacles_dodged += 1

func _increment_combo() -> void:
	"""Increase combo counter."""
	combo_count += 1
	combo_reset_timer = Settings.COMBO_RESET_TIME
	hud.update_combo(combo_count)

func _reset_combo() -> void:
	"""Reset combo to zero."""
	combo_count = 0
	hud.update_combo(0)

func start_game() -> void:
	"""Initialize and start a new game."""
	score = 0
	coins = 0
	run_speed = Settings.RUN_SPEED_START
	elapsed_time = 0.0
	is_game_over = false
	is_paused = false
	distance_traveled = 0.0
	combo_count = 0
	combo_reset_timer = 0.0
	obstacles_dodged = 0
	active_obstacles.clear()
	
	# Reset time scale (in case it was frozen)
	Engine.time_scale = 1.0
	
	# Reset difficulty manager
	if DifficultyManager:
		DifficultyManager.reset()
	
	# Reset player
	player.reset_player()
	
	# Reset spawner
	obstacle_spawner.reset()
	obstacle_spawner.start_spawning()
	
	# Start difficulty timer
	difficulty_timer.wait_time = Settings.DIFFICULTY_INCREASE_INTERVAL
	difficulty_timer.start()
	
	# Update HUD
	hud.update_score(0)
	hud.update_coins(0)
	hud.update_combo(0)
	hud.update_distance(0)
	hud.update_best_score(SaveManager.get_high_score())
	
	# Hide menus
	if pause_menu:
		pause_menu.hide()
	if game_over_screen:
		game_over_screen.hide()
	
	get_tree().paused = false

func toggle_pause() -> void:
	"""Toggle pause state."""
	is_paused = !is_paused
	get_tree().paused = is_paused
	
	if pause_menu:
		pause_menu.visible = is_paused
		if is_paused:
			pause_menu.update_stats(score, distance_traveled, obstacles_dodged)

func _on_player_died() -> void:
	"""Handle player death."""
	if is_game_over:
		return
	
	is_game_over = true
	
	# Stop spawning
	obstacle_spawner.stop_spawning()
	difficulty_timer.stop()
	
	# Screen shake
	shake_timer = Settings.SHAKE_DURATION
	shake_intensity = Settings.SHAKE_INTENSITY
	
	# Freeze effect - slow down time dramatically
	Engine.time_scale = 0.1
	
	# Wait briefly in slow motion
	await get_tree().create_timer(0.3, true, false, true).timeout
	
	# Complete freeze
	Engine.time_scale = 0.0
	
	# Check for high score
	var is_new_record = SaveManager.save_high_score(score)
	
	# Wait a bit while frozen, using unscaled time
	await get_tree().create_timer(0.5, true, false, true).timeout
	
	# Restore time scale so UI can display
	Engine.time_scale = 1.0
	
	# Show game over screen
	_show_game_over(is_new_record)

func _on_coin_collected(_value: int) -> void:
	"""Handle coin collection."""
	coins += 1
	hud.update_coins(coins)
	SaveManager.add_coins(1)
	
	# Spawn coin particles at player position
	if coin_particles:
		coin_particles.global_position = player.global_position
		coin_particles.restart()
	
	# Tutorial check
	if tutorial_active and not TutorialManager.get_current_step() >= TutorialManager.TutorialStep.COMPLETED:
		if TutorialManager.get_current_step() == TutorialManager.TutorialStep.COLLECT_COIN:
			TutorialManager.complete_step(TutorialManager.TutorialStep.COLLECT_COIN)

func _on_difficulty_timer_timeout() -> void:
	"""Increase difficulty periodically."""
	obstacle_spawner.increase_difficulty()

func _on_obstacle_spawned(obstacle: Node) -> void:
	"""Track spawned obstacles."""
	active_obstacles.append(obstacle)
	
	# Store obstacle type for game over screen
	if obstacle.has_method("get_type"):
		last_obstacle_killed_type = obstacle.get_type()
	elif obstacle.name.begins_with("Bomb"):
		last_obstacle_killed_type = "bomb"
	elif obstacle.name.begins_with("Bird"):
		last_obstacle_killed_type = "bird"

func _on_milestone_reached(_milestone: int, message: String) -> void:
	"""Display milestone celebration."""
	hud.show_milestone(_milestone, message)

func _update_tutorial() -> void:
	"""Update tutorial state based on player actions."""
	if not tutorial_active or not TutorialManager:
		return
	
	var current_step = TutorialManager.get_current_step()
	
	# Check jump
	if current_step == TutorialManager.TutorialStep.JUMP and not tutorial_jump_done:
		if Input.is_action_just_pressed("ui_jump"):
			tutorial_jump_done = true
			TutorialManager.complete_step(TutorialManager.TutorialStep.JUMP)
			_show_tutorial_hint(TutorialManager.get_step_hint(TutorialManager.TutorialStep.DUCK))
	
	# Check duck
	elif current_step == TutorialManager.TutorialStep.DUCK and not tutorial_duck_done:
		if Input.is_action_just_pressed("ui_duck"):
			tutorial_duck_done = true
			TutorialManager.complete_step(TutorialManager.TutorialStep.DUCK)
			_show_tutorial_hint(TutorialManager.get_step_hint(TutorialManager.TutorialStep.COLLECT_COIN))

func _show_tutorial_hint(hint: String) -> void:
	"""Display tutorial hint."""
	if tutorial_label:
		tutorial_label.text = hint
		tutorial_label.show()
		
		# Fade animation
		var tween = create_tween()
		tween.tween_property(tutorial_label, "modulate:a", 1.0, 0.3)

func _on_tutorial_completed() -> void:
	"""Hide tutorial when completed."""
	tutorial_active = false
	if tutorial_label:
		var tween = create_tween()
		tween.tween_property(tutorial_label, "modulate:a", 0.0, 0.5)
		tween.tween_callback(tutorial_label.hide)

func _show_game_over(is_new_record: bool) -> void:
	"""Display game over screen."""
	if game_over_screen:
		game_over_screen.show_game_over(
			score,
			coins,
			is_new_record,
			obstacles_dodged,
			distance_traveled,
			last_obstacle_killed_type
		)
		game_over_screen.show()

func restart_game() -> void:
	"""Restart the game."""
	# Reload the scene
	get_tree().reload_current_scene()

func return_to_menu() -> void:
	"""Return to main menu."""
	get_tree().paused = false
	TransitionManager.fade_to_scene("res://scenes/main_menu.tscn")

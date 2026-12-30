extends Node

# Game state
enum GameState { PLAYING, PAUSED, GAME_OVER, LEVEL_COMPLETE }
var current_state = GameState.PLAYING

# Player lives
var max_lives = 3
var current_lives = 3

# Score tracking
var level_start_time: float = 0.0
var was_hit_this_level: bool = false

# Time Attack mode
var time_attack_timer: float = 60.0
var is_time_attack: bool = false

# Endless mode
var is_endless: bool = false

# References
@onready var player = $"../Player"
@onready var level_manager = $"../LevelManager"
@onready var hud = $HUD
@onready var level_label = $HUD/LevelLabel
@onready var lives_label = $HUD/LivesLabel
@onready var score_label = $HUD/ScoreLabel
@onready var timer_label = $HUD/TimerLabel
@onready var flash_overlay = $FlashOverlay
@onready var level_complete_screen = $LevelCompleteScreen
@onready var game_over_screen = $GameOverScreen
@onready var pause_menu = $PauseMenu
@onready var taggers_container = $"../Taggers"

func _ready():
	# Connect player signals
	player.player_tagged.connect(_on_player_tagged)
	player.reached_goal.connect(_on_player_reached_goal)
	
	# Connect UI signals
	level_complete_screen.next_level_pressed.connect(_on_next_level)
	game_over_screen.retry_pressed.connect(_on_retry)
	game_over_screen.main_menu_pressed.connect(_on_main_menu)
	
	# Connect pause menu signals
	pause_menu.resume_pressed.connect(_on_pause_resume)
	pause_menu.restart_pressed.connect(_on_retry)
	pause_menu.main_menu_pressed.connect(_on_main_menu)
	
	# Initialize game based on mode
	setup_game_mode()
	start_game()
	
	# Start gameplay music
	AudioManager.play_music("game_music")
	
	# Show tutorial for first-time players
	if GameData.should_show_tutorial():
		show_tutorial()

func setup_game_mode():
	# Set lives based on difficulty
	max_lives = GameData.get_lives()
	
	# Check game mode
	match GameData.current_mode:
		"time_attack":
			is_time_attack = true
			time_attack_timer = 60.0
			timer_label.show()
		"endless":
			is_endless = true
			max_lives = 1
			timer_label.hide()
		_:
			is_time_attack = false
			is_endless = false
			timer_label.hide()

func start_game():
	current_lives = max_lives
	GameData.reset_score()
	level_manager.load_level(1)
	level_start_time = Time.get_unix_time_from_system()
	was_hit_this_level = false
	update_hud()
	hide_all_screens()
	current_state = GameState.PLAYING

func _process(delta):
	# Handle pause input
	if Input.is_action_just_pressed("ui_cancel"):
		toggle_pause()
		return
	
	if current_state == GameState.PLAYING:
		# Check collision with taggers every frame
		player.check_collision_with_taggers(taggers_container)
		
		# Time attack countdown
		if is_time_attack:
			time_attack_timer -= delta
			timer_label.text = "Time: " + str(int(time_attack_timer))
			
			# Play ticking sound when low on time
			if time_attack_timer <= 10 and time_attack_timer > 0:
				if not AudioManager.ambient_player.playing:
					AudioManager.play_ambient("clock_tick", true)
			
			if time_attack_timer <= 0:
				AudioManager.stop_ambient()
				game_over()

func toggle_pause():
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		pause_menu.show_menu()
	elif current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		pause_menu.hide_menu()

func _on_pause_resume():
	current_state = GameState.PLAYING

func _on_player_tagged():
	if current_state != GameState.PLAYING:
		return
	
	was_hit_this_level = true
	
	# Flash red
	flash_red()
	
	# Decrease lives
	current_lives -= 1
	update_hud()
	
	if current_lives <= 0:
		game_over()
	else:
		# Reset player position with brief invincibility
		await get_tree().create_timer(0.5).timeout
		player.reset_position()

func _on_player_reached_goal():
	if current_state != GameState.PLAYING:
		return
	
	# Calculate score
	var time_taken = Time.get_unix_time_from_system() - level_start_time
	var _points = GameData.add_level_score(time_taken, current_lives, was_hit_this_level)
	
	# For endless mode, track highest level
	if is_endless:
		var current_level = level_manager.get_current_level()
		if current_level > GameData.get_high_score("endless"):
			GameData.high_scores["endless"] = current_level
			GameData.save_data()
	
	update_hud()
	
	current_state = GameState.LEVEL_COMPLETE
	level_complete_screen.show_screen(level_manager.get_current_level())

func _on_next_level():
	var next_level = level_manager.get_current_level() + 1
	level_manager.load_level(next_level)
	player.reset_position()
	level_start_time = Time.get_unix_time_from_system()
	was_hit_this_level = false
	update_hud()
	hide_all_screens()
	current_state = GameState.PLAYING

func _on_retry():
	# Restart current level
	current_lives = max_lives
	GameData.reset_score()
	if is_time_attack:
		time_attack_timer = 60.0
	level_manager.load_level(1)
	player.reset_position()
	level_start_time = Time.get_unix_time_from_system()
	was_hit_this_level = false
	update_hud()
	hide_all_screens()
	current_state = GameState.PLAYING
	
	# Resume game music
	AudioManager.play_music("game_music", 0.5)

func _on_main_menu():
	# Stop all music when going to main menu
	AudioManager.stop_music(0.5)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func game_over():
	current_state = GameState.GAME_OVER
	
	# Stop ambient sounds
	AudioManager.stop_ambient()
	
	# Play game over music (very loud)
	AudioManager.play_music("game_over_music", 0.5, 5.0)
	
	# Check for high score
	var _is_new_high = GameData.check_high_score()
	
	game_over_screen.show_screen()

func update_hud():
	level_label.text = "Level: " + str(level_manager.get_current_level())
	lives_label.text = "Lives: " + str(current_lives)
	score_label.text = "Score: " + str(GameData.current_score)
	
	if is_time_attack:
		timer_label.text = "Time: " + str(int(time_attack_timer))

func hide_all_screens():
	level_complete_screen.hide()
	game_over_screen.hide()
	pause_menu.hide()

func flash_red():
	flash_overlay.modulate = Color(1, 0, 0, 0.5)
	var tween = create_tween()
	tween.tween_property(flash_overlay, "modulate", Color(1, 0, 0, 0), 0.3)

func show_tutorial():
	var tutorial_scene = preload("res://scenes/tutorial.tscn")
	var tutorial = tutorial_scene.instantiate()
	add_child(tutorial)
	
	# Pause the game while tutorial is showing
	current_state = GameState.PAUSED
	
	# Resume when tutorial is completed
	tutorial.tutorial_completed.connect(_on_tutorial_completed)

func _on_tutorial_completed():
	current_state = GameState.PLAYING

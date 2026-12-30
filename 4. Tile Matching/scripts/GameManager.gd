extends Node

# GameManager - Central game controller managing all gameplay logic

@onready var grid_container: GridContainer = $GameUI/CenterContainer/GridContainer
@onready var timer_label: Label = $GameUI/TopBar/TimerContainer/TimerLabel
@onready var score_label: Label = $GameUI/TopBar/ScoreContainer/ScoreLabel
@onready var level_label: Label = $GameUI/TopBar/LevelContainer/LevelLabel
@onready var pause_button: Button = $GameUI/TopBar/PauseButton
@onready var game_timer: Timer = $GameTimer
@onready var countdown_label: Label = $GameUI/CountdownLabel
@onready var progress_label: Label = $GameUI/TopBar/ProgressContainer/ProgressLabel

# Particle effect scene
const MATCH_PARTICLES = preload("res://scenes/MatchParticles.tscn")
const PAUSE_MENU = preload("res://scenes/PauseMenu.tscn")

var pause_menu: CanvasLayer

var grid_generator: GridGenerator
var current_level: int = 1
var current_score: int = 0
var time_remaining: float = 60.0
var selected_tiles: Array = []
var all_tiles: Array = []
var is_paused: bool = false
var checking_match: bool = false
var camera_shake_amount: float = 0.0
var total_matches: int = 0
var completed_matches: int = 0

# Level configurations
var level_settings = {
	1: {"name": "Easy", "time": 60.0, "multiplier": 1.0, "base_points": 100},
	2: {"name": "Medium", "time": 45.0, "multiplier": 1.5, "base_points": 100},
	3: {"name": "Hard", "time": 30.0, "multiplier": 2.0, "base_points": 100}
}

func _ready():
	# Create grid generator
	grid_generator = GridGenerator.new()
	add_child(grid_generator)
	
	# Create pause menu
	pause_menu = PAUSE_MENU.instantiate()
	add_child(pause_menu)
	pause_menu.resume_pressed.connect(_on_resume_pressed)
	pause_menu.main_menu_pressed.connect(_on_main_menu_pressed)
	
	# Connect signals
	pause_button.pressed.connect(_on_pause_pressed)
	game_timer.timeout.connect(_on_game_timer_timeout)
	
	# Start the game with current level from GameState
	start_level(GameState.current_level)

func _process(delta):
	if not is_paused and time_remaining > 0:
		time_remaining -= delta
		timer_label.text = "Time: %d" % int(time_remaining)
		
		# Timer warning at 10 seconds
		if time_remaining <= 10 and int(time_remaining) == 10:
			AudioManager.play_timer_warning()
		
		# Flash timer red when low
		if time_remaining <= 10:
			var intensity = sin(time_remaining * 10) * 0.5 + 0.5
			timer_label.modulate = Color(1.0, intensity, intensity)
		else:
			timer_label.modulate = Color.WHITE
		
		if time_remaining <= 0:
			game_over()

func _input(event):
	# ESC key to toggle pause
	if event.is_action_pressed("ui_cancel"):
		_on_pause_pressed()

func start_level(level_num: int):
	current_level = level_num
	# Use GameState for score persistence
	current_score = GameState.current_score
	selected_tiles.clear()
	completed_matches = 0
	
	# Get level settings
	var settings = level_settings.get(level_num, level_settings[1])
	time_remaining = settings["time"]
	
	# Update UI
	level_label.text = "Level: %s" % settings["name"]
	score_label.text = "Score: %d" % current_score
	timer_label.text = "Time: %d" % int(time_remaining)
	
	# Generate grid
	all_tiles = grid_generator.generate_grid(grid_container, level_num)
	
	# Calculate total matches needed (total tiles / 3)
	total_matches = all_tiles.size() / 3
	progress_label.text = "Matches: 0/%d" % total_matches
	
	# Connect tile signals
	for tile in all_tiles:
		tile.tile_clicked.connect(_on_tile_clicked)
	
	# Reveal all tiles for 3 seconds (preview phase)
	await _preview_tiles()


func _preview_tiles():
	# Pause the game during preview
	is_paused = true
	
	# Flip all tiles to show fruits
	for tile in all_tiles:
		tile.flip_to_front()
	
	# Show countdown: 3... 2... 1... GO!
	countdown_label.visible = true
	for i in range(3, 0, -1):
		countdown_label.text = str(i)
		countdown_label.modulate = Color.WHITE
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(countdown_label, "scale", Vector2(1.5, 1.5), 0.3)
		tween.tween_property(countdown_label, "modulate:a", 0.0, 0.8)
		await get_tree().create_timer(1.0).timeout
		countdown_label.scale = Vector2.ONE
	
	# Show GO!
	countdown_label.text = "GO!"
	countdown_label.modulate = Color(0.3, 1.0, 0.3)
	var go_tween = create_tween()
	go_tween.set_parallel(true)
	go_tween.tween_property(countdown_label, "scale", Vector2(2.0, 2.0), 0.3)
	go_tween.tween_property(countdown_label, "modulate:a", 0.0, 0.5)
	await get_tree().create_timer(0.5).timeout
	
	countdown_label.visible = false
	countdown_label.scale = Vector2.ONE
	
	# Flip all tiles back
	for tile in all_tiles:
		tile.flip_to_back()
	
	# Wait for flip animation to complete
	await get_tree().create_timer(0.3).timeout
	
	# Unpause and start the game
	is_paused = false



func _on_tile_clicked(tile):
	# Ignore clicks if checking match or paused
	if checking_match or is_paused:
		return
	
	# Don't select more than 3 tiles
	if selected_tiles.size() >= 3:
		return
	
	# Don't select already selected tiles
	if tile in selected_tiles:
		return
	
	# Add to selected and flip
	selected_tiles.append(tile)
	tile.flip_to_front()
	
	# Add glow effect to selected tile
	tile.modulate = Color(1.2, 1.2, 1.0)  # Slight yellow glow
	
	# Check if we have 3 tiles selected
	if selected_tiles.size() == 3:
		checking_match = true
		# Add small delay before checking match
		await get_tree().create_timer(0.5).timeout
		check_match()

func check_match():
	# Check if all 3 selected tiles have the same symbol_id
	var first_id = selected_tiles[0].symbol_id
	var is_match = true
	
	for tile in selected_tiles:
		if tile.symbol_id != first_id:
			is_match = false
			break
	
	if is_match:
		# Match found!
		AudioManager.play_match_success()
		_handle_match()
	else:
		# No match - flip back with shake animation
		AudioManager.play_match_fail()
		# Shake tiles
		for tile in selected_tiles:
			tile.shake()
		await get_tree().create_timer(0.5).timeout
		for tile in selected_tiles:
			tile.flip_to_back()
			# Reset glow
			tile.modulate = Color.WHITE
		selected_tiles.clear()
		checking_match = false

func _handle_match():
	# Spawn particle effects at each matched tile
	for tile in selected_tiles:
		var particles = MATCH_PARTICLES.instantiate()
		get_tree().root.add_child(particles)
		particles.global_position = tile.global_position
		particles.emit_at_position(tile.global_position)
	
	# Mark tiles as matched and remove them
	for tile in selected_tiles:
		tile.mark_as_matched()
	
	# Update score
	var settings = level_settings[current_level]
	var points = int(settings["base_points"] * settings["multiplier"])
	current_score += points
	completed_matches += 1
	progress_label.text = "Matches: %d/%d" % [completed_matches, total_matches]
	score_label.text = "Score: %d" % current_score
	
	# Show floating score popup
	_show_score_popup(points, selected_tiles[1].global_position)
	
	selected_tiles.clear()
	checking_match = false
	
	# Check if level is complete
	check_level_complete()

func check_level_complete():
	var all_matched = true
	for tile in all_tiles:
		if not tile.is_matched:
			all_matched = false
			break
	
	if all_matched:
		level_complete()

func level_complete():
	is_paused = true
	
	# Play success sound
	AudioManager.play_level_complete()
	
	# Update GameState
	GameState.current_score = current_score
	GameState.advance_level()
	SaveSystem.update_high_score(current_score)
	SaveSystem.update_highest_level(current_level + 1)
	
	# Go to next level screen
	if current_level < 3:
		get_tree().change_scene_to_file("res://scenes/NextLevel.tscn")
	else:
		# All levels complete!
		GameState.set_final_score(current_score)
		get_tree().change_scene_to_file("res://scenes/GameOver.tscn")

func game_over():
	is_paused = true
	
	# Play game over sound
	AudioManager.play_game_over()
	
	# Update GameState and high score
	GameState.set_final_score(current_score)
	
	# Go to game over screen
	get_tree().change_scene_to_file("res://scenes/GameOver.tscn")

func _on_pause_pressed():
	AudioManager.play_button_click()
	is_paused = not is_paused
	
	if is_paused:
		pause_menu.show_menu()
	else:
		pause_menu.hide_menu()

func _on_resume_pressed():
	is_paused = false
	pause_menu.hide_menu()

func _on_main_menu_pressed():
	# Reset game state
	GameState.reset_game()
	# Go to main menu
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_game_timer_timeout():
	pass # Timer handled in _process

# Visual effect: floating score popup
func _show_score_popup(points: int, pos: Vector2):
	var label = Label.new()
	label.text = "+%d" % points
	label.add_theme_font_size_override("font_size", 32)
	label.modulate = Color(1.0, 0.9, 0.3)  # Gold color
	get_tree().root.add_child(label)
	label.global_position = pos
	
	# Animate upward and fade out
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position:y", pos.y - 100, 1.0)
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
	
	# Clean up
	tween.chain().tween_callback(func(): label.queue_free())

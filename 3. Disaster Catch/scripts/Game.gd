extends Node2D

## Main game controller with level system

@onready var tile_grid = $GridCenter/TileGrid
@onready var spawn_timer = $SpawnTimer
@onready var score_label = $UI/ScoreLabel
@onready var high_score_label = $UI/HighScoreLabel
@onready var hearts_container = $UI/HeartsContainer
@onready var level_label = $UI/LevelLabel
@onready var progress_label = $UI/ProgressLabel

# Preload scenes
var floating_text_scene = preload("res://scenes/FloatingText.tscn")

# New UI elements
@onready var pause_button = $UI/PauseButton
@onready var level_start_panel = $UI/LevelStartPanel
@onready var level_title_label = $UI/LevelStartPanel/VBoxContainer/LevelTitleLabel
@onready var level_desc_label = $UI/LevelStartPanel/VBoxContainer/LevelDescLabel
@onready var start_level_button = $UI/LevelStartPanel/VBoxContainer/StartLevelButton
@onready var pause_menu_panel = $UI/PauseMenuPanel
@onready var resume_button = $UI/PauseMenuPanel/VBoxContainer/ResumeButton
@onready var main_menu_button = $UI/PauseMenuPanel/VBoxContainer/MainMenuButton
@onready var speed_indicator = $UI/SpeedIndicator
@onready var speed_bar = $UI/SpeedIndicator/SpeedBar

var tiles = []
var score: int = 0
var lives: int = 5
var game_over: bool = false
var is_transitioning: bool = false
var is_paused: bool = false

# Level system
var current_level: int = 1
var items_caught_this_level: int = 0
var total_items_caught: int = 0

# Level configurations
var level_configs = {
	1: {"tiles": 6, "target": 10, "speed_min": 0.7, "speed_max": 1.5, "grid": [2, 3]},
	2: {"tiles": 9, "target": 15, "speed_min": 0.5, "speed_max": 1.2, "grid": [3, 3]},
	3: {"tiles": 12, "target": 20, "speed_min": 0.4, "speed_max": 1.0, "grid": [3, 4]},
	4: {"tiles": 15, "target": 30, "speed_min": 0.3, "speed_max": 0.8, "grid": [3, 5]},
	5: {"tiles": 20, "target": -1, "speed_min": 0.3, "speed_max": 0.7, "grid": [4, 5]}  # -1 = endless
}

# Available item types
var item_types = ["flashlight", "batteries", "clothes", "firstaid", "water", "food"]

func _ready():
	# Connect UI buttons
	pause_button.pressed.connect(_on_pause_pressed)
	start_level_button.pressed.connect(_on_start_level_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	# Initialize UI
	update_score(0)
	update_lives()
	update_high_score()
	
	# Start spawning items
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	# Start based on GameData
	start_level(GameData.target_start_level)

func start_level(level_num: int):
	is_transitioning = false
	current_level = level_num
	items_caught_this_level = 0
	
	# Show speed indicator only in endless mode (level 5)
	speed_indicator.visible = (level_num == 5)
	if level_num == 5:
		update_speed_indicator()
	
	var config = level_configs[current_level]
	
	# Create tiles for this level
	create_tiles_dynamically(config["tiles"], config["grid"][0], config["grid"][1])
	
	# Update UI
	update_level_ui()
	
	# Show level start screen instead of starting immediately
	show_level_start_screen()

func show_level_start_screen():
	spawn_timer.stop()
	
	# Fade in level start panel
	level_start_panel.modulate.a = 0.0
	level_start_panel.visible = true
	level_title_label.text = "LEVEL " + str(current_level)
	
	var config = level_configs[current_level]
	if config["target"] == -1:
		level_desc_label.text = "Endless Mode\nSurvive as long as you can!"
	else:
		level_desc_label.text = "Target: " + str(config["target"]) + " Items"
	
	var tween = create_tween()
	tween.tween_property(level_start_panel, "modulate:a", 1.0, 0.4)

func _on_start_level_pressed():
	# Fade out level start panel
	var tween = create_tween()
	tween.tween_property(level_start_panel, "modulate:a", 0.0, 0.3)
	await tween.finished
	level_start_panel.visible = false
	level_start_panel.modulate.a = 1.0
	
	# Start spawning with level-specific speed
	var config = level_configs[current_level]
	spawn_timer.start(randf_range(config["speed_min"], config["speed_max"]))
	print("Started Level ", current_level, " - ", config["tiles"], " tiles, target: ", config["target"])

func _on_pause_pressed():
	is_paused = true
	spawn_timer.paused = true
	
	# Fade in pause menu
	pause_menu_panel.modulate.a = 0.0
	pause_menu_panel.visible = true
	var tween = pause_menu_panel.create_tween()
	tween.tween_property(pause_menu_panel, "modulate:a", 1.0, 0.2)
	
	get_tree().paused = true

func _on_resume_pressed():
	# Fade out pause menu
	var tween = pause_menu_panel.create_tween()
	tween.tween_property(pause_menu_panel, "modulate:a", 0.0, 0.2)
	get_tree().paused = false
	await tween.finished
	
	is_paused = false
	spawn_timer.paused = false
	pause_menu_panel.visible = false
	pause_menu_panel.modulate.a = 1.0

func _on_main_menu_pressed():
	get_tree().paused = false # Make sure to unpause before changing scene
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func create_tiles_dynamically(count: int, rows: int, cols: int):
	# Clear existing tiles
	for tile in tiles:
		tile.queue_free()
	tiles.clear()
	
	# Update grid container
	tile_grid.columns = cols
	
	# Calculate optimal tile size
	# Available space: 1280 width, 620 height (720 - 100 top margin)
	# Margins: let's leave 20px padding
	var available_width = 1240.0
	var available_height = 600.0
	var separation = 20.0
	
	var max_width = (available_width - (cols - 1) * separation) / cols
	var max_height = (available_height - (rows - 1) * separation) / rows
	var tile_size = min(max_width, max_height)
	
	# Cap max size so they don't get huge on level 1
	tile_size = min(tile_size, 200.0)
	
	print("Dynamic Tile Size: ", tile_size, "x", tile_size)
	
	# Create new tiles
	var tile_scene = preload("res://scenes/Tile.tscn")
	for i in range(count):
		var tile = tile_scene.instantiate()
		tile.tile_id = i
		tile.custom_minimum_size = Vector2(tile_size, tile_size)
		tile.item_tapped.connect(_on_item_tapped)
		tile.item_missed.connect(_on_item_missed)
		tile_grid.add_child(tile)
		tiles.append(tile)

func _on_spawn_timer_timeout():
	if game_over or is_transitioning:
		return
	
	# Find available tiles (ones without items)
	var available_tiles = []
	for tile in tiles:
		if not tile.has_item:
			available_tiles.append(tile)
	
	if available_tiles.size() > 0:
		# Pick a random tile and item type
		var random_tile = available_tiles[randi() % available_tiles.size()]
		var random_item = item_types[randi() % item_types.size()]
		random_tile.show_item(random_item)
	
	# Set next spawn time based on current level
	var config = level_configs[current_level]
	spawn_timer.start(randf_range(config["speed_min"], config["speed_max"]))

func _on_item_tapped(tile_id: int, _item_type: String):
	if game_over:
		return
	
	# Spawn floating text at tile position
	if tile_id < tiles.size():
		var tile = tiles[tile_id]
		var floating_text = floating_text_scene.instantiate()
		floating_text.setup("+10", Color(1, 0.9, 0.3))
		floating_text.position = tile.global_position + tile.size / 2
		add_child(floating_text)
	
	# Update counts
	items_caught_this_level += 1
	total_items_caught += 1
	update_score(10)  # Add 10 points per item
	
	# Update UI
	update_level_ui()
	
	# Check level completion
	check_level_completion()
	
	# Endless mode difficulty scaling
	if current_level == 5 and items_caught_this_level > 0 and items_caught_this_level % 10 == 0:
		increase_endless_difficulty()
		show_milestone_celebration(items_caught_this_level)

func increase_endless_difficulty():
	var config = level_configs[5]
	# Decrease spawn times by 10%, capped at 0.15s
	config["speed_min"] = max(0.15, config["speed_min"] * 0.9)
	config["speed_max"] = max(0.25, config["speed_max"] * 0.9)
	print("Endless Mode Speed Up! New range: ", config["speed_min"], " - ", config["speed_max"])
	
	# Update speed indicator
	update_speed_indicator()
	
	# Visual feedback (optional, but nice)
	var tween = create_tween()
	tween.tween_property(level_label, "scale", Vector2(1.5, 1.5), 0.2)
	tween.tween_property(level_label, "scale", Vector2.ONE, 0.2)

func _on_item_missed(_tile_id: int):
	if game_over:
		return
	lives -= 1
	update_lives()
	
	if lives <= 0:
		end_game()

func check_level_completion():
	var config = level_configs[current_level]
	var target = config["target"]
	
	# -1 means endless (Level 5)
	if target == -1:
		return
	
	# Check if target reached
	if items_caught_this_level >= target:
		advance_to_next_level()

func advance_to_next_level():
	if is_transitioning:
		return
		
	is_transitioning = true
	
	# Stop spawning temporarily
	spawn_timer.stop()
	
	# Show level complete message (optional - could add visual feedback here)
	print("Level ", current_level, " Complete!")
	
	# Check if there's a next level
	if current_level < 5:
		# Wait a moment before advancing
		await get_tree().create_timer(1.5).timeout
		start_level(current_level + 1)
	else:
		# Already at max level, continue playing
		var config = level_configs[current_level]
		spawn_timer.start(randf_range(config["speed_min"], config["speed_max"]))

func update_score(points: int):
	score += points
	score_label.text = "Score: " + str(score)

func update_lives():
	# Update heart icons visibility
	for i in range(hearts_container.get_child_count()):
		var heart = hearts_container.get_child(i)
		if i < lives:
			heart.visible = true
			heart.modulate = Color.WHITE
			# Add pulsing warning at low health
			if lives <= 2:
				_pulse_heart(heart)
		else:
			heart.visible = false

func update_high_score():
	high_score_label.text = "High Score: " + str(SaveSystem.get_high_score())

func update_level_ui():
	level_label.text = "Level: " + str(current_level)
	
	var config = level_configs[current_level]
	var target = config["target"]
	
	if target == -1:
		progress_label.text = "Endless Mode - Items: " + str(items_caught_this_level)
	else:
		progress_label.text = "Progress: " + str(items_caught_this_level) + "/" + str(target)

func end_game():
	game_over = true
	spawn_timer.stop()
	
	# Store current score in GameData for GameOver screen
	GameData.last_game_score = score
	
	# Save high score and level
	SaveSystem.save_high_score(score)
	SaveSystem.save_highest_level(current_level)
	
	# Switch to game over scene
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/GameOver.tscn")

func _pulse_heart(heart: TextureRect):
	# Create pulsing red effect for low health warning
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(heart, "modulate", Color(1.5, 0.3, 0.3), 0.5)
	tween.tween_property(heart, "modulate", Color.WHITE, 0.5)

func update_speed_indicator():
	# Calculate speed as percentage (faster = higher %)
	# Base speed: 0.3-0.7, max speed: 0.15-0.25
	var config = level_configs[5]
	var current_speed = config["speed_min"]
	var base_speed = 0.3
	var max_speed = 0.15
	
	# Invert so faster speeds show higher percentage
	var speed_percent = ((base_speed - current_speed) / (base_speed - max_speed)) * 100
	speed_bar.value = clamp(speed_percent, 0, 100)

func show_milestone_celebration(milestone: int):
	# Show big floating text for milestone achievements
	var celebration_text = floating_text_scene.instantiate()
	celebration_text.setup(str(milestone) + " Items!", Color(0.3, 1, 0.5))
	celebration_text.position = Vector2(640, 360)  # Center of screen
	var label = celebration_text as Label
	label.add_theme_font_size_override("font_size", 48)
	add_child(celebration_text)

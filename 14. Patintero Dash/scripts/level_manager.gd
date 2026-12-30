extends Node

# Level configuration
var current_level = 1
var level_configs = []
var challenge_configs = []

# Tagger scene
var tagger_scene = preload("res://scenes/tagger.tscn")

# References
@onready var taggers_container = get_parent().get_node("Taggers")

func _ready():
	setup_level_configs()
	setup_challenge_configs()

func setup_level_configs():
	# Define level configurations
	# Each config has: taggers array with [grid_pos, direction, speed, min_bound, max_bound]
	
	# Level 1: 3 horizontal taggers, slow
	level_configs.append({
		"taggers": [
			{"pos": Vector2(4, 2), "dir": 0, "speed": 60, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 3), "dir": 0, "speed": 60, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(6, 4), "dir": 0, "speed": 60, "min": 0, "max": 8, "type": "normal"},
		]
	})
	
	# Level 2: 4 horizontal taggers, faster
	level_configs.append({
		"taggers": [
			{"pos": Vector2(3, 1), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(5, 2), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 3), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(7, 4), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "normal"},
		]
	})
	
	# Level 3: Mix of horizontal and vertical taggers
	level_configs.append({
		"taggers": [
			{"pos": Vector2(4, 2), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(6, 3), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 3), "dir": 1, "speed": 100, "min": 1, "max": 6, "type": "normal"},
			{"pos": Vector2(6, 1), "dir": 1, "speed": 100, "min": 1, "max": 6, "type": "normal"},
		]
	})
	
	# Level 4: More taggers, faster + one fast tagger
	level_configs.append({
		"taggers": [
			{"pos": Vector2(4, 1), "dir": 0, "speed": 120, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 2), "dir": 0, "speed": 120, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(6, 3), "dir": 0, "speed": 120, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(1, 2), "dir": 1, "speed": 120, "min": 1, "max": 6, "type": "normal"},
			{"pos": Vector2(7, 3), "dir": 1, "speed": 120, "min": 1, "max": 6, "type": "normal"},
		]
	})
	
	# Level 5: Introduce smart tagger
	level_configs.append({
		"taggers": [
			{"pos": Vector2(3, 1), "dir": 0, "speed": 140, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(5, 2), "dir": 0, "speed": 140, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(1, 3), "dir": 0, "speed": 140, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 2), "dir": 1, "speed": 140, "min": 1, "max": 6, "type": "normal"},
			{"pos": Vector2(4, 1), "dir": 1, "speed": 140, "min": 1, "max": 6, "type": "smart"},
			{"pos": Vector2(6, 3), "dir": 1, "speed": 140, "min": 1, "max": 6, "type": "normal"},
		]
	})

func setup_challenge_configs():
	# Challenge 1: The Gauntlet - 5 horizontal taggers in a row
	challenge_configs.append({
		"taggers": [
			{"pos": Vector2(0, 1), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(8, 2), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(0, 3), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(8, 4), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(0, 5), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "normal"},
		]
	})
	
	# Challenge 2: The Corridor - vertical taggers with narrow path
	challenge_configs.append({
		"taggers": [
			{"pos": Vector2(1, 1), "dir": 1, "speed": 120, "min": 0, "max": 6, "type": "fast"},
			{"pos": Vector2(3, 3), "dir": 1, "speed": 120, "min": 0, "max": 6, "type": "fast"},
			{"pos": Vector2(5, 1), "dir": 1, "speed": 120, "min": 0, "max": 6, "type": "fast"},
			{"pos": Vector2(7, 3), "dir": 1, "speed": 120, "min": 0, "max": 6, "type": "fast"},
		]
	})
	
	# Challenge 3: Smart Pursuit - multiple smart taggers
	challenge_configs.append({
		"taggers": [
			{"pos": Vector2(2, 2), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "smart"},
			{"pos": Vector2(6, 3), "dir": 0, "speed": 80, "min": 0, "max": 8, "type": "smart"},
			{"pos": Vector2(4, 4), "dir": 1, "speed": 80, "min": 1, "max": 6, "type": "smart"},
		]
	})
	
	# Challenge 4: Speed Demons - all fast taggers
	challenge_configs.append({
		"taggers": [
			{"pos": Vector2(2, 1), "dir": 0, "speed": 180, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(6, 2), "dir": 0, "speed": 180, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(4, 3), "dir": 0, "speed": 180, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(2, 4), "dir": 0, "speed": 180, "min": 0, "max": 8, "type": "fast"},
		]
	})
	
	# Challenge 5: The Ultimate Test - mix of all types
	challenge_configs.append({
		"taggers": [
			{"pos": Vector2(1, 1), "dir": 0, "speed": 150, "min": 0, "max": 8, "type": "fast"},
			{"pos": Vector2(7, 2), "dir": 0, "speed": 100, "min": 0, "max": 8, "type": "smart"},
			{"pos": Vector2(4, 3), "dir": 0, "speed": 130, "min": 0, "max": 8, "type": "normal"},
			{"pos": Vector2(2, 4), "dir": 1, "speed": 120, "min": 1, "max": 6, "type": "fast"},
			{"pos": Vector2(6, 2), "dir": 1, "speed": 100, "min": 1, "max": 6, "type": "smart"},
			{"pos": Vector2(4, 1), "dir": 1, "speed": 110, "min": 1, "max": 6, "type": "normal"},
		]
	})

func load_level(level: int):
	current_level = level
	clear_taggers()
	spawn_taggers()

func spawn_taggers():
	var config: Dictionary
	
	# Get appropriate config based on game mode
	if GameData.current_mode == "challenge":
		var config_index = min(current_level - 1, challenge_configs.size() - 1)
		config = challenge_configs[config_index]
	else:
		var config_index = min(current_level - 1, level_configs.size() - 1)
		config = level_configs[config_index]
	
	# Apply difficulty modifier to tagger count
	var tagger_modifier = GameData.get_tagger_modifier()
	var speed_multiplier = GameData.get_speed_multiplier()
	
	var taggers_to_spawn = config["taggers"].duplicate(true)
	
	# Add or remove taggers based on difficulty
	if tagger_modifier < 0:
		# Easy: Remove some taggers (but keep at least 2)
		var remove_count = min(abs(tagger_modifier), taggers_to_spawn.size() - 2)
		for i in range(remove_count):
			taggers_to_spawn.pop_back()
	elif tagger_modifier > 0 and current_level > 2:
		# Hard: Add extra taggers on later levels
		var extra = taggers_to_spawn[0].duplicate()
		extra["pos"] = Vector2(randi() % 9, randi() % 4 + 1)
		taggers_to_spawn.append(extra)
	
	# Spawn taggers
	for tagger_data in taggers_to_spawn:
		var tagger = tagger_scene.instantiate()
		taggers_container.add_child(tagger)
		
		# Apply speed multiplier from difficulty
		var adjusted_speed = tagger_data["speed"] * speed_multiplier
		
		tagger.setup(
			tagger_data["pos"],
			tagger_data["dir"],
			adjusted_speed,
			tagger_data["min"],
			tagger_data["max"]
		)
		
		# Set tagger type for different behaviors
		if tagger_data.has("type"):
			tagger.set_tagger_type(tagger_data["type"])

func clear_taggers():
	for tagger in taggers_container.get_children():
		tagger.queue_free()

func get_current_level() -> int:
	return current_level

func get_max_challenge_levels() -> int:
	return challenge_configs.size()

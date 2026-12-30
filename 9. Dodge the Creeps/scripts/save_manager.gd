# ==============================================================================
# SAVE MANAGER (Autoload Singleton)
# ==============================================================================
# Handles persistent storage of game data using ConfigFile.
# Saves to user:// directory so it works on all platforms.
# Registered as autoload "SaveManager".
# ==============================================================================
extends Node

# Path to save file in user directory
const SAVE_PATH: String = "user://dodge_creeps.cfg"
const SECTION: String = "game_data"
const KEY_HIGH_SCORE: String = "high_score"

# ==============================================================================
# PUBLIC METHODS
# ==============================================================================

## Saves the high score to the config file
## @param score: The high score value to save
func save_highscore(score: int) -> void:
	var config := ConfigFile.new()
	
	# Try to load existing config first (to preserve other data if any)
	config.load(SAVE_PATH)
	
	# Set the high score value
	config.set_value(SECTION, KEY_HIGH_SCORE, score)
	
	# Save to disk
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("Failed to save high score: " + str(error))

## Loads the high score from the config file
## @return: The saved high score, or 0 if no save file exists
func load_highscore() -> int:
	var config := ConfigFile.new()
	
	# Try to load the config file
	var error := config.load(SAVE_PATH)
	if error != OK:
		# File doesn't exist yet, return default value
		return 0
	
	# Return the high score, defaulting to 0 if not found
	return config.get_value(SECTION, KEY_HIGH_SCORE, 0)

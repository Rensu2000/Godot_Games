extends Node

# Difficulty settings manager
# Singleton autoload to manage game difficulty

enum Difficulty { EASY, NORMAL, HARD }

var current_difficulty: Difficulty = Difficulty.NORMAL
const SAVE_PATH = "user://difficulty_settings.save"

func _ready() -> void:
	load_settings()


func set_difficulty(diff: Difficulty) -> void:
	current_difficulty = diff
	save_settings()


func get_difficulty() -> Difficulty:
	return current_difficulty


func get_difficulty_name() -> String:
	match current_difficulty:
		Difficulty.EASY:
			return "Easy"
		Difficulty.HARD:
			return "Hard"
		_:
			return "Normal"


# Difficulty modifiers for game parameters
func get_time_multiplier() -> float:
	match current_difficulty:
		Difficulty.EASY:
			return 1.5  # 50% more time
		Difficulty.HARD:
			return 0.75  # 25% less time
		_:
			return 1.0  # Normal


func get_card_count_modifier() -> int:
	match current_difficulty:
		Difficulty.EASY:
			return -2  # 2 fewer cards per level
		Difficulty.HARD:
			return 2  # 2 more cards per level
		_:
			return 0  # Normal


func get_mistake_limit_modifier() -> int:
	match current_difficulty:
		Difficulty.EASY:
			return 2  # 2 extra mistakes allowed
		Difficulty.HARD:
			return -1  # 1 fewer mistake allowed
		_:
			return 0  # Normal


func save_settings() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data := {
			"difficulty": current_difficulty
		}
		file.store_var(data)
		file.close()


func load_settings() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var data = file.get_var()
			if data and data.has("difficulty"):
				current_difficulty = data.difficulty
			file.close()

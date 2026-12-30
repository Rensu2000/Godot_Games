extends Node
## GameData Autoload - Manages game progression and save/load

# ==========================================
# LEVEL COMPLETION STATUS
# ==========================================
var levels_completed: Dictionary = {
	"bio_1": false,
	"bio_2": false,
	"bio_3": false,
	"chem_1": false,
	"chem_2": false,
	"chem_3": false,
	"astro_1": false,
	"astro_2": false,
	"astro_3": false
}

# ==========================================
# CATEGORY UNLOCK STATUS
# ==========================================
var categories_unlocked: Dictionary = {
	"biology": true,   # Always starts unlocked
	"chemistry": false,
	"astronomy": false
}

# Save file path
const SAVE_PATH = "user://game_progress.save"

# ==========================================
# INITIALIZATION
# ==========================================
func _ready() -> void:
	load_game()

# ==========================================
# LEVEL COMPLETION FUNCTIONS
# ==========================================
func is_level_completed(level_id: String) -> bool:
	if levels_completed.has(level_id):
		return levels_completed[level_id]
	return false

func complete_level(level_id: String) -> void:
	if levels_completed.has(level_id):
		levels_completed[level_id] = true
		_check_category_unlocks()
		save_game()
		print("Level completed: ", level_id)

func is_level_unlocked(level_id: String) -> bool:
	# First level of each category is always unlocked if category is unlocked
	if level_id in ["bio_1", "chem_1", "astro_1"]:
		var category = _get_category_from_level(level_id)
		return is_category_unlocked(category)
	
	# Other levels require previous level completion
	var prev_level = _get_previous_level(level_id)
	if prev_level != "":
		return is_level_completed(prev_level)
	return false

func _get_previous_level(level_id: String) -> String:
	var mapping = {
		"bio_2": "bio_1",
		"bio_3": "bio_2",
		"chem_2": "chem_1",
		"chem_3": "chem_2",
		"astro_2": "astro_1",
		"astro_3": "astro_2"
	}
	return mapping.get(level_id, "")

func _get_category_from_level(level_id: String) -> String:
	if level_id.begins_with("bio"):
		return "biology"
	elif level_id.begins_with("chem"):
		return "chemistry"
	elif level_id.begins_with("astro"):
		return "astronomy"
	return ""

# ==========================================
# CATEGORY UNLOCK FUNCTIONS
# ==========================================
func is_category_unlocked(category: String) -> bool:
	if categories_unlocked.has(category):
		return categories_unlocked[category]
	return false

func unlock_category(category: String) -> void:
	if categories_unlocked.has(category):
		categories_unlocked[category] = true
		save_game()
		print("Category unlocked: ", category)

func _check_category_unlocks() -> void:
	# Check if all biology levels are complete -> unlock chemistry
	if is_level_completed("bio_1") and is_level_completed("bio_2") and is_level_completed("bio_3"):
		if not is_category_unlocked("chemistry"):
			unlock_category("chemistry")
	
	# Check if all chemistry levels are complete -> unlock astronomy
	if is_level_completed("chem_1") and is_level_completed("chem_2") and is_level_completed("chem_3"):
		if not is_category_unlocked("astronomy"):
			unlock_category("astronomy")

func get_category_progress(category: String) -> int:
	# Returns number of completed levels in a category (0-3)
	var count = 0
	match category:
		"biology":
			if is_level_completed("bio_1"): count += 1
			if is_level_completed("bio_2"): count += 1
			if is_level_completed("bio_3"): count += 1
		"chemistry":
			if is_level_completed("chem_1"): count += 1
			if is_level_completed("chem_2"): count += 1
			if is_level_completed("chem_3"): count += 1
		"astronomy":
			if is_level_completed("astro_1"): count += 1
			if is_level_completed("astro_2"): count += 1
			if is_level_completed("astro_3"): count += 1
	return count

# ==========================================
# SAVE/LOAD FUNCTIONS
# ==========================================
func save_game() -> void:
	var save_data = {
		"levels_completed": levels_completed,
		"categories_unlocked": categories_unlocked
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("Game saved successfully!")

func load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var save_data = file.get_var()
			file.close()
			
			if save_data is Dictionary:
				if save_data.has("levels_completed"):
					for key in save_data["levels_completed"]:
						if levels_completed.has(key):
							levels_completed[key] = save_data["levels_completed"][key]
				
				if save_data.has("categories_unlocked"):
					for key in save_data["categories_unlocked"]:
						if categories_unlocked.has(key):
							categories_unlocked[key] = save_data["categories_unlocked"][key]
			
			print("Game loaded successfully!")
	else:
		print("No save file found, starting fresh.")

func reset_progress() -> void:
	# Reset all progress (for testing or new game option)
	for key in levels_completed:
		levels_completed[key] = false
	
	categories_unlocked["biology"] = true
	categories_unlocked["chemistry"] = false
	categories_unlocked["astronomy"] = false
	
	save_game()
	print("Progress reset!")

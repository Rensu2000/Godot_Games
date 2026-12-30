# save_manager.gd - Handles high score persistence
# Autoloaded as "SaveManager"
extends Node

const SAVE_PATH: String = "user://trex_runner.save"

var high_score: int = 0
var total_coins_collected: int = 0
var tutorial_completed: bool = false
var previous_run_score: int = 0

func _ready() -> void:
	load_data()

func save_high_score(score: int) -> bool:
	"""Save score if it's a new high score. Returns true if new record."""
	previous_run_score = score  # Always save previous run
	var is_new_record = false
	if score > high_score:
		high_score = score
		is_new_record = true
	_save_to_file()
	return is_new_record

func add_coins(amount: int) -> void:
	"""Add to total coins collected (persistent stat)."""
	total_coins_collected += amount
	_save_to_file()

func is_tutorial_completed() -> bool:
	"""Check if tutorial has been completed."""
	return tutorial_completed

func set_tutorial_completed(completed: bool) -> void:
	"""Set tutorial completion status."""
	tutorial_completed = completed
	_save_to_file()

func get_previous_run_score() -> int:
	"""Get the score from the previous run."""
	return previous_run_score

func load_data() -> void:
	"""Load saved data from file."""
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Failed to open save file for reading")
		return
	
	var json = JSON.new()
	var parse_result = json.parse(file.get_as_text())
	file.close()
	
	if parse_result != OK:
		push_warning("Failed to parse save file")
		return
	
	var data = json.get_data()
	if data is Dictionary:
		high_score = data.get("high_score", 0)
		total_coins_collected = data.get("total_coins", 0)
		tutorial_completed = data.get("tutorial_completed", false)
		previous_run_score = data.get("previous_run_score", 0)

func _save_to_file() -> void:
	"""Save current data to file."""
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open save file for writing")
		return
	
	var data = {
		"high_score": high_score,
		"total_coins": total_coins_collected,
		"tutorial_completed": tutorial_completed,
		"previous_run_score": previous_run_score
	}
	
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func get_high_score() -> int:
	return high_score

func reset_data() -> void:
	"""Reset all saved data (for debugging)."""
	high_score = 0
	total_coins_collected = 0
	tutorial_completed = false
	previous_run_score = 0
	_save_to_file()

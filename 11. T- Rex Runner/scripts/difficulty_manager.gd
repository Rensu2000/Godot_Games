# difficulty_manager.gd - Manages difficulty progression and milestones
extends Node

signal difficulty_increased(new_level: int)
signal milestone_reached(milestone: int, message: String)

# Difficulty state
var current_difficulty_level: int = 1
var score_for_milestone: int = 0

# Milestone thresholds (scores at which milestones are reached)
const MILESTONES: Array[int] = [100, 250, 500, 1000, 2000, 5000, 10000]
const MILESTONE_MESSAGES: Array[String] = [
	"Nice Start!",
	"Getting Better!",
	"You're on Fire!",
	"Incredible!",
	"Unstoppable!",
	"Legendary!",
	"MASTER RUNNER!"
]

var milestone_index: int = 0

func _ready() -> void:
	reset()

func reset() -> void:
	"""Reset difficulty state."""
	current_difficulty_level = 1
	milestone_index = 0
	score_for_milestone = 0

func update_difficulty(elapsed_time: float) -> void:
	"""Update difficulty based on elapsed time."""
	var new_level = 1 + int(elapsed_time / Settings.DIFFICULTY_INCREASE_INTERVAL)
	if new_level > current_difficulty_level:
		current_difficulty_level = new_level
		difficulty_increased.emit(current_difficulty_level)

func check_milestone(current_score: int) -> void:
	"""Check if a milestone has been reached."""
	if milestone_index >= MILESTONES.size():
		return
	
	if current_score >= MILESTONES[milestone_index]:
		var message = MILESTONE_MESSAGES[milestone_index]
		milestone_reached.emit(MILESTONES[milestone_index], message)
		milestone_index += 1

func get_difficulty_level() -> int:
	"""Get current difficulty level."""
	return current_difficulty_level

func get_difficulty_color() -> Color:
	"""Get color tint based on difficulty (for environment shifts)."""
	# Gradually shift from normal to more intense colors
	var t = min(1.0, (current_difficulty_level - 1) / 10.0)
	return Color.WHITE.lerp(Color(1.2, 0.9, 0.8), t)

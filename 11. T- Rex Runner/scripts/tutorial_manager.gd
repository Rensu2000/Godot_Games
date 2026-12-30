# tutorial_manager.gd - Manages tutorial hints and first-time player experience
extends Node

signal tutorial_step_completed(step_name: String)
signal tutorial_completed

# Tutorial state
var is_tutorial_active: bool = false
var current_step: int = 0
var is_tutorial_finished: bool = false

# Tutorial steps
enum TutorialStep {
	JUMP,
	DUCK,
	COLLECT_COIN,
	COMPLETED
}

func _ready() -> void:
	# Load tutorial completion status
	is_tutorial_finished = SaveManager.is_tutorial_completed()

func should_show_tutorial() -> bool:
	"""Check if tutorial should be shown."""
	return not is_tutorial_finished

func start_tutorial() -> void:
	"""Start the tutorial sequence."""
	if is_tutorial_finished:
		return
	
	is_tutorial_active = true
	current_step = TutorialStep.JUMP as int

func complete_step(step: TutorialStep) -> void:
	"""Mark a tutorial step as completed."""
	if not is_tutorial_active or current_step != step:
		return
	
	tutorial_step_completed.emit(get_step_name(step))
	current_step += 1
	
	# Check if tutorial is finished
	if current_step >= TutorialStep.COMPLETED:
		finish_tutorial()

func finish_tutorial() -> void:
	"""Complete the tutorial."""
	is_tutorial_active = false
	is_tutorial_finished = true
	SaveManager.set_tutorial_completed(true)
	tutorial_completed.emit()

func get_current_step() -> TutorialStep:
	"""Get the current tutorial step."""
	return current_step as TutorialStep

func get_step_name(step: TutorialStep) -> String:
	"""Get human-readable step name."""
	match step:
		TutorialStep.JUMP:
			return "jump"
		TutorialStep.DUCK:
			return "duck"
		TutorialStep.COLLECT_COIN:
			return "collect_coin"
		_:
			return "unknown"

func get_step_hint(step: TutorialStep) -> String:
	"""Get hint text for a tutorial step."""
	match step:
		TutorialStep.JUMP:
			return "Press SPACE or UP to jump!"
		TutorialStep.DUCK:
			return "Press DOWN to duck under birds!"
		TutorialStep.COLLECT_COIN:
			return "Collect coins for bonus points!"
		_:
			return ""

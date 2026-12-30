extends Node

const MODE_CLASSIC := "classic"
const MODE_SURVIVAL := "survival"
const MODE_SPEEDRUN := "speedrun"

var selected_mode: String = MODE_CLASSIC
var last_result: Dictionary = {}
var mistakes_left: int = 3
var speed_run_time_left: float = 90.0

const MODE_CONFIG := {
	MODE_CLASSIC: {
		"display_name": "Classic Mode",
		"description": "Beat level after level by clearing all matching pairs.",
		"base_cards": 4,
		"cards_step": 2,
		"base_time": 25.0,
		"time_step": -1.5,
		"shuffle_speed": 0.5,
		"target_type": "pairs",
		"mistakes": 3,
		"global_time": 0.0
	},
	MODE_SURVIVAL: {
		"display_name": "Survival Mode",
		"description": "Limited mistakes. Clear all pairs before timer runs out.",
		"base_cards": 6,
		"cards_step": 2,
		"base_time": 30.0,
		"time_step": -1.0,
		"shuffle_speed": 0.65,
		"target_type": "pairs",
		"mistakes": 3,
		"global_time": 0.0
	},
	MODE_SPEEDRUN: {
		"display_name": "Speed Run Mode",
		"description": "Race against a global timer and climb as high as possible.",
		"base_cards": 4,
		"cards_step": 2,
		"base_time": 18.0,
		"time_step": -0.75,
		"shuffle_speed": 0.4,
		"target_type": "pairs",
		"mistakes": 3,
		"global_time": 90.0
	}
}

func get_mode_config(mode_name: String = "") -> Dictionary:
	if mode_name == "":
		mode_name = selected_mode
	return MODE_CONFIG.get(mode_name, MODE_CONFIG[MODE_CLASSIC])


func _ready() -> void:
	reset_state()


func select_mode(mode_name: String) -> void:
	if not MODE_CONFIG.has(mode_name):
		mode_name = MODE_CLASSIC
	selected_mode = mode_name
	reset_state()


func reset_state() -> void:
	var cfg := get_mode_config()
	mistakes_left = cfg.get("mistakes", 3)
	speed_run_time_left = cfg.get("global_time", 0.0)
	last_result = {
		"won": false,
		"levels": 0,
		"mode": selected_mode,
		"reason": "",
		"score": 0
	}


func consume_mistake() -> bool:
	# All modes now use the 3-lives system
	mistakes_left = max(0, mistakes_left - 1)
	return mistakes_left > 0


func record_speedrun_time(delta: float) -> void:
	if get_mode_config().get("global_time", 0.0) <= 0.0:
		return
	speed_run_time_left = max(0.0, speed_run_time_left - delta)


func has_speedrun_time() -> bool:
	if get_mode_config().get("global_time", 0.0) <= 0.0:
		return true
	return speed_run_time_left > 0.0


func store_result(result: Dictionary) -> void:
	last_result = result.duplicate(true)

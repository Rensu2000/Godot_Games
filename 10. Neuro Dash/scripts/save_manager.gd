extends Node
## Handles saving and loading high scores
## Access via SaveManager.method() from any script

const SAVE_PATH: String = "user://neuro_dash.save"

var _config: ConfigFile


func _ready() -> void:
	_config = ConfigFile.new()
	_load_config()


func _load_config() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK:
		# First run, create default values
		_config.set_value("scores", "highscore", 0)
		_save_config()


func _save_config() -> void:
	_config.save(SAVE_PATH)


## Save a new high score (only if higher than current)
func save_highscore(score: int) -> void:
	var current_best := load_highscore()
	if score > current_best:
		_config.set_value("scores", "highscore", score)
		_save_config()


## Load the current high score
func load_highscore() -> int:
	return _config.get_value("scores", "highscore", 0)


## Reset high score to zero
func reset_highscore() -> void:
	_config.set_value("scores", "highscore", 0)
	_save_config()

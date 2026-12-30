extends CanvasLayer
## HUD controller for score, coins, and speed display

@onready var score_label: Label = $Control/TopBar/ScoreLabel
@onready var coin_count: Label = $Control/TopBar/CoinContainer/CoinCount
@onready var speed_label: Label = $Control/TopBar/SpeedLabel
@onready var pause_button: Button = $Control/PauseButton


func _ready() -> void:
	# Connect to game signals
	var game = get_parent()
	if game.has_signal("score_updated"):
		game.score_updated.connect(_on_score_updated)
	if game.has_signal("coins_updated"):
		game.coins_updated.connect(_on_coins_updated)
	if game.has_signal("speed_updated"):
		game.speed_updated.connect(_on_speed_updated)
	
	# Connect pause button
	pause_button.pressed.connect(_on_pause_pressed)
	
	# Initialize display
	_on_score_updated(0)
	_on_coins_updated(0)
	_on_speed_updated(Settings.RUN_SPEED_START)


func _on_score_updated(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_coins_updated(new_coins: int) -> void:
	coin_count.text = "%d" % new_coins


func _on_speed_updated(new_speed: float) -> void:
	speed_label.text = "Speed: %.0f" % new_speed


func _on_pause_pressed() -> void:
	var game = get_parent()
	if game.has_method("_toggle_pause"):
		game._toggle_pause()

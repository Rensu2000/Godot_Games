# ==============================================================================
# HUD (HEADS-UP DISPLAY)
# ==============================================================================
# Displays current score, high score, and shield status.
# Updates automatically via GameManager signals.
# ==============================================================================
extends CanvasLayer

# Node references
@onready var score_label: Label = $Control/ScoreLabel
@onready var high_score_label: Label = $Control/HighScoreLabel
@onready var shield_icon: TextureRect = $Control/ShieldIcon
@onready var difficulty_label: Label = $Control/DifficultyLabel
@onready var life_icons: Array[TextureRect] = [
	$Control/LivesContainer/Life1,
	$Control/LivesContainer/Life2,
	$Control/LivesContainer/Life3
]

# ==============================================================================
# LIFECYCLE METHODS
# ==============================================================================

func _ready() -> void:
	# Connect to GameManager signals
	GameManager.score_updated.connect(_on_score_updated)
	GameManager.shield_changed.connect(_on_shield_changed)
	GameManager.life_changed.connect(_on_life_changed)
	GameManager.difficulty_changed.connect(_on_difficulty_changed)
	
	# Initialize display
	update_score(GameManager.current_score)
	update_high_score(GameManager.high_score)
	update_shield_icon(GameManager.has_shield)
	update_lives(GameManager.current_lives)
	update_difficulty(GameManager.current_difficulty_level)

# ==============================================================================
# DISPLAY UPDATE METHODS
# ==============================================================================

## Updates the current score display
func update_score(score: int) -> void:
	score_label.text = "Score: " + str(score)

## Updates the high score display
func update_high_score(score: int) -> void:
	high_score_label.text = "Best: " + str(score)

## Shows or hides the shield icon
func update_shield_icon(has_shield: bool) -> void:
	shield_icon.visible = has_shield

## Updates the lives display
func update_lives(remaining_lives: int) -> void:
	for i in range(life_icons.size()):
		life_icons[i].visible = i < remaining_lives

## Updates the difficulty level display
func update_difficulty(level: int) -> void:
	difficulty_label.text = "Level: " + str(level)

# ==============================================================================
# SIGNAL CALLBACKS
# ==============================================================================

func _on_score_updated(new_score: int) -> void:
	update_score(new_score)

func _on_shield_changed(has_shield: bool) -> void:
	update_shield_icon(has_shield)

func _on_life_changed(remaining_lives: int) -> void:
	update_lives(remaining_lives)

func _on_difficulty_changed(level: int) -> void:
	update_difficulty(level)

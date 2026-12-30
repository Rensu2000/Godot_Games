# hud.gd - In-game HUD display
extends CanvasLayer

@onready var score_label: Label = $Control/ScoreContainer/ScoreLabel
@onready var best_score_label: Label = $Control/ScoreContainer/BestScoreLabel
@onready var coin_label: Label = $Control/CoinContainer/CoinLabel
@onready var speed_label: Label = $Control/SpeedLabel
@onready var combo_label: Label = $Control/ComboContainer/ComboLabel
@onready var distance_label: Label = $Control/DistanceLabel
@onready var near_miss_label: Label = $Control/NearMissLabel
@onready var milestone_label: Label = $Control/MilestoneLabel

var displayed_score: int = 0
var target_score: int = 0
var score_tween: Tween
var current_combo: int = 0
var near_miss_timer: float = 0.0
var milestone_timer: float = 0.0

func _ready() -> void:
	update_best_score(SaveManager.get_high_score())
	update_score(0)
	update_coins(0)
	update_combo(0)
	update_distance(0)
	
	# Hide special labels initially
	if near_miss_label:
		near_miss_label.hide()
	if milestone_label:
		milestone_label.hide()

func _process(delta: float) -> void:
	# Smooth score counting up
	if displayed_score != target_score:
		var diff = target_score - displayed_score
		var change = max(1, int(abs(diff) * 10 * delta))
		if diff > 0:
			displayed_score = min(displayed_score + change, target_score)
		else:
			displayed_score = max(displayed_score - change, target_score)
		if score_label:
			score_label.text = "SCORE: %d" % displayed_score
	
	# Handle near miss timer
	if near_miss_timer > 0:
		near_miss_timer -= delta
		if near_miss_timer <= 0 and near_miss_label:
			near_miss_label.hide()
	
	# Handle milestone timer
	if milestone_timer > 0:
		milestone_timer -= delta
		if milestone_timer <= 0 and milestone_label:
			milestone_label.hide()

func update_score(score: int) -> void:
	"""Update the score display with animation."""
	target_score = score
	
	# Pulse animation on score change
	if score_tween and score_tween.is_running():
		score_tween.kill()
	
	if score_label:
		score_tween = create_tween()
		score_tween.tween_property(score_label, "scale", Vector2(1.2, 1.2), 0.1)
		score_tween.tween_property(score_label, "scale", Vector2(1, 1), 0.1)

func update_best_score(score: int) -> void:
	"""Update the best score display."""
	if best_score_label:
		best_score_label.text = "BEST: %d" % score

func update_coins(coins: int) -> void:
	"""Update the coin count display."""
	if coin_label:
		coin_label.text = "x %d" % coins
		
		# Small pulse animation
		var tween = create_tween()
		tween.tween_property(coin_label, "scale", Vector2(1.3, 1.3), 0.1)
		tween.tween_property(coin_label, "scale", Vector2(1, 1), 0.1)

func update_speed(speed: float) -> void:
	"""Update the speed display."""
	if speed_label:
		speed_label.text = "SPEED: %.0f" % speed

func update_combo(combo: int) -> void:
	"""Update combo counter display."""
	current_combo = combo
	if combo_label:
		if combo > 1:
			combo_label.text = "COMBO x%d" % combo
			combo_label.show()
			
			# Pulse animation
			var tween = create_tween()
			tween.tween_property(combo_label, "scale", Vector2(1.4, 1.4), 0.1)
			tween.tween_property(combo_label, "scale", Vector2(1, 1), 0.1)
		else:
			combo_label.hide()

func update_distance(distance: float) -> void:
	"""Update distance traveled display."""
	if distance_label:
		distance_label.text = "%.0fm" % distance

func show_near_miss() -> void:
	"""Display near miss indicator."""
	if near_miss_label:
		near_miss_label.show()
		near_miss_timer = Settings.NEAR_MISS_DISPLAY_TIME
		
		# Pop animation
		near_miss_label.scale = Vector2.ZERO
		var tween = create_tween()
		tween.tween_property(near_miss_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)
		tween.tween_property(near_miss_label, "scale", Vector2(1, 1), 0.1)

func show_milestone(_milestone: int, message: String) -> void:
	"""Display milestone celebration."""
	if milestone_label:
		milestone_label.text = message
		milestone_label.show()
		milestone_timer = Settings.MILESTONE_CELEBRATION_DURATION
		
		# Celebration animation
		milestone_label.modulate.a = 0
		milestone_label.scale = Vector2(0.5, 0.5)
		var tween = create_tween()
		tween.tween_property(milestone_label, "modulate:a", 1.0, 0.3)
		tween.parallel().tween_property(milestone_label, "scale", Vector2(1.5, 1.5), 0.3).set_trans(Tween.TRANS_BACK)
		tween.tween_interval(1.4)
		tween.tween_property(milestone_label, "modulate:a", 0.0, 0.3)

func show_new_high_score() -> void:
	"""Flash effect for new high score."""
	if best_score_label:
		best_score_label.modulate = Color.GOLD
		var tween = create_tween()
		tween.set_loops(3)
		tween.tween_property(best_score_label, "modulate", Color.WHITE, 0.3)
		tween.tween_property(best_score_label, "modulate", Color.GOLD, 0.3)

extends Node

# Score system
var current_score: int = 0
var high_score: int = 0
var total_bricks: int = 0
var bricks_remaining: int = 0

# Lives system
var lives: int = 3
const MAX_LIVES: int = 3

# Combo system
var combo_count: int = 0
var combo_multiplier: float = 1.0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 2.0  # Seconds before combo resets

# Signals
signal score_changed(new_score: int)
signal brick_destroyed(position: Vector2, points: int)
signal ball_lost()
signal game_won()
signal game_over()
signal lives_changed(new_lives: int)
signal combo_changed(combo: int, multiplier: float)

func _process(delta: float) -> void:
	# Combo timeout
	if combo_count > 0:
		combo_timer += delta
		if combo_timer >= COMBO_TIMEOUT:
			reset_combo()

func reset_game() -> void:
	current_score = 0
	total_bricks = 0
	bricks_remaining = 0
	lives = MAX_LIVES
	combo_count = 0
	combo_multiplier = 1.0
	combo_timer = 0.0
	score_changed.emit(current_score)
	lives_changed.emit(lives)
	combo_changed.emit(combo_count, combo_multiplier)

func add_score(points: int) -> void:
	var actual_points = int(points * combo_multiplier)
	current_score += actual_points
	if current_score > high_score:
		high_score = current_score
	score_changed.emit(current_score)

func set_brick_count(count: int) -> void:
	total_bricks = count
	bricks_remaining = count

func on_brick_destroyed(brick_position: Vector2) -> void:
	bricks_remaining -= 1
	
	# Update combo
	combo_count += 1
	combo_timer = 0.0
	combo_multiplier = min(1.0 + (combo_count - 1) * 0.5, 5.0)  # Max 5x
	combo_changed.emit(combo_count, combo_multiplier)
	
	# Calculate score with multiplier
	var base_points = 10
	var actual_points = int(base_points * combo_multiplier)
	add_score(base_points)
	
	brick_destroyed.emit(brick_position, actual_points)
	
	if bricks_remaining <= 0:
		game_won.emit()

func reset_combo() -> void:
	combo_count = 0
	combo_multiplier = 1.0
	combo_timer = 0.0
	combo_changed.emit(combo_count, combo_multiplier)

func on_ball_lost() -> void:
	lives -= 1
	reset_combo()
	lives_changed.emit(lives)
	
	if lives <= 0:
		game_over.emit()
	else:
		ball_lost.emit()

func save_high_score() -> void:
	var file = FileAccess.open("user://highscore.save", FileAccess.WRITE)
	if file:
		file.store_32(high_score)
		file.close()

func load_high_score() -> void:
	if FileAccess.file_exists("user://highscore.save"):
		var file = FileAccess.open("user://highscore.save", FileAccess.READ)
		if file:
			high_score = file.get_32()
			file.close()

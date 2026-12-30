extends Node2D
## Procedural obstacle spawner with pattern generation and difficulty scaling

# Reference to the object pool
@onready var pool: Node = get_node_or_null("../ObstaclePool")

# Spawning state
var _spawn_timer: float = 0.0
var _current_spawn_interval: float = Settings.BASE_SPAWN_INTERVAL
var _elapsed_time: float = 0.0
var _is_spawning: bool = false

# Pattern definitions
enum Pattern {
	SINGLE_SPIKE,
	DOUBLE_SPIKE,  # Two spikes with gap (passable)
	BLOCK_SINGLE,
	BLOCK_SPACED,  # Two blocks with gap (passable)
	COIN_LINE,
	SPIKE_COIN_COMBO,
	GAP  # Empty space for breathing room
}

# Track last spawn for spacing
var _last_spawn_x: float = 0.0
var _min_spacing: float = 300.0  # Increased spacing between patterns


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	if not _is_spawning:
		return
	
	_elapsed_time += delta
	_spawn_timer -= delta
	
	if _spawn_timer <= 0:
		_spawn_pattern()
		_spawn_timer = _current_spawn_interval


func _spawn_pattern() -> void:
	if not pool:
		pool = get_node_or_null("../ObstaclePool")
		if not pool:
			push_warning("ObstacleSpawner: No pool found!")
			return
	
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	var spawn_x = player.global_position.x + Settings.SPAWN_OFFSET
	
	# Ensure minimum spacing
	if spawn_x < _last_spawn_x + _min_spacing:
		spawn_x = _last_spawn_x + _min_spacing
	
	# Choose a random pattern
	var pattern = _choose_pattern()
	
	match pattern:
		Pattern.SINGLE_SPIKE:
			_spawn_single_spike(spawn_x)
		Pattern.DOUBLE_SPIKE:
			_spawn_double_spike(spawn_x)
		Pattern.BLOCK_SINGLE:
			_spawn_single_block(spawn_x)
		Pattern.BLOCK_SPACED:
			_spawn_spaced_blocks(spawn_x)
		Pattern.COIN_LINE:
			_spawn_coin_line(spawn_x)
		Pattern.SPIKE_COIN_COMBO:
			_spawn_spike_coin_combo(spawn_x)
		Pattern.GAP:
			# Just spawn some coins in the gap
			_spawn_coin_arc(spawn_x)


func _choose_pattern() -> Pattern:
	# Weight patterns based on difficulty
	var weights = [
		30,  # SINGLE_SPIKE - common
		15,  # DOUBLE_SPIKE - less common
		25,  # BLOCK_SINGLE - common
		10,  # BLOCK_SPACED - less common
		15,  # COIN_LINE - reward
		5,   # SPIKE_COIN_COMBO - challenge
		10   # GAP - breathing room (more gaps = easier)
	]
	
	# Increase hazard weights as time passes
	if _elapsed_time > 30.0:
		weights[1] += 5   # More double spikes
		weights[3] += 5   # More spaced blocks
		weights[5] += 5   # More combos
	
	var total = 0
	for w in weights:
		total += w
	
	var roll = randi() % total
	var cumulative = 0
	
	for i in range(weights.size()):
		cumulative += weights[i]
		if roll < cumulative:
			return i as Pattern
	
	return Pattern.SINGLE_SPIKE


func _spawn_single_spike(x: float) -> void:
	var spike = pool.get_object("spike")
	if spike:
		var pos = Vector2(x, Settings.GROUND_Y - 16)
		spike.activate(pos, pool, "spike")
		_last_spawn_x = x


func _spawn_double_spike(x: float) -> void:
	# Two spikes close together (must jump over both)
	for i in range(2):
		var spike = pool.get_object("spike")
		if spike:
			var pos = Vector2(x + i * 50, Settings.GROUND_Y - 16)  # Close together
			spike.activate(pos, pool, "spike")
	_last_spawn_x = x + 50


func _spawn_single_block(x: float) -> void:
	var block = pool.get_object("block")
	if block:
		var pos = Vector2(x, Settings.GROUND_Y)  # Block sits on ground
		block.activate(pos, pool, "block")
		_last_spawn_x = x


func _spawn_spaced_blocks(x: float) -> void:
	# Two blocks close together (can jump on both or over)
	for i in range(2):
		var block = pool.get_object("block")
		if block:
			var pos = Vector2(x + i * 60, Settings.GROUND_Y)  # Close together
			block.activate(pos, pool, "block")
	_last_spawn_x = x + 60


func _spawn_coin_line(x: float) -> void:
	for i in range(5):
		var coin = pool.get_object("coin")
		if coin:
			var pos = Vector2(x + i * 40, Settings.GROUND_Y - 80)
			coin.activate(pos, pool)
	_last_spawn_x = x + 160


func _spawn_coin_arc(x: float) -> void:
	# Arc of coins for jumping through
	var arc_points = [
		Vector2(0, -50),
		Vector2(40, -80),
		Vector2(80, -100),
		Vector2(120, -80),
		Vector2(160, -50)
	]
	
	for offset in arc_points:
		var coin = pool.get_object("coin")
		if coin:
			var pos = Vector2(x + offset.x, Settings.GROUND_Y + offset.y)
			coin.activate(pos, pool)
	_last_spawn_x = x + 160


func _spawn_spike_coin_combo(x: float) -> void:
	# Spike on ground with coins above (requires jump)
	_spawn_single_spike(x)
	
	# Coins above the spike
	for i in range(3):
		var coin = pool.get_object("coin")
		if coin:
			var pos = Vector2(x + i * 40, Settings.GROUND_Y - 120)
			coin.activate(pos, pool)
	_last_spawn_x = x + 80


## Start spawning obstacles
func start_spawning() -> void:
	_is_spawning = true
	_spawn_timer = _current_spawn_interval
	_elapsed_time = 0.0
	_last_spawn_x = 0.0


## Stop spawning obstacles
func stop_spawning() -> void:
	_is_spawning = false


## Increase difficulty (decrease spawn interval)
func increase_difficulty() -> void:
	_current_spawn_interval = max(
		_current_spawn_interval - Settings.SPAWN_INTERVAL_REDUCTION,
		Settings.MIN_SPAWN_INTERVAL
	)
	_min_spacing = max(_min_spacing - 5.0, 100.0)


## Reset spawner state
func reset_spawner() -> void:
	_is_spawning = false
	_spawn_timer = 0.0
	_current_spawn_interval = Settings.BASE_SPAWN_INTERVAL
	_elapsed_time = 0.0
	_last_spawn_x = 0.0
	_min_spacing = 150.0

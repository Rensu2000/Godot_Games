# obstacle_spawner.gd - Spawns obstacles and coins with increasing difficulty
extends Node2D

signal obstacle_spawned(obstacle: Node)
signal coin_spawned(coin: Node)

@export var pool: Node
@export var player: Node2D

var spawn_timer: float = 0.0
var current_spawn_interval: float = Settings.BASE_SPAWN_INTERVAL
var run_speed: float = Settings.RUN_SPEED_START
var difficulty_level: int = 0
var is_spawning: bool = false

# Spawn patterns
enum SpawnType { BOMB, BIRD, COIN, BOMB_PAIR, COIN_LINE }

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	if not is_spawning or pool == null:
		return
	
	spawn_timer -= delta
	
	if spawn_timer <= 0:
		_spawn_pattern()
		spawn_timer = current_spawn_interval

func start_spawning() -> void:
	"""Start the spawner."""
	is_spawning = true
	spawn_timer = current_spawn_interval * 0.5  # First spawn comes quickly

func stop_spawning() -> void:
	"""Stop spawning new obstacles."""
	is_spawning = false

func set_run_speed(speed: float) -> void:
	"""Update the run speed for obstacle movement."""
	run_speed = speed

func increase_difficulty() -> void:
	"""Called periodically to increase spawn rate."""
	difficulty_level += 1
	current_spawn_interval = max(
		Settings.MIN_SPAWN_INTERVAL,
		Settings.BASE_SPAWN_INTERVAL - (difficulty_level * Settings.SPAWN_RATE_DECREASE)
	)

func _spawn_pattern() -> void:
	"""Choose and spawn a pattern based on difficulty."""
	var pattern_weights = _get_pattern_weights()
	var total_weight = 0.0
	for w in pattern_weights.values():
		total_weight += w
	
	var roll = randf() * total_weight
	var cumulative = 0.0
	var chosen_pattern = SpawnType.BOMB
	
	for pattern in pattern_weights:
		cumulative += pattern_weights[pattern]
		if roll <= cumulative:
			chosen_pattern = pattern
			break
	
	_execute_pattern(chosen_pattern)

func _get_pattern_weights() -> Dictionary:
	"""Get spawn pattern weights based on difficulty."""
	var weights = {
		SpawnType.BOMB: 3.0,
		SpawnType.COIN: 2.0,
	}
	
	# Add birds at difficulty 2+
	if difficulty_level >= 2:
		weights[SpawnType.BIRD] = 2.0
	
	# Add bomb pairs at difficulty 4+
	if difficulty_level >= 4:
		weights[SpawnType.BOMB_PAIR] = 1.5
	
	# Add coin lines at difficulty 3+
	if difficulty_level >= 3:
		weights[SpawnType.COIN_LINE] = 1.5
	
	return weights

func _execute_pattern(pattern: SpawnType) -> void:
	"""Execute a spawn pattern."""
	var spawn_x = get_viewport_rect().size.x + Settings.SPAWN_DISTANCE
	
	match pattern:
		SpawnType.BOMB:
			_spawn_bomb(spawn_x)
		SpawnType.BIRD:
			_spawn_bird(spawn_x)
		SpawnType.COIN:
			_spawn_coin(spawn_x, Settings.GROUND_Y - 80)
		SpawnType.BOMB_PAIR:
			_spawn_bomb(spawn_x)
			_spawn_bomb(spawn_x + Settings.BOMB_GAP_MIN)
		SpawnType.COIN_LINE:
			for i in range(3):
				_spawn_coin(spawn_x + (i * 60), Settings.GROUND_Y - 80)

func _spawn_bomb(x_pos: float) -> void:
	"""Spawn a bomb at ground level."""
	var bomb = pool.get_object("bomb")
	if bomb:
		var pos = Vector2(x_pos, Settings.GROUND_Y - 30)  # Slightly above ground
		bomb.activate(pos, run_speed)
		if not bomb.hit_player.is_connected(_on_obstacle_hit_player):
			bomb.hit_player.connect(_on_obstacle_hit_player.bind(bomb), CONNECT_ONE_SHOT)
		obstacle_spawned.emit(bomb)

func _spawn_bird(x_pos: float) -> void:
	"""Spawn a bird at random height."""
	var bird = pool.get_object("bird")
	if bird:
		var height = Settings.GROUND_Y - randf_range(Settings.BIRD_HEIGHT_LOW, Settings.BIRD_HEIGHT_HIGH)
		var pos = Vector2(x_pos, height)
		bird.activate(pos, run_speed)
		if not bird.hit_player.is_connected(_on_obstacle_hit_player):
			bird.hit_player.connect(_on_obstacle_hit_player.bind(bird), CONNECT_ONE_SHOT)
		obstacle_spawned.emit(bird)

func _spawn_coin(x_pos: float, y_pos: float) -> void:
	"""Spawn a coin at specified position."""
	var coin = pool.get_object("coin")
	if coin:
		var pos = Vector2(x_pos, y_pos)
		coin.activate(pos, run_speed)
		if not coin.collected.is_connected(_on_coin_collected):
			coin.collected.connect(_on_coin_collected.bind(coin), CONNECT_ONE_SHOT)
		coin_spawned.emit(coin)

func _on_obstacle_hit_player(_obstacle: Node) -> void:
	"""Forward hit signal - trigger player death."""
	if player and player.has_method("die"):
		player.die()

func _on_coin_collected(_coin: Node) -> void:
	"""Forward collection - notify player to trigger coin_collected signal."""
	if player and player.has_method("collect_coin"):
		player.collect_coin()

func reset() -> void:
	"""Reset spawner for new game."""
	spawn_timer = 0.0
	current_spawn_interval = Settings.BASE_SPAWN_INTERVAL
	run_speed = Settings.RUN_SPEED_START
	difficulty_level = 0
	is_spawning = false
	
	if pool:
		pool.release_all()

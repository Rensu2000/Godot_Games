extends Node
## Object pool for efficient obstacle/coin reuse
## Prevents runtime allocations by pre-instantiating objects

# Preloaded scenes
var _spike_scene: PackedScene = preload("res://scenes/spike.tscn")
var _block_scene: PackedScene = preload("res://scenes/block.tscn")
var _coin_scene: PackedScene = preload("res://scenes/coin.tscn")

# Object pools (arrays of inactive objects)
var _spike_pool: Array[Node2D] = []
var _block_pool: Array[Node2D] = []
var _coin_pool: Array[Node2D] = []

# Active objects (for cleanup)
var _active_spikes: Array[Node2D] = []
var _active_blocks: Array[Node2D] = []
var _active_coins: Array[Node2D] = []


func _ready() -> void:
	_initialize_pools()


func _initialize_pools() -> void:
	# Pre-instantiate spikes
	for i in range(Settings.POOL_SIZE_SPIKES):
		var spike = _spike_scene.instantiate()
		spike.visible = false
		spike.global_position = Vector2(-1000, -1000)
		add_child(spike)
		_spike_pool.append(spike)
	
	# Pre-instantiate blocks
	for i in range(Settings.POOL_SIZE_BLOCKS):
		var block = _block_scene.instantiate()
		block.visible = false
		block.global_position = Vector2(-1000, -1000)
		add_child(block)
		_block_pool.append(block)
	
	# Pre-instantiate coins
	for i in range(Settings.POOL_SIZE_COINS):
		var coin = _coin_scene.instantiate()
		coin.visible = false
		coin.global_position = Vector2(-1000, -1000)
		add_child(coin)
		_coin_pool.append(coin)


## Get an object from the pool
func get_object(type: String) -> Node2D:
	var obj: Node2D = null
	
	match type:
		"spike":
			if _spike_pool.size() > 0:
				obj = _spike_pool.pop_back()
				_active_spikes.append(obj)
			else:
				# Pool exhausted, create new instance
				obj = _spike_scene.instantiate()
				add_child(obj)
				_active_spikes.append(obj)
		
		"block":
			if _block_pool.size() > 0:
				obj = _block_pool.pop_back()
				_active_blocks.append(obj)
			else:
				obj = _block_scene.instantiate()
				add_child(obj)
				_active_blocks.append(obj)
		
		"coin":
			if _coin_pool.size() > 0:
				obj = _coin_pool.pop_back()
				_active_coins.append(obj)
			else:
				obj = _coin_scene.instantiate()
				add_child(obj)
				_active_coins.append(obj)
	
	return obj


## Return an object to the pool
func release_object(obj: Node2D, type: String) -> void:
	match type:
		"spike":
			if obj in _active_spikes:
				_active_spikes.erase(obj)
			if obj not in _spike_pool:
				_spike_pool.append(obj)
		
		"block":
			if obj in _active_blocks:
				_active_blocks.erase(obj)
			if obj not in _block_pool:
				_block_pool.append(obj)
		
		"coin":
			if obj in _active_coins:
				_active_coins.erase(obj)
			if obj not in _coin_pool:
				_coin_pool.append(obj)


## Release all active objects back to pools
func release_all() -> void:
	for spike in _active_spikes.duplicate():
		if spike.has_method("deactivate"):
			spike.deactivate()
		else:
			spike.visible = false
			spike.global_position = Vector2(-1000, -1000)
			_spike_pool.append(spike)
	_active_spikes.clear()
	
	for block in _active_blocks.duplicate():
		if block.has_method("deactivate"):
			block.deactivate()
		else:
			block.visible = false
			block.global_position = Vector2(-1000, -1000)
			_block_pool.append(block)
	_active_blocks.clear()
	
	for coin in _active_coins.duplicate():
		if coin.has_method("deactivate"):
			coin.deactivate()
		else:
			coin.visible = false
			coin.global_position = Vector2(-1000, -1000)
			_coin_pool.append(coin)
	_active_coins.clear()

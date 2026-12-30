# pool.gd - Object pooling system for performance
extends Node

var pools: Dictionary = {}
var scene_paths: Dictionary = {
	"bomb": "res://scenes/bomb.tscn",
	"bird": "res://scenes/bird.tscn",
	"coin": "res://scenes/coin.tscn"
}

func _ready() -> void:
	# Initialize pools
	_create_pool("bomb", Settings.BOMB_POOL_SIZE)
	_create_pool("bird", Settings.BIRD_POOL_SIZE)
	_create_pool("coin", Settings.COIN_POOL_SIZE)

func _create_pool(type: String, count: int) -> void:
	"""Pre-instantiate objects for a pool."""
	if not scene_paths.has(type):
		push_error("Unknown pool type: " + type)
		return
	
	var scene = load(scene_paths[type])
	if scene == null:
		push_error("Failed to load scene: " + scene_paths[type])
		return
	
	pools[type] = []
	
	for i in range(count):
		var instance = scene.instantiate()
		instance.deactivate()
		add_child(instance)
		pools[type].append(instance)

func get_object(type: String) -> Node:
	"""Get an inactive object from the pool."""
	if not pools.has(type):
		push_error("Pool not found: " + type)
		return null
	
	# Find an inactive object
	for obj in pools[type]:
		if not obj.is_active:
			return obj
	
	# Pool exhausted, create a new one (with warning)
	push_warning("Pool exhausted for type: " + type + ", creating new instance")
	var scene = load(scene_paths[type])
	var instance = scene.instantiate()
	instance.deactivate()
	add_child(instance)
	pools[type].append(instance)
	return instance

func release_object(obj: Node) -> void:
	"""Return an object to its pool (deactivate it)."""
	if obj.has_method("deactivate"):
		obj.deactivate()

func release_all() -> void:
	"""Deactivate all pooled objects."""
	for type in pools:
		for obj in pools[type]:
			if obj.has_method("deactivate"):
				obj.deactivate()

func get_active_count(type: String) -> int:
	"""Get count of active objects of a type."""
	if not pools.has(type):
		return 0
	
	var count = 0
	for obj in pools[type]:
		if obj.is_active:
			count += 1
	return count

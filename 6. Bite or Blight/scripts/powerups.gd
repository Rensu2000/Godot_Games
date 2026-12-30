extends Node
class_name PowerupManager

## Signal emitted when a power-up is activated
signal powerup_activated(type: Item.ItemType, duration: float)
## Signal emitted when a power-up expires
signal powerup_expired(type: Item.ItemType)

## Reference to the game controller
var game_controller: Node

## Active power-ups tracking
var active_shield: bool = false
var speed_boost_active: bool = false
var slowdown_active: bool = false

## Timer references
var shield_timer: Timer
var speed_timer: Timer
var slowdown_timer: Timer

func _ready() -> void:
	# Create timers for each power-up
	shield_timer = Timer.new()
	shield_timer.one_shot = true
	shield_timer.timeout.connect(_on_shield_timeout)
	add_child(shield_timer)
	
	speed_timer = Timer.new()
	speed_timer.one_shot = true
	speed_timer.timeout.connect(_on_speed_timeout)
	add_child(speed_timer)
	
	slowdown_timer = Timer.new()
	slowdown_timer.one_shot = true
	slowdown_timer.timeout.connect(_on_slowdown_timeout)
	add_child(slowdown_timer)

func activate_powerup(type: Item.ItemType) -> void:
	"""Activate a power-up with random duration between 5-10 seconds"""
	var duration: float = randf_range(5.0, 10.0)
	
	match type:
		Item.ItemType.POWERUP_APPLE:
			_activate_shield(duration)
		Item.ItemType.POWERUP_BANANA:
			_activate_speed_boost(duration)
		Item.ItemType.POWERUP_CARROT:
			_activate_slowdown(duration)
	
	powerup_activated.emit(type, duration)

func _activate_shield(duration: float) -> void:
	"""Activate shield power-up - blocks next junk food hit"""
	active_shield = true
	shield_timer.start(duration)
	print("Shield activated for %.1f seconds" % duration)

func _activate_speed_boost(duration: float) -> void:
	"""Activate speed boost - doubles basket movement speed"""
	speed_boost_active = true
	speed_timer.start(duration)
	print("Speed boost activated for %.1f seconds" % duration)

func _activate_slowdown(duration: float) -> void:
	"""Activate slowdown - reduces falling item speed"""
	slowdown_active = true
	slowdown_timer.start(duration)
	print("Slowdown activated for %.1f seconds" % duration)

func _on_shield_timeout() -> void:
	"""Called when shield duration expires"""
	active_shield = false
	powerup_expired.emit(Item.ItemType.POWERUP_APPLE)
	print("Shield expired")

func _on_speed_timeout() -> void:
	"""Called when speed boost duration expires"""
	speed_boost_active = false
	powerup_expired.emit(Item.ItemType.POWERUP_BANANA)
	print("Speed boost expired")

func _on_slowdown_timeout() -> void:
	"""Called when slowdown duration expires"""
	slowdown_active = false
	powerup_expired.emit(Item.ItemType.POWERUP_CARROT)
	print("Slowdown expired")

func consume_shield() -> bool:
	"""Consume the shield if active. Returns true if shield was consumed."""
	if active_shield:
		active_shield = false
		shield_timer.stop()
		powerup_expired.emit(Item.ItemType.POWERUP_APPLE)
		print("Shield consumed blocking junk food")
		return true
	return false

func is_speed_boost_active() -> bool:
	return speed_boost_active

func is_slowdown_active() -> bool:
	return slowdown_active

func get_shield_time_remaining() -> float:
	return shield_timer.time_left if active_shield else 0.0

func get_speed_time_remaining() -> float:
	return speed_timer.time_left if speed_boost_active else 0.0

func get_slowdown_time_remaining() -> float:
	return slowdown_timer.time_left if slowdown_active else 0.0
